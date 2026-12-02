--[[
	ServerScriptService.Server.Guard  (ModuleScript)
	Toute entrée client passe par ici : limitation de débit, validation de types, pcall.
	Règle : le client DEMANDE, le serveur VÉRIFIE et DÉCIDE (prix, gains, tirages, distances).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Lib.Net)

local Guard = {}

local buckets = {} -- [Player] = { [clé] = { tokens, last } }

Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
end)

-- Seau à jetons : `perSecond` actions/s en moyenne, `burst` d'affilée au maximum.
function Guard.allow(player: Player, key: string, perSecond: number, burst: number): boolean
	local now = os.clock()
	local perPlayer = buckets[player]
	if not perPlayer then
		perPlayer = {}
		buckets[player] = perPlayer
	end
	local b = perPlayer[key]
	if not b then
		b = { tokens = burst, last = now }
		perPlayer[key] = b
	end
	b.tokens = math.min(burst, b.tokens + (now - b.last) * perSecond)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

-------------------------------------------------------------------- validateurs
function Guard.num(v, min: number, max: number): boolean
	return typeof(v) == "number" and v == v and v >= min and v <= max -- v == v exclut NaN, bornes excluent ±inf
end

function Guard.int(v, min: number, max: number): boolean
	return Guard.num(v, min, max) and v % 1 == 0
end

function Guard.str(v, maxLen: number?): boolean
	return typeof(v) == "string" and #v > 0 and #v <= (maxLen or 64)
end

-- v est une clé existante d'un dictionnaire de config (ex. M.UpgradesById)
function Guard.oneOf(v, dict): boolean
	return typeof(v) == "string" and #v <= 64 and dict[v] ~= nil
end

-- Le personnage du joueur est-il à moins de maxDistance studs de position ?
function Guard.near(player: Player, position: Vector3, maxDistance: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and (root.Position - position).Magnitude <= maxDistance
end

-------------------------------------------------------------------- branchements
local function report(name, player, err)
	warn(("[Guard:%s] %s (%d) : %s"):format(name, player.Name, player.UserId, tostring(err)))
end

-- RemoteEvent client -> serveur. opts = { rate = actions/s, burst = rafale }
function Guard.event(name: string, opts, handler)
	local remote = Net.get(name)
	remote.OnServerEvent:Connect(function(player, ...)
		if not Guard.allow(player, name, opts.rate or 5, opts.burst or 10) then
			return
		end
		local ok, err = pcall(handler, player, ...)
		if not ok then
			report(name, player, err)
		end
	end)
end

-- RemoteFunction : le handler retourne une table { ok = bool, ... }. Jamais d'InvokeClient.
function Guard.invoke(name: string, opts, handler)
	local remote = Net.get(name)
	remote.OnServerInvoke = function(player, ...)
		if not Guard.allow(player, name, opts.rate or 3, opts.burst or 5) then
			return { ok = false, err = "err.rate" }
		end
		local ok, result = pcall(handler, player, ...)
		if not ok then
			report(name, player, result)
			return { ok = false, err = "err.server" }
		end
		return result
	end
end

return Guard
