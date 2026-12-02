--[[
	ServerScriptService.Server.Services.EconomyService  (ModuleScript)
	Monnaies (seul endroit qui crédite/débite), revenu passif, upgrades, leaderstats, notifications.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Formulas = require(Shared.Lib.Formulas)
local Net = require(Shared.Lib.Net)
local Theme = require(Shared.Lib.Theme)

local Guard = require(script.Parent.Parent.Guard)

local Economy = {}
local Data, Monetization

local function finitePositive(x)
	return typeof(x) == "number" and x == x and x >= 0 and x < math.huge
end

-------------------------------------------------------------------- notifications (texte = clé du thème)
function Economy.notify(player: Player, key: string, ...)
	Net.get("Notify"):FireClient(player, key, ...)
end

-------------------------------------------------------------------- leaderstats
local function ensureLeaderstats(player: Player)
	local folder = player:FindFirstChild("leaderstats")
	if folder then
		return folder
	end
	folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	local soft = Instance.new("NumberValue")
	soft.Name = Theme.text("leaderstats.soft")
	soft:SetAttribute("Key", "soft")
	soft.Parent = folder
	local rebirths = Instance.new("IntValue")
	rebirths.Name = Theme.text("leaderstats.rebirths")
	rebirths:SetAttribute("Key", "rebirths")
	rebirths.Parent = folder
	folder.Parent = player
	return folder
end

function Economy.refreshLeaderstats(player: Player)
	local data = Data.get(player)
	if not data then
		return
	end
	for _, v in ensureLeaderstats(player):GetChildren() do
		local key = v:GetAttribute("Key")
		if key == "soft" then
			v.Value = math.floor(data.currencies.soft)
		elseif key == "rebirths" then
			v.Value = data.rebirths
		end
	end
end

-------------------------------------------------------------------- monnaies
function Economy.canAfford(data, price): boolean
	return (data.currencies[price.currency] or 0) >= price.amount
end

function Economy.add(player: Player, currency: string, amount: number): boolean
	local data = Data.get(player)
	if not data or not finitePositive(amount) or data.currencies[currency] == nil then
		return false
	end
	data.currencies[currency] += amount
	Data.push(player, "currencies")
	Economy.refreshLeaderstats(player)
	return true
end

-- Vérifie et débite sans yield entre les deux : atomique côté serveur.
function Economy.spend(player: Player, price): boolean
	local data = Data.get(player)
	if not data or not finitePositive(price.amount) or not Economy.canAfford(data, price) then
		return false
	end
	data.currencies[price.currency] -= price.amount
	Data.push(player, "currencies")
	Economy.refreshLeaderstats(player)
	return true
end

-------------------------------------------------------------------- upgrades
local function buyUpgrade(player: Player, upgradeId, count)
	if not Guard.oneOf(upgradeId, M.UpgradesById) then
		return
	end
	if count ~= -1 and not Guard.int(count, 1, 100) then
		return
	end
	local data = Data.get(player)
	if not data then
		return
	end
	local def = M.UpgradesById[upgradeId]
	local level = data.upgrades[upgradeId] or 0
	local maxLevel = def.maxLevel or math.huge
	local n, total
	if count == -1 then
		n, total = Formulas.maxAffordable(def.cost, level, data.currencies[def.cost.currency] or 0, maxLevel)
		if n == 0 then
			Economy.notify(player, if level >= maxLevel then "err.max" else "err.funds")
			return
		end
	else
		n = math.min(count, maxLevel - level)
		if n <= 0 then
			Economy.notify(player, "err.max")
			return
		end
		total = Formulas.bulkCost(def.cost, level, n)
		if total == nil then
			Economy.notify(player, "err.max")
			return
		end
	end
	if not Economy.spend(player, { currency = def.cost.currency, amount = total }) then
		Economy.notify(player, "err.funds")
		return
	end
	data.upgrades[upgradeId] = level + n
	Data.push(player, "upgrades")
end

-------------------------------------------------------------------- cycle de vie
function Economy.init(services)
	Data = services.DataService
	Monetization = services.MonetizationService
end

function Economy.start()
	Guard.event("BuyUpgrade", { rate = 8, burst = 12 }, buyUpgrade)

	Data.onLoaded(function(player)
		Economy.refreshLeaderstats(player)
	end)

	-- Revenu passif : le serveur crédite à intervalle fixe (le tick mesuré sur l'original).
	task.spawn(function()
		local tick = M.Income.tick
		while true do
			task.wait(tick)
			for player, profile in Data.profiles() do
				local data = profile.data
				data.stats.playTime += tick
				local perSecond = Formulas.incomePerSecond(data, M, Monetization.incomeMult(player))
				if perSecond > 0 then
					data.currencies.soft += perSecond * tick
					Data.push(player, "currencies")
					Economy.refreshLeaderstats(player)
				end
			end
		end
	end)
end

return Economy
