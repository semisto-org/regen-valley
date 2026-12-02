--[[
	ServerScriptService.Server.Services.ZoneService  (ModuleScript)
	Déblocage des zones dans l'ordre. Les portes physiques (Workspace.Map.Gates.<zoneId>) restent solides
	côté serveur ; le client les rend franchissables localement pour les zones débloquées.
	Toute action liée à une zone (tirage, récolte…) re-vérifie data.zones côté serveur.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)

local Guard = require(script.Parent.Parent.Guard)

local Zones = {}
local Data, Economy

local function unlock(player: Player, zoneId)
	if not Guard.oneOf(zoneId, M.ZonesById) then
		return
	end
	local data = Data.get(player)
	local def = M.ZonesById[zoneId]
	if not data or data.zones[zoneId] or not def.unlock then
		return
	end
	local previous = M.Zones[def.rank - 1]
	if previous and not data.zones[previous.id] then
		Economy.notify(player, "err.zone_locked")
		return
	end
	if not Economy.spend(player, def.unlock) then
		Economy.notify(player, "err.funds")
		return
	end
	data.zones[zoneId] = true
	Data.push(player, "zones")
	Economy.notify(player, "ok.unlocked")
end

function Zones.init(services)
	Data = services.DataService
	Economy = services.EconomyService
end

function Zones.start()
	Guard.event("UnlockZone", { rate = 2, burst = 3 }, unlock)

	-- Portes physiques : Workspace.Map.Gates.<zoneId> avec un ProximityPrompt (déclenché côté serveur,
	-- distance vérifiée par Roblox). Le client masque la porte et le prompt pour les zones débloquées.
	local map = workspace:FindFirstChild("Map")
	local gates = map and map:FindFirstChild("Gates")
	if gates then
		for _, zone in M.Zones do
			local gate = gates:FindFirstChild(zone.id)
			local prompt = gate and gate:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				prompt.Triggered:Connect(function(player)
					if Guard.allow(player, "GatePrompt", 2, 3) then
						unlock(player, zone.id)
					end
				end)
			end
		end
	end
end

return Zones
