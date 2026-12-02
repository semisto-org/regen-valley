--[[
	tools/PrepareToolboxModel.luau — mode Edit (MCP execute_luau datamodel "Edit", ou Command Bar).
	Nettoie et normalise un modèle inséré depuis le Toolbox (cf. references/toolbox-assets.md §5).
	Modifier les constantes ci-dessous, exécuter d'abord avec DRY_RUN = true (rapport seul).
]]

local SOURCE = "ServerStorage._Quarantine.u04_123456" -- chemin de l'objet inséré
local DRY_RUN = true -- true : rapport uniquement, rien n'est modifié
local NEW_NAME = "u04" -- nom final (= Theme.units[id].model, anchor gacha, etc.)
local DESTINATION = "ServerStorage.UnitModels" -- dossier final (créé si absent)
local TARGET_HEIGHT = 5 -- hauteur finale en studs (nil = ne pas mettre à l'échelle)
local ANCHORED = false -- false pour une unité qui suit le joueur, true pour du décor
local COLLIDE = false -- collisions des parts
local SOURCE_ASSET_ID = "123456"
local SOURCE_CREATOR = "créateur"
local SOURCE_NAME = "nom d'origine"

-- Motifs suspects dans un modèle du Toolbox (un prop ou un personnage statique n'en a aucun besoin).
-- « IsStudio() » : charge cachée qui ne s'active que dans Studio (leurre visant le développeur), observée en 2026.
local SUSPICIOUS = { "require%s*%(%s*%d", "getfenv", "setfenv", "loadstring", "InsertService", "HttpService", "MarketplaceService", "TeleportService", "IsStudio%s*%(%s*%)", "overlay window", "input binding system" }

local function resolve(path: string, create: boolean): Instance?
	local cur: Instance = game
	for name in string.gmatch(path, "[^%.]+") do
		if name ~= "game" then
			local nxt = cur:FindFirstChild(name)
			if not nxt then
				if not create then
					return nil
				end
				nxt = Instance.new("Folder")
				nxt.Name = name
				nxt.Parent = cur
			end
			cur = nxt
		end
	end
	return cur
end

-- Taille dans le repère MONDE (GetExtentsSize mesure dans le repère du PrimaryPart, souvent tourné)
local function worldSize(root: Instance): Vector3
	local minV, maxV = Vector3.one * math.huge, -Vector3.one * math.huge
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, p in list do
		if p:IsA("BasePart") then
			local half = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local c = p.CFrame * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z)
						minV, maxV = minV:Min(c), maxV:Max(c)
					end
				end
			end
		end
	end
	return if maxV.X >= minV.X then maxV - minV else Vector3.zero
end

local source = resolve(SOURCE, false)
assert(source, "Introuvable : " .. SOURCE)

local report = { "Rapport : " .. source:GetFullName() }
local scripts, suspicious, remotes, parts, humanoids = {}, {}, {}, 0, 0
for _, d in source:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(scripts, d)
		local ok, src = pcall(function()
			return (d :: any).Source
		end)
		if ok and type(src) == "string" then
			for _, pattern in SUSPICIOUS do
				if string.find(src, pattern) then
					table.insert(suspicious, d:GetFullName() .. " [" .. pattern .. "]")
					break
				end
			end
		end
	elseif d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("BindableEvent") then
		table.insert(remotes, d)
	elseif d:IsA("BasePart") then
		parts += 1
	elseif d:IsA("Humanoid") then
		humanoids += 1
	end
end
table.insert(report, ("Parts : %d | Humanoid : %d | Scripts : %d | Remotes/Bindables : %d"):format(parts, humanoids, #scripts, #remotes))
for _, s in suspicious do
	table.insert(report, "  SUSPECT : " .. s)
end

-- Regrouper dans un Model si besoin
local model: Model
if source:IsA("Model") then
	model = source
else
	model = Instance.new("Model")
	model.Name = source.Name
	if not DRY_RUN then
		model.Parent = source.Parent
		source.Parent = model
	end
end

local size = worldSize(source)
table.insert(report, ("Taille actuelle : %.1f x %.1f x %.1f studs"):format(size.X, size.Y, size.Z))
if parts > 2000 then
	table.insert(report, "  ATTENTION : plus de 2000 parts (lourd sur mobile)")
end

if DRY_RUN then
	table.insert(report, "DRY_RUN : rien n'a été modifié.")
	return table.concat(report, "\n")
end

for _, s in scripts do
	s:Destroy()
end
for _, r in remotes do
	r:Destroy()
end
table.insert(report, ("Supprimés : %d script(s), %d remote(s)"):format(#scripts, #remotes))

-- PrimaryPart : HumanoidRootPart, sinon la plus grande part
if not model.PrimaryPart then
	local root = model:FindFirstChild("HumanoidRootPart", true)
	local best, bestVolume = nil, -1
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local v = d.Size.X * d.Size.Y * d.Size.Z
			if v > bestVolume then
				best, bestVolume = d, v
			end
		end
	end
	model.PrimaryPart = if root and root:IsA("BasePart") then root else best
end

if TARGET_HEIGHT and size.Y > 0 then
	model:ScaleTo(model:GetScale() * TARGET_HEIGHT / size.Y)
	table.insert(report, ("Mis à l'échelle : hauteur %.1f -> %.1f"):format(size.Y, TARGET_HEIGHT))
end

for _, d in model:GetDescendants() do
	if d:IsA("BasePart") then
		d.Anchored = ANCHORED
		d.CanCollide = COLLIDE
	end
end

model.Name = NEW_NAME
model:SetAttribute("SourceAssetId", SOURCE_ASSET_ID)
model:SetAttribute("SourceCreator", SOURCE_CREATOR)
model:SetAttribute("SourceName", SOURCE_NAME)
local destination = resolve(DESTINATION, true) :: Instance
local existing = destination:FindFirstChild(NEW_NAME)
if existing and existing ~= model then
	existing:Destroy()
end
model.Parent = destination
local left = 0
for _, d in model:GetDescendants() do
	if d:IsA("LuaSourceContainer") or d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
		left += 1
	end
end
table.insert(report, ("Placé : %s | hauteur finale %.2f | scripts/remotes restants : %d"):format(model:GetFullName(), worldSize(model).Y, left))
return table.concat(report, "\n")
