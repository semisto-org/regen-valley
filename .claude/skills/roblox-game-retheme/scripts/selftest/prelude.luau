--!nocheck
-- Simulation minimale de l'API Roblox côté serveur pour exécuter le kit hors de Studio.
-- Horloge virtuelle (task.wait / task.delay / os.clock), Instances, signaux, remotes, DataStore en mémoire.

local NOW = 0
local QUEUE = {}
local SEQ = 0
local LOG = {} -- FireClient : { remote, player, args }
local WARNS = {}
local STUDIO = true
local BIND = nil

local function deepcopy(v)
	if type(v) ~= "table" or getmetatable(v) ~= nil then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = deepcopy(x)
	end
	return t
end

local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		error(debug.traceback(co, tostring(err)), 0)
	end
end

local function schedule(t, co, ...)
	SEQ += 1
	table.insert(QUEUE, { t = t, seq = SEQ, co = co, args = table.pack(...) })
end

local task = {}
function task.spawn(f, ...)
	local co = if type(f) == "thread" then f else coroutine.create(f)
	resume(co, ...)
	return co
end
function task.defer(f, ...)
	local co = coroutine.create(f)
	schedule(NOW, co, ...)
	return co
end
function task.delay(t, f, ...)
	local co = coroutine.create(f)
	schedule(NOW + (t or 0), co, ...)
	return co
end
function task.wait(t)
	assert(coroutine.isyieldable(), "task.wait appelé hors coroutine")
	schedule(NOW + (t or 0.03), coroutine.running())
	coroutine.yield()
	return t or 0.03
end

local function advance(dt)
	local target = NOW + dt
	while true do
		table.sort(QUEUE, function(a, b)
			return if a.t == b.t then a.seq < b.seq else a.t < b.t
		end)
		local item = QUEUE[1]
		if not item or item.t > target then
			break
		end
		table.remove(QUEUE, 1)
		NOW = math.max(NOW, item.t)
		resume(item.co, table.unpack(item.args, 1, item.args.n))
	end
	NOW = target
end

local fakeOs = setmetatable({
	clock = function()
		return NOW
	end,
	time = function()
		return 1700000000 + math.floor(NOW)
	end,
}, { __index = os })

local function warn(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	local msg = table.concat(parts, " ")
	table.insert(WARNS, msg)
	print("  [warn] " .. msg)
end

------------------------------------------------------------------ signaux
local function newSignal()
	local s = { handlers = {} }
	function s:Connect(f)
		table.insert(self.handlers, f)
		return { Disconnect = function() end }
	end
	function s:Once(f)
		return self:Connect(f)
	end
	function s:Fire(...)
		for _, h in table.clone(self.handlers) do
			task.spawn(h, ...)
		end
	end
	function s:Wait() end
	return s
end

------------------------------------------------------------------ instances
local EVENTS = {
	OnServerEvent = true, OnClientEvent = true, PlayerAdded = true, PlayerRemoving = true,
	CharacterAdded = true, Changed = true, AttributeChanged = true, DescendantAdded = true,
	Triggered = true, PromptGamePassPurchaseFinished = true, Event = true,
}
local SUPER = {
	Part = { BasePart = true, PVInstance = true }, SpawnLocation = { BasePart = true, Part = true },
	Script = { LuaSourceContainer = true, BaseScript = true }, LocalScript = { LuaSourceContainer = true, BaseScript = true },
	ModuleScript = { LuaSourceContainer = true }, Model = { PVInstance = true },
	NumberValue = { ValueBase = true }, IntValue = { ValueBase = true },
}
local methods = {}
local MT = {}
MT.__index = function(self, k)
	local m = methods[k]
	if m then
		return m
	end
	local raw = rawget(self, "_raw")
	local v = raw[k]
	if v ~= nil then
		return v
	end
	if EVENTS[k] then
		local s = newSignal()
		raw[k] = s
		return s
	end
	for _, c in raw._children do
		if rawget(c, "_raw").Name == k then
			return c
		end
	end
	return nil
end
MT.__newindex = function(self, k, v)
	local raw = rawget(self, "_raw")
	if k == "Parent" then
		local old = raw.Parent
		if old then
			local list = rawget(old, "_raw")._children
			local i = table.find(list, self)
			if i then
				table.remove(list, i)
			end
		end
		raw.Parent = v
		if v then
			table.insert(rawget(v, "_raw")._children, self)
		end
	else
		raw[k] = v
	end
end
MT.__tostring = function(self)
	return rawget(self, "_raw").Name
end

local function newInstance(className, name)
	return setmetatable({ _raw = { ClassName = className, Name = name or className, _children = {}, _attrs = {} } }, MT)
end

function methods:FindFirstChild(name, recursive)
	for _, c in rawget(self, "_raw")._children do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in rawget(self, "_raw")._children do
			local f = c:FindFirstChild(name, true)
			if f then
				return f
			end
		end
	end
	return nil
end
function methods:WaitForChild(name)
	local c = self:FindFirstChild(name)
	if not c then
		error("Infinite yield possible on '" .. self.Name .. ":WaitForChild(\"" .. name .. "\")'", 2)
	end
	return c
end
function methods:GetChildren()
	return table.clone(rawget(self, "_raw")._children)
end
function methods:GetDescendants()
	local out = {}
	for _, c in rawget(self, "_raw")._children do
		table.insert(out, c)
		for _, d in c:GetDescendants() do
			table.insert(out, d)
		end
	end
	return out
end
function methods:IsA(class)
	local cn = rawget(self, "_raw").ClassName
	return class == cn or class == "Instance" or (SUPER[cn] ~= nil and SUPER[cn][class] == true)
end
function methods:FindFirstChildWhichIsA(class, recursive)
	for _, c in (if recursive then self:GetDescendants() else self:GetChildren()) do
		if c:IsA(class) then
			return c
		end
	end
	return nil
end
function methods:FindFirstChildOfClass(class)
	for _, c in self:GetChildren() do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function methods:Destroy()
	self.Parent = nil
end
function methods:SetAttribute(k, v)
	rawget(self, "_raw")._attrs[k] = v
end
function methods:GetAttribute(k)
	return rawget(self, "_raw")._attrs[k]
end
function methods:GetAttributes()
	return table.clone(rawget(self, "_raw")._attrs)
end
function methods:GetPropertyChangedSignal()
	return newSignal()
end
function methods:GetAttributeChangedSignal()
	return newSignal()
end
function methods:FireClient(player, ...)
	local args = table.pack(...)
	for i = 1, args.n do
		args[i] = deepcopy(args[i])
	end
	table.insert(LOG, { remote = self.Name, player = player, args = args })
end
function methods:FireAllClients(...) end
function methods:Kick(msg)
	rawget(self, "_raw").kicked = msg or ""
end
function methods:Clone()
	return newInstance(self.ClassName, self.Name)
end
function methods:PivotTo() end

local Instance = { new = newInstance }

------------------------------------------------------------------ types de données
local Color3 = {
	fromRGB = function(r, g, b)
		return { r = r, g = g, b = b }
	end,
	new = function(r, g, b)
		return { r = r, g = g, b = b }
	end,
}
local function enumProxy(path)
	return setmetatable({}, {
		__index = function(_, k)
			return enumProxy(path .. "." .. k)
		end,
		__tostring = function()
			return path
		end,
		__eq = function(a, b)
			return tostring(a) == tostring(b)
		end,
	})
end
local Enum = setmetatable({}, {
	__index = function(_, k)
		return enumProxy("Enum." .. k)
	end,
})
local Font = {
	fromEnum = function(e)
		return { font = e }
	end,
}
local ColorSequence = {
	new = function(...)
		return { ... }
	end,
}
local V3 = {}
V3.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	return nil
end
V3.__sub = function(a, b)
	return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, V3)
end
local Vector3 = {
	new = function(x, y, z)
		return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3)
	end,
}
local CFrame = {
	new = function()
		return setmetatable({}, { __mul = function(a)
			return a
		end })
	end,
}
local Random = {
	new = function(seed)
		if seed then
			math.randomseed(seed)
		end
		return {
			NextNumber = function(_, a, b)
				local r = math.random()
				return if a then a + (b - a) * r else r
			end,
			NextInteger = function(_, a, b)
				return math.random(a, b)
			end,
		}
	end,
}
math.randomseed(12345)

------------------------------------------------------------------ DataModel et services
local game = newInstance("DataModel", "game")
local GUID = 0
local STORES = {}

local function validateSave(v, path)
	local t = type(v)
	if t == "number" then
		assert(v == v and v ~= math.huge and v ~= -math.huge, "valeur non finie dans la sauvegarde : " .. path)
	elseif t == "table" then
		assert(getmetatable(v) == nil, "objet non sérialisable dans la sauvegarde : " .. path)
		local n, strKeys, numKeys = #v, 0, 0
		for k, x in v do
			if type(k) == "string" then
				strKeys += 1
			elseif type(k) == "number" then
				numKeys += 1
			else
				error("clé non sérialisable dans la sauvegarde : " .. path)
			end
			validateSave(x, path .. "." .. tostring(k))
		end
		assert(not (strKeys > 0 and numKeys > 0), "table mixte (clés texte + nombres) : " .. path)
		assert(numKeys == n, "tableau à trous / clés numériques éparses : " .. path)
	elseif t ~= "string" and t ~= "boolean" then
		error("type non sérialisable (" .. t .. ") : " .. path)
	end
end

local SERVICE_EXTRA = {
	RunService = {
		IsServer = function()
			return true
		end,
		IsClient = function()
			return false
		end,
		IsStudio = function()
			return STUDIO
		end,
	},
	Players = {
		GetPlayers = function(self)
			local out = {}
			for _, c in self:GetChildren() do
				if c.ClassName == "Player" then
					table.insert(out, c)
				end
			end
			return out
		end,
		GetPlayerByUserId = function(self, id)
			for _, c in self:GetChildren() do
				if c.ClassName == "Player" and c.UserId == id then
					return c
				end
			end
			return nil
		end,
	},
	HttpService = {
		GenerateGUID = function()
			GUID += 1
			return "GUID-" .. GUID
		end,
	},
	DataStoreService = {
		GetDataStore = function(_, name)
			local store = STORES[name]
			if not store then
				store = { data = {}, calls = 0 }
				function store:UpdateAsync(key, fn)
					self.calls += 1
					local new = fn(deepcopy(self.data[key]))
					if new == nil then
						return nil
					end
					validateSave(new, key)
					self.data[key] = deepcopy(new)
					return deepcopy(new)
				end
				function store:GetAsync(key)
					return deepcopy(self.data[key])
				end
				STORES[name] = store
			end
			return store
		end,
	},
	MarketplaceService = {
		UserOwnsGamePassAsync = function()
			return false
		end,
	},
	PolicyService = {
		GetPolicyInfoForPlayerAsync = function()
			return { ArePaidRandomItemsRestricted = false }
		end,
	},
}

function methods:GetService(name)
	local s = self:FindFirstChild(name)
	if not s then
		s = newInstance(name, name)
		for k, v in SERVICE_EXTRA[name] or {} do
			rawget(s, "_raw")[k] = v
		end
		s.Parent = self
	end
	return s
end
rawget(game, "_raw").BindToClose = function(_, fn)
	BIND = fn
end
local workspace = game:GetService("Workspace")

------------------------------------------------------------------ chargeur de modules
local SRC = {}
local CACHE = {}
local MOCKS -- défini après __require

local function mkpath(path, className)
	local parts = string.split(path, ".")
	local cur = game
	for i = 2, #parts do
		local name = parts[i]
		local nxt = cur:FindFirstChild(name)
		if not nxt then
			if i == 2 then
				nxt = game:GetService(name)
			else
				nxt = newInstance(if i == #parts then className else "Folder", name)
				nxt.Parent = cur
			end
		end
		cur = nxt
	end
	rawget(cur, "_raw")._path = path
	return cur
end

local function requireInst(inst)
	local path = rawget(inst, "_raw")._path
	assert(path and SRC[path], "require : module inconnu " .. tostring(inst))
	if CACHE[path] == nil then
		CACHE[path] = SRC[path](inst, table.unpack(MOCKS))
	end
	return CACHE[path]
end

MOCKS = { game, workspace, task, fakeOs, Instance, warn, Color3, Enum, Font, ColorSequence, Vector3, CFrame, Random, requireInst }

local function SET_STUDIO(v)
	STUDIO = v
end
local function GET_BIND()
	return BIND
end
