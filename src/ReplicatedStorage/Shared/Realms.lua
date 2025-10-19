local Constants = require(game:GetService("ReplicatedStorage").Shared.Constants)

local Realms = {}

function Realms.getRealm(realmIndex)
	return Constants.Realms[realmIndex]
end

function Realms.getRealmName(realmIndex)
	local r = Realms.getRealm(realmIndex)
	return r and r.name or "Unknown"
end

function Realms.qiRequiredForStage(realmIndex, stage)
	local realm = Realms.getRealm(realmIndex)
	if not realm then
		return math.huge
	end
	local base = realm.qiPerStageBase
	local difficultyScale = 1 + math.pow(math.max(stage, 1), 1.25) * 0.5
	local realmScale = 1 + (realmIndex - 1) * 0.6
	return math.floor(base * difficultyScale * realmScale)
end

function Realms.getNext(realmIndex, stage)
	local realm = Realms.getRealm(realmIndex)
	if not realm then
		return realmIndex, stage
	end
	if stage < realm.stages then
		return realmIndex, stage + 1
	else
		if realmIndex < #Constants.Realms then
			return realmIndex + 1, 1
		end
		return realmIndex, realm.stages
	end
end

return Realms
