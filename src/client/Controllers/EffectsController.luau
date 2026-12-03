--!strict
-- Petits effets qui rendent les gestes agréables : nuage de feuilles quand une ronce part, éclat à la
-- récolte, lucioles la nuit, et les sons qui vont avec. Tout est local au joueur.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Sfx = require(script.Parent.Parent.Sfx)

local PUFF_LIFE = 1.2 -- secondes avant de retirer le support d'un nuage
local STEAL_GAP = 3 -- secondes minimum entre deux ricanements de raton

local EffectsController = {}

local player = Players.LocalPlayer
local fireflies: Folder? = nil
local random = Random.new()
local lastSteal = 0

local function anchor(position: Vector3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Position = position
	part.Parent = Workspace
	return part
end

-- Petit nuage de particules d'une couleur, à un endroit.
local function puff(position: Vector3, color: Color3)
	local part = anchor(position)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color)
	emitter.Size =
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	emitter.Lifetime = NumberRange.new(0.5, 0.9)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, -18, 0)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-180, 180)
	emitter.LightEmission = 0.2
	emitter.Rate = 0
	emitter.Parent = part
	emitter:Emit(Config.Effects.PuffCount)
	task.delay(PUFF_LIFE, function()
		part:Destroy()
	end)
end

local function watchPlot(plot: Instance)
	plot.ChildRemoved:Connect(function(child)
		if not child:IsA("BasePart") then
			return
		end
		if child.Name == "Bramble" then
			puff(child.Position, Color3.fromRGB(70, 96, 52))
			Sfx.play("Bramble", random:NextNumber(0.9, 1.15))
		elseif child.Name == "Radish" then
			puff(child.Position, Color3.fromRGB(240, 110, 140))
			Sfx.play("Harvest", random:NextNumber(0.95, 1.1))
		end
	end)
	plot.ChildAdded:Connect(function(child)
		if child.Name == "Radish" and child:IsA("BasePart") then
			puff(child.Position, Color3.fromRGB(120, 86, 60))
			Sfx.play("Harvest", 1.5) -- même son, plus aigu : la graine entre en terre
		elseif child.Name == "AppleTree" and child:IsA("Model") then
			puff(child:GetPivot().Position + Vector3.new(0, 2, 0), Color3.fromRGB(130, 200, 90))
		end
	end)
end

local function setFireflies(on: boolean)
	if fireflies then
		fireflies:Destroy()
		fireflies = nil
	end
	local center = player:GetAttribute("PlotCenter")
	if not on or typeof(center) ~= "Vector3" then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Fireflies"
	local half = Config.Plot.Size / 2 - 10
	for _ = 1, Config.Effects.Fireflies do
		local offset = Vector3.new(
			random:NextNumber(-half, half),
			random:NextNumber(3, 9),
			random:NextNumber(-half, half)
		)
		local part = anchor(center + offset)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 240, 140))
		emitter.LightEmission = 1
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.Lifetime = NumberRange.new(2, 4)
		emitter.Speed = NumberRange.new(0.5, 1.5)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Rate = 1.5
		emitter.Parent = part
		part.Parent = folder
	end
	folder.Parent = Workspace
	fireflies = folder
end

function EffectsController:Start()
	local plotName = `Plot_{player.UserId}`
	local plot = Workspace:FindFirstChild(plotName)
	if plot then
		watchPlot(plot)
	end
	Workspace.ChildAdded:Connect(function(child)
		if child.Name == plotName then
			watchPlot(child)
		elseif child.Name == "Raccoon" and os.clock() - lastSteal > STEAL_GAP then
			-- Un seul ricanement, même quand la bande arrive à trois.
			lastSteal = os.clock()
			Sfx.play("RaccoonSteal")
		end
	end)

	Remotes.get("Toast").OnClientEvent:Connect(function(_text: string, sound: string?)
		if sound then
			Sfx.play(sound)
		end
	end)

	player:GetAttributeChangedSignal("Phase"):Connect(function()
		setFireflies(player:GetAttribute("Phase") == "Night")
	end)
end

return EffectsController
