--!strict
-- Boutique : game passes (achat unique) et produits développeur (achat répétable).
-- Les IDs sont dans Config.Shop. Les prix sont lus chez Roblox (jamais en dur) et publiés
-- en attributs de ReplicatedStorage.ShopPrices (ex. ShopPrices:GetAttribute("VIP") -> 199).
-- Client : Remotes.get("ShopPrompt"):FireServer("Pass" | "Product", nom) ouvre la fenêtre d'achat.
-- Pass possédé : attribut joueur "Pass_<nom>" = true. Serveur : ShopService:HasPass(player, nom).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PURCHASE_ID_CACHE_SIZE = 100

local ShopService = {}
local DataService: any

local lastPrompt: { [Player]: number } = {}

local function passName(passId: number): string?
	for name, id in Config.Shop.GamePasses do
		if id == passId then
			return name
		end
	end
	return nil
end

local function productByName(name: string)
	return (Config.Shop.Products :: any)[name]
end

local function productById(productId: number)
	for _, product in Config.Shop.Products do
		if product.Id == productId then
			return product
		end
	end
	return nil
end

local function publishPrices()
	local folder = Instance.new("Folder")
	folder.Name = "ShopPrices"
	folder.Parent = ReplicatedStorage

	local function fetch(name: string, id: number, infoType: Enum.InfoType)
		if id == 0 then
			return
		end
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(id, infoType)
		end)
		if ok and info and info.PriceInRobux then
			folder:SetAttribute(name, info.PriceInRobux)
		else
			warn(`[ShopService] prix introuvable pour {name} ({id})`)
		end
	end

	for name, id in Config.Shop.GamePasses do
		task.spawn(fetch, name, id, Enum.InfoType.GamePass)
	end
	for name, product in Config.Shop.Products do
		task.spawn(fetch, name, product.Id, Enum.InfoType.Product)
	end
end

local function checkPasses(player: Player)
	for name, id in Config.Shop.GamePasses do
		if id ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
			end)
			if ok and owns then
				player:SetAttribute(`Pass_{name}`, true)
			end
		end
	end
end

function ShopService:HasPass(player: Player, name: string): boolean
	return player:GetAttribute(`Pass_{name}`) == true
end

-- Accorde un produit une seule fois par reçu, et ne confirme à Roblox qu'après sauvegarde.
-- Sinon un crash serveur au mauvais moment = Robux débités sans récompense, ou récompense en double.
local function processReceipt(receipt): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and DataService:GetProfile(player)
	local product = productById(receipt.ProductId)
	if not (player and profile and profile:IsActive()) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not product then
		warn(`[ShopService] produit inconnu {receipt.ProductId} : ajoute-le dans Config.Shop.Products`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local purchaseId = receipt.PurchaseId
	local ids = profile.Data.PurchaseIds
	if not table.find(ids, purchaseId) then
		for key, amount in product.Reward do
			DataService:Increment(player, key, amount)
		end
		while #ids >= PURCHASE_ID_CACHE_SIZE do
			table.remove(ids, 1)
		end
		table.insert(ids, purchaseId)
	end

	local function isSaved(): boolean
		local saved = profile.LastSavedData.PurchaseIds
		return saved ~= nil and table.find(saved, purchaseId) ~= nil
	end
	while profile:IsActive() and not isSaved() do
		profile:Save()
		profile.OnAfterSave:Wait()
	end
	if isSaved() then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local function onPrompt(player: Player, kind: unknown, name: unknown)
	if typeof(kind) ~= "string" or typeof(name) ~= "string" then
		return
	end
	local now = os.clock()
	if now - (lastPrompt[player] or 0) < Config.Shop.PromptCooldown then
		return
	end
	lastPrompt[player] = now

	if kind == "Pass" then
		local id = (Config.Shop.GamePasses :: any)[name]
		if typeof(id) == "number" and id ~= 0 and not ShopService:HasPass(player, name) then
			MarketplaceService:PromptGamePassPurchase(player, id)
		end
	elseif kind == "Product" then
		local product = productByName(name)
		if product and product.Id ~= 0 then
			MarketplaceService:PromptProductPurchase(player, product.Id)
		end
	end
end

function ShopService:Init(services: any)
	DataService = services.DataService
	Remotes.get("ShopPrompt")
end

function ShopService:Start()
	publishPrices()
	MarketplaceService.ProcessReceipt = processReceipt

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local name = passName(passId)
		if purchased and name then
			player:SetAttribute(`Pass_{name}`, true)
		end
	end)

	Remotes.get("ShopPrompt").OnServerEvent:Connect(onPrompt)

	Players.PlayerAdded:Connect(checkPasses)
	for _, player in Players:GetPlayers() do
		task.spawn(checkPasses, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastPrompt[player] = nil
	end)
end

return ShopService
