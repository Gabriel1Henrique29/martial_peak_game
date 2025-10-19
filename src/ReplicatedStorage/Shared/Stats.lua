local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Realms = require(ReplicatedStorage.Shared.Realms)

local Stats = {}

local playerStats = {}

local function computeMaxQi(stats)
	return 100 + stats.stage * 25 + stats.realmIndex * 125
end

local function setAttributes(player, stats)
	player:SetAttribute("RealmIndex", stats.realmIndex)
	player:SetAttribute("RealmName", Realms.getRealmName(stats.realmIndex))
	player:SetAttribute("Stage", stats.stage)
	player:SetAttribute("Qi", stats.qi)
	player:SetAttribute("MaxQi", stats.maxQi)
	player:SetAttribute("PrimaryElement", stats.primaryElement)
end

function Stats.createForPlayer(player)
	local primaryElement = Constants.Elements[math.random(1, #Constants.Elements)]
	local stats = {
		realmIndex = 1,
		stage = 1,
		qi = 0,
		maxQi = 0,
		primaryElement = primaryElement,
	}
	stats.maxQi = computeMaxQi(stats)
	playerStats[player] = stats
	setAttributes(player, stats)
	return stats
end

function Stats.cleanup(player)
	playerStats[player] = nil
end

function Stats.get(player)
	return playerStats[player]
end

function Stats.addQi(player, amount)
	local stats = Stats.get(player)
	if not stats then return end
	stats.qi = math.clamp(stats.qi + amount, 0, stats.maxQi)
	setAttributes(player, stats)
end

function Stats.spendQi(player, amount)
	local stats = Stats.get(player)
	if not stats then return false end
	if stats.qi < amount then return false end
	stats.qi = stats.qi - amount
	setAttributes(player, stats)
	return true
end

function Stats.tryBreakthrough(player)
	local stats = Stats.get(player)
	if not stats then return false end
	local required = Realms.qiRequiredForStage(stats.realmIndex, stats.stage)
	if stats.qi < required then
		return false
	end
	-- Spend the required qi and advance
	stats.qi = stats.qi - required
	stats.realmIndex, stats.stage = Realms.getNext(stats.realmIndex, stats.stage)
	stats.maxQi = computeMaxQi(stats)
	-- After breakthrough, refill a bit of qi as a reward
	stats.qi = math.min(stats.qi + math.floor(stats.maxQi * 0.2), stats.maxQi)
	setAttributes(player, stats)
	return true
end

return Stats
