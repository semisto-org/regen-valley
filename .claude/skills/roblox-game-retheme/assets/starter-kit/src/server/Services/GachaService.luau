--[[
	ServerScriptService.Server.Services.GachaService  (ModuleScript)
	Tirages pondérés côté serveur (le client ne voit que le résultat), chance, pity, vérifications.
	Si un tirage est vendu contre des Robux (produit développeur) :
	  - afficher les probabilités AVANT l'achat (règle Roblox des objets aléatoires payants) ;
	  - vérifier PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted
	    et désactiver l'offre pour les joueurs concernés (ex. Belgique, Pays-Bas).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local M = require(Shared.Config.Mechanics)
local Formulas = require(Shared.Lib.Formulas)
local GachaMath = require(Shared.Lib.GachaMath)

local Guard = require(script.Parent.Parent.Guard)

local Gacha = {}
local Data, Economy, Units, Monetization

local rng = Random.new()
local pityPools = {} -- [gachaId] = sous-pool garanti

local function rarityRank(unitId: string): number
	return M.RaritiesById[M.UnitsById[unitId].rarity].rank
end

-- Un tirage, pity incluse. Modifie data.pity.
function Gacha.rollOne(data, gachaId: string, luck: number): string
	local def = M.Gacha[gachaId]
	local pity = def.pity
	local counter = (data.pity[gachaId] or 0) + 1
	local pool = def.pool
	if pity and counter >= pity.threshold and #pityPools[gachaId] > 0 then
		pool = pityPools[gachaId]
	end
	local unitId = GachaMath.pick(pool, luck, M, rng).unit
	if pity and rarityRank(unitId) >= M.RaritiesById[pity.minRarity].rank then
		counter = 0
	end
	data.pity[gachaId] = counter
	return unitId
end

local function roll(player: Player, gachaId, count)
	if not Guard.oneOf(gachaId, M.Gacha) then
		return { ok = false, err = "err.invalid" }
	end
	local def = M.Gacha[gachaId]
	if typeof(count) ~= "number" or not table.find(def.counts, count) then
		return { ok = false, err = "err.invalid" }
	end
	local data = Data.get(player)
	if not data then
		return { ok = false, err = "err.loading" }
	end
	if def.zone and not data.zones[def.zone] then
		return { ok = false, err = "err.zone_locked" }
	end
	if def.anchor then
		local anchor = workspace:FindFirstChild(def.anchor, true)
		if anchor and anchor:IsA("BasePart") and not Guard.near(player, anchor.Position, def.maxDistance or 20) then
			return { ok = false, err = "err.too_far" }
		end
	end
	if not M.UniqueUnits and Units.count(data) + count > M.MaxInventory then
		return { ok = false, err = "err.inventory_full" }
	end
	local price = { currency = def.price.currency, amount = def.price.amount * count }
	if not Economy.spend(player, price) then
		return { ok = false, err = "err.funds" }
	end
	local luck = Formulas.luck(data, M, Monetization.luckMult(player))
	local results = table.create(count)
	for i = 1, count do
		local unitId = Gacha.rollOne(data, gachaId, luck)
		Units.grant(player, unitId)
		results[i] = unitId
	end
	data.stats.rolls += count
	Data.push(player, "pity", "stats")
	return { ok = true, results = results }
end

function Gacha.init(services)
	Data = services.DataService
	Economy = services.EconomyService
	Units = services.UnitService
	Monetization = services.MonetizationService
	for id, def in M.Gacha do
		if def.pity then
			pityPools[id] = GachaMath.filter(def.pool, M.RaritiesById[def.pity.minRarity].rank, M)
		end
	end
end

function Gacha.start()
	Guard.invoke("Roll", { rate = 2, burst = 3 }, roll)
end

return Gacha
