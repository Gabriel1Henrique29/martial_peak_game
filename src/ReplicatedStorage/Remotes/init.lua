local ReplicatedStorage = game:GetService("ReplicatedStorage")
local eventsFolder = ReplicatedStorage:FindFirstChild("RemoteEvents") or Instance.new("Folder")
eventsFolder.Name = "RemoteEvents"
eventsFolder.Parent = ReplicatedStorage

local function getOrCreate(name)
    local r = eventsFolder:FindFirstChild(name)
	if r then return r end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
    remote.Parent = eventsFolder
	return remote
end

local Remotes = {
	Cultivate = getOrCreate("Cultivate"),
	TryBreakthrough = getOrCreate("TryBreakthrough"),
	UseTechnique = getOrCreate("UseTechnique"),
	NpcDamaged = getOrCreate("NpcDamaged"),
}

return Remotes
