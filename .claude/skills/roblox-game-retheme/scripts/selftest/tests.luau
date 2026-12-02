--!nocheck
-- Tests génériques du serveur : lisent Config.Mechanics, donc restent valides après adaptation au Blueprint.
-- Variables disponibles (prelude) : game, task, advance, LOG, WARNS, STORES, BIND, requireInst, Instance, Vector3, deepcopy

local PASS, FAIL = 0, 0
local function check(name, cond, detail)
	if cond then
		PASS += 1
		print("  ok    " .. name)
	else
		FAIL += 1
		print("  FAIL  " .. name .. (if detail ~= nil then "  —  " .. tostring(detail) else ""))
	end
end
local function section(t)
	print("\n== " .. t)
end

local function deepEqual(a, b)
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b or (a ~= a and b ~= b)
	end
	for k, v in a do
		if not deepEqual(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end
local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local M = requireInst(RS.Shared.Config.Mechanics)
local Formulas = requireInst(RS.Shared.Lib.Formulas)
local GachaMath = requireInst(RS.Shared.Lib.GachaMath)
local NumberFormat = requireInst(RS.Shared.Lib.NumberFormat)
local Theme = requireInst(RS.Shared.Lib.Theme)

-- Produit factice pour tester ProcessReceipt (les IDs réels valent 0 = désactivés)
local TEST_PRODUCT
for key, def in M.Products do
	if def.grant then
		TEST_PRODUCT = key
		def.id = 900001
		break
	end
end

------------------------------------------------------------------ démarrage
section("Démarrage")
local MAIN = "game.ServerScriptService.Server.Main"
task.spawn(SRC[MAIN], game:GetService("ServerScriptService").Server.Main, table.unpack(MOCKS))
advance(0.1)
local SS = game:GetService("ServerScriptService").Server.Services
local function svc(name)
	return requireInst(SS[name])
end
local Data, Economy, Units, Gacha = svc("DataService"), svc("EconomyService"), svc("UnitService"), svc("GachaService")
local Remotes = RS:FindFirstChild("Remotes")
check("remotes créés", Remotes ~= nil and #Remotes:GetChildren() > 0)
check("Theme.validate sans manque", Theme.validate(M))

local function newPlayer(id)
	local p = Instance.new("Player", "P" .. id)
	p.UserId = id
	local char = Instance.new("Model", "P" .. id)
	local root = Instance.new("Part", "HumanoidRootPart")
	root.Position = Vector3.new(0, 0, 0)
	root.Parent = char
	char.Parent = workspace
	p.Character = char
	p.Parent = Players
	Players.PlayerAdded:Fire(p)
	advance(0.1)
	return p
end
local function leave(p)
	Players.PlayerRemoving:Fire(p)
	p.Parent = nil
	advance(1)
end
local function fire(name, p, ...)
	Remotes[name].OnServerEvent:Fire(p, ...)
end
local function invoke(name, p, ...)
	return Remotes[name].OnServerInvoke(p, ...)
end
local function rest()
	advance(5) -- recharge les limites de débit
end
local function richNoIncome(data, amount)
	data.currencies.soft = amount
end

------------------------------------------------------------------ connexion
section("Connexion et réplication")
local P = newPlayer(1001)
local data = Data.get(P)
check("données chargées", data ~= nil)
local gotState, leaked = false, false
for _, e in LOG do
	if e.remote == "State" and e.player == P then
		gotState = true
		if e.args[1]._lock ~= nil or e.args[1].receipts ~= nil then
			leaked = true
		end
	end
end
check("état envoyé au client", gotState)
check("_lock / receipts jamais envoyés au client", not leaked)
check("leaderstats créés", P:FindFirstChild("leaderstats") ~= nil)

------------------------------------------------------------------ choix de départ
section("Choix de départ")
if #M.StarterChoice > 0 then
	check("aucune unité avant le choix", count(data.units) == 0)
	fire("ChooseStarter", P, "__inexistant")
	fire("ChooseStarter", P, 42)
	check("choix invalide refusé", count(data.units) == 0)
	rest()
	fire("ChooseStarter", P, M.StarterChoice[1])
	check("choix valide accordé et équipé", count(data.units) == 1 and #data.equipped == 1, count(data.units))
	rest()
	fire("ChooseStarter", P, M.StarterChoice[#M.StarterChoice])
	check("second choix refusé", count(data.units) == 1)
else
	check("unités de départ données", count(data.units) == #M.StarterUnits)
end

------------------------------------------------------------------ revenu passif
section("Revenu passif")
do
	local rate = Formulas.incomePerSecond(data, M, 1)
	local before = data.currencies.soft
	local ticks = 10
	advance(ticks * M.Income.tick)
	local gained = data.currencies.soft - before
	local expected = rate * M.Income.tick * ticks
	check(("gain sur %d ticks ≈ %.4g"):format(ticks, expected), math.abs(gained - expected) <= rate * M.Income.tick + 1e-9, gained)
	check("playTime incrémenté", data.stats.playTime >= ticks * M.Income.tick - M.Income.tick)
end

------------------------------------------------------------------ entrées malveillantes
section("Entrées invalides (anti-exploit)")
do
	rest()
	local snapshot = deepcopy(data)
	local up = M.Upgrades[1] and M.Upgrades[1].id
	local gid = next(M.Gacha)
	local bad = { 0 / 0, math.huge, -math.huge, -5, 0, 1.5, 1e9, "1", {}, nil, true, string.rep("x", 5000) }
	for _, v in bad do
		fire("BuyUpgrade", P, v, 1)
		if up then
			fire("BuyUpgrade", P, up, v)
		end
		fire("BuyUnit", P, v)
		fire("Equip", P, v)
		fire("UnlockZone", P, v)
		fire("ChooseStarter", P, v)
		if gid then
			local r1 = invoke("Roll", P, v, 1)
			local r2 = invoke("Roll", P, gid, v)
			if (r1 and r1.ok) or (r2 and r2.ok) then
				check("tirage invalide accepté", false, tostring(v))
			end
		end
		advance(2)
	end
	local now = deepcopy(data)
	now.currencies.soft, snapshot.currencies.soft = 0, 0 -- le revenu passif a tourné pendant le test
	now.stats.playTime, snapshot.stats.playTime = 0, 0
	check("aucune donnée modifiée par des entrées invalides", deepEqual(now, snapshot))
end

------------------------------------------------------------------ limitation de débit
section("Limitation de débit")
if M.Upgrades[1] then
	rest()
	local def = M.Upgrades[1]
	data.upgrades[def.id] = 0
	richNoIncome(data, 1e300)
	for _ = 1, 40 do
		fire("BuyUpgrade", P, def.id, 1)
	end
	local lvl = data.upgrades[def.id]
	check("rafale de 40 achats limitée", lvl >= 1 and lvl < 40 and lvl <= (def.maxLevel or math.huge), lvl)
end

------------------------------------------------------------------ upgrades
section("Upgrades : coûts débités = formule")
for _, def in M.Upgrades do
	rest()
	data.upgrades[def.id] = 0
	local start = Formulas.bulkCost(def.cost, 0, math.min(def.maxLevel or 30, 30)) or 1e6
	richNoIncome(data, start * 0.7)
	local before = data.currencies.soft
	fire("BuyUpgrade", P, def.id, -1)
	local lvl = data.upgrades[def.id] or 0
	local spent = before - data.currencies.soft
	local expected = Formulas.bulkCost(def.cost, 0, lvl)
	check(("%s : achat max -> niv. %d, débit exact"):format(def.id, lvl), lvl > 0 and math.abs(spent - expected) < 1e-6, ("%s vs %s"):format(spent, tostring(expected)))
	local nextCost = Formulas.cost(def.cost, lvl)
	check(("%s : s'arrête au bon niveau"):format(def.id), lvl == (def.maxLevel or math.huge) or nextCost == nil or nextCost > data.currencies.soft)
	rest()
	richNoIncome(data, 0)
	fire("BuyUpgrade", P, def.id, 1)
	check(("%s : refus sans argent"):format(def.id), data.upgrades[def.id] == lvl)
	if def.maxLevel then
		rest()
		data.upgrades[def.id] = def.maxLevel
		richNoIncome(data, 1e300)
		fire("BuyUpgrade", P, def.id, 1)
		check(("%s : bloqué au niveau max"):format(def.id), data.upgrades[def.id] == def.maxLevel)
	end
	data.upgrades[def.id] = 0
end

------------------------------------------------------------------ achat d'unités
section("Achat d'unités")
for _, def in M.Units do
	if def.price and def.price.amount > 0 then
		rest()
		local n = count(data.units)
		richNoIncome(data, def.price.amount - 1)
		fire("BuyUnit", P, def.id)
		check(def.id .. " : refus si fonds insuffisants", count(data.units) == n)
		rest()
		richNoIncome(data, def.price.amount)
		fire("BuyUnit", P, def.id)
		check(def.id .. " : achat accordé et débité", count(data.units) == n + 1 and data.currencies.soft == 0)
	end
end

------------------------------------------------------------------ gacha
section("Gacha : vérifications serveur")
for id, def in M.Gacha do
	rest()
	if def.zone and def.zone ~= M.Zones[1].id then
		data.zones[def.zone] = nil
		richNoIncome(data, 1e300)
		local r = invoke("Roll", P, id, def.counts[1])
		check(id .. " : refus si zone verrouillée", r and not r.ok and r.err == "err.zone_locked", r and r.err)
		rest()
	end
	if def.zone then
		data.zones[def.zone] = true
	end
	local c = def.counts[#def.counts]
	richNoIncome(data, def.price.amount * c - 1)
	local r0 = invoke("Roll", P, id, c)
	check(id .. " : refus si fonds insuffisants", r0 and not r0.ok and r0.err == "err.funds", r0 and r0.err)
	rest()
	richNoIncome(data, def.price.amount * c)
	local n = count(data.units)
	local r = invoke("Roll", P, id, c)
	check(id .. (" : tirage x%d accordé"):format(c), r and r.ok and #r.results == c, r and r.err)
	check(id .. " : débit exact", data.currencies.soft == 0, data.currencies.soft)
	check(id .. " : unités ajoutées", M.UniqueUnits or count(data.units) == n + c)
	local inPool = true
	for _, u in (r and r.results) or {} do
		local found = false
		for _, e in def.pool do
			found = found or e.unit == u
		end
		inPool = inPool and found
	end
	check(id .. " : résultats issus du pool", inPool)
end
-- vider l'inventaire de test
data.units, data.equipped = {}, {}
Units.ensureStarter(P)

section("Gacha : distribution (20 000 tirages simulés)")
for id, def in M.Gacha do
	for _, luck in { 1, 2 } do
		local pity = def.pity
		def.pity = nil
		local fake = { pity = {} }
		local N = 20000
		local freq = {}
		for _ = 1, N do
			local u = Gacha.rollOne(fake, id, luck)
			freq[u] = (freq[u] or 0) + 1
		end
		def.pity = pity
		local worst = 0
		local okAll = true
		for _, o in GachaMath.odds(def.pool, luck, M) do
			local f = (freq[o.unit] or 0) / N
			local tol = 4 * math.sqrt(o.chance * (1 - o.chance) / N) + 1e-3
			worst = math.max(worst, math.abs(f - o.chance))
			okAll = okAll and math.abs(f - o.chance) <= tol
		end
		check(("%s chance x%d : fréquences = taux affichés (écart max %.2f pt)"):format(id, luck, worst * 100), okAll)
	end
	if def.pity then
		local fake = { pity = {} }
		local minRank = M.RaritiesById[def.pity.minRarity].rank
		local gap, maxGap = 0, 0
		for _ = 1, 20000 do
			local u = Gacha.rollOne(fake, id, 1)
			gap += 1
			if M.RaritiesById[M.UnitsById[u].rarity].rank >= minRank then
				maxGap = math.max(maxGap, gap)
				gap = 0
			end
		end
		check(("%s : pity garantie (écart max %d ≤ %d)"):format(id, maxGap, def.pity.threshold), maxGap <= def.pity.threshold)
	end
end

------------------------------------------------------------------ zones
section("Zones")
if #M.Zones >= 3 then
	rest()
	for i = 2, #M.Zones do
		data.zones[M.Zones[i].id] = nil
	end
	richNoIncome(data, 1e300)
	fire("UnlockZone", P, M.Zones[3].id)
	check("zone 3 refusée avant zone 2", not data.zones[M.Zones[3].id])
end
do
	rest()
	for i = 2, #M.Zones do
		data.zones[M.Zones[i].id] = nil
	end
	local equipped = data.equipped
	data.equipped = {} -- revenu nul pendant le test : seul le débit compte
	local total = 0
	for i = 2, #M.Zones do
		total += M.Zones[i].unlock.amount
	end
	richNoIncome(data, total)
	for i = 2, #M.Zones do
		fire("UnlockZone", P, M.Zones[i].id)
		advance(1)
	end
	local all = true
	for _, z in M.Zones do
		all = all and data.zones[z.id] == true
	end
	check("toutes les zones débloquées dans l'ordre, débit exact", all and data.currencies.soft == 0, data.currencies.soft)
	data.equipped = equipped
end

------------------------------------------------------------------ rebirth
section("Rebirth")
do
	rest()
	local cost = Formulas.rebirthCost(data, M)
	local r0 = data.rebirths
	richNoIncome(data, cost - 1)
	fire("Rebirth", P)
	check("refus si fonds insuffisants", data.rebirths == r0)
	advance(5)
	data.upgrades[M.Upgrades[1].id] = 3
	richNoIncome(data, cost)
	local premium = data.currencies.premium
	fire("Rebirth", P)
	check("rebirth effectué", data.rebirths == r0 + 1)
	local template = M.dataTemplate()
	for _, path in M.Rebirth.reset do
		local parts = string.split(path, ".")
		local a, b = data, template
		for _, k in parts do
			a, b = a and a[k], b and b[k]
		end
		if path == "units" or path == "equipped" then
			check("reset " .. path .. " (+ unité de départ rendue)", count(a) <= 1 and (#M.StarterChoice == 0 or data.starter == "" or count(a) == 1))
		else
			check("reset " .. path, deepEqual(a, b))
		end
	end
	if M.Rebirth.reward then
		check("récompense de rebirth", data.currencies[M.Rebirth.reward.currency] == premium + M.Rebirth.reward.amount)
	end
	check("multiplicateur appliqué au revenu", Formulas.rebirthMultiplier(data.rebirths, M.Rebirth) > Formulas.rebirthMultiplier(r0, M.Rebirth))
	advance(1)
	fire("Rebirth", P)
	check("pas de double rebirth (double clic)", data.rebirths == r0 + 1)
end

------------------------------------------------------------------ achats Robux
section("Achats Robux (ProcessReceipt)")
if TEST_PRODUCT then
	local MS = game:GetService("MarketplaceService")
	local g = M.Products[TEST_PRODUCT].grant
	local before = data.currencies[g.currency]
	local info = { PlayerId = P.UserId, PurchaseId = "PURCHASE-1", ProductId = 900001 }
	local d1 = MS.ProcessReceipt(info)
	local d2 = MS.ProcessReceipt(info)
	check("produit accordé une seule fois (idempotent)", data.currencies[g.currency] == before + g.amount, data.currencies[g.currency] - before)
	check("réponse PurchaseGranted", tostring(d1) == "Enum.ProductPurchaseDecision.PurchaseGranted" and tostring(d2) == tostring(d1))
	local d3 = MS.ProcessReceipt({ PlayerId = 424242, PurchaseId = "PURCHASE-2", ProductId = 900001 })
	check("joueur absent -> NotProcessedYet", tostring(d3) == "Enum.ProductPurchaseDecision.NotProcessedYet")
else
	print("  (aucun produit avec grant)")
end

------------------------------------------------------------------ sauvegarde
section("Sauvegarde")
do
	local store = STORES["PlayerData_" .. M.DataKey]
	local rebirths, starter = data.rebirths, data.starter
	leave(P)
	local saved = store and store.data["u_1001"]
	check("sauvegardé à la sortie, verrou libéré", saved ~= nil and saved._lock == nil)
	local P2 = newPlayer(1001)
	local d2 = Data.get(P2)
	check("données restaurées au retour", d2 and d2.rebirths == rebirths and d2.starter == starter)
	leave(P2)

	-- verrou détenu par un autre serveur (hors Studio) : le joueur ne doit PAS charger une copie
	SET_STUDIO(false)
	store.data["u_2002"] = M.dataTemplate()
	store.data["u_2002"]._lock = { id = "autre-serveur", t = fakeOs.time() }
	local P3 = Instance.new("Player", "P2002")
	P3.UserId = 2002
	P3.Parent = Players
	Players.PlayerAdded:Fire(P3)
	advance(5)
	store.data["u_2002"]._lock.t = fakeOs.time() -- l'autre serveur rafraîchit son verrou
	advance(60)
	check("sauvegarde verrouillée ailleurs -> pas de chargement", Data.get(P3) == nil and P3.kicked ~= nil, P3.kicked)
	SET_STUDIO(true)
	P3.Parent = nil

	-- fermeture du serveur
	local P4 = newPlayer(3003)
	Data.get(P4).currencies.premium = 77
	task.spawn(GET_BIND())
	advance(30)
	local s4 = store.data["u_3003"]
	check("BindToClose sauvegarde et libère", s4 and s4._lock == nil and s4.currencies.premium == 77)
end

------------------------------------------------------------------ formats
section("Formatage des nombres")
local cases = {
	{ 0, "0" }, { 999, "999" }, { 1000, "1K" }, { 1234, "1.23K" }, { 12345, "12.3K" }, { 999999, "999K" },
	{ 1500000, "1.5M" }, { 1e9, "1B" }, { 2.5e12, "2.5T" }, { 1e15, "1Qa" }, { -1234, "-1.23K" },
}
local fmtOk = true
for _, c in cases do
	local got = NumberFormat.short(c[1])
	if got ~= c[2] then
		fmtOk = false
		print(("    short(%s) = %s (attendu %s)"):format(tostring(c[1]), got, c[2]))
	end
end
check("NumberFormat.short", fmtOk)
check("NumberFormat.percent", NumberFormat.percent(0.6) == "60%" and NumberFormat.percent(0.0123) == "1.23%", NumberFormat.percent(0.0123))

------------------------------------------------------------------ journal
section("Journal serveur")
local guardErrors, saveErrors = 0, 0
for _, w in WARNS do
	if string.find(w, "[Guard:", 1, true) then
		guardErrors += 1
	end
	if string.find(w, "échec de sauvegarde", 1, true) then
		saveErrors += 1
	end
end
check("aucune erreur dans les handlers de remotes", guardErrors == 0, guardErrors)
check("aucun échec de sauvegarde", saveErrors == 0, saveErrors)

print(("\nRESULT pass=%d fail=%d"):format(PASS, FAIL))
