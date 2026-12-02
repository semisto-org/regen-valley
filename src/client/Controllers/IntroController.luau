--!strict
-- Survol de la ruine à la toute première arrivée (attribut « Intro » posé par le serveur), puis caméra normale.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local RADIUS_START = 70
local RADIUS_END = 34
local HEIGHT_START = 46
local HEIGHT_END = 14
local TURN = math.rad(110) -- angle parcouru pendant le survol

local IntroController = {}

local player = Players.LocalPlayer

local function flyOver(center: Vector3)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local started = os.clock()
	local duration = Config.Intro.FlyOver
	while true do
		local alpha = math.clamp((os.clock() - started) / duration, 0, 1)
		local eased = 1 - (1 - alpha) ^ 2
		local angle = math.rad(200) + TURN * eased
		local radius = RADIUS_START + (RADIUS_END - RADIUS_START) * eased
		local height = HEIGHT_START + (HEIGHT_END - HEIGHT_START) * eased
		local position = center + Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
		camera.CFrame = CFrame.lookAt(position, center + Vector3.new(0, 3, 0))
		if alpha >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	camera.CameraType = Enum.CameraType.Custom
end

function IntroController:Start()
	if player:GetAttribute("PlotReady") ~= true then
		player:GetAttributeChangedSignal("PlotReady"):Wait()
	end
	local center = player:GetAttribute("PlotCenter")
	if player:GetAttribute("Intro") == true and typeof(center) == "Vector3" then
		flyOver(center)
	end
end

return IntroController
