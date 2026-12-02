--!strict
-- Trait jaune entre le joueur et son objectif du moment (valeur « Target » posée par le serveur).
-- Remplace tout texte de tutoriel : on suit le trait.

local Players = game:GetService("Players")

local GuideController = {}

local player = Players.LocalPlayer
local beam: Beam
local fromAttachment: Attachment?
local toAttachment: Attachment?

local function refresh()
	local target = player:FindFirstChild("Target") :: ObjectValue?
	local part = target and target.Value
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if toAttachment then
		toAttachment:Destroy()
		toAttachment = nil
	end
	if fromAttachment and fromAttachment.Parent ~= root then
		fromAttachment:Destroy()
		fromAttachment = nil
	end
	if not part or not part:IsA("BasePart") or not root then
		beam.Enabled = false
		return
	end

	if not fromAttachment then
		local attachment = Instance.new("Attachment")
		attachment.Name = "GuideFrom"
		attachment.Position = Vector3.new(0, -2, 0)
		attachment.Parent = root
		fromAttachment = attachment
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "GuideTo"
	attachment.Parent = part
	toAttachment = attachment

	beam.Attachment0 = fromAttachment
	beam.Attachment1 = attachment
	beam.Enabled = true
end

function GuideController:Start()
	beam = Instance.new("Beam")
	beam.Name = "Guide"
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 214, 64))
	beam.Width0 = 0.8
	beam.Width1 = 0.8
	beam.FaceCamera = true
	beam.LightEmission = 0.6
	beam.Transparency = NumberSequence.new(0.25)
	beam.Enabled = false
	beam.Parent = workspace

	local target = player:WaitForChild("Target") :: ObjectValue
	target.Changed:Connect(refresh)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart")
		refresh()
	end)
	refresh()
end

return GuideController
