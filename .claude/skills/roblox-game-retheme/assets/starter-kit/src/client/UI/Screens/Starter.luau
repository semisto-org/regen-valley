--[[
	StarterPlayerScripts.Client.UI.Screens.Starter  (ModuleScript)
	Écran « choisis ton personnage » au premier lancement (si M.StarterChoice n'est pas vide).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Net = require(Shared.Lib.Net)

local UI = script.Parent.Parent
local UIKit = require(UI.UIKit)
local Common = require(script.Parent.Common)
local State = require(UI.Parent.State)

local Starter = {}

function Starter.mount(gui: ScreenGui)
	if #M.StarterChoice == 0 then
		return
	end
	local overlay = UIKit.new("Frame", {
		Name = "StarterOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.35,
		ZIndex = 10,
		Visible = false,
		["@ThemeBg"] = "bg",
		Parent = gui,
	})
	local box = UIKit.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(#M.StarterChoice * 216 + 40, 350),
		["@ThemeBg"] = "panel",
		Parent = overlay,
	}, { UIKit.corner(18), UIKit.stroke("stroke", 3) })
	local scale = UIKit.autoScale(box)
	UIKit.label({
		["@ThemeText"] = "starter.title",
		font = "title",
		maxSize = 40,
		stroke = true,
		Position = UDim2.fromOffset(20, 10),
		Size = UDim2.new(1, -40, 0, 50),
		Parent = box,
	})
	local row = UIKit.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 72),
		Size = UDim2.new(1, -40, 0, 256),
		Parent = box,
	}, {
		UIKit.new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 16),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local chosen = false
	for i, unitId in M.StarterChoice do
		Common.unitCard(row, unitId, i, "starter.pick", function()
			if chosen then
				return
			end
			chosen = true
			Net.get("ChooseStarter"):FireServer(unitId)
			-- Si le serveur ignore la demande (limite de débit, latence), réautoriser le clic :
			-- sinon le joueur resterait bloqué sur cet écran.
			task.delay(2, function()
				if State.data.starter == "" then
					chosen = false
				end
			end)
		end)
	end
	State.on("starter", function()
		local show = State.data.starter == ""
		if show and not overlay.Visible then
			UIKit.animate(scale, 0.8, 1, 0.3)
		end
		overlay.Visible = show
		if not show then
			chosen = false
		end
	end)
end

return Starter
