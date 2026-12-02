--[[
	StarterPlayerScripts.Client.UI.Screens.Common  (ModuleScript)
	Composants partagés par les écrans : carte d'unité, multiplicateurs de gamepass côté affichage.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Format = require(Shared.Lib.NumberFormat)
local Theme = require(Shared.Lib.Theme)

local UIKit = require(script.Parent.Parent.UIKit)

local Common = {}
local player = Players.LocalPlayer

-- Produit des multiplicateurs de gamepass possédées (affichage uniquement ; le serveur recalcule).
function Common.passMult(field: string): number
	local m = 1
	for key, pass in M.GamePasses do
		if pass[field] and player:GetAttribute("gp_" .. key) == true then
			m *= pass[field]
		end
	end
	return m
end

-- Carte d'unité 200×250 : bandeau de rareté, icône (ou pastille), nom, gain, bouton d'action.
function Common.unitCard(parent: Instance, unitId: string, order: number, buttonTextKey: string, onClick)
	local def = M.UnitsById[unitId]
	local card = UIKit.new("Frame", {
		Name = unitId,
		LayoutOrder = order,
		Size = UDim2.fromOffset(200, 250),
		["@ThemeBg"] = "panelAlt",
		Parent = parent,
	}, { UIKit.corner(14), UIKit.stroke(def.rarity, 3) })

	local band = UIKit.new("Frame", {
		Name = "Rarity",
		Size = UDim2.new(1, 0, 0, 30),
		["@ThemeBg"] = def.rarity,
		Parent = card,
	}, { UIKit.corner(14) })
	UIKit.label({
		Text = Theme.name("rarities", def.rarity),
		font = "title",
		maxSize = 18,
		stroke = true,
		Size = UDim2.new(1, -10, 1, -4),
		Position = UDim2.fromOffset(5, 2),
		Parent = band,
	})

	local entry = Theme.entry("units", unitId)
	local icon = entry and entry.icon or ""
	if icon ~= "" then
		UIKit.new("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 38),
			Size = UDim2.fromOffset(110, 110),
			ScaleType = Enum.ScaleType.Fit,
			Image = icon,
			Parent = card,
		})
	else
		UIKit.new("Frame", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 44),
			Size = UDim2.fromOffset(96, 96),
			["@ThemeBg"] = def.rarity,
			Parent = card,
		}, { UIKit.corner(48), UIKit.stroke("stroke", 3) })
	end

	UIKit.label({
		Name = "UnitName",
		Text = Theme.name("units", unitId),
		font = "title",
		maxSize = 22,
		stroke = true,
		Position = UDim2.fromOffset(8, 150),
		Size = UDim2.new(1, -16, 0, 28),
		Parent = card,
	})
	UIKit.label({
		Name = "Income",
		Text = Theme.text("units.income", Format.smart(def.income)),
		color = "success",
		font = "number",
		maxSize = 18,
		stroke = true,
		Position = UDim2.fromOffset(8, 178),
		Size = UDim2.new(1, -16, 0, 20),
		Parent = card,
	})
	local button = UIKit.button({
		Name = "Action",
		["@ThemeText"] = buttonTextKey,
		maxSize = 20,
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -44),
		Parent = card,
	}, onClick)
	return card, button
end

return Common
