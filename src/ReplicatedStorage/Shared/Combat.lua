local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Techniques = require(ReplicatedStorage.Shared.Techniques)

local Combat = {}

function Combat.computeDamage(attackerStats, technique)
	local base = 12 + attackerStats.stage * 3 + attackerStats.realmIndex * 7
	local mult = 1
	if technique then
		mult = mult * (technique.damageMultiplier or 1)
		if technique.element == attackerStats.primaryElement then
			mult = mult * 1.2
		end
	end
	local damage = math.max(0, math.floor(base * mult))
	return damage
end

return Combat
