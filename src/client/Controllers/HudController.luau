--!strict
-- Interface brute : pièces, panier, compte à rebours de la poursuite, petits messages, message de fin.
-- Emojis et cadres simples : c'est un brouillon, le kit d'images viendra après le test.
-- API : Toast(text)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local REFERENCE_HEIGHT = 720 -- l'interface est dessinée pour cette hauteur, puis mise à l'échelle

local HudController = {}
local DataController: any

local player = Players.LocalPlayer
local counters: TextLabel
local chaseFrame: Frame
local chaseFill: Frame
local toastLabel: TextLabel
local banner: TextLabel

local function text(parent: Instance, size: UDim2, position: UDim2, anchor: Vector2): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = position
	label.AnchorPoint = anchor
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = ""
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(40, 30, 20)
	stroke.Parent = label
	label.Parent = parent
	return label
end

local function refreshCounters()
	local coins = DataController:Get("Coins") or 0
	local basket = player:GetAttribute("Basket") or 0
	counters.Text = `🪙 {coins}   🧺 {basket}`
end

function HudController:Toast(message: string)
	toastLabel.Text = message
	toastLabel.TextTransparency = 0
	toastLabel.Position = UDim2.fromScale(0.5, 0.42)
	TweenService:Create(toastLabel, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.3),
		TextTransparency = 1,
	}):Play()
end

function HudController:Init(controllers: any)
	DataController = controllers.DataController
end

function HudController:Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false

	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = gui

	local scale = Instance.new("UIScale")
	scale.Parent = root
	local function rescale()
		local camera = Workspace.CurrentCamera
		if camera then
			scale.Scale = camera.ViewportSize.Y / REFERENCE_HEIGHT
			root.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
		end
	end
	rescale()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	counters = text(root, UDim2.fromOffset(300, 52), UDim2.new(0.5, 0, 0, 14), Vector2.new(0.5, 0))

	-- Compte à rebours de la poursuite : un rond avec le raton, et un disque qui se vide.
	chaseFrame = Instance.new("Frame")
	chaseFrame.Size = UDim2.fromOffset(110, 110)
	chaseFrame.Position = UDim2.new(0.5, 0, 0, 80)
	chaseFrame.AnchorPoint = Vector2.new(0.5, 0)
	chaseFrame.BackgroundColor3 = Color3.fromRGB(40, 30, 20)
	chaseFrame.Visible = false
	chaseFrame.Parent = root
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = chaseFrame
	chaseFill = Instance.new("Frame")
	chaseFill.Size = UDim2.fromScale(1, 1)
	chaseFill.Position = UDim2.fromScale(0.5, 0.5)
	chaseFill.AnchorPoint = Vector2.new(0.5, 0.5)
	chaseFill.BackgroundColor3 = Color3.fromRGB(250, 200, 70)
	chaseFill.Parent = chaseFrame
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = chaseFill
	local face = text(chaseFrame, UDim2.fromScale(0.6, 0.6), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	face.Text = "🦝"
	face.ZIndex = 2

	toastLabel = text(root, UDim2.fromOffset(520, 64), UDim2.fromScale(0.5, 0.42), Vector2.new(0.5, 0.5))
	toastLabel.TextTransparency = 1

	banner = text(root, UDim2.new(0.8, 0, 0, 120), UDim2.fromScale(0.5, 0.3), Vector2.new(0.5, 0.5))
	banner.Text = Config.Text.EndBanner
	banner.Visible = false

	gui.Parent = player:WaitForChild("PlayerGui")

	DataController:OnChanged("Coins", refreshCounters)
	player:GetAttributeChangedSignal("Basket"):Connect(refreshCounters)
	refreshCounters()

	player:GetAttributeChangedSignal("Phase"):Connect(function()
		banner.Visible = player:GetAttribute("Phase") == "End"
	end)

	Remotes.get("Toast").OnClientEvent:Connect(function(message: string)
		self:Toast(message)
	end)

	RunService.Heartbeat:Connect(function()
		local chaseEnd = (player:GetAttribute("ChaseEnd") :: number?) or 0
		local total = (player:GetAttribute("ChaseTotal") :: number?) or 1
		local left = chaseEnd - Workspace:GetServerTimeNow()
		chaseFrame.Visible = left > 0
		if left > 0 then
			local alpha = math.clamp(left / total, 0, 1)
			chaseFill.Size = UDim2.fromScale(alpha, alpha)
		end
	end)
end

return HudController
