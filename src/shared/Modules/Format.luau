--!strict
-- Petits utilitaires d'affichage partagés client/serveur.

local Format = {}

-- 1234567 -> "1.2M", 15300 -> "15.3K"
function Format.compact(n: number): string
	local abs = math.abs(n)
	if abs >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif abs >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif abs >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(math.floor(n))
end

return Format
