--[[
	StarterPlayerScripts.Client.UI.UIKit  (ModuleScript)

	Briques d'UI responsive et thémables :
	  - tailles conçues en pixels à la résolution de référence (1280×720), mises à l'échelle par UIScale
	    selon l'écran (mobile -> PC) : le layout relevé sur les captures se reproduit tel quel ;
	  - couleurs / textes / polices via attributs Theme* (ThemeApplier) : changer de thème ne touche pas au layout ;
	  - panneaux exclusifs avec animation d'ouverture, boutons avec retour tactile et son.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage.Shared.Lib.Theme)
local ThemeApplier = require(script.Parent.ThemeApplier)

local UIKit = {}

local REFERENCE = Vector2.new(1280, 720)
local MIN_SCALE, MAX_SCALE = 0.55, 1.35

-------------------------------------------------------------------- création
-- UIKit.new("TextLabel", { Size = …, ["@ThemeText"] = "hud.title" }, { enfants })
-- Les clés "@Xxx" deviennent des attributs ; "Parent" est appliqué en dernier.
function UIKit.new(className: string, props, children)
	local inst = Instance.new(className)
	local parent
	for k, v in props or {} do
		if k == "Parent" then
			parent = v
		elseif string.sub(k, 1, 1) == "@" then
			inst:SetAttribute(string.sub(k, 2), v)
		else
			inst[k] = v
		end
	end
	ThemeApplier.bind(inst)
	for _, child in children or {} do
		child.Parent = inst
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function UIKit.corner(px: number?)
	return UIKit.new("UICorner", { CornerRadius = UDim.new(0, px or 12) })
end

function UIKit.stroke(colorKey: string?, thickness: number?)
	return UIKit.new("UIStroke", {
		Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		["@ThemeStroke"] = colorKey or "stroke",
	})
end

function UIKit.padding(px: number)
	local u = UDim.new(0, px)
	return UIKit.new("UIPadding", { PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u })
end

-------------------------------------------------------------------- échelle écran
local scales = {}
local viewportScale = 1

local function applyScale(s: UIScale)
	s.Scale = viewportScale * (s:GetAttribute("Anim") or 1)
end

local function updateViewport()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local vp = camera.ViewportSize
	viewportScale = math.clamp(math.min(vp.X / REFERENCE.X, vp.Y / REFERENCE.Y), MIN_SCALE, MAX_SCALE)
	for s in scales do
		if s.Parent then
			applyScale(s)
		else
			scales[s] = nil
		end
	end
end

local function watchCamera()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateViewport)
	end
	updateViewport()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()

-- Ajoute un UIScale piloté par la taille d'écran (et par UIKit.animate). L'objet grandit/rétrécit autour de son AnchorPoint.
function UIKit.autoScale(obj: GuiObject): UIScale
	local s = Instance.new("UIScale")
	s.Name = "AutoScale"
	s.Parent = obj
	scales[s] = true
	applyScale(s)
	s:GetAttributeChangedSignal("Anim"):Connect(function()
		applyScale(s)
	end)
	return s
end

-- Anime le facteur « Anim » d'un UIScale (ouverture de panneau, pop).
function UIKit.animate(s: UIScale, from: number, to: number, duration: number, style: Enum.EasingStyle?)
	local value = Instance.new("NumberValue")
	value.Value = from
	s:SetAttribute("Anim", from)
	value.Changed:Connect(function(v)
		s:SetAttribute("Anim", v)
	end)
	local tween = TweenService:Create(
		value,
		TweenInfo.new(duration, style or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Value = to }
	)
	tween.Completed:Once(function()
		value:Destroy()
	end)
	tween:Play()
	return tween
end

-------------------------------------------------------------------- sons
local soundCache = {}
function UIKit.sound(key: string)
	local id = Theme.sound(key)
	if id == "" then
		return
	end
	local s = soundCache[key]
	if not s then
		s = Instance.new("Sound")
		s.SoundId = id
		s.Parent = SoundService
		soundCache[key] = s
	end
	SoundService:PlayLocalSound(s)
end

-------------------------------------------------------------------- composants
function UIKit.screen(name: string, displayOrder: number?): ScreenGui
	return UIKit.new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder or 0,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
end

-- Texte auto-dimensionné. props spéciales : font, color (clés du thème), maxSize, stroke (bool)
function UIKit.label(props, children)
	local base = {
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		["@ThemeFont"] = props.font or "body",
		["@ThemeTextColor"] = props.color or "text",
	}
	for k, v in props do
		if k ~= "font" and k ~= "color" and k ~= "maxSize" and k ~= "stroke" then
			base[k] = v
		end
	end
	local label = UIKit.new("TextLabel", base, children)
	UIKit.new("UITextSizeConstraint", { MaxTextSize = props.maxSize or 28, Parent = label })
	if props.stroke then
		UIKit.new("UIStroke", { Thickness = 2, ["@ThemeStroke"] = "stroke", Parent = label })
	end
	return label
end

-- Bouton avec retour tactile + son. props spéciales : bg, color, font, maxSize ; onClick()
function UIKit.button(props, onClick)
	local base = {
		AutoButtonColor = false,
		TextScaled = true,
		["@ThemeBg"] = props.bg or "primary",
		["@ThemeFont"] = props.font or "title",
		["@ThemeTextColor"] = props.color or "text",
	}
	for k, v in props do
		if k ~= "bg" and k ~= "color" and k ~= "font" and k ~= "maxSize" then
			base[k] = v
		end
	end
	base.TextStrokeTransparency = 0.55 -- contour du texte (un 2e UIStroke ne s'appliquerait pas)
	local button = UIKit.new("TextButton", base, { UIKit.corner(10), UIKit.stroke("stroke", 2) })
	UIKit.new("UITextSizeConstraint", { MaxTextSize = props.maxSize or 24, Parent = button })
	local press = UIKit.new("UIScale", { Parent = button })
	local function to(v)
		TweenService:Create(press, TweenInfo.new(0.08), { Scale = v }):Play()
	end
	button.MouseButton1Down:Connect(function()
		to(0.92)
	end)
	button.MouseButton1Up:Connect(function()
		to(1)
	end)
	button.MouseLeave:Connect(function()
		to(1)
	end)
	button.Activated:Connect(function()
		UIKit.sound("click")
		if onClick then
			onClick()
		end
	end)
	return button
end

-- Grille défilante (shop, inventaire)
function UIKit.grid(parent: Instance, cell: Vector2, gap: number?)
	local scroll = UIKit.new("ScrollingFrame", {
		Name = "Grid",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 6,
		Parent = parent,
	})
	UIKit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(cell.X, cell.Y),
		CellPadding = UDim2.fromOffset(gap or 10, gap or 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = scroll,
	})
	UIKit.new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = scroll })
	return scroll
end

-- Liste verticale défilante
function UIKit.list(parent: Instance, gap: number?)
	local scroll = UIKit.new("ScrollingFrame", {
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 6,
		Parent = parent,
	})
	UIKit.new("UIListLayout", {
		Padding = UDim.new(0, gap or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = scroll,
	})
	return scroll
end

-------------------------------------------------------------------- panneaux (un seul ouvert à la fois)
local panels = {}
local current = nil

function UIKit.panel(gui: ScreenGui, name: string, size: Vector2, titleKey: string)
	local frame = UIKit.new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y),
		Visible = false,
		["@ThemeBg"] = "panel",
		Parent = gui,
	}, { UIKit.corner(18), UIKit.stroke("stroke", 3) })
	local scale = UIKit.autoScale(frame)
	UIKit.label({
		Name = "Title",
		["@ThemeText"] = titleKey,
		font = "title",
		maxSize = 36,
		stroke = true,
		Size = UDim2.new(1, -90, 0, 46),
		Position = UDim2.fromOffset(20, 12),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = frame,
	})
	UIKit.button({
		Name = "Close",
		["@ThemeText"] = "common.close",
		bg = "danger",
		Size = UDim2.fromOffset(44, 44),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Parent = frame,
	}, function()
		UIKit.close(name)
	end)
	local body = UIKit.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 68),
		Size = UDim2.new(1, -32, 1, -84),
		Parent = frame,
	})
	local panel = { frame = frame, scale = scale, body = body, onOpen = nil }
	panels[name] = panel
	return panel
end

function UIKit.close(name: string)
	local p = panels[name]
	if p then
		p.frame.Visible = false
	end
	if current == name then
		current = nil
	end
end

function UIKit.open(name: string)
	if current and current ~= name then
		UIKit.close(current)
	end
	local p = panels[name]
	if not p then
		return
	end
	current = name
	p.frame.Visible = true
	if p.onOpen then
		p.onOpen()
	end
	UIKit.animate(p.scale, 0.85, 1, 0.25)
end

function UIKit.toggle(name: string)
	if current == name then
		UIKit.close(name)
	else
		UIKit.open(name)
	end
end

-------------------------------------------------------------------- notifications
local toastHolder
function UIKit.toast(gui: ScreenGui, text: string, colorKey: string?)
	if not toastHolder or not toastHolder.Parent then
		toastHolder = UIKit.new("Frame", {
			Name = "Toasts",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.fromOffset(460, 200),
			Parent = gui,
		}, {
			UIKit.new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }),
		})
		UIKit.autoScale(toastHolder)
	end
	local label = UIKit.label({
		Text = text,
		font = "title",
		color = colorKey or "text",
		stroke = true,
		maxSize = 30,
		Size = UDim2.fromOffset(460, 36),
		Parent = toastHolder,
	})
	task.delay(1.6, function()
		local t = TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1 })
		t:Play()
		t.Completed:Wait()
		label:Destroy()
	end)
end

return UIKit
