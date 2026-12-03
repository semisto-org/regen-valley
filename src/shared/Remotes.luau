--!strict
-- Toutes les RemoteEvents du jeu, déclarées ici et nulle part ailleurs.
-- Serveur : Remotes.get("Nom") les crée. Client : Remotes.get("Nom") les attend.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = {
	"DataChanged", -- serveur -> client : (key: string, value: any)
	"ShopPrompt", -- client -> serveur : (kind: "Pass" | "Product", name: string)
	"Toast", -- serveur -> client : (text: string, sound: string?) ; sound = clé de Config.Sounds
}

local FOLDER_NAME = "Remotes"

local Remotes = {}

local function folder(): Folder
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing then
			return existing :: Folder
		end
		local f = Instance.new("Folder")
		f.Name = FOLDER_NAME
		f.Parent = ReplicatedStorage
		for _, name in NAMES do
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = f
		end
		return f
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

function Remotes.get(name: string): RemoteEvent
	assert(table.find(NAMES, name), `Remote inconnue : {name} (ajoute-la dans Remotes.luau)`)
	return folder():WaitForChild(name) :: RemoteEvent
end

return Remotes
