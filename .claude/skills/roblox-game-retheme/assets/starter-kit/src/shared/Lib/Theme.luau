--[[
	ReplicatedStorage.Shared.Lib.Theme  (ModuleScript)
	Point d'accès unique à l'habillage actif. Le code de jeu ne lit JAMAIS un module de thème directement.
]]

local Shared = script.Parent.Parent
local activeName = require(Shared.Config.ActiveTheme)
local themeModule = Shared.Themes:FindFirstChild(activeName)
assert(themeModule, ("[Theme] Thème « %s » introuvable dans Shared.Themes"):format(tostring(activeName)))
local data = require(themeModule)

local MISSING_COLOR = Color3.fromRGB(255, 0, 255) -- magenta : une clé manquante saute aux yeux

local Theme = { id = activeName, data = data } -- id = nom du module de thème actif

-- Texte de l'UI. Theme.text("upgrades.level", 3) -> "Niv. 3"
function Theme.text(key: string, ...): string
	local s = data.strings[key]
	if s == nil then
		return "#" .. key
	end
	if select("#", ...) > 0 then
		return string.format(s, ...)
	end
	return s
end

function Theme.color(key: string): Color3
	return data.palette[key] or data.rarityColors[key] or MISSING_COLOR
end

function Theme.gradient(key: string): ColorSequence
	local g = data.gradients and data.gradients[key]
	if not g then
		local c = Theme.color(key)
		return ColorSequence.new(c)
	end
	return ColorSequence.new(g[1], g[2])
end

function Theme.font(key: string): Font
	return Font.fromEnum(data.fonts[key] or Enum.Font.GothamMedium)
end

function Theme.image(key: string): string
	return data.images[key] or ""
end

function Theme.sound(key: string): string
	return data.sounds[key] or ""
end

-- Entrée d'un contenu : Theme.entry("units", "u04") -> { name, desc, icon, model }
function Theme.entry(kind: string, id: string)
	local t = data[kind]
	return t and t[id]
end

-- Nom affiché d'un contenu (accepte les entrées-chaînes comme rarities.r1 = "Commun")
function Theme.name(kind: string, id: string): string
	local e = Theme.entry(kind, id)
	if type(e) == "string" then
		return e
	end
	return (e and e.name) or ("#" .. kind .. "." .. id)
end

-- Vérifie que chaque ID mécanique a son habillage. Appelé au démarrage du serveur.
function Theme.validate(M): boolean
	local missing = {}
	local function need(kind, id)
		if Theme.entry(kind, id) == nil then
			table.insert(missing, kind .. "." .. id)
		end
	end
	for _, d in M.Units do
		need("units", d.id)
	end
	for _, d in M.Rarities do
		need("rarities", d.id)
		if not data.rarityColors[d.id] then
			table.insert(missing, "rarityColors." .. d.id)
		end
	end
	for _, d in M.Upgrades do
		need("upgrades", d.id)
	end
	for _, d in M.Zones do
		need("zones", d.id)
	end
	for id in M.Gacha do
		need("gacha", id)
	end
	for id in M.GamePasses do
		need("gamepasses", id)
	end
	for id in M.Products do
		need("products", id)
	end
	for id in M.Currencies do
		if not data.strings["currency." .. id] then
			table.insert(missing, "strings.currency." .. id)
		end
	end
	-- Toutes les clés du gabarit Neutre doivent exister dans le thème actif (textes, couleurs, polices…)
	local template = Shared.Themes:FindFirstChild("Neutre")
	if template and template ~= themeModule then
		local ref = require(template)
		for _, section in { "strings", "palette", "rarityColors", "fonts", "images", "sounds", "gradients" } do
			local mine = data[section] or {}
			for key in ref[section] or {} do
				if mine[key] == nil then
					table.insert(missing, section .. "." .. key)
				end
			end
		end
	end
	if #missing > 0 then
		warn(("[Theme] « %s » : %d entrée(s) manquante(s) : %s"):format(activeName, #missing, table.concat(missing, ", ")))
	else
		print(("[Theme] « %s » complet."):format(activeName))
	end
	return #missing == 0
end

return Theme
