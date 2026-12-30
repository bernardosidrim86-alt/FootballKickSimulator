local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local trainRemote = remotes:WaitForChild("Train")
local kickRemote = remotes:WaitForChild("Kick")
local feedbackRemote = remotes:WaitForChild("Feedback")

local gui = Instance.new("ScreenGui")
gui.Name = "FootballHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.Parent = parent
end

local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(300, 154)
panel.Position = UDim2.new(0, 24, 0, 24)
panel.BackgroundColor3 = Color3.fromRGB(248, 252, 255)
panel.Parent = gui
corner(panel, 18)
stroke(panel, Color3.fromRGB(205, 226, 235), 1.5)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 12)
title.Size = UDim2.new(1, -36, 0, 28)
title.Font = Enum.Font.GothamBold
title.Text = "KICK ACADEMY"
title.TextColor3 = Color3.fromRGB(20, 55, 72)
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local strengthLabel = Instance.new("TextLabel")
strengthLabel.BackgroundTransparency = 1
strengthLabel.Position = UDim2.fromOffset(18, 48)
strengthLabel.Size = UDim2.new(1, -36, 0, 24)
strengthLabel.Font = Enum.Font.GothamSemibold
strengthLabel.TextColor3 = Color3.fromRGB(31, 105, 89)
strengthLabel.TextSize = 15
strengthLabel.TextXAlignment = Enum.TextXAlignment.Left
strengthLabel.Parent = panel

local trainButton = Instance.new("TextButton")
trainButton.Size = UDim2.fromOffset(126, 42)
trainButton.Position = UDim2.fromOffset(18, 94)
trainButton.BackgroundColor3 = Color3.fromRGB(31, 190, 125)
trainButton.Text = "TREINAR  [E]"
trainButton.TextColor3 = Color3.new(1, 1, 1)
trainButton.TextSize = 13
trainButton.Font = Enum.Font.GothamBold
trainButton.Parent = panel
corner(trainButton, 12)

local kickButton = Instance.new("TextButton")
kickButton.Size = UDim2.fromOffset(126, 42)
kickButton.Position = UDim2.fromOffset(156, 94)
kickButton.BackgroundColor3 = Color3.fromRGB(35, 125, 220)
kickButton.Text = "CHUTAR  [F]"
kickButton.TextColor3 = Color3.new(1, 1, 1)
kickButton.TextSize = 12
kickButton.Font = Enum.Font.GothamBold
kickButton.Parent = panel
corner(kickButton, 12)

local status = Instance.new("TextLabel")
status.AnchorPoint = Vector2.new(0.5, 1)
status.Position = UDim2.new(0.5, 0, 1, -34)
status.Size = UDim2.fromOffset(420, 42)
status.BackgroundColor3 = Color3.fromRGB(20, 45, 58)
status.BackgroundTransparency = 0.12
status.TextColor3 = Color3.new(1, 1, 1)
status.Text = "E para treinar  •  F para chutar  •  ESPAÇO para pular"
status.TextSize = 14
status.Font = Enum.Font.GothamSemibold
status.Parent = gui
corner(status, 14)

local function refreshStrength()
	strengthLabel.Text = "FORÇA: " .. tostring(player:GetAttribute("Strength") or 0) .. " / 100"
end
player:GetAttributeChangedSignal("Strength"):Connect(refreshStrength)
refreshStrength()

local function train()
	trainRemote:FireServer()
end

local function kick()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local direction = camera.CFrame.LookVector
	kickRemote:FireServer(direction, 0.9)
end

trainButton.Activated:Connect(train)
kickButton.Activated:Connect(kick)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E then
		train()
	elseif input.KeyCode == Enum.KeyCode.F then
		kick()
	end
end)

feedbackRemote.OnClientEvent:Connect(function(message)
	status.Text = tostring(message)
end)
