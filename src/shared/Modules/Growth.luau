--!strict
-- Règles de croissance partagées client/serveur (arbre au temps réel, radis éclair).

local RunService = game:GetService("RunService")

local Config = require(script.Parent.Parent.Config)

local Growth = {}

-- Secondes écoulées depuis une plantation (accélérées dans Studio si StudioTimeScale > 1).
function Growth.elapsed(plantedAt: number, now: number): number
	local scale = if RunService:IsStudio() then Config.StudioTimeScale else 1
	return math.max(0, now - plantedAt) * scale
end

-- Hauteur du pommier, en studs.
function Growth.treeHeight(plantedAt: number, now: number): number
	local tree = Config.Tree
	local alpha = math.clamp(Growth.elapsed(plantedAt, now) / tree.GrowSeconds, 0, 1)
	return tree.StartHeight + (tree.MaxHeight - tree.StartHeight) * alpha
end

function Growth.hasBird(plantedAt: number, now: number): boolean
	return Growth.elapsed(plantedAt, now) >= Config.Tree.BirdAfter
end

function Growth.radishRipe(plantedAt: number, now: number): boolean
	return plantedAt > 0 and now - plantedAt >= Config.Radish.GrowTime
end

return Growth
