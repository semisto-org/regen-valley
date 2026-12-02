--!strict
-- Ambiance propre à chaque joueur : lumière dorée le jour, nuit quand la bande arrive, chant d'oiseau
-- quand le pommier accueille son premier oiseau. La ruine est silencieuse tant qu'il n'y a pas d'oiseau.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)

local AmbianceController = {}

local player = Players.LocalPlayer
local birdsong: Sound?

local function applyPhase()
	local night = player:GetAttribute("Phase") == "Night"
	local clock = if night then Config.Light.NightClock else Config.Light.DayClock
	TweenService
		:Create(
			Lighting,
			TweenInfo.new(Config.Light.Transition, Enum.EasingStyle.Sine),
			{ ClockTime = clock }
		)
		:Play()
end

local function applyBird()
	local sound = birdsong
	if not sound then
		return
	end
	if player:GetAttribute("Bird") == true then
		if not sound.IsPlaying then
			sound:Play()
		end
	else
		sound:Stop()
	end
end

function AmbianceController:Start()
	Lighting.ClockTime = Config.Light.DayClock
	local warm = Instance.new("ColorCorrectionEffect")
	warm.Name = "Warm"
	warm.TintColor = Color3.fromRGB(255, 240, 220)
	warm.Saturation = 0.1
	warm.Parent = Lighting

	if Config.Sounds.Birdsong ~= 0 then
		local sound = Instance.new("Sound")
		sound.Name = "Birdsong"
		sound.SoundId = `rbxassetid://{Config.Sounds.Birdsong}`
		sound.Looped = true
		sound.Volume = 0.5
		sound.Parent = SoundService
		birdsong = sound
	end

	player:GetAttributeChangedSignal("Phase"):Connect(applyPhase)
	player:GetAttributeChangedSignal("Bird"):Connect(applyBird)
	applyPhase()
	applyBird()
end

return AmbianceController
