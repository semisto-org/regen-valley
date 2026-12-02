--!nonstrict
-- Point d'entrée serveur. Charge chaque module de Services/, appelle Init() puis Start().
-- Ne rien ajouter ici : crée plutôt un nouveau fichier dans Services/.

local Services = script.Parent.Services

local loaded = {}
for _, module in Services:GetChildren() do
	if module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok then
			loaded[module.Name] = result
		else
			warn(`[Server] {module.Name} n'a pas pu être chargé : {result}`)
		end
	end
end

for name, service in loaded do
	if service.Init then
		local ok, err = pcall(service.Init, service, loaded)
		if not ok then
			warn(`[Server] {name}.Init a échoué : {err}`)
		end
	end
end

for name, service in loaded do
	if service.Start then
		task.spawn(function()
			local ok, err = pcall(service.Start, service)
			if not ok then
				warn(`[Server] {name}.Start a échoué : {err}`)
			end
		end)
	end
end
