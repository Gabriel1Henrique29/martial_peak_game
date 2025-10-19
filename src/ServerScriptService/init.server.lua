local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Require remotes setup first
local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"))

local Services = ServerScriptService:WaitForChild("Services")
local CultivationService = require(Services:WaitForChild("CultivationService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local NPCService = require(Services:WaitForChild("NPCService"))

Players.PlayerAdded:Connect(function(player)
	CultivationService.onPlayerAdded(player)
end)

Players.PlayerRemoving:Connect(function(player)
	CultivationService.onPlayerRemoving(player)
end)

-- Start background loops
CultivationService.start()
NPCService.start()

-- Remote handlers
Remotes.Cultivate.OnServerEvent:Connect(function(player, delta)
	CultivationService.cultivateTick(player, delta)
end)

Remotes.TryBreakthrough.OnServerEvent:Connect(function(player)
	CultivationService.tryBreakthrough(player)
end)

Remotes.UseTechnique.OnServerEvent:Connect(function(player, techniqueId, info)
	CombatService.useTechnique(player, techniqueId, info)
end)
