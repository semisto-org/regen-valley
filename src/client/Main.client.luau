--!nonstrict
-- Point d'entrée client. Charge chaque module de Controllers/, appelle Init() puis Start().

local Controllers = script.Parent.Controllers

local loaded = {}
for _, module in Controllers:GetChildren() do
	if module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok then
			loaded[module.Name] = result
		else
			warn(`[Client] {module.Name} n'a pas pu être chargé : {result}`)
		end
	end
end

for name, controller in loaded do
	if controller.Init then
		local ok, err = pcall(controller.Init, controller, loaded)
		if not ok then
			warn(`[Client] {name}.Init a échoué : {err}`)
		end
	end
end

for name, controller in loaded do
	if controller.Start then
		task.spawn(function()
			local ok, err = pcall(controller.Start, controller)
			if not ok then
				warn(`[Client] {name}.Start a échoué : {err}`)
			end
		end)
	end
end
