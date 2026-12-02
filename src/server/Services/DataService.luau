--!strict
-- Données joueur avec ProfileStore (verrou de session : pas de duplication entre serveurs).
-- ProfileStore sauvegarde tout seul (toutes les 5 min, au départ du joueur, à l'arrêt du serveur).
-- Dans une place non publiée, il passe en mode simulé : rien n'est sauvegardé, rien ne plante.
-- API : Get(player, key), Set(player, key, value), Increment(player, key, delta), IsLoaded(player),
--       GetProfile(player) (réservé à ShopService pour les reçus d'achat)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

-- Clés internes, jamais envoyées au client.
local INTERNAL_KEYS = { PurchaseIds = true }

local template = table.clone(Config.DefaultData) :: any
template.PurchaseIds = {}

local store = ProfileStore.New(Config.DataStoreName, template)
local profiles: { [Player]: any } = {}

local DataService = {}

local function sendAll(player: Player, data: { [string]: any })
	local remote = Remotes.get("DataChanged")
	for key, value in data do
		if not INTERNAL_KEYS[key] then
			remote:FireClient(player, key, value)
		end
	end
end

local function load(player: Player)
	local profile = store:StartSessionAsync(`player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		-- Les serveurs Roblox n'ont pas pu charger les données : mieux vaut réessayer que tout perdre.
		player:Kick(Config.Messages.DataLoadFailed)
		return
	end

	profile:AddUserId(player.UserId) -- RGPD
	profile:Reconcile() -- ajoute les nouvelles clés de DefaultData aux anciens joueurs
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick(Config.Messages.SessionEnded)
	end)

	if player.Parent == Players then
		profiles[player] = profile
		sendAll(player, profile.Data)
	else
		profile:EndSession()
	end
end

function DataService:Get(player: Player, key: string): any
	local profile = profiles[player]
	return profile and profile.Data[key]
end

function DataService:Set(player: Player, key: string, value: any)
	local profile = profiles[player]
	if not profile then
		return
	end
	profile.Data[key] = value
	Remotes.get("DataChanged"):FireClient(player, key, value)

	local stats = player:FindFirstChild("leaderstats")
	local stat = stats and stats:FindFirstChild(key)
	if stat and stat:IsA("ValueBase") then
		(stat :: any).Value = value
	end
end

function DataService:Increment(player: Player, key: string, delta: number): number
	local new = (self:Get(player, key) or 0) + delta
	self:Set(player, key, new)
	return new
end

function DataService:IsLoaded(player: Player): boolean
	return profiles[player] ~= nil
end

function DataService:GetProfile(player: Player): any
	return profiles[player]
end

function DataService:Init()
	Remotes.get("DataChanged") -- crée les remotes côté serveur
end

function DataService:Start()
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			profile:EndSession()
		end
	end)
end

return DataService
