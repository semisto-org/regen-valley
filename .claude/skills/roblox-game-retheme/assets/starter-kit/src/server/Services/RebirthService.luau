--[[
	ServerScriptService.Server.Services.RebirthService  (ModuleScript)
	Rebirth : coût croissant, remise à zéro des chemins listés dans M.Rebirth.reset, multiplicateur permanent.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Formulas = require(Shared.Lib.Formulas)
local Util = require(Shared.Lib.Util)

local Guard = require(script.Parent.Parent.Guard)

local Rebirth = {}
local Data, Economy, Units

local function doRebirth(player: Player)
	local data = Data.get(player)
	if not data then
		return
	end
	local R = M.Rebirth
	local cost = Formulas.rebirthCost(data, M)
	if (data.currencies[R.cost.currency] or 0) < cost then
		Economy.notify(player, "err.funds")
		return
	end
	-- Le coût n'est pas « dépensé » : la monnaie est remise à zéro par le reset (comme dans la plupart des jeux).
	-- Si l'original déduit le coût sans reset de la monnaie, remplacer par Economy.spend.
	local template = M.dataTemplate()
	for _, path in R.reset do
		Util.resetPath(data, template, path)
	end
	data.rebirths += 1
	if R.reward then
		data.currencies[R.reward.currency] += R.reward.amount
	end
	Units.ensureStarter(player)
	Data.push(player) -- beaucoup de clés ont changé : état complet
	Units.applyVisual(player)
	Economy.refreshLeaderstats(player)
	Economy.notify(player, "ok.rebirth")
end

function Rebirth.init(services)
	Data = services.DataService
	Economy = services.EconomyService
	Units = services.UnitService
end

function Rebirth.start()
	Guard.event("Rebirth", { rate = 0.5, burst = 1 }, doRebirth)
end

return Rebirth
