--[[
	tools/ScanPlace.luau — mode Edit, LECTURE SEULE (ne modifie rien).
	Recherche dans toute la place les scripts et objets suspects, en particulier ceux apportés par des
	modèles du Toolbox. À lancer après chaque insertion d'assets et avant chaque playtest / publication.
	OWN_CODE = dossiers/scripts du code du jeu (structure du kit par défaut). Sur un projet qui ne suit pas
	le kit, y ajouter les chemins de ses propres scripts, sinon ils apparaissent tous « hors code du jeu ».
]]

local OWN_CODE = {
	"ServerScriptService.Server",
	"ReplicatedStorage.Shared",
	"StarterPlayer.StarterPlayerScripts.Client",
}

-- Motifs observés dans des charges cachées de modèles gratuits (2026) + motifs classiques de backdoor
local SIGNATURES = {
	"require%s*%(%s*%d",
	"getfenv",
	"setfenv",
	"loadstring",
	"input binding system",
	"overlay window",
	"InsertService",
	"MarketplaceService:Prompt",
	"TeleportService",
}

-- Suspect seulement HORS du code du jeu : le code du jeu l'utilise légitimement (repli DataStore en Studio),
-- un modèle du Toolbox n'a aucune raison de savoir s'il tourne dans Studio.
local FOREIGN_ONLY = { "IsStudio%s*%(%s*%)" }

local function resolve(path: string): Instance?
	local cur: Instance? = game
	for name in string.gmatch(path, "[^%.]+") do
		cur = cur and cur:FindFirstChild(name)
	end
	return cur
end

local own = {}
for _, p in OWN_CODE do
	local inst = resolve(p)
	if inst then
		table.insert(own, inst)
	end
end
local function isOwn(d: Instance): boolean
	for _, root in own do
		if d == root or d:IsDescendantOf(root) then
			return true
		end
	end
	return false
end

local roots = {
	workspace, game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), game:GetService("ServerStorage"),
	game:GetService("ServerScriptService"), game:GetService("StarterGui"), game:GetService("StarterPack"),
	game:GetService("StarterPlayer"), game:GetService("Lighting"), game:GetService("SoundService"),
}

local total, flagged, foreign, foreignRemotes = 0, {}, {}, {}
for _, root in roots do
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			total += 1
			local ok, src = pcall(function()
				return (d :: any).Source
			end)
			if ok and type(src) == "string" then
				local sigs = table.clone(SIGNATURES)
				if not isOwn(d) then
					table.move(FOREIGN_ONLY, 1, #FOREIGN_ONLY, #sigs + 1, sigs)
				end
				for _, sig in sigs do
					if string.find(src, sig) then
						table.insert(flagged, ("%s [%s] motif « %s »"):format(d:GetFullName(), d.ClassName, sig))
						break
					end
				end
			end
			if not isOwn(d) then
				table.insert(foreign, d:GetFullName() .. " [" .. d.ClassName .. "]")
			end
		elseif (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and not isOwn(d) and d.Parent and d.Parent.Name ~= "Remotes" then
			table.insert(foreignRemotes, d:GetFullName() .. " [" .. d.ClassName .. "]")
		end
	end
end

local out = { ("Scripts analysés : %d"):format(total) }
table.insert(out, ("Motifs suspects : %d"):format(#flagged))
for _, l in flagged do
	table.insert(out, "  " .. l)
end
table.insert(out, ("Scripts hors code du jeu : %d"):format(#foreign))
for i, l in foreign do
	if i > 40 then
		table.insert(out, "  …")
		break
	end
	table.insert(out, "  " .. l)
end
table.insert(out, ("Remotes hors code du jeu : %d"):format(#foreignRemotes))
for _, l in foreignRemotes do
	table.insert(out, "  " .. l)
end
return table.concat(out, "\n")
