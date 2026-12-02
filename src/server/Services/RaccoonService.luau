--!strict
-- Le raton laveur : il vole le panier et fuit sur le terrain du joueur. Le toucher suffit à l'attraper.
-- Tout est décidé par le serveur (trajet, capture par distance, butin).
-- API : Steal(player) (première poursuite), Band(player) (bande de la nuit, bloquant), IsChased(player)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local TUNING = Config.Raccoon
local STEP = 0.15 -- secondes entre deux décisions du raton
local REPICK = 2.5 -- il change de cap au moins toutes les REPICK secondes
local MARGIN = 6 -- il reste à cette distance des bords du terrain

type Raccoon = {
	Model: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Waypoint: Vector3,
	PickedAt: number,
	Done: boolean,
}

local RaccoonService = {}
local DataService: any
local FarmService: any

local chased: { [Player]: boolean } = {}
local random = Random.new()

local function rootOf(player: Player): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function weld(part: BasePart, to: BasePart)
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = to
	constraint.Part1 = part
	constraint.Parent = part
end

local function build(position: Vector3, withBasket: boolean): Raccoon
	local model = Instance.new("Model")
	model.Name = "Raccoon"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 3.2)
	root.Color = Color3.fromRGB(128, 128, 134)
	root.Material = Enum.Material.SmoothPlastic
	root.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 0))
	root.Parent = model

	local function add(name: string, size: Vector3, offset: Vector3, color: Color3)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.CanCollide = false
		part.Massless = true
		part.CFrame = root.CFrame * CFrame.new(offset)
		part.Parent = model
		weld(part, root)
	end
	add("Head", Vector3.new(1.8, 1.6, 1.4), Vector3.new(0, 0.6, -2), Color3.fromRGB(150, 150, 156))
	add("Mask", Vector3.new(1.9, 0.5, 0.4), Vector3.new(0, 0.8, -2.6), Color3.fromRGB(34, 34, 38))
	add("Tail", Vector3.new(0.9, 0.9, 2.2), Vector3.new(0, 0.5, 2.5), Color3.fromRGB(60, 60, 66))
	if withBasket then
		add("Basket", Vector3.new(1.6, 1.2, 1.6), Vector3.new(0, 1.6, 0), Color3.fromRGB(190, 140, 80))
	end

	-- R15 : seul ce type de rig utilise HipHeight (même recette que les monstres de Ding Dong Monsters).
	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.RequiresNeck = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	humanoid.HipHeight = 0.2
	humanoid.WalkSpeed = TUNING.Speed
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.BreakJointsOnDeath = false
	humanoid.Parent = model

	model.PrimaryPart = root
	model.Parent = Workspace
	root:SetNetworkOwner(nil)

	return {
		Model = model,
		Root = root,
		Humanoid = humanoid,
		Waypoint = position,
		PickedAt = 0,
		Done = false,
	}
end

-- Point du terrain le plus loin du joueur parmi quelques tirages : le trajet change à chaque fois.
local function pickWaypoint(plot: any, from: Vector3, playerPosition: Vector3): Vector3
	local half = Config.Plot.Size / 2 - MARGIN
	local best = from
	local bestScore = -math.huge
	for _ = 1, 6 do
		local point = (plot.Origin * CFrame.new(
			random:NextNumber(-half, half),
			0,
			random:NextNumber(-half, half)
		)).Position
		local score = (point - playerPosition).Magnitude + random:NextNumber(0, 8)
		if (point - from).Magnitude < 10 then
			score -= 30
		end
		if score > bestScore then
			best = point
			bestScore = score
		end
	end
	return best
end

local function leave(raccoon: Raccoon, playerPosition: Vector3)
	raccoon.Done = true
	local away = raccoon.Root.Position - playerPosition
	local direction = if away.Magnitude > 0.1 then Vector3.new(away.X, 0, away.Z).Unit else Vector3.xAxis
	raccoon.Humanoid.WalkSpeed = TUNING.Speed * 1.5
	raccoon.Humanoid:MoveTo(raccoon.Root.Position + direction * Config.Plot.Size)
	task.delay(2, function()
		raccoon.Model:Destroy()
	end)
end

-- Fait fuir les ratons jusqu'à la capture ou la fin du temps. Renvoie le nombre attrapé.
local function run(player: Player, raccoons: { Raccoon }, duration: number, slowMidway: boolean): number
	local plot = FarmService:GetPlot(player)
	if not plot then
		for _, raccoon in raccoons do
			raccoon.Model:Destroy()
		end
		return 0
	end

	chased[player] = true
	player:SetAttribute("ChaseTotal", duration)
	player:SetAttribute("ChaseEnd", Workspace:GetServerTimeNow() + duration)
	FarmService:SetTarget(player, raccoons[1].Root)

	local caught = 0
	local started = os.clock()
	local lastPosition = plot.Origin.Position

	while player.Parent == Players do
		local elapsed = os.clock() - started
		if elapsed >= duration then
			break
		end
		local root = rootOf(player)
		if root then
			lastPosition = root.Position
		end

		local remaining = 0
		local nextTarget: BasePart? = nil
		for _, raccoon in raccoons do
			if raccoon.Done then
				continue
			end
			local position = raccoon.Root.Position
			if
				root
				and elapsed >= TUNING.HeadStart
				and (position - lastPosition).Magnitude <= TUNING.CatchRadius
			then
				raccoon.Done = true
				raccoon.Model:Destroy()
				caught += 1
				continue
			end
			remaining += 1
			nextTarget = nextTarget or raccoon.Root
			if slowMidway and elapsed >= duration / 2 then
				raccoon.Humanoid.WalkSpeed = TUNING.SlowSpeed
			end
			local now = os.clock()
			local arrived = (position - raccoon.Waypoint).Magnitude < 4
			local cornered = (raccoon.Waypoint - lastPosition).Magnitude < TUNING.FleeDistance / 2
			if arrived or cornered or now - raccoon.PickedAt >= REPICK then
				raccoon.Waypoint = pickWaypoint(plot, position, lastPosition)
				raccoon.PickedAt = now
			end
			raccoon.Humanoid:MoveTo(raccoon.Waypoint)
		end
		if remaining == 0 then
			break
		end
		FarmService:SetTarget(player, nextTarget)
		task.wait(STEP)
	end

	for _, raccoon in raccoons do
		if not raccoon.Done then
			leave(raccoon, lastPosition)
		end
	end

	chased[player] = nil
	if player.Parent == Players then
		player:SetAttribute("ChaseEnd", 0)
		DataService:Increment(player, "Chases", 1)
		if caught > 0 then
			DataService:Increment(player, "Caught", caught)
		end
		local text = if caught == #raccoons then Config.Text.Caught else Config.Text.Missed
		Remotes.get("Toast"):FireClient(player, text)
	end
	return caught
end

function RaccoonService:IsChased(player: Player): boolean
	return chased[player] == true
end

-- Première poursuite : le raton part avec tout le panier. Raté = il mange un seul radis.
function RaccoonService:Steal(player: Player)
	local root = rootOf(player)
	if chased[player] or not root then
		FarmService:ChaseDone(player)
		return
	end
	local loot = FarmService:GetBasket(player)
	player:SetAttribute("Basket", 0)
	local raccoon = build(root.Position - root.CFrame.LookVector * 4, true)
	local caught = run(player, { raccoon }, TUNING.Duration, true)
	if player.Parent == Players then
		FarmService:AddBasket(player, if caught > 0 then loot else math.max(0, loot - 1))
		FarmService:ChaseDone(player)
	end
end

-- Bande de la nuit : chaque raton attrapé lâche un radis, chaque raton raté en emporte un.
function RaccoonService:Band(player: Player)
	local plot = FarmService:GetPlot(player)
	if chased[player] or not plot then
		return
	end
	local raccoons = {}
	local edge = Config.Plot.Size / 2 - MARGIN
	for i = 1, TUNING.BandSize do
		local angle = (i / TUNING.BandSize) * math.pi * 2
		local position = (plot.Origin * CFrame.new(math.cos(angle) * edge, 0, math.sin(angle) * edge)).Position
		table.insert(raccoons, build(position, true))
	end
	local caught = run(player, raccoons, TUNING.BandDuration, false)
	if player.Parent == Players then
		FarmService:AddBasket(player, caught - (#raccoons - caught))
		FarmService:ChaseDone(player)
	end
end

function RaccoonService:Init(services: any)
	DataService = services.DataService
	FarmService = services.FarmService
end

function RaccoonService:Start()
	Players.PlayerRemoving:Connect(function(player)
		chased[player] = nil
	end)
end

return RaccoonService
