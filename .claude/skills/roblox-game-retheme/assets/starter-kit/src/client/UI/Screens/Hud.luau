--[[
	StarterPlayerScripts.Client.UI.Screens.Hud  (ModuleScript)
	HUD permanent : monnaies (haut-gauche), gain/s, barre de menus (gauche), notifications, « +X » flottant.
	Reproduire positions et tailles relevées sur les captures de l'original (Blueprint §5).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Formulas = require(Shared.Lib.Formulas)
local Format = require(Shared.Lib.NumberFormat)
local Net = require(Shared.Lib.Net)
local Theme = require(Shared.Lib.Theme)

local UI = script.Parent.Parent
local UIKit = require(UI.UIKit)
local Common = require(script.Parent.Common)
local State = require(UI.Parent.State)

local Hud = {}

-- Ordre et cibles des boutons du menu (nom de panneau = nom passé à UIKit.panel)
local MENU = {
	{ key = "units", panel = "Units" },
	{ key = "gacha", panel = "Gacha" },
	{ key = "upgrades", panel = "Upgrades" },
	{ key = "rebirth", panel = "Rebirth" },
	{ key = "zones", panel = "Zones" },
}

local function pill(parent, currency: string, order: number)
	local frame = UIKit.new("Frame", {
		Name = currency,
		LayoutOrder = order,
		Size = UDim2.fromOffset(240, 48),
		["@ThemeBg"] = "panel",
		Parent = parent,
	}, { UIKit.corner(24), UIKit.stroke("stroke", 3) })
	if Theme.image(currency) ~= "" then
		UIKit.new("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(40, 40),
			Position = UDim2.fromOffset(6, 4),
			["@ThemeImage"] = currency,
			Parent = frame,
		})
	else
		UIKit.new("Frame", {
			Size = UDim2.fromOffset(28, 28),
			Position = UDim2.fromOffset(10, 10),
			["@ThemeBg"] = currency,
			Parent = frame,
		}, { UIKit.corner(14), UIKit.stroke("stroke", 2) })
	end
	local amount = UIKit.label({
		Name = "Amount",
		Text = "0",
		font = "number",
		maxSize = 30,
		stroke = true,
		Position = UDim2.fromOffset(52, 4),
		Size = UDim2.new(1, -60, 1, -8),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = frame,
	})
	return frame, amount
end

local function floatGain(anchor: GuiObject, delta: number)
	local label = UIKit.label({
		Text = "+" .. Format.smart(delta),
		color = "success",
		font = "number",
		maxSize = 24,
		stroke = true,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 8, 0.5, 0),
		Size = UDim2.fromOffset(120, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = anchor,
	})
	local info = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(label, info, { Position = UDim2.new(1, 8, 0.5, -30), TextTransparency = 1 }):Play()
	local stroke = label:FindFirstChildOfClass("UIStroke")
	if stroke then
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
	end
	task.delay(0.85, function()
		label:Destroy()
	end)
end

function Hud.mount(gui: ScreenGui)
	-- Monnaies
	local currencies = UIKit.new("Frame", {
		Name = "Currencies",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(240, 140),
		Parent = gui,
	}, { UIKit.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	UIKit.autoScale(currencies)
	local softPill, softAmount = pill(currencies, "soft", 1)
	local perSecond = UIKit.label({
		Name = "PerSecond",
		Text = "",
		color = "success",
		font = "number",
		maxSize = 20,
		stroke = true,
		LayoutOrder = 2,
		Size = UDim2.fromOffset(240, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = currencies,
	})
	local _, premiumAmount = pill(currencies, "premium", 3)

	-- Menu
	local menu = UIKit.new("Frame", {
		Name = "Menu",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 40),
		Size = UDim2.fromOffset(96, #MENU * 104),
		Parent = gui,
	}, { UIKit.new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	UIKit.autoScale(menu)
	for i, item in MENU do
		local iconKey = "menu_" .. item.key
		local hasIcon = Theme.image(iconKey) ~= ""
		local button = UIKit.button({
			Name = item.key,
			LayoutOrder = i,
			Size = UDim2.fromOffset(96, 96),
			bg = "panelAlt",
			maxSize = 18,
			Text = "",
			Parent = menu,
		}, function()
			UIKit.toggle(item.panel)
		end)
		if hasIcon then
			UIKit.new("ImageLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 6),
				Size = UDim2.new(1, -28, 1, -34),
				ScaleType = Enum.ScaleType.Fit,
				["@ThemeImage"] = iconKey,
				Parent = button,
			})
			UIKit.label({
				["@ThemeText"] = "menu." .. item.key,
				font = "title",
				maxSize = 16,
				stroke = true,
				Position = UDim2.new(0, 4, 1, -26),
				Size = UDim2.new(1, -8, 0, 22),
				Parent = button,
			})
		else
			button:SetAttribute("ThemeText", "menu." .. item.key)
		end
	end

	-- Valeurs
	local lastSoft = nil
	State.on({ "currencies", "equipped", "units", "upgrades", "rebirths", "zones" }, function()
		local d = State.data
		local soft = d.currencies.soft
		softAmount.Text = Format.short(soft)
		premiumAmount.Text = Format.short(d.currencies.premium)
		local rate = Formulas.incomePerSecond(d, M, Common.passMult("incomeMult"))
		perSecond.Text = Theme.text("hud.per_second", Format.smart(rate))
		if lastSoft and soft > lastSoft then
			floatGain(softPill, soft - lastSoft)
		end
		lastSoft = soft
	end)

	-- Notifications serveur (clé de texte du thème)
	Net.get("Notify").OnClientEvent:Connect(function(key: string, ...)
		local isError = string.sub(key, 1, 4) == "err."
		UIKit.toast(gui, Theme.text(key, ...), if isError then "danger" else "success")
		UIKit.sound(if isError then "error" else "unlock")
	end)
end

return Hud
