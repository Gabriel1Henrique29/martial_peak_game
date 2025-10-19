local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"))

local player = Players.LocalPlayer

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = player:WaitForChild("PlayerGui")

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(0, 380, 0, 70)
infoLabel.Position = UDim2.fromOffset(20, 20)
infoLabel.BackgroundTransparency = 0.3
infoLabel.BackgroundColor3 = Color3.fromRGB(20,20,25)
infoLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.Font = Enum.Font.Ubuntu
infoLabel.TextSize = 18
infoLabel.Text = ""
infoLabel.Parent = screenGui

local cultivateHint = Instance.new("TextLabel")
cultivateHint.Size = UDim2.new(0, 380, 0, 26)
cultivateHint.Position = UDim2.fromOffset(20, 96)
cultivateHint.BackgroundTransparency = 0.35
cultivateHint.BackgroundColor3 = Color3.fromRGB(20,20,25)
cultivateHint.TextColor3 = Color3.fromRGB(200, 200, 200)
cultivateHint.TextXAlignment = Enum.TextXAlignment.Left
cultivateHint.Font = Enum.Font.Ubuntu
cultivateHint.TextSize = 16
cultivateHint.Text = "Hold F to cultivate | Press R to breakthrough | Q Iron Palm | E Fireball | LeftShift Dash"
cultivateHint.Parent = screenGui

-- HUD update pulling attributes
local function updateHud()
	local realmIndex = player:GetAttribute("RealmIndex") or 1
	local realmName = player:GetAttribute("RealmName") or "Body Tempering"
	local stage = player:GetAttribute("Stage") or 1
	local qi = player:GetAttribute("Qi") or 0
	local maxQi = player:GetAttribute("MaxQi") or 100
	local element = player:GetAttribute("PrimaryElement") or ""
	infoLabel.Text = string.format("Realm: %s (%d) | Stage: %d\nQi: %d / %d | Element: %s", realmName, realmIndex, stage, math.floor(qi), math.floor(maxQi), element)
end

player.AttributeChanged:Connect(updateHud)
updateHud()

-- Input handling
local cultivating = false

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		cultivating = true
	elseif input.KeyCode == Enum.KeyCode.R then
		Remotes.TryBreakthrough:FireServer()
	elseif input.KeyCode == Enum.KeyCode.Q then
		Remotes.UseTechnique:FireServer("iron_palm")
	elseif input.KeyCode == Enum.KeyCode.E then
		local mouse = player:GetMouse()
		Remotes.UseTechnique:FireServer("fireball", { targetPosition = mouse.Hit.Position })
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		Remotes.UseTechnique:FireServer("wind_step")
	end
end)

UserInputService.InputEnded:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		cultivating = false
	end
end)

RunService.RenderStepped:Connect(function(dt)
	updateHud()
	if cultivating then
		Remotes.Cultivate:FireServer(dt)
	end
end)

-- Feedback on breakthrough
Remotes.TryBreakthrough.OnClientEvent:Connect(function(success)
	if success then
		cultivateHint.Text = "Breakthrough! Keep cultivating."
		cultivateHint.TextColor3 = Color3.fromRGB(120, 255, 120)
		task.delay(2, function()
			cultivateHint.Text = "Hold F to cultivate | Press R to breakthrough | Q Iron Palm | E Fireball | LeftShift Dash"
			cultivateHint.TextColor3 = Color3.fromRGB(200, 200, 200)
		end)
	else
		cultivateHint.Text = "Not enough Qi for breakthrough."
		cultivateHint.TextColor3 = Color3.fromRGB(255, 120, 120)
		task.delay(2, function()
			cultivateHint.Text = "Hold F to cultivate | Press R to breakthrough | Q Iron Palm | E Fireball | LeftShift Dash"
			cultivateHint.TextColor3 = Color3.fromRGB(200, 200, 200)
		end)
	end
end)
