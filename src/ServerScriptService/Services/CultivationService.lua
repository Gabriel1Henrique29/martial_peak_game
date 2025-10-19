local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Stats = require(ReplicatedStorage.Shared.Stats)
local Remotes = require(ReplicatedStorage.Remotes)

local CultivationService = {}

local regenConnections = {}

function CultivationService.onPlayerAdded(player)
	Stats.createForPlayer(player)
end

function CultivationService.onPlayerRemoving(player)
	Stats.cleanup(player)
	local conn = regenConnections[player]
	if conn then
		conn:Disconnect()
		regenConnections[player] = nil
	end
end

function CultivationService.start()
	Players.PlayerAdded:Connect(function(player)
		-- passive qi regen
		local conn = game:GetService("RunService").Heartbeat:Connect(function(dt)
			local s = Stats.get(player)
			if s then
				Stats.addQi(player, Constants.BaseQiRegenPerSecond * dt)
			end
		end)
		regenConnections[player] = conn
	end)
end

function CultivationService.cultivateTick(player, delta)
	-- Active cultivation adds more qi per tick
	Stats.addQi(player, (Constants.BaseQiRegenPerSecond * 3) * delta)
end

function CultivationService.tryBreakthrough(player)
	if Stats.tryBreakthrough(player) then
		Remotes.TryBreakthrough:FireClient(player, true)
	else
		Remotes.TryBreakthrough:FireClient(player, false)
	end
end

return CultivationService
