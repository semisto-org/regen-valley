--!strict
-- Modèles 3D importés à la main dans ServerStorage.<Config.Models.Folder>.<Nom>.
-- Tant qu'un modèle manque, les services gardent leurs formes en blocs.
-- API : Models.clone(name) -> Model? (pivot au pied, taille 1), Models.fit(model, height, base),
--       Models.weldTo(model, root)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Models = {}

-- Copie le modèle importé, le rend purement décoratif et place son pivot au milieu de sa base.
function Models.clone(name: string): Model?
	local folder = ServerStorage:FindFirstChild(Config.Models.Folder)
	local source = folder and folder:FindFirstChild(name)
	if not source or not source:IsA("Model") then
		return nil
	end
	local model = source:Clone()
	model.Name = "Visual"
	local count = 0
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
			descendant.CastShadow = true
			count += 1
		elseif descendant:IsA("BaseScript") then
			descendant:Destroy()
		end
	end
	if count == 0 then
		model:Destroy()
		return nil
	end
	-- Boîte alignée sur le monde, pivot au pied : ScaleTo grandit alors depuis le sol.
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new(model:GetPivot().Position)
	local boxCFrame, boxSize = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(boxCFrame.Position - Vector3.new(0, boxSize.Y / 2, 0))
	model:SetAttribute("BaseHeight", math.max(boxSize.Y, 0.01))
	return model
end

-- Donne au modèle la hauteur voulue et pose son pied sur `base`, tourné selon le réglage du modèle.
function Models.fit(model: Model, name: string, height: number, base: CFrame)
	local baseHeight = (model:GetAttribute("BaseHeight") :: number?) or 1
	local tuning = (Config.Models :: any)[name]
	local yaw = if tuning then math.rad(tuning.Yaw or 0) else 0
	model:ScaleTo(math.max(height / baseHeight, 0.01))
	model:PivotTo(base * CFrame.Angles(0, yaw, 0))
end

-- Attache toutes les pièces à une pièce mobile (raton) : elles suivent sans peser.
function Models.weldTo(model: Model, root: BasePart)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = descendant
			weld.Parent = descendant
		end
	end
end

return Models
