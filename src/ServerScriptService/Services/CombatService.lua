local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Stats = require(ReplicatedStorage.Shared.Stats)
local Techniques = require(ReplicatedStorage.Shared.Techniques)
local Combat = require(ReplicatedStorage.Shared.Combat)
local Remotes = require(ReplicatedStorage.Remotes)

local CombatService = {}

local lastUseByPlayer = {}

local function canUse(player, tech)
	local now = os.clock()
	local t = lastUseByPlayer[player]
	if t and t[tech.id] and (now - t[tech.id]) < tech.cooldownSeconds then
		return false
	end
	local s = Stats.get(player)
	if not s then return false end
	if s.realmIndex < (tech.minRealmIndex or 1) then return false end
	return true
end

local function markUsed(player, tech)
	lastUseByPlayer[player] = lastUseByPlayer[player] or {}
	lastUseByPlayer[player][tech.id] = os.clock()
end

local function dealDamageToHumanoid(humanoid, damage)
	if humanoid and humanoid.Health > 0 then
		humanoid:TakeDamage(damage)
	end
end

function CombatService.useTechnique(player, techniqueId, info)
	local tech = Techniques.get(techniqueId)
	if not tech then return end
	if not canUse(player, tech) then return end

	local spent = Stats.spendQi(player, tech.qiCost)
	if not spent then return end
	markUsed(player, tech)

	local s = Stats.get(player)
	local damage = Combat.computeDamage(s, tech)

	if tech.effect == "palm" then
		-- short range AoE in front of player
		local character = player.Character
		if not character or not character.PrimaryPart then return end
		local origin = character.PrimaryPart.Position
		local forward = character.PrimaryPart.CFrame.LookVector
		for _, part in pairs(workspace:GetDescendants()) do
			if part:IsA("Humanoid") and part.Parent ~= character then
				local head = part.Parent:FindFirstChild("Head")
				if head then
					local dir = (head.Position - origin)
					if dir.Magnitude <= (tech.range or 8) and forward:Dot(dir.Unit) > 0.5 then
						dealDamageToHumanoid(part, damage)
					end
				end
			end
		end
	elseif tech.effect == "projectile" then
		local character = player.Character
		if not character or not character.PrimaryPart then return end
		local head = character:FindFirstChild("Head") or character.PrimaryPart
		local origin = head.Position
		local targetPos = info and info.targetPosition or (origin + head.CFrame.LookVector * 100)
		local dir = (targetPos - origin).Unit
		local proj = Instance.new("Part")
		proj.Shape = Enum.PartType.Ball
		proj.Color = Color3.fromRGB(255, 120, 60)
		proj.Material = Enum.Material.Neon
		proj.Size = Vector3.new(1,1,1)
		proj.CFrame = CFrame.new(origin)
		proj.CanCollide = false
		proj.Anchored = true
		proj.Name = "Fireball"
		proj.Parent = workspace
		local speed = 80
		local traveled = 0
		local range = tech.range or 60
		local connection
		connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
			if not proj.Parent then connection:Disconnect() return end
			local step = math.min(speed * dt, range - traveled)
			traveled += step
			proj.CFrame = proj.CFrame + dir * step
			-- simple hit detection
			for _, model in ipairs(workspace:GetChildren()) do
				local hum = model:FindFirstChildOfClass("Humanoid")
				local head = model:FindFirstChild("Head")
				if hum and head and (head.Position - proj.Position).Magnitude < 3 and model ~= character then
					dealDamageToHumanoid(hum, damage)
					proj:Destroy()
					connection:Disconnect()
					break
				end
			end
			if traveled >= range then
				proj:Destroy()
				connection:Disconnect()
			end
		end)
		Debris:AddItem(proj, 5)
	elseif tech.effect == "dash" then
		local character = player.Character
		if not character or not character.PrimaryPart then return end
		local root = character.PrimaryPart
		local look = root.CFrame.LookVector
		root.AssemblyLinearVelocity = look * 80
	end
end

return CombatService
