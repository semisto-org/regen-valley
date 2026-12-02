--[[
	ServerScriptService.Server.Services.DataService  (ModuleScript)

	Sauvegarde DataStore avec :
	  - verrou de session (empêche deux serveurs d'écrire la même sauvegarde -> pas de duplication d'objets)
	  - retries exponentiels, autosave, sauvegarde à la sortie et à la fermeture du serveur
	  - réconciliation avec le template (nouveaux champs) + migrations versionnées
	  - réplication vers le client par clés de premier niveau (remote State)
	  - repli « données temporaires » en Studio si l'accès aux API n'est pas activé

	Pour un jeu en production à fort trafic, ProfileStore (open source, MIT) est une alternative éprouvée ;
	ce module suffit pour un projet de taille raisonnable.
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Net = require(Shared.Lib.Net)
local Theme = require(Shared.Lib.Theme)
local Util = require(Shared.Lib.Util)

local DataService = {}

local AUTOSAVE_INTERVAL = 120
local LOCK_EXPIRY = AUTOSAVE_INTERVAL * 3 -- un verrou non rafraîchi depuis 6 min est considéré mort
local LOAD_ATTEMPTS = 6
local SESSION_ID = HttpService:GenerateGUID(false)
local PRIVATE_KEYS = { _lock = true, receipts = true } -- jamais envoyé au client

-- Migrations : MIGRATIONS[v] transforme une donnée de version v en version v+1.
local MIGRATIONS = {
	-- [1] = function(data) data.nouveauChamp = data.ancienChamp; data.ancienChamp = nil end,
}
local CURRENT_VERSION = M.dataTemplate()._v

local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("PlayerData_" .. M.DataKey)
end)

local profiles = {} -- [Player] = { data = table, temporary = bool }
local loadedListeners = {}

local function keyOf(player: Player): string
	return "u_" .. player.UserId
end

local function retry(attempts: number, fn)
	local lastErr
	for i = 1, attempts do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		local msg = tostring(result)
		if RunService:IsStudio() and (msg:find("Studio") or msg:find("publish") or msg:find("403")) then
			break -- accès API désactivé en Studio : inutile d'insister
		end
		if i < attempts then
			task.wait(math.min(2 ^ i, 10))
		end
	end
	return false, lastErr
end

local function migrate(data)
	local v = data._v or 1
	while v < CURRENT_VERSION do
		local step = MIGRATIONS[v]
		if step then
			step(data)
		end
		v += 1
	end
	data._v = CURRENT_VERSION
end

local function load(player: Player)
	if not store then
		return nil, "datastore indisponible"
	end
	for _ = 1, LOAD_ATTEMPTS do
		local lockedElsewhere = false
		local ok, result = retry(3, function()
			return store:UpdateAsync(keyOf(player), function(old)
				lockedElsewhere = false -- la transform peut être rappelée : repartir de zéro
				old = old or M.dataTemplate()
				local lock = old._lock
				if lock and lock.id ~= SESSION_ID and os.time() - lock.t < LOCK_EXPIRY then
					lockedElsewhere = true
					return nil -- annule l'écriture : un autre serveur a la main
				end
				old._lock = { id = SESSION_ID, t = os.time() }
				return old
			end)
		end)
		if not ok then
			return nil, tostring(result)
		end
		if not lockedElsewhere then
			return result
		end
		task.wait(5) -- laisser l'autre serveur finir sa sauvegarde de sortie
	end
	return nil, "sauvegarde verrouillée par un autre serveur"
end

local function save(player: Player, profile, release: boolean): boolean
	if profile.temporary or not store then
		return true
	end
	local snapshot = Util.deepCopy(profile.data)
	snapshot._lock = if release then nil else { id = SESSION_ID, t = os.time() }
	local ok, err = retry(if release then 3 else 4, function()
		return store:UpdateAsync(keyOf(player), function(old)
			if old and old._lock and old._lock.id ~= SESSION_ID then
				return nil -- une autre session a pris la main : ne jamais l'écraser
			end
			if not release and profiles[player] ~= profile then
				return nil -- le joueur est déjà parti : la sauvegarde de sortie fait foi
			end
			return snapshot
		end)
	end)
	if not ok then
		warn(("[DataService] échec de sauvegarde %d : %s"):format(player.UserId, tostring(err)))
	end
	return ok
end

local function release(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	profiles[player] = nil
	save(player, profile, true)
end

local function onPlayerAdded(player: Player)
	local data, err = load(player)
	local temporary = false
	if not data and RunService:IsStudio() then
		warn(
			"[DataService] DataStore indisponible en Studio (" .. tostring(err) .. ") : données temporaires. "
				.. "Pour tester la sauvegarde : publier la place puis Game Settings > Security > Enable Studio Access to API Services."
		)
		data, temporary = M.dataTemplate(), true
	end
	if not player.Parent then -- parti pendant le chargement : rendre le verrou
		if data and not temporary then
			save(player, { data = data }, true)
		end
		return
	end
	if not data then
		player:Kick(Theme.text("sys.load_error", tostring(err)))
		return
	end
	Util.reconcile(data, M.dataTemplate())
	migrate(data)
	profiles[player] = { data = data, temporary = temporary }
	for _, listener in loadedListeners do
		local ok, e = pcall(listener, player, data)
		if not ok then
			warn("[DataService] listener onLoaded : " .. tostring(e))
		end
	end
	DataService.push(player)
end

-------------------------------------------------------------------- API

-- Données du joueur (nil tant que non chargées). Les services modifient cette table puis appellent push().
function DataService.get(player: Player)
	local p = profiles[player]
	return p and p.data
end

-- Itération : for player, profile in DataService.profiles() do ... end
function DataService.profiles()
	return profiles
end

-- Appelé (sans yield) quand les données d'un joueur sont prêtes, AVANT le premier envoi au client.
function DataService.onLoaded(fn)
	table.insert(loadedListeners, fn)
end

-- Envoie au client les clés de premier niveau listées ; sans clé : tout l'état public.
function DataService.push(player: Player, ...: string)
	local profile = profiles[player]
	if not profile then
		return
	end
	local payload = {}
	local n = select("#", ...)
	if n == 0 then
		for k, v in profile.data do
			if not PRIVATE_KEYS[k] then
				payload[k] = v
			end
		end
	else
		for i = 1, n do
			local k = select(i, ...)
			if not PRIVATE_KEYS[k] then
				payload[k] = profile.data[k]
			end
		end
	end
	Net.get("State"):FireClient(player, payload)
end

-- Sauvegarde immédiate (après un achat Robux par exemple).
function DataService.saveNow(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and save(player, profile, false)
end

function DataService.init(_services) end

function DataService.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(release)

	-- Le client redemande l'état complet quand ses scripts sont prêts (évite de rater le 1er envoi).
	local Guard = require(script.Parent.Parent.Guard)
	Guard.event("State", { rate = 0.5, burst = 2 }, function(player)
		DataService.push(player)
	end)

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_INTERVAL)
			for player, profile in profiles do
				task.spawn(save, player, profile, false)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				release(player)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return DataService
