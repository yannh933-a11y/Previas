--!strict
-- Canais entre cliente e servidor. O servidor cria, o cliente espera.
local RunService = game:GetService("RunService")
local Rede = {}

local function canal(nome: string): RemoteEvent
	if RunService:IsServer() then
		local e = Instance.new("RemoteEvent")
		e.Name = nome
		e.Parent = script
		return e
	end
	return script:WaitForChild(nome) :: RemoteEvent
end

Rede.Acao = canal("Acao") -- cliente pede algo
Rede.Estado = canal("Estado") -- servidor manda a ficha do jogador
Rede.Efeito = canal("Efeito") -- servidor manda efeitos visuais e avisos

return Rede
