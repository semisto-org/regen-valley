--[[
	ReplicatedStorage.Shared.Lib.Formulas  (ModuleScript)
	Toutes les formules d'économie, partagées serveur (autorité) / client (affichage).
	⚠ L'ordre et le type de cumul des multiplicateurs DOIVENT reproduire la formule mesurée
	  (Blueprint §3, mesures-economie-drops.md §5). Adapter incomePerSecond en conséquence.
]]

local Formulas = {}

local ROUND = {
	floor = math.floor,
	round = function(x)
		return math.floor(x + 0.5)
	end,
	ceil = math.ceil,
	none = function(x)
		return x
	end,
}

-- Coût du passage du niveau `level` au niveau `level + 1` (level = niveau actuel, 0 = jamais acheté).
-- Retourne nil si la courbe est une table épuisée (niveau max).
function Formulas.cost(def, level: number): number?
	local c
	if def.curve == "geometric" then
		c = def.base * def.growth ^ level
	elseif def.curve == "linear" then
		c = def.base + def.step * level
	elseif def.curve == "quadratic" then
		c = def.a + def.b * level + def.c * level * level
	elseif def.curve == "power" then
		c = def.base * (level + 1) ^ def.power
	elseif def.curve == "table" then
		return def.costs[level + 1]
	else
		error("[Formulas] courbe inconnue : " .. tostring(def.curve))
	end
	return ROUND[def.rounding or "round"](c)
end

-- Coût total de `count` niveaux à partir de `level` (achat x10). nil si un niveau n'existe pas.
function Formulas.bulkCost(def, level: number, count: number): number?
	local total = 0
	for i = 0, count - 1 do
		local c = Formulas.cost(def, level + i)
		if c == nil then
			return nil
		end
		total += c
	end
	return total
end

-- Nombre de niveaux achetables avec `money` (achat « Max ») et leur coût total.
function Formulas.maxAffordable(def, level: number, money: number, maxLevel: number?): (number, number)
	local n, total = 0, 0
	local cap = math.min(maxLevel or math.huge, level + 1000) -- garde-fou
	while level + n < cap do
		local c = Formulas.cost(def, level + n)
		if c == nil or total + c > money then
			break
		end
		total += c
		n += 1
	end
	return n, total
end

-- Bonus d'une stat apportés par les upgrades : (somme des bonus additifs, produit des bonus multiplicatifs)
function Formulas.upgradeBonus(data, M, stat: string): (number, number)
	local add, mult = 0, 1
	for id, level in data.upgrades do
		local up = M.UpgradesById[id]
		if up and up.stat == stat and level > 0 then
			if up.mode == "mult" then
				mult *= (1 + up.perLevel) ^ level
			else
				add += up.perLevel * level
			end
		end
	end
	return add, mult
end

function Formulas.rebirthMultiplier(rebirths: number, R): number
	if R.multMode == "mult" then
		return R.multPerRebirth ^ rebirths
	end
	return 1 + R.multPerRebirth * rebirths
end

-- Multiplicateur de la meilleure zone débloquée (adapter si l'original applique la zone où se trouve le joueur).
function Formulas.zoneMultiplier(data, M): number
	local best = 1
	for _, zone in M.Zones do
		if data.zones[zone.id] then
			best = math.max(best, zone.incomeMult or 1)
		end
	end
	return best
end

function Formulas.baseIncome(data, M): number
	local total = 0
	for _, uid in data.equipped do
		local owned = data.units[uid]
		local unit = owned and M.UnitsById[owned.id]
		if unit then
			total += unit.income
		end
	end
	return total
end

-- Gain de soft par seconde. passMult = multiplicateur des gamepasses (serveur uniquement).
function Formulas.incomePerSecond(data, M, passMult: number?): number
	local add, mult = Formulas.upgradeBonus(data, M, "income")
	return Formulas.baseIncome(data, M)
		* (1 + add)
		* mult
		* Formulas.rebirthMultiplier(data.rebirths, M.Rebirth)
		* Formulas.zoneMultiplier(data, M)
		* (passMult or 1)
end

function Formulas.luck(data, M, passMult: number?): number
	local add, mult = Formulas.upgradeBonus(data, M, "luck")
	return (1 + add) * mult * (passMult or 1)
end

function Formulas.rebirthCost(data, M): number
	return Formulas.cost(M.Rebirth.cost, data.rebirths) :: number
end

return Formulas
