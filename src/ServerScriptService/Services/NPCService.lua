local NPCService = {}

local function spawnDummy(position)
	local model = Instance.new("Model")
	model.Name = "Bandit"
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2,1,1)
	head.Position = position + Vector3.new(0, 3, 0)
    head.Anchored = true
	head.Parent = model
	local torso = Instance.new("Part")
	torso.Name = "HumanoidRootPart"
	torso.Size = Vector3.new(2,2,1)
	torso.Position = position + Vector3.new(0, 2, 0)
    torso.Anchored = true
	torso.Parent = model
	model.PrimaryPart = torso
	model.Parent = workspace
	return model
end

local spawned = false

function NPCService.start()
	if spawned then return end
	spawned = true
	for i=1,5 do
		local pos = Vector3.new(math.random(-60,60), 5, math.random(-60,60))
		spawnDummy(pos)
	end
end

return NPCService
