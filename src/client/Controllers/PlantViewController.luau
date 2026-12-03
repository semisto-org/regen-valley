--!strict
-- Fait pousser les radis à l'écran : le serveur donne l'heure de maturité, le client anime la taille.

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local START_SCALE = 0.2

local PlantViewController = {}

-- Radis en modèle importé : on fait grandir le modèle depuis son pied (ScaleTo), pas la pièce.
local function growVisual(instance: Instance, remaining: number, progress: number)
	local visual = instance:WaitForChild("Visual", 3)
	if not visual or not visual:IsA("Model") then
		return
	end
	local full = visual:GetScale()
	local factor = Instance.new("NumberValue")
	factor.Value = START_SCALE + (1 - START_SCALE) * progress
	local function apply()
		if visual.Parent then
			visual:ScaleTo(full * factor.Value)
		end
	end
	factor.Changed:Connect(apply)
	apply()
	local tween =
		TweenService:Create(factor, TweenInfo.new(remaining, Enum.EasingStyle.Linear), { Value = 1 })
	tween.Completed:Connect(function()
		-- Petit rebond quand le radis est mûr.
		factor.Value = 1.25
		local bounce = TweenService:Create(factor, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Value = 1 })
		bounce.Completed:Connect(function()
			factor:Destroy()
		end)
		bounce:Play()
	end)
	tween:Play()
end

local function grow(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local ripeAt = (instance:GetAttribute("RipeAt") :: number?) or 0
	local growTime = (instance:GetAttribute("GrowTime") :: number?) or 1
	local remaining = ripeAt - Workspace:GetServerTimeNow()
	if remaining <= 0 then
		return
	end
	local progress = 1 - math.clamp(remaining / growTime, 0, 1)
	if instance:GetAttribute("HasVisual") then
		growVisual(instance, remaining, progress)
		return
	end
	local full = instance.Size
	instance.Size = full * (START_SCALE + (1 - START_SCALE) * progress)
	local tween =
		TweenService:Create(instance, TweenInfo.new(remaining, Enum.EasingStyle.Linear), { Size = full })
	tween.Completed:Connect(function()
		-- Petit rebond quand le radis est mûr.
		if instance.Parent then
			instance.Size = full * 1.25
			TweenService:Create(instance, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = full }):Play()
		end
	end)
	tween:Play()
end

function PlantViewController:Start()
	CollectionService:GetInstanceAddedSignal("Radish"):Connect(grow)
	for _, instance in CollectionService:GetTagged("Radish") do
		task.spawn(grow, instance)
	end
end

return PlantViewController
