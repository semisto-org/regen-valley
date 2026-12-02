--[[
	ServerScriptService.Server.Services.MonetizationService  (ModuleScript)
	Gamepasses (possession vérifiée côté serveur, mise en cache) et produits développeur (ProcessReceipt idempotent).
	IDs dans M.GamePasses / M.Products (0 = désactivé). Créer les vrais produits sur le Creator Hub,
	avec des noms/visuels du NOUVEAU thème, puis renseigner les IDs.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local M = require(ReplicatedStorage.Shared.Config.Mechanics)

local Monetization = {}
local Data, Economy

local owned = {} -- [Player] = { [gamepassKey] = true }
local passKeyById = {}
local productById = {}

local function refreshPasses(player: Player)
	local set = {}
	for key, pass in M.GamePasses do
		if pass.id ~= 0 then
			local ok, has = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
			set[key] = ok and has or nil
			player:SetAttribute("gp_" .. key, set[key] == true) -- lisible par le client pour l'affichage
		end
	end
	owned[player] = set
end

function Monetization.has(player: Player, key: string): boolean
	local set = owned[player]
	return set ~= nil and set[key] == true
end

local function product(field: string, player: Player): number
	local m = 1
	for key, pass in M.GamePasses do
		if pass[field] and Monetization.has(player, key) then
			m *= pass[field]
		end
	end
	return m
end

function Monetization.incomeMult(player: Player): number
	return product("incomeMult", player)
end

function Monetization.luckMult(player: Player): number
	return product("luckMult", player)
end

local function processReceipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local data = player and Data.get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox rappellera au prochain passage
	end
	if table.find(data.receipts, info.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- déjà accordé
	end
	local def = productById[info.ProductId]
	if not def then
		warn("[Monetization] produit inconnu " .. tostring(info.ProductId))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if def.grant then
		Economy.add(player, def.grant.currency, def.grant.amount)
	end
	table.insert(data.receipts, info.PurchaseId)
	if #data.receipts > 50 then
		table.remove(data.receipts, 1)
	end
	Data.saveNow(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Monetization.init(services)
	Data = services.DataService
	Economy = services.EconomyService
	for key, pass in M.GamePasses do
		if pass.id ~= 0 then
			passKeyById[pass.id] = key
		end
	end
	for _, def in M.Products do
		if def.id ~= 0 then
			productById[def.id] = def
		end
	end
end

function Monetization.start()
	Players.PlayerAdded:Connect(refreshPasses)
	for _, p in Players:GetPlayers() do
		task.spawn(refreshPasses, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		owned[p] = nil
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local key = passKeyById[passId]
		if purchased and key then
			owned[player] = owned[player] or {}
			owned[player][key] = true
			player:SetAttribute("gp_" .. key, true)
		end
	end)
	MarketplaceService.ProcessReceipt = processReceipt
end

return Monetization
