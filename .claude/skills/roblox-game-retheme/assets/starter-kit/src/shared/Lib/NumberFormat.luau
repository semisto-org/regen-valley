--[[
	ReplicatedStorage.Shared.Lib.NumberFormat  (ModuleScript)
	Affichage des grands nombres. Reproduire le format de l'original (suffixes, décimales, troncature) :
	c'est une mécanique de lisibilité, pas un élément de thème.
	Les nombres Luau sont des doubles : entiers exacts jusqu'à 2^53 ≈ 9e15, au-delà approximations
	(acceptable pour un simulator ; sinon passer à une représentation mantisse/exposant).
]]

local NumberFormat = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

local function trimZeros(s: string): string
	if string.find(s, "%.") then
		s = (string.gsub(s, "0+$", ""))
		s = (string.gsub(s, "%.$", ""))
	end
	return s
end

-- 1234 -> "1.23K" ; 999 -> "999" ; 1500000 -> "1.5M". Tronque (n'arrondit pas au-dessus).
function NumberFormat.short(n: number): string
	if n ~= n then
		return "NaN"
	end
	local sign = if n < 0 then "-" else ""
	n = math.abs(n)
	if n < 1000 then
		return sign .. tostring(math.floor(n))
	end
	local tier = math.floor(math.log10(n) / 3)
	local value = n / 10 ^ (tier * 3)
	if value >= 1000 then -- garde-fou flottant
		tier += 1
		value /= 1000
	elseif value < 1 then
		tier -= 1
		value *= 1000
	end
	if tier >= #SUFFIXES then
		return sign .. string.format("%.2e", n)
	end
	local text
	if value < 10 then
		text = string.format("%.2f", math.floor(value * 100) / 100)
	elseif value < 100 then
		text = string.format("%.1f", math.floor(value * 10) / 10)
	else
		text = tostring(math.floor(value))
	end
	return sign .. trimZeros(text) .. SUFFIXES[tier + 1]
end

-- Comme short, mais garde une décimale sous 100 (gains par seconde : 1.5 -> "1.5")
function NumberFormat.smart(n: number): string
	if math.abs(n) < 100 then
		return trimZeros(string.format("%.1f", math.floor(n * 10) / 10))
	end
	return NumberFormat.short(n)
end

-- 1234567 -> "1 234 567"
function NumberFormat.full(n: number): string
	local s = tostring(math.floor(math.abs(n)))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	out = (string.gsub(out, "^ ", ""))
	return (if n < 0 then "-" else "") .. out
end

-- 0.0512 -> "5.12%"
function NumberFormat.percent(p: number): string
	if p >= 0.1 then
		return trimZeros(string.format("%.1f", p * 100)) .. "%"
	end
	return trimZeros(string.format("%.3f", p * 100)) .. "%"
end

function NumberFormat.multiplier(m: number): string
	return trimZeros(string.format("%.2f", m))
end

return NumberFormat
