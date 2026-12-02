--[[
	StarterPlayerScripts.Client.Main  (LocalScript)
	Monte l'UI puis demande l'état complet au serveur.
]]

local Players = game:GetService("Players")

local Client = script.Parent
local UI = Client:WaitForChild("UI")
local Screens = UI:WaitForChild("Screens")

local State = require(Client:WaitForChild("State"))
local ThemeApplier = require(UI:WaitForChild("ThemeApplier"))
local UIKit = require(UI:WaitForChild("UIKit"))

-- UI faite à la main dans StarterGui (si besoin) : thémée via ses attributs Theme*
ThemeApplier.watch(Players.LocalPlayer:WaitForChild("PlayerGui"))

local gui = UIKit.screen("Game", 1)
require(Screens:WaitForChild("Hud")).mount(gui)
require(Screens:WaitForChild("Panels")).mount(gui)
require(Screens:WaitForChild("Starter")).mount(gui)

State.request()
