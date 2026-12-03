--!strict
-- Déroulé d'une session : jour, nuit avec la bande de ratons, puis le message « reviens demain ».
-- L'heure est propre à chaque joueur : le serveur pose l'attribut Phase, le client règle sa lumière.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local SessionService = {}
local DataService: any
local RaccoonService: any

-- Attend une condition, ou renvoie false si le joueur part.
local function waitFor(player: Player, condition: () -> boolean): boolean
	while player.Parent == Players do
		if condition() then
			return true
		end
		task.wait(1)
	end
	return false
end

local function run(player: Player)
	player:SetAttribute("Phase", "Day")
	if not waitFor(player, function()
		return player:GetAttribute("PlotReady") == true
	end) then
		return
	end
	local started = os.clock()
	local function free(): boolean
		return (DataService:Get(player, "Step") or 0) >= Config.Steps.Free
			and not RaccoonService:IsChased(player)
	end

	if
		not waitFor(player, function()
			return os.clock() - started >= Config.Session.NightAt and free()
		end)
	then
		return
	end
	player:SetAttribute("Phase", "Night")
	task.wait(Config.Session.BandDelay)
	if player.Parent ~= Players then
		return
	end
	RaccoonService:Band(player)

	if
		not waitFor(player, function()
			return os.clock() - started >= Config.Session.EndAt and free()
		end)
	then
		return
	end
	player:SetAttribute("Phase", "End")
	task.wait(Config.Session.EndBanner)
	if player.Parent == Players then
		player:SetAttribute("Phase", "Day")
	end
end

function SessionService:Init(services: any)
	DataService = services.DataService
	RaccoonService = services.RaccoonService
end

function SessionService:Start()
	Players.PlayerAdded:Connect(run)
	for _, player in Players:GetPlayers() do
		task.spawn(run, player)
	end
end

return SessionService
