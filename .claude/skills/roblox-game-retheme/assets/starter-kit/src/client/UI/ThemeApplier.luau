--[[
	StarterPlayerScripts.Client.UI.ThemeApplier  (ModuleScript)

	Habille n'importe quelle UI à partir d'attributs, sans toucher au layout :
	  ThemeBg         = clé de palette   -> BackgroundColor3
	  ThemeTextColor  = clé de palette   -> TextColor3
	  ThemeImageColor = clé de palette   -> ImageColor3
	  ThemeStroke     = clé de palette   -> UIStroke.Color
	  ThemeGradient   = clé de gradients -> UIGradient.Color
	  ThemeText       = clé de strings   -> Text
	  ThemeFont       = clé de fonts     -> FontFace
	  ThemeImage      = clé d'images     -> Image

	Fonctionne aussi pour une UI construite à la main dans Studio (StarterGui) : poser les attributs
	dans la fenêtre Properties, puis ThemeApplier.watch(PlayerGui).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Lib.Theme)

local ThemeApplier = {}

local bound = setmetatable({}, { __mode = "k" })

local function isText(i)
	return i:IsA("TextLabel") or i:IsA("TextButton") or i:IsA("TextBox")
end

local function isImage(i)
	return i:IsA("ImageLabel") or i:IsA("ImageButton")
end

function ThemeApplier.apply(target: Instance)
	local inst = target :: any -- propriétés vérifiées par IsA ci-dessous
	local a = inst:GetAttributes()
	if a.ThemeBg and inst:IsA("GuiObject") then
		inst.BackgroundColor3 = Theme.color(a.ThemeBg)
	end
	if isText(inst) then
		if a.ThemeTextColor then
			inst.TextColor3 = Theme.color(a.ThemeTextColor)
		end
		if a.ThemeText then
			inst.Text = Theme.text(a.ThemeText)
		end
		if a.ThemeFont then
			inst.FontFace = Theme.font(a.ThemeFont)
		end
	end
	if isImage(inst) then
		if a.ThemeImageColor then
			inst.ImageColor3 = Theme.color(a.ThemeImageColor)
		end
		if a.ThemeImage then
			inst.Image = Theme.image(a.ThemeImage)
		end
	end
	if a.ThemeStroke and inst:IsA("UIStroke") then
		inst.Color = Theme.color(a.ThemeStroke)
	end
	if a.ThemeGradient and inst:IsA("UIGradient") then
		inst.Color = Theme.gradient(a.ThemeGradient)
	end
end

-- Applique et ré-applique à chaque changement d'attribut.
function ThemeApplier.bind(inst: Instance)
	if bound[inst] then
		return
	end
	bound[inst] = true
	ThemeApplier.apply(inst)
	inst.AttributeChanged:Connect(function(name)
		if string.sub(name, 1, 5) == "Theme" then
			ThemeApplier.apply(inst)
		end
	end)
end

-- Surveille tout un arbre (ex. PlayerGui) : existant + futur.
function ThemeApplier.watch(root: Instance)
	for _, d in root:GetDescendants() do
		ThemeApplier.bind(d)
	end
	root.DescendantAdded:Connect(ThemeApplier.bind)
end

return ThemeApplier
