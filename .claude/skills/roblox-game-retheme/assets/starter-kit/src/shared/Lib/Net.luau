--[[
	ReplicatedStorage.Shared.Lib.Net  (ModuleScript)
	Déclaration unique de tous les remotes. Le serveur les crée, le client les attend.
	Ajouter un remote = une ligne ici + un handler via Guard (serveur).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DEFINITIONS = {
	-- serveur -> client
	State = "RemoteEvent", -- { [clé de data] = valeur } ; le client le déclenche aussi pour demander l'état complet
	Notify = "RemoteEvent", -- (clé de texte du thème, ...args)
	Fx = "UnreliableRemoteEvent", -- effets non critiques
	-- client -> serveur (toujours validés par Guard)
	ChooseStarter = "RemoteEvent", -- (unitId)
	Equip = "RemoteEvent", -- (uid)
	BuyUnit = "RemoteEvent", -- (unitId)
	BuyUpgrade = "RemoteEvent", -- (upgradeId, count | -1 pour max)
	UnlockZone = "RemoteEvent", -- (zoneId)
	Rebirth = "RemoteEvent", -- ()
	Roll = "RemoteFunction", -- (gachaId, count) -> { ok, results?, err? }
}

local Net = {}
local folder

if RunService:IsServer() then
	folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
	end
	for name, className in DEFINITIONS do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new(className)
			remote.Name = name
			remote.Parent = folder
		end
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end

function Net.get(name: string): any
	assert(DEFINITIONS[name], "[Net] remote non déclaré : " .. tostring(name))
	return folder:WaitForChild(name)
end

return Net
