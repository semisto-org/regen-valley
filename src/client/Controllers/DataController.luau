--!strict
-- Copie locale des données du joueur, mise à jour par le serveur via Remotes "DataChanged".
-- API : DataController:Get(key), DataController:OnChanged(key, callback)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

local data: { [string]: any } = {}
local listeners: { [string]: { (any) -> () } } = {}

local DataController = {}

function DataController:Get(key: string): any
	return data[key]
end

function DataController:OnChanged(key: string, callback: (any) -> ())
	listeners[key] = listeners[key] or {}
	table.insert(listeners[key], callback)
end

function DataController:Start()
	Remotes.get("DataChanged").OnClientEvent:Connect(function(key: string, value: any)
		data[key] = value
		for _, callback in listeners[key] or {} do
			task.spawn(callback, value)
		end
	end)
end

return DataController
