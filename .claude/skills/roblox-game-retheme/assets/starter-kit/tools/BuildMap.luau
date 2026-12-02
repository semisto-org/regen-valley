--[[
	tools/BuildMap.luau — à exécuter UNE FOIS en mode Edit (MCP execute_luau datamodel "Edit", ou Command Bar).
	Construit Workspace.Map à partir de Config.Mechanics (zones, portes) et du thème actif (noms, couleurs).
	Point de départ « blockout » : remplacer ensuite le décor par des modèles du thème
	(parts + matériaux, outils de génération de Studio, ou Toolbox après suppression des scripts).
	Relancer = reconstruire (l'ancienne Map est supprimée).
]]

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local M = require(ReplicatedStorage.Shared.Config.Mechanics)
local Theme = require(ReplicatedStorage.Shared.Lib.Theme)
local Format = require(ReplicatedStorage.Shared.Lib.NumberFormat)

local ZONE = Vector3.new(160, 2, 160) -- taille d'une zone (studs) : caler sur les distances mesurées de l'original
local WALL_HEIGHT = 60

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		p[k] = v
	end
	return p
end

local function sign(parent: BasePart, text: string, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.TextScaled = true
	label.FontFace = Theme.font("title")
	label.TextColor3 = Theme.color("text")
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = gui
	gui.Parent = parent
	return gui
end

local old = workspace:FindFirstChild("Map")
if old then
	old:Destroy()
end

local map = Instance.new("Folder")
map.Name = "Map"
local zonesFolder = Instance.new("Folder")
zonesFolder.Name = "Zones"
zonesFolder.Parent = map
local gates = Instance.new("Folder")
gates.Name = "Gates"
gates.Parent = map
local bounds = Instance.new("Folder")
bounds.Name = "Bounds"
bounds.Parent = map

local totalLength = #M.Zones * ZONE.Z
for i, zone in M.Zones do
	local z = (i - 1) * ZONE.Z
	local entry = Theme.entry("zones", zone.id)
	local floor = part({
		Name = zone.id,
		Size = ZONE,
		Position = Vector3.new(0, -1, z),
		Color = (entry and entry.color) or Color3.fromRGB(120, 120, 120),
		Material = (entry and entry.material) or Enum.Material.Grass,
	})
	floor.Parent = zonesFolder

	if i > 1 then
		-- Porte sur toute la largeur : seul passage vers la zone suivante
		local gate = part({
			Name = zone.id,
			Size = Vector3.new(ZONE.X, WALL_HEIGHT, 2),
			Position = Vector3.new(0, WALL_HEIGHT / 2, z - ZONE.Z / 2),
			Color = Theme.color("accent"),
			Material = Enum.Material.ForceField,
			Transparency = 0.2,
		})
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = Theme.text("zones.unlock")
		prompt.ObjectText = Theme.name("zones", zone.id)
			.. (if zone.unlock then " — " .. Format.short(zone.unlock.amount) else "")
		prompt.HoldDuration = 0.3
		prompt.MaxActivationDistance = 14
		prompt.RequiresLineOfSight = false
		prompt.Parent = gate
		sign(gate, Theme.name("zones", zone.id), Enum.NormalId.Front)
		sign(gate, Theme.name("zones", zone.id), Enum.NormalId.Back)
		gate.Parent = gates
	end
end

-- Murs invisibles autour de la map
local centerZ = (totalLength - ZONE.Z) / 2
local wallProps = { Transparency = 1, CanQuery = false }
for _, w in
	{
		{ Vector3.new(2, WALL_HEIGHT, totalLength), Vector3.new(-ZONE.X / 2 - 1, WALL_HEIGHT / 2, centerZ) },
		{ Vector3.new(2, WALL_HEIGHT, totalLength), Vector3.new(ZONE.X / 2 + 1, WALL_HEIGHT / 2, centerZ) },
		{ Vector3.new(ZONE.X, WALL_HEIGHT, 2), Vector3.new(0, WALL_HEIGHT / 2, -ZONE.Z / 2 - 1) },
		{ Vector3.new(ZONE.X, WALL_HEIGHT, 2), Vector3.new(0, WALL_HEIGHT / 2, totalLength - ZONE.Z / 2 + 1) },
	}
do
	local p = part({ Name = "Wall", Size = w[1], Position = w[2] })
	for k, v in wallProps do
		p[k] = v
	end
	p.Parent = bounds
end

-- Points de tirage physiques (si M.Gacha[x].anchor est défini)
for id, def in M.Gacha do
	if def.anchor then
		local zone = M.ZonesById[def.zone or M.Zones[1].id]
		local stand = part({
			Name = def.anchor,
			Size = Vector3.new(8, 8, 8),
			Shape = Enum.PartType.Ball,
			Position = Vector3.new(-40, 5, (zone.rank - 1) * ZONE.Z + 30),
			Color = Theme.color("secondary"),
			Material = Enum.Material.Neon,
		})
		sign(stand, Theme.name("gacha", id), Enum.NormalId.Front)
		stand.Parent = map
	end
end

-- Spawn dans la première zone
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn"
spawn.Anchored = true
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 0.5, 0)
spawn.Color = Theme.color("primary")
spawn.Material = Enum.Material.SmoothPlastic
spawn.Duration = 0
spawn.Parent = map

local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end
local defaultSpawn = workspace:FindFirstChild("SpawnLocation")
if defaultSpawn then
	defaultSpawn:Destroy()
end

-- Ambiance du thème (optionnelle) : Theme.data.lighting = { ClockTime = 20, Brightness = 2, ... }
if Theme.data.lighting then
	for k, v in Theme.data.lighting do
		Lighting[k] = v
	end
end

map.Parent = workspace
return ("Map construite : %d zones, %d portes"):format(#M.Zones, #gates:GetChildren())
