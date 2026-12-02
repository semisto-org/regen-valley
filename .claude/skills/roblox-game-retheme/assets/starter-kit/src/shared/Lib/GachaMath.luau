--[[
	ReplicatedStorage.Shared.Lib.GachaMath  (ModuleScript)
	Poids et probabilités du gacha : UNE seule source pour le tirage (serveur) et l'affichage des taux (client).
	Ainsi les taux affichés sont toujours exacts (obligatoire pour les objets aléatoires payants sur Roblox).
]]

local GachaMath = {}

-- Poids effectifs d'un pool avec un multiplicateur de chance.
-- La chance multiplie le poids des raretés luckAffected, puis tout est renormalisé par le total.
function GachaMath.weights(pool, luck: number, M): ({ number }, number)
	local weights = table.create(#pool)
	local total = 0
	for i, entry in pool do
		local unit = M.UnitsById[entry.unit]
		local rarity = M.RaritiesById[unit.rarity]
		local w = entry.weight
		if luck ~= 1 and rarity.luckAffected then
			w *= luck
		end
		weights[i] = w
		total += w
	end
	return weights, total
end

-- Probabilités affichables : { { unit = "u04", chance = 0.6 }, ... }
function GachaMath.odds(pool, luck: number, M)
	local weights, total = GachaMath.weights(pool, luck, M)
	local out = table.create(#pool)
	for i, entry in pool do
		out[i] = { unit = entry.unit, chance = weights[i] / total }
	end
	return out
end

-- Sous-pool des entrées de rang >= minRank (pity)
function GachaMath.filter(pool, minRank: number, M)
	local out = {}
	for _, entry in pool do
		if M.RaritiesById[M.UnitsById[entry.unit].rarity].rank >= minRank then
			table.insert(out, entry)
		end
	end
	return out
end

-- Tirage pondéré. rng = Random (serveur uniquement).
function GachaMath.pick(pool, luck: number, M, rng: Random)
	local weights, total = GachaMath.weights(pool, luck, M)
	local r = rng:NextNumber() * total
	local acc = 0
	for i, w in weights do
		acc += w
		if r < acc then
			return pool[i]
		end
	end
	return pool[#pool]
end

return GachaMath
