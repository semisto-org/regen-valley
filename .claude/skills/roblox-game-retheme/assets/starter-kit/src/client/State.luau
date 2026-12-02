--[[
	StarterPlayerScripts.Client.State  (ModuleScript)
	Miroir LECTURE SEULE des données du joueur, alimenté par le serveur (remote State).
	Le client n'écrit jamais dedans : il envoie des demandes via Net, le serveur répond par un nouvel état.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Lib.Net)

local State = { data = {}, ready = false }

local changed = Instance.new("BindableEvent")
local remote = Net.get("State")

remote.OnClientEvent:Connect(function(payload)
	for k, v in payload do
		State.data[k] = v
	end
	State.ready = true
	for k in payload do
		changed:Fire(k)
	end
end)

-- Appelle fn() quand l'une des clés change (et tout de suite si l'état est déjà là).
-- Plusieurs changements dans la même frame = un seul appel.
function State.on(keys, fn)
	local watched = {}
	if type(keys) == "string" then
		watched[keys] = true
	else
		for _, k in keys do
			watched[k] = true
		end
	end
	local scheduled = false
	local function schedule()
		if scheduled then
			return
		end
		scheduled = true
		task.defer(function()
			scheduled = false
			fn()
		end)
	end
	if State.ready then
		schedule()
	end
	return changed.Event:Connect(function(k)
		if watched[k] then
			schedule()
		end
	end)
end

-- Demande l'état complet (à appeler une fois l'UI montée).
function State.request()
	remote:FireServer()
end

return State
