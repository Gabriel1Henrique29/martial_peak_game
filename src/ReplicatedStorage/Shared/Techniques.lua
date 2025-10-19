local Techniques = {}

local list = {
	iron_palm = {
		id = "iron_palm",
		name = "Iron Palm",
		element = "Metal",
		minRealmIndex = 1,
		qiCost = 20,
		cooldownSeconds = 2,
		damageMultiplier = 1.2,
		range = 8,
		effect = "palm",
	},
	fireball = {
		id = "fireball",
		name = "Fireball",
		element = "Fire",
		minRealmIndex = 2,
		qiCost = 40,
		cooldownSeconds = 5,
		damageMultiplier = 1.8,
		range = 60,
		effect = "projectile",
	},
	wind_step = {
		id = "wind_step",
		name = "Wind Step",
		element = "Wind",
		minRealmIndex = 1,
		qiCost = 15,
		cooldownSeconds = 8,
		damageMultiplier = 0.0,
		range = 0,
		effect = "dash",
	},
}

function Techniques.get(id)
	return list[id]
end

function Techniques.all()
	local t = {}
	for _, data in pairs(list) do
		t[#t+1] = data
	end
	return t
end

return Techniques
