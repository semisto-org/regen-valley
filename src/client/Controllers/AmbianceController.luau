--!strict
-- Ambiance propre à chaque joueur : lumière dorée de fin d'après-midi, brume chaude, nuit quand la bande
-- arrive. La ruine est terne et balayée par le vent ; la couleur revient quand on plante, le chant
-- d'oiseau quand le pommier accueille son premier oiseau. Réglages dans Config.Light.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Sfx = require(script.Parent.Parent.Sfx)

local LIGHT = Config.Light

local AmbianceController = {}

local player = Players.LocalPlayer
local grade: ColorCorrectionEffect

local function tween(instance: Instance, seconds: number, goal: { [string]: any })
	TweenService:Create(instance, TweenInfo.new(seconds, Enum.EasingStyle.Sine), goal):Play()
end

local function apply()
	local night = player:GetAttribute("Phase") == "Night"
	local step = (player:GetAttribute("Step") :: number?) or Config.Steps.Brambles
	local alive = step >= Config.Steps.PlantRadish
	local bird = player:GetAttribute("Bird") == true

	tween(Lighting, LIGHT.Transition, {
		ClockTime = if night then LIGHT.NightClock else LIGHT.DayClock,
		Brightness = if night then LIGHT.NightBrightness else LIGHT.DayBrightness,
	})
	tween(grade, LIGHT.Transition, {
		TintColor = if night then LIGHT.NightTint else LIGHT.DayTint,
		Saturation = if alive then LIGHT.AliveSaturation else LIGHT.DeadSaturation,
	})

	local volume = Config.SoundVolume
	Sfx.loop("Night", if night then volume.Night else 0)
	Sfx.loop("Birdsong", if bird and not night then volume.Birdsong else 0)
	-- Le vent s'efface dès que quelque chose pousse.
	Sfx.loop("Wind", if night or bird then 0 elseif alive then volume.Wind * 0.35 else volume.Wind)
end

local function effect(className: string, name: string): any
	local existing = Lighting:FindFirstChild(name)
	if existing then
		return existing
	end
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = Lighting
	return instance
end

function AmbianceController:Start()
	Lighting.ClockTime = LIGHT.DayClock
	Lighting.GeographicLatitude = LIGHT.Latitude
	Lighting.Brightness = LIGHT.DayBrightness
	Lighting.ShadowSoftness = 0.3
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.3
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 130, 120)

	local atmosphere = effect("Atmosphere", "Haze") :: Atmosphere
	atmosphere.Density = LIGHT.HazeDensity
	atmosphere.Offset = 0.2
	atmosphere.Color = LIGHT.HazeColor
	atmosphere.Decay = Color3.fromRGB(190, 150, 120)
	atmosphere.Glare = 0.3
	atmosphere.Haze = 1.6

	local bloom = effect("BloomEffect", "Glow") :: BloomEffect
	bloom.Intensity = LIGHT.BloomIntensity
	bloom.Size = 30
	bloom.Threshold = 1.1

	local rays = effect("SunRaysEffect", "Rays") :: SunRaysEffect
	rays.Intensity = LIGHT.SunRays
	rays.Spread = 0.8

	grade = effect("ColorCorrectionEffect", "Grade") :: ColorCorrectionEffect
	grade.TintColor = LIGHT.DayTint
	grade.Saturation = LIGHT.DeadSaturation
	grade.Contrast = 0.06

	for _, attribute in { "Phase", "Step", "Bird" } do
		player:GetAttributeChangedSignal(attribute):Connect(apply)
	end
	apply()
end

return AmbianceController
