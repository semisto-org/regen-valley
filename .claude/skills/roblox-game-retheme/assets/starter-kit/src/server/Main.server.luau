--[[
	ServerScriptService.Server.Main  (Script)
	Démarre les services dans l'ordre : init (références croisées, sans yield) puis start.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local M = require(ReplicatedStorage.Shared.Config.Mechanics)
local Theme = require(ReplicatedStorage.Shared.Lib.Theme)

Theme.validate(M)

local ORDER = {
	"DataService",
	"MonetizationService",
	"EconomyService",
	"UnitService",
	"GachaService",
	"ZoneService",
	"RebirthService",
}

local servicesFolder = script.Parent:WaitForChild("Services")
local services = {}
for _, name in ORDER do
	services[name] = require(servicesFolder:WaitForChild(name))
end
for _, name in ORDER do
	services[name].init(services)
end
-- DataService démarre en dernier : tous les onLoaded sont branchés avant le premier joueur.
for _, name in ORDER do
	if name ~= "DataService" then
		services[name].start()
	end
end
services.DataService.start()

print("[Server] prêt — thème « " .. Theme.id .. " »")
