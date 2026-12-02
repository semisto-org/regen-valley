--[[
	StarterPlayerScripts.Client.UI.Screens.Panels  (ModuleScript)
	Panneaux du menu : Unités, Tirages, Améliorations, Rebirth, Zones (+ portes de zones dans le monde).
	Chaque panneau = layout fixe (à caler sur les captures de l'original) + textes/couleurs du thème.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Formulas = require(Shared.Lib.Formulas)
local Format = require(Shared.Lib.NumberFormat)
local GachaMath = require(Shared.Lib.GachaMath)
local Net = require(Shared.Lib.Net)
local Theme = require(Shared.Lib.Theme)

local UI = script.Parent.Parent
local UIKit = require(UI.UIKit)
local Common = require(script.Parent.Common)
local State = require(UI.Parent.State)

local Panels = {}

local function canAfford(price)
	return (State.data.currencies[price.currency] or 0) >= price.amount
end

local function ownedUid(unitId: string): string?
	for uid, owned in State.data.units do
		if owned.id == unitId then
			return uid
		end
	end
	return nil
end

-------------------------------------------------------------------- Unités
local function mountUnits(gui)
	local panel = UIKit.panel(gui, "Units", Vector2.new(900, 560), "units.title")
	local grid = UIKit.grid(panel.body, Vector2.new(200, 250), 12)
	local buttons = {}
	for i, def in M.Units do
		local _, button = Common.unitCard(grid, def.id, i, "units.buy", function()
			local uid = ownedUid(def.id)
			if uid then
				Net.get("Equip"):FireServer(uid)
			elseif def.price then
				Net.get("BuyUnit"):FireServer(def.id)
			end
		end)
		buttons[def.id] = button
	end
	State.on({ "units", "equipped", "currencies" }, function()
		for id, button in buttons do
			local def = M.UnitsById[id]
			local uid = ownedUid(id)
			if uid then
				local equipped = table.find(State.data.equipped, uid) ~= nil
				button:SetAttribute("ThemeText", if equipped then "units.equipped" else "units.equip")
				button:SetAttribute("ThemeBg", if equipped then "success" else "primary")
			elseif def.price then
				button:SetAttribute("ThemeText", nil)
				button.Text = Format.short(def.price.amount)
				button:SetAttribute("ThemeBg", if canAfford(def.price) then "secondary" else "panel")
			else
				button:SetAttribute("ThemeText", "units.gacha_only")
				button:SetAttribute("ThemeBg", "panel")
			end
		end
	end)
end

-------------------------------------------------------------------- Améliorations
local function mountUpgrades(gui)
	local panel = UIKit.panel(gui, "Upgrades", Vector2.new(760, 520), "upgrades.title")
	local list = UIKit.list(panel.body, 10)
	local rows = {}
	for i, def in M.Upgrades do
		local row = UIKit.new("Frame", {
			Name = def.id,
			LayoutOrder = i,
			Size = UDim2.new(1, -12, 0, 96),
			["@ThemeBg"] = "panelAlt",
			Parent = list,
		}, { UIKit.corner(12), UIKit.stroke("stroke", 2) })
		local entry = Theme.entry("upgrades", def.id)
		UIKit.label({
			Text = Theme.name("upgrades", def.id),
			font = "title",
			maxSize = 26,
			stroke = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 8),
			Size = UDim2.new(0.5, 0, 0, 32),
			Parent = row,
		})
		UIKit.label({
			Text = entry and entry.desc or "",
			color = "textDim",
			maxSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 44),
			Size = UDim2.new(0.5, 0, 0, 22),
			Parent = row,
		})
		local level = UIKit.label({
			font = "number",
			maxSize = 18,
			color = "secondary",
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 68),
			Size = UDim2.new(0.5, 0, 0, 20),
			Parent = row,
		})
		local cost = UIKit.label({
			font = "number",
			maxSize = 24,
			stroke = true,
			Position = UDim2.new(0.5, 0, 0, 10),
			Size = UDim2.fromOffset(120, 32),
			Parent = row,
		})
		local buy = UIKit.button({
			["@ThemeText"] = "upgrades.buy",
			Position = UDim2.new(0.5, 0, 0, 48),
			Size = UDim2.fromOffset(120, 38),
			Parent = row,
		}, function()
			Net.get("BuyUpgrade"):FireServer(def.id, 1)
		end)
		UIKit.button({
			["@ThemeText"] = "upgrades.buy_max",
			bg = "secondary",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 48),
			Size = UDim2.fromOffset(110, 38),
			Parent = row,
		}, function()
			Net.get("BuyUpgrade"):FireServer(def.id, -1)
		end)
		rows[def.id] = { level = level, cost = cost, buy = buy }
	end
	State.on({ "upgrades", "currencies" }, function()
		for id, r in rows do
			local def = M.UpgradesById[id]
			local lvl = State.data.upgrades[id] or 0
			r.level.Text = Theme.text("upgrades.level", lvl)
			local c = if lvl < (def.maxLevel or math.huge) then Formulas.cost(def.cost, lvl) else nil
			if c then
				r.cost.Text = Format.short(c)
				r.buy:SetAttribute("ThemeBg", if canAfford({ currency = def.cost.currency, amount = c }) then "primary" else "panel")
			else
				r.cost.Text = Theme.text("upgrades.max")
				r.buy:SetAttribute("ThemeBg", "panel")
			end
		end
	end)
end

-------------------------------------------------------------------- Tirages
local function mountGacha(gui)
	local panel = UIKit.panel(gui, "Gacha", Vector2.new(860, 540), "gacha.title")
	local list = UIKit.list(panel.body, 12)
	local ids = {}
	for id in M.Gacha do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		return M.Gacha[a].price.amount < M.Gacha[b].price.amount
	end)
	local oddsLabels = {} -- [gachaId] = { [index] = label }
	local busy = false

	local function roll(id, count)
		if busy then
			return
		end
		busy = true
		UIKit.sound("roll")
		local result = Net.get("Roll"):InvokeServer(id, count)
		busy = false
		if not result or not result.ok then
			UIKit.toast(gui, Theme.text(result and result.err or "err.server"), "danger")
			UIKit.sound("error")
			return
		end
		for _, unitId in result.results do
			local rarity = M.UnitsById[unitId].rarity
			UIKit.toast(gui, Theme.text("gacha.result") .. " " .. Theme.name("units", unitId), rarity)
			if M.RaritiesById[rarity].rank >= 4 then
				UIKit.sound("rare")
			end
		end
	end

	for order, id in ids do
		local def = M.Gacha[id]
		local card = UIKit.new("Frame", {
			Name = id,
			LayoutOrder = order,
			Size = UDim2.new(1, -12, 0, 60 + #def.pool * 26 + 56),
			["@ThemeBg"] = "panelAlt",
			Parent = list,
		}, { UIKit.corner(12), UIKit.stroke("stroke", 2) })
		UIKit.label({
			Text = Theme.name("gacha", id),
			font = "title",
			maxSize = 28,
			stroke = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 8),
			Size = UDim2.new(0.6, 0, 0, 34),
			Parent = card,
		})
		UIKit.label({
			Text = Format.short(def.price.amount) .. " " .. Theme.text("currency." .. def.price.currency),
			font = "number",
			color = def.price.currency,
			maxSize = 24,
			stroke = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 10),
			Size = UDim2.fromOffset(240, 30),
			Parent = card,
		})
		oddsLabels[id] = {}
		for i, entry in def.pool do
			local rarity = M.UnitsById[entry.unit].rarity
			oddsLabels[id][i] = UIKit.label({
				color = rarity,
				maxSize = 20,
				stroke = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(24, 48 + (i - 1) * 26),
				Size = UDim2.new(1, -48, 0, 24),
				Parent = card,
			})
		end
		local buttons = UIKit.new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 14, 1, -10),
			Size = UDim2.new(1, -28, 0, 40),
			Parent = card,
		}, {
			UIKit.new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				Padding = UDim.new(0, 10),
			}),
		})
		for _, count in def.counts do
			UIKit.button({
				Text = Theme.text("gacha.roll", count),
				Size = UDim2.fromOffset(110, 40),
				Parent = buttons,
			}, function()
				roll(id, count)
			end)
		end
	end

	State.on({ "upgrades", "zones" }, function()
		local luck = Formulas.luck(State.data, M, Common.passMult("luckMult"))
		for id, labels in oddsLabels do
			for i, o in GachaMath.odds(M.Gacha[id].pool, luck, M) do
				labels[i].Text = Theme.name("units", o.unit) .. "  —  " .. Format.percent(o.chance)
			end
		end
	end)
end

-------------------------------------------------------------------- Rebirth
local function mountRebirth(gui)
	local panel = UIKit.panel(gui, "Rebirth", Vector2.new(560, 380), "rebirth.title")
	UIKit.label({
		["@ThemeText"] = "rebirth.desc",
		color = "textDim",
		maxSize = 22,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 56),
		Parent = panel.body,
	})
	local mult = UIKit.label({
		font = "number",
		color = "secondary",
		maxSize = 30,
		stroke = true,
		Position = UDim2.fromOffset(0, 70),
		Size = UDim2.new(1, 0, 0, 40),
		Parent = panel.body,
	})
	local cost = UIKit.label({
		font = "number",
		maxSize = 26,
		stroke = true,
		Position = UDim2.fromOffset(0, 120),
		Size = UDim2.new(1, 0, 0, 34),
		Parent = panel.body,
	})
	local button = UIKit.button({
		["@ThemeText"] = "rebirth.button",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.fromOffset(240, 54),
		maxSize = 30,
		Parent = panel.body,
	}, function()
		Net.get("Rebirth"):FireServer()
	end)
	State.on({ "rebirths", "currencies" }, function()
		local d = State.data
		local now = Formulas.rebirthMultiplier(d.rebirths, M.Rebirth)
		local nextMult = Formulas.rebirthMultiplier(d.rebirths + 1, M.Rebirth)
		mult.Text = Theme.text("rebirth.mult", Format.multiplier(now), Format.multiplier(nextMult))
		local c = Formulas.rebirthCost(d, M)
		cost.Text = Theme.text("rebirth.cost", Format.short(c))
		button:SetAttribute("ThemeBg", if canAfford({ currency = M.Rebirth.cost.currency, amount = c }) then "success" else "panel")
	end)
end

-------------------------------------------------------------------- Zones + portes
local function updateGates()
	local map = workspace:FindFirstChild("Map")
	local gates = map and map:FindFirstChild("Gates")
	if not gates then
		return
	end
	for _, zone in M.Zones do
		local gate = gates:FindFirstChild(zone.id)
		if gate then
			local open = State.data.zones[zone.id] == true
			local parts = if gate:IsA("BasePart") then { gate } else gate:GetDescendants()
			for _, p in parts do
				if p:IsA("BasePart") then
					if p:GetAttribute("BaseTransparency") == nil then
						p:SetAttribute("BaseTransparency", p.Transparency)
					end
					p.CanCollide = not open -- modification locale : seul ce joueur passe
					p.Transparency = if open then 1 else p:GetAttribute("BaseTransparency")
				elseif p:IsA("ProximityPrompt") or p:IsA("BillboardGui") or p:IsA("SurfaceGui") then
					p.Enabled = not open
				end
			end
		end
	end
end

local function mountZones(gui)
	local panel = UIKit.panel(gui, "Zones", Vector2.new(700, 480), "zones.title")
	local list = UIKit.list(panel.body, 10)
	local rows = {}
	for i, def in M.Zones do
		local row = UIKit.new("Frame", {
			Name = def.id,
			LayoutOrder = i,
			Size = UDim2.new(1, -12, 0, 72),
			["@ThemeBg"] = "panelAlt",
			Parent = list,
		}, { UIKit.corner(12), UIKit.stroke("stroke", 2) })
		UIKit.label({
			Text = Theme.name("zones", def.id),
			font = "title",
			maxSize = 26,
			stroke = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 6),
			Size = UDim2.new(0.5, 0, 0, 32),
			Parent = row,
		})
		UIKit.label({
			Text = Theme.text("zones.mult", Format.multiplier(def.incomeMult or 1)),
			color = "success",
			font = "number",
			maxSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(14, 40),
			Size = UDim2.new(0.5, 0, 0, 22),
			Parent = row,
		})
		local button = UIKit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(200, 44),
			Parent = row,
		}, function()
			Net.get("UnlockZone"):FireServer(def.id)
		end)
		rows[def.id] = button
	end
	State.on({ "zones", "currencies" }, function()
		for id, button in rows do
			local def = M.ZonesById[id]
			if State.data.zones[id] then
				button:SetAttribute("ThemeText", "zones.unlocked")
				button:SetAttribute("ThemeBg", "success")
			elseif def.unlock then
				button:SetAttribute("ThemeText", nil)
				button.Text = Theme.text("zones.unlock") .. " " .. Format.short(def.unlock.amount)
				button:SetAttribute("ThemeBg", if canAfford(def.unlock) then "primary" else "panel")
			end
		end
		updateGates()
	end)
end

function Panels.mount(gui: ScreenGui)
	mountUnits(gui)
	mountUpgrades(gui)
	mountGacha(gui)
	mountRebirth(gui)
	mountZones(gui)
end

return Panels
