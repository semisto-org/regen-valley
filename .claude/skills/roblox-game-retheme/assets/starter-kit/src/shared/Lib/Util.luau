-- ReplicatedStorage.Shared.Lib.Util  (ModuleScript) — petites fonctions partagées

local Util = {}

function Util.deepCopy(t)
	local copy = {}
	for k, v in t do
		copy[k] = if type(v) == "table" then Util.deepCopy(v) else v
	end
	return copy
end

-- Ajoute à `data` les champs du template absents (nouvelles features) sans écraser l'existant.
function Util.reconcile(data, template)
	for k, v in template do
		if data[k] == nil then
			data[k] = if type(v) == "table" then Util.deepCopy(v) else v
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil then
			Util.reconcile(data[k], v)
		end
	end
end

-- Remet data[chemin] à la valeur du template. chemin = "currencies.soft" ou "upgrades".
function Util.resetPath(data, template, path: string)
	local parts = string.split(path, ".")
	local target, source = data, template
	for i = 1, #parts - 1 do
		target = target[parts[i]]
		source = source[parts[i]]
		assert(type(target) == "table" and type(source) == "table", "[Util] chemin invalide : " .. path)
	end
	local last = parts[#parts]
	local value = source[last]
	target[last] = if type(value) == "table" then Util.deepCopy(value) else value
end

function Util.count(t): number
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

return Util
