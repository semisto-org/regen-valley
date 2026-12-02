--[[
	ServerScriptService.Server.Services.UnitService  (ModuleScript)
	Unités / personnages : choix de départ, achat, attribution (gacha), équipement, visuel.
	Visuel : ServerStorage.UnitModels.<model> (Model avec PrimaryPart), nom donné par Theme.entry("units", id).model.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Theme = require(Shared.Lib.Theme)
local Util = require(Shared.Lib.Util)

local Guard = require(script.Parent.Parent.Guard)

local Units = {}
local Data, Economy

local VISUAL_OFFSET = CFrame.new(3, 0.5, 2) -- position de l'unité par rapport au joueur

-------------------------------------------------------------------- visuel
local function clearVisual(character: Model?)
	local old = character and character:FindFirstChild("EquippedUnit")
	if old then
		old:Destroy()
	end
end

function Units.applyVisual(player: Player)
	if M.UnitVisual ~= "follow" then
		return
	end
	local character = player.Character
	clearVisual(character)
	local data = Data.get(player)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not data or not root then
		return
	end
	local uid = data.equipped[1]
	local owned = uid and data.units[uid]
	if not owned then
		return
	end
	local entry = Theme.entry("units", owned.id)
	local folder = ServerStorage:FindFirstChild("UnitModels")
	local template = folder and folder:FindFirstChild((entry and entry.model) or owned.id)
	if not template then
		return
	end
	local model = template:Clone()
	model.Name = "EquippedUnit"
	local primary = if model:IsA("Model") then model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true) else model
	if not primary or not primary:IsA("BasePart") then
		model:Destroy()
		return
	end
	model:PivotTo(root.CFrame * VISUAL_OFFSET)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			if part ~= primary then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1 = primary, part
				w.Parent = part
			end
		end
	end
	if primary ~= model then
		primary.Anchored = false
		primary.CanCollide = false
		primary.Massless = true
	end
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = root, primary
	weld.Parent = primary
	model.Parent = character
end

-------------------------------------------------------------------- inventaire
local function incomeOf(data, uid)
	local owned = data.units[uid]
	return owned and M.UnitsById[owned.id].income or 0
end

local function equip(data, uid)
	if table.find(data.equipped, uid) then
		return false
	end
	if #data.equipped >= M.MaxEquipped then
		-- remplace la moins rentable
		local worst, worstIncome = 1, math.huge
		for i, e in data.equipped do
			local inc = incomeOf(data, e)
			if inc < worstIncome then
				worst, worstIncome = i, inc
			end
		end
		table.remove(data.equipped, worst)
	end
	table.insert(data.equipped, uid)
	return true
end

local function shouldAutoEquip(data, uid)
	if #data.equipped < M.MaxEquipped then
		return true
	end
	if not M.AutoEquipBetter then
		return false
	end
	local newIncome = incomeOf(data, uid)
	for _, e in data.equipped do
		if incomeOf(data, e) < newIncome then
			return true
		end
	end
	return false
end

function Units.ownsId(data, unitId: string): string?
	for uid, owned in data.units do
		if owned.id == unitId then
			return uid
		end
	end
	return nil
end

-- Donne une unité au joueur. forceEquip : équiper quoi qu'il arrive (choix de départ).
-- Retourne l'uid (existant si UniqueUnits et déjà possédée).
function Units.grant(player: Player, unitId: string, forceEquip: boolean?): string?
	local data = Data.get(player)
	if not data or not M.UnitsById[unitId] then
		return nil
	end
	if M.UniqueUnits then
		local existing = Units.ownsId(data, unitId)
		if existing then
			return existing
		end
	end
	local uid = HttpService:GenerateGUID(false)
	data.units[uid] = { id = unitId }
	local equipped = false
	if forceEquip or shouldAutoEquip(data, uid) then
		equipped = equip(data, uid)
	end
	Data.push(player, "units", "equipped")
	if equipped then
		Units.applyVisual(player)
	end
	return uid
end

function Units.count(data): number
	return Util.count(data.units)
end

-- Après un reset (rebirth) : redonne l'unité de départ si l'inventaire est vide.
function Units.ensureStarter(player: Player)
	local data = Data.get(player)
	if not data or next(data.units) ~= nil then
		return
	end
	if data.starter ~= "" then
		Units.grant(player, data.starter, true)
	elseif #M.StarterChoice == 0 then
		for _, id in M.StarterUnits do
			Units.grant(player, id, true)
		end
	end
end

-------------------------------------------------------------------- remotes
local function chooseStarter(player: Player, unitId)
	local data = Data.get(player)
	if not data or data.starter ~= "" or #M.StarterChoice == 0 then
		return
	end
	if typeof(unitId) ~= "string" or not table.find(M.StarterChoice, unitId) then
		return
	end
	data.starter = unitId
	Units.grant(player, unitId, true)
	Data.push(player, "starter")
end

local function equipRemote(player: Player, uid)
	if not Guard.str(uid, 64) then
		return
	end
	local data = Data.get(player)
	if not data or not data.units[uid] then
		return
	end
	local index = table.find(data.equipped, uid)
	if index then
		if M.MaxEquipped > 1 then
			table.remove(data.equipped, index) -- déséquiper (avec un seul slot, on reste équipé)
		end
	else
		equip(data, uid)
	end
	Data.push(player, "equipped")
	Units.applyVisual(player)
end

local function buyUnit(player: Player, unitId)
	if not Guard.oneOf(unitId, M.UnitsById) then
		return
	end
	local def = M.UnitsById[unitId]
	local data = Data.get(player)
	if not data or not def.price then
		return
	end
	if M.UniqueUnits and Units.ownsId(data, unitId) then
		Economy.notify(player, "err.invalid")
		return
	end
	if Units.count(data) >= M.MaxInventory then
		Economy.notify(player, "err.inventory_full")
		return
	end
	if not Economy.spend(player, def.price) then
		Economy.notify(player, "err.funds")
		return
	end
	Units.grant(player, unitId)
end

-------------------------------------------------------------------- cycle de vie
function Units.init(services)
	Data = services.DataService
	Economy = services.EconomyService
end

function Units.start()
	Guard.event("ChooseStarter", { rate = 1, burst = 2 }, chooseStarter)
	Guard.event("Equip", { rate = 4, burst = 6 }, equipRemote)
	Guard.event("BuyUnit", { rate = 3, burst = 5 }, buyUnit)

	Data.onLoaded(function(player)
		Units.ensureStarter(player)
	end)

	local function hookCharacter(player)
		player.CharacterAdded:Connect(function()
			task.wait(0.5) -- laisser le personnage s'assembler
			Units.applyVisual(player)
		end)
		if player.Character then
			task.spawn(Units.applyVisual, player)
		end
	end
	Players.PlayerAdded:Connect(hookCharacter)
	for _, p in Players:GetPlayers() do
		hookCharacter(p)
	end
end

return Units
