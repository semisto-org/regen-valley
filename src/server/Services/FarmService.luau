--!strict
-- Terrain de chaque joueur (ruine, ronces, pommier, planche de radis, étal) et étapes de la première session.
-- Tout se fait en marchant sur les objets : pas de bouton, pas de texte à lire.
-- API : GetPlot(player), SetTarget(player, part?), ChaseDone(player), AddBasket(player, delta), GetBasket(player)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Growth = require(ReplicatedStorage.Shared.Modules.Growth)
local Models = require(script.Parent.Parent.Models)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local STEPS = Config.Steps
local BED_X = { 6, 10, 14, 18 }
local TREE_POS = Vector3.new(-12, 0, -6)
local STAND_POS = Vector3.new(4, 0, 14)
local SPAWN_POS = Vector3.new(0, 4, 24)
local NEXT_TREE_POS = Vector3.new(-24, 0, 8)
local TREE_REFRESH = 20 -- secondes entre deux mises à jour de la taille de l'arbre

export type Plot = {
	Owner: Player,
	Index: number,
	Origin: CFrame,
	Folder: Folder,
	Brambles: { BasePart },
	AppleSpot: BasePart,
	BedSpots: { BasePart },
	Radishes: { [number]: BasePart },
	Armed: { [number]: boolean },
	Stand: BasePart,
	Tree: Model?,
	NextTree: Model?,
	StandArmed: boolean,
}

local FarmService = {}
local DataService: any
local RaccoonService: any

local plots: { [Player]: Plot } = {}
local slots: { [number]: Player } = {}

local function make(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	props: { [string]: any }?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props or {} do
		(part :: any)[key] = value
	end
	part.Parent = parent
	return part
end

local function label(parent: Instance, text: string, face: Enum.NormalId?)
	local gui: any
	if face then
		gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
	else
		gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(8, 1.6)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.AlwaysOnTop = false
	end
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeTransparency = 0
	textLabel.Parent = gui
	gui.Parent = parent
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function at(plot: Plot, offset: Vector3): CFrame
	return plot.Origin * CFrame.new(offset)
end

-- Arbre -----------------------------------------------------------------

local function sizeTree(plot: Plot)
	local tree = plot.Tree
	local appleAt = DataService:Get(plot.Owner, "AppleAt") or 0
	if not tree or appleAt <= 0 then
		return
	end
	local now = os.time()
	local height = Growth.treeHeight(appleAt, now)
	local width = math.max(0.3, height * 0.07)
	local base = at(plot, TREE_POS)
	local trunk = tree:FindFirstChild("Trunk") :: Part
	local crown = tree:FindFirstChild("Crown") :: Part
	local bird = tree:FindFirstChild("Bird") :: Part
	trunk.Size = Vector3.new(width, height * 0.6, width)
	trunk.CFrame = base * CFrame.new(0, height * 0.3, 0)
	crown.Size = Vector3.one * height * 0.6
	crown.CFrame = base * CFrame.new(0, height * 0.7, 0)
	local visual = tree:FindFirstChild("Visual")
	if visual and visual:IsA("Model") then
		Models.fit(visual, "AppleTree", height, base)
	end
	local hasBird = Growth.hasBird(appleAt, now)
	bird.Transparency = if hasBird then 0 else 1
	bird.CFrame = base * CFrame.new(height * 0.2, height, 0)
	plot.Owner:SetAttribute("Bird", hasBird)
	plot.Owner:SetAttribute("TreeHeight", height)
end

local function buildTree(plot: Plot)
	if plot.Tree then
		return
	end
	local tree = Instance.new("Model")
	tree.Name = "AppleTree"
	local base = at(plot, TREE_POS)
	make(tree, "Trunk", Vector3.one, base, Color3.fromRGB(110, 78, 52))
	make(
		tree,
		"Crown",
		Vector3.one,
		base,
		Color3.fromRGB(104, 168, 76),
		{ Shape = Enum.PartType.Ball, CanCollide = false }
	)
	make(
		tree,
		"Bird",
		Vector3.new(0.8, 0.7, 1.1),
		base,
		Color3.fromRGB(226, 92, 60),
		{ CanCollide = false, Transparency = 1 }
	)
	local plaque = make(
		tree,
		"Plaque",
		Vector3.new(4, 1.4, 0.3),
		at(plot, TREE_POS + Vector3.new(0, 0.9, 4)),
		Color3.fromRGB(92, 66, 46)
	)
	label(plaque, string.format(Config.Text.Plaque, plot.Owner.DisplayName), Enum.NormalId.Back)
	label(plaque, string.format(Config.Text.Plaque, plot.Owner.DisplayName), Enum.NormalId.Front)
	-- Modèle importé : le tronc et la boule deviennent invisibles (le tronc garde sa collision).
	local visual = Models.clone("AppleTree")
	if visual then
		(tree:FindFirstChild("Trunk") :: Part).Transparency = 1;
		(tree:FindFirstChild("Crown") :: Part).Transparency = 1
		visual.Parent = tree
	end
	tree.Parent = plot.Folder
	plot.Tree = tree
	sizeTree(plot)
end

local function buildNextTree(plot: Plot)
	if plot.NextTree then
		return
	end
	local ghost = Instance.new("Model")
	ghost.Name = "NextTree"
	local base = at(plot, NEXT_TREE_POS)
	local props = { Transparency = 0.6, CanCollide = false }
	local trunk = make(
		ghost,
		"Trunk",
		Vector3.new(0.4, 2.4, 0.4),
		base * CFrame.new(0, 1.2, 0),
		Color3.new(1, 1, 1),
		props
	)
	make(ghost, "Crown", Vector3.one * 2, base * CFrame.new(0, 3, 0), Color3.new(1, 1, 1), {
		Transparency = 0.6,
		CanCollide = false,
		Shape = Enum.PartType.Ball,
	})
	label(trunk, string.format(Config.Text.NextTree, Config.Tree.NextTree))
	ghost.Parent = plot.Folder
	plot.NextTree = ghost
end

-- Radis -----------------------------------------------------------------

local function buildRadish(plot: Plot, index: number, plantedAt: number)
	local spot = plot.BedSpots[index]
	local visual = Models.clone("Radish")
	local radish = make(
		plot.Folder,
		"Radish",
		Vector3.one * 1.8,
		spot.CFrame * CFrame.new(0, 0.7, 0),
		Color3.fromRGB(226, 70, 104),
		{ Shape = Enum.PartType.Ball, CanCollide = false, Transparency = if visual then 1 else 0 }
	)
	if visual then
		-- Modèle importé posé sur la planche ; le client le fait grossir (attribut HasVisual).
		Models.fit(visual, "Radish", Config.Models.Radish.Height, radish.CFrame * CFrame.new(0, -0.9, 0))
		radish:SetAttribute("HasVisual", true)
		visual.Parent = radish
	else
		make(
			radish,
			"Leaves",
			Vector3.new(0.5, 1.6, 0.5),
			radish.CFrame * CFrame.new(0, 1.3, 0),
			Color3.fromRGB(86, 170, 70),
			{
				CanCollide = false,
			}
		)
	end
	-- Le client fait grossir le radis jusqu'à RipeAt (heure serveur).
	local remaining = math.max(0, Config.Radish.GrowTime - (os.time() - plantedAt))
	radish:SetAttribute("RipeAt", Workspace:GetServerTimeNow() + remaining)
	radish:SetAttribute("GrowTime", Config.Radish.GrowTime)
	CollectionService:AddTag(radish, "Radish")
	plot.Radishes[index] = radish
end

local function setBed(plot: Plot, index: number, plantedAt: number)
	local beds = table.clone(DataService:Get(plot.Owner, "Beds") or { 0, 0, 0, 0 })
	beds[index] = plantedAt
	DataService:Set(plot.Owner, "Beds", beds)
end

-- Terrain ---------------------------------------------------------------

local function buildPlot(player: Player, index: number): Plot
	local folder = Instance.new("Folder")
	folder.Name = `Plot_{player.UserId}`
	local origin = CFrame.new((index - 1) * Config.Plot.Spacing, 1, 0) -- un peu au-dessus de la Baseplate de Studio
	local size = Config.Plot.Size
	local stone = Color3.fromRGB(128, 124, 116)

	make(
		folder,
		"Ground",
		Vector3.new(size, 2, size),
		origin * CFrame.new(0, -1, 0),
		Color3.fromRGB(150, 128, 96)
	)
	-- La ruine : trois pans de mur cassés au fond.
	make(folder, "Wall", Vector3.new(16, 9, 2), origin * CFrame.new(-10, 4.5, -28), stone)
	make(folder, "Wall", Vector3.new(2, 6, 12), origin * CFrame.new(-18, 3, -22), stone)
	make(
		folder,
		"Wall",
		Vector3.new(9, 4, 2),
		origin * CFrame.new(8, 2, -28) * CFrame.Angles(0, 0, math.rad(8)),
		stone
	)

	local appleSpot = make(
		folder,
		"AppleSpot",
		Vector3.new(4, 0.3, 4),
		origin * CFrame.new(TREE_POS + Vector3.new(0, 0.15, 0)),
		Color3.fromRGB(92, 64, 44)
	)

	local brambles = {}
	for i = 1, 5 do
		local angle = (i - 1) / 4 * math.pi * 2
		local offset = if i == 5
			then Vector3.zero
			else Vector3.new(math.cos(angle) * 4.5, 0, math.sin(angle) * 4.5)
		local bramble = make(
			folder,
			"Bramble",
			Vector3.one * 3.4,
			origin * CFrame.new(TREE_POS + offset + Vector3.new(0, 1.2, 0)) * CFrame.Angles(i, i * 2, 0),
			Color3.fromRGB(58, 74, 46),
			{ CanCollide = false, Material = Enum.Material.Grass }
		)
		table.insert(brambles, bramble)
	end

	local bedSpots = {}
	for i, x in BED_X do
		bedSpots[i] = make(
			folder,
			"Bed",
			Vector3.new(3, 0.3, 3),
			origin * CFrame.new(x, 0.15, -6),
			Color3.fromRGB(92, 64, 44)
		)
	end

	local stand = make(
		folder,
		"Stand",
		Vector3.new(5, 3, 3),
		origin * CFrame.new(STAND_POS + Vector3.new(0, 1.5, 0)),
		Color3.fromRGB(214, 164, 84)
	)
	make(
		stand,
		"Roof",
		Vector3.new(6, 0.4, 4),
		stand.CFrame * CFrame.new(0, 3.2, 0),
		Color3.fromRGB(206, 80, 70)
	)

	folder.Parent = Workspace

	return {
		Owner = player,
		Index = index,
		Origin = origin,
		Folder = folder,
		Brambles = brambles,
		AppleSpot = appleSpot,
		BedSpots = bedSpots,
		Radishes = {},
		Armed = { true, true, true, true },
		Stand = stand,
		Tree = nil,
		NextTree = nil,
		StandArmed = true,
	}
end

local function setStep(plot: Plot, step: number)
	DataService:Set(plot.Owner, "Step", step)
	plot.Owner:SetAttribute("Step", step)
end

local function refreshTarget(plot: Plot)
	local player = plot.Owner
	if RaccoonService:IsChased(player) then
		return -- RaccoonService pointe déjà le raton
	end
	local step = DataService:Get(player, "Step") or STEPS.Brambles
	local beds = DataService:Get(player, "Beds") or {}
	local target: Instance? = nil
	if step == STEPS.Brambles then
		target = plot.Brambles[1]
	elseif step == STEPS.PlantApple then
		target = plot.AppleSpot
	elseif step == STEPS.PlantRadish then
		for i, spot in plot.BedSpots do
			if (beds[i] or 0) == 0 then
				target = spot
				break
			end
		end
	elseif step == STEPS.Harvest then
		target = plot.BedSpots[1]
	elseif step == STEPS.Sell or (step == STEPS.Free and FarmService:GetBasket(player) > 0) then
		target = plot.Stand
	end
	FarmService:SetTarget(player, target)
end

local function movePlayer(plot: Plot)
	local character = plot.Owner.Character
	if character then
		character:PivotTo(at(plot, SPAWN_POS) * CFrame.Angles(0, 0, 0))
	end
end

local function setup(player: Player)
	while player.Parent and not DataService:IsLoaded(player) do
		task.wait(0.1)
	end
	if not player.Parent then
		return
	end

	local index = 1
	while slots[index] do
		index += 1
	end
	slots[index] = player

	local target = Instance.new("ObjectValue")
	target.Name = "Target"
	target.Parent = player

	local plot = buildPlot(player, index)
	plots[player] = plot

	-- Reprise d'une session interrompue : on rejoue la poursuite, on ne bloque jamais sur un panier vide.
	local step = DataService:Get(player, "Step") or STEPS.Brambles
	if step == STEPS.Chase then
		step = STEPS.Harvest
	elseif step == STEPS.Sell then
		step = STEPS.Free
	end
	setStep(plot, step)

	if step > STEPS.Brambles then
		for _, bramble in plot.Brambles do
			bramble:Destroy()
		end
		table.clear(plot.Brambles)
	end
	if (DataService:Get(player, "AppleAt") or 0) > 0 then
		buildTree(plot)
	end
	for i, plantedAt in DataService:Get(player, "Beds") or {} do
		if plantedAt > 0 and plot.BedSpots[i] then
			buildRadish(plot, i, plantedAt)
		end
	end
	if step >= STEPS.Free then
		buildNextTree(plot)
	end

	player:SetAttribute("Basket", 0)
	player:SetAttribute("PlotCenter", plot.Origin.Position)
	player:SetAttribute("Intro", step == STEPS.Brambles)
	refreshTarget(plot)

	movePlayer(plot)
	player.CharacterAdded:Connect(function()
		task.wait() -- laisse Roblox poser le personnage avant de le déplacer
		if plots[player] == plot then
			movePlayer(plot)
		end
	end)
	player:SetAttribute("PlotReady", true)
end

-- Gestes (proximité) ----------------------------------------------------

-- Distance à plat jusqu'au bord de l'objet (et non son centre) : un gros objet comme l'étal
-- réagit dès qu'on arrive contre lui, quel que soit le côté.
local function near(part: BasePart, position: Vector3): boolean
	local half = part.Size / 2
	local localPosition = part.CFrame:PointToObjectSpace(position)
	local closest = part.CFrame:PointToWorldSpace(
		Vector3.new(
			math.clamp(localPosition.X, -half.X, half.X),
			math.clamp(localPosition.Y, -half.Y, half.Y),
			math.clamp(localPosition.Z, -half.Z, half.Z)
		)
	)
	local offset = closest - position
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= Config.Plot.Reach
end

local function useBed(plot: Plot, index: number, step: number)
	local player = plot.Owner
	local beds = DataService:Get(player, "Beds") or {}
	local plantedAt = beds[index] or 0
	local now = os.time()

	if plantedAt == 0 then
		setBed(plot, index, now)
		buildRadish(plot, index, now)
		plot.Armed[index] = false
		if step == STEPS.PlantRadish then
			local all = true
			for i in plot.BedSpots do
				if ((DataService:Get(player, "Beds") or {})[i] or 0) == 0 then
					all = false
				end
			end
			if all then
				setStep(plot, STEPS.Harvest)
			end
		end
	elseif Growth.radishRipe(plantedAt, now) and step >= STEPS.Harvest then
		setBed(plot, index, 0)
		local radish = plot.Radishes[index]
		if radish then
			radish:Destroy()
			plot.Radishes[index] = nil
		end
		plot.Armed[index] = false
		FarmService:AddBasket(player, 1)
		if step == STEPS.Harvest then
			-- Première récolte : le raton arrive.
			setStep(plot, STEPS.Chase)
			task.delay(Config.Raccoon.StealDelay, function()
				if plots[player] == plot then
					RaccoonService:Steal(player)
				end
			end)
		end
	end
end

local function poll(plot: Plot)
	local player = plot.Owner
	local root = rootOf(player)
	if not root or RaccoonService:IsChased(player) then
		return
	end
	local position = root.Position
	local step = DataService:Get(player, "Step") or STEPS.Brambles

	if step == STEPS.Brambles then
		for i = #plot.Brambles, 1, -1 do
			if near(plot.Brambles[i], position) then
				plot.Brambles[i]:Destroy()
				table.remove(plot.Brambles, i)
			end
		end
		if #plot.Brambles == 0 then
			setStep(plot, STEPS.PlantApple)
		end
	elseif step == STEPS.PlantApple then
		if near(plot.AppleSpot, position) then
			DataService:Set(player, "AppleAt", os.time())
			buildTree(plot)
			setStep(plot, STEPS.PlantRadish)
		end
	end

	if step >= STEPS.PlantRadish and step ~= STEPS.Chase then
		for i, spot in plot.BedSpots do
			if near(spot, position) then
				if plot.Armed[i] then
					useBed(plot, i, step)
				end
			else
				plot.Armed[i] = true -- il faut s'éloigner avant le geste suivant
			end
		end
	end

	if step >= STEPS.Sell then
		if near(plot.Stand, position) then
			local basket = FarmService:GetBasket(player)
			if plot.StandArmed and basket > 0 then
				plot.StandArmed = false
				local gain = basket * Config.Radish.Price
				player:SetAttribute("Basket", 0)
				DataService:Increment(player, "Coins", gain)
				Remotes.get("Toast"):FireClient(player, string.format(Config.Text.Gain, gain), "Coin")
				if step == STEPS.Sell then
					setStep(plot, STEPS.Free)
					buildNextTree(plot)
				end
			end
		else
			plot.StandArmed = true
		end
	end

	-- Geste du lendemain : arroser l'arbre une fois par jour (jours UTC).
	local appleAt = DataService:Get(player, "AppleAt") or 0
	local today = os.time() // 86400
	if
		step >= STEPS.Free
		and appleAt > 0
		and Growth.elapsed(appleAt, os.time()) >= 3600
		and DataService:Get(player, "WateredDay") ~= today
		and near(plot.AppleSpot, position)
	then
		DataService:Set(player, "WateredDay", today)
		DataService:Increment(player, "Coins", Config.Tree.WaterReward)
		Remotes.get("Toast")
			:FireClient(player, string.format(Config.Text.Gain, Config.Tree.WaterReward), "Coin")
	end

	refreshTarget(plot)
end

-- API -------------------------------------------------------------------

function FarmService:GetPlot(player: Player): Plot?
	return plots[player]
end

function FarmService:SetTarget(player: Player, part: Instance?)
	local target = player:FindFirstChild("Target")
	if target and target:IsA("ObjectValue") and target.Value ~= part then
		target.Value = part
	end
end

function FarmService:GetBasket(player: Player): number
	return (player:GetAttribute("Basket") :: number?) or 0
end

function FarmService:AddBasket(player: Player, delta: number)
	player:SetAttribute("Basket", math.max(0, self:GetBasket(player) + delta))
end

-- Appelé par RaccoonService à la fin d'une poursuite.
function FarmService:ChaseDone(player: Player)
	local plot = plots[player]
	if not plot then
		return
	end
	if DataService:Get(player, "Step") == STEPS.Chase then
		setStep(plot, STEPS.Sell)
	end
	refreshTarget(plot)
end

function FarmService:Init(services: any)
	DataService = services.DataService
	RaccoonService = services.RaccoonService
	Remotes.get("Toast")
end

function FarmService:Start()
	Players.PlayerAdded:Connect(setup)
	for _, player in Players:GetPlayers() do
		task.spawn(setup, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		local plot = plots[player]
		if plot then
			plots[player] = nil
			slots[plot.Index] = nil
			plot.Folder:Destroy()
		end
	end)

	task.spawn(function()
		local sinceTree = 0
		while true do
			task.wait(Config.Plot.PollRate)
			sinceTree += Config.Plot.PollRate
			for _, plot in plots do
				local ok, err = pcall(poll, plot)
				if not ok then
					warn(`[Farm] {err}`)
				end
				if sinceTree >= TREE_REFRESH then
					sizeTree(plot)
				end
			end
			if sinceTree >= TREE_REFRESH then
				sinceTree = 0
			end
		end
	end)
end

return FarmService
