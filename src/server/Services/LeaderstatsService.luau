--!nonstrict
-- Affiche Coins et Level dans le classement Roblox (leaderstats), synchronisés avec DataService.

local Players = game:GetService("Players")

local LeaderstatsService = {}
local DataService

local STATS = { "Coins", "Level" }

function LeaderstatsService:Init(services)
	DataService = services.DataService
end

local function setup(player: Player)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	for _, stat in STATS do
		local value = Instance.new("IntValue")
		value.Name = stat
		value.Parent = folder
	end
	folder.Parent = player

	while player.Parent and not DataService:IsLoaded(player) do
		task.wait(0.1)
	end
	for _, stat in STATS do
		folder[stat].Value = DataService:Get(player, stat) or 0
	end
end

function LeaderstatsService:Start()
	Players.PlayerAdded:Connect(setup)
	for _, player in Players:GetPlayers() do
		task.spawn(setup, player)
	end
end

return LeaderstatsService
