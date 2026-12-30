local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local trainRemote = remotes:WaitForChild("Train")
local kickRemote = remotes:WaitForChild("Kick")
local feedbackRemote = remotes:WaitForChild("Feedback")

local COLORS = {
	ink = Color3.fromRGB(12, 25, 38),
	panel = Color3.fromRGB(19, 39, 55),
	panelLight = Color3.fromRGB(28, 54, 71),
	white = Color3.fromRGB(245, 249, 250),
	muted = Color3.fromRGB(157, 178, 190),
	lime = Color3.fromRGB(183, 255, 72),
	blue = Color3.fromRGB(72, 170, 255),
	orange = Color3.fromRGB(255, 166, 74),
	red = Color3.fromRGB(255, 94, 94),
}

local oldGui = player:WaitForChild("PlayerGui"):FindFirstChild("FootballHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FootballHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = player.PlayerGui

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, transparency, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = transparency or 0
	stroke.Thickness = thickness or 1
	stroke.Parent = parent
	return stroke
end

local function makeLabel(parent, name, text, size, font, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextSize = size
	label.Font = font or Enum.Font.GothamMedium
	label.TextColor3 = color or COLORS.white
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makePanel(parent, name, size, position)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = COLORS.panel
	frame.BackgroundTransparency = 0.08
	frame.Parent = parent
	addCorner(frame, 18)
	addStroke(frame, Color3.fromRGB(76, 108, 126), 0.55, 1)
	return frame
end

-- Player profile / progression card
local profile = makePanel(gui, "ProfileCard", UDim2.fromOffset(278, 116), UDim2.fromOffset(22, 22))
local brand = makeLabel(profile, "Brand", "KICK  /  ACADEMY", 12, Enum.Font.GothamBold, COLORS.lime)
brand.Position = UDim2.fromOffset(17, 12)
brand.Size = UDim2.new(1, -34, 0, 18)

local strengthTitle = makeLabel(profile, "StrengthTitle", "POTÊNCIA DO CHUTE", 10, Enum.Font.GothamBold, COLORS.muted)
strengthTitle.Position = UDim2.fromOffset(17, 38)
strengthTitle.Size = UDim2.new(1, -34, 0, 15)

local strengthValue = makeLabel(profile, "StrengthValue", "0 / 100", 24, Enum.Font.GothamBlack, COLORS.white)
strengthValue.Position = UDim2.fromOffset(17, 54)
strengthValue.Size = UDim2.new(1, -34, 0, 30)

local strengthTrack = Instance.new("Frame")
strengthTrack.Name = "StrengthTrack"
strengthTrack.Position = UDim2.fromOffset(17, 91)
strengthTrack.Size = UDim2.new(1, -34, 0, 7)
strengthTrack.BackgroundColor3 = COLORS.panelLight
strengthTrack.Parent = profile
addCorner(strengthTrack, 8)

local strengthFill = Instance.new("Frame")
strengthFill.Name = "Fill"
strengthFill.Size = UDim2.new(0, 0, 1, 0)
strengthFill.BackgroundColor3 = COLORS.lime
strengthFill.Parent = strengthTrack
addCorner(strengthFill, 8)

-- Currency / stats card
local stats = makePanel(gui, "StatsCard", UDim2.fromOffset(188, 76), UDim2.new(1, -210, 0, 22))
local coins = makeLabel(stats, "Coins", "◈  0", 20, Enum.Font.GothamBold, COLORS.lime)
coins.Position = UDim2.fromOffset(15, 10)
coins.Size = UDim2.new(1, -30, 0, 26)
local best = makeLabel(stats, "Best", "RECORDE  0 m", 10, Enum.Font.GothamBold, COLORS.muted)
best.Position = UDim2.fromOffset(16, 43)
best.Size = UDim2.new(1, -30, 0, 18)

-- Bottom action controls
local actions = makePanel(gui, "ActionBar", UDim2.fromOffset(350, 76), UDim2.new(0.5, -175, 1, -96))
actions.AnchorPoint = Vector2.new(0, 0)
local trainButton = Instance.new("TextButton")
trainButton.Name = "TrainButton"
trainButton.Position = UDim2.fromOffset(10, 10)
trainButton.Size = UDim2.fromOffset(126, 56)
trainButton.BackgroundColor3 = COLORS.lime
trainButton.Text = "TREINAR\n[E]"
trainButton.TextColor3 = COLORS.ink
trainButton.TextSize = 14
trainButton.Font = Enum.Font.GothamBlack
trainButton.Parent = actions
addCorner(trainButton, 13)

local kickButton = Instance.new("TextButton")
kickButton.Name = "KickButton"
kickButton.Position = UDim2.fromOffset(146, 10)
kickButton.Size = UDim2.fromOffset(194, 56)
kickButton.BackgroundColor3 = COLORS.blue
kickButton.Text = "SEGURE PARA CHUTAR  [F]"
kickButton.TextColor3 = Color3.new(1, 1, 1)
kickButton.TextSize = 13
kickButton.Font = Enum.Font.GothamBold
kickButton.Parent = actions
addCorner(kickButton, 13)

-- Power / timing meter
local meter = makePanel(gui, "PowerMeter", UDim2.fromOffset(300, 66), UDim2.new(0.5, -150, 1, -174))
local meterTitle = makeLabel(meter, "MeterTitle", "POTÊNCIA  •  SOLTE NO VERDE", 10, Enum.Font.GothamBold, COLORS.muted)
meterTitle.Position = UDim2.fromOffset(14, 8)
meterTitle.Size = UDim2.new(1, -28, 0, 15)

local meterTrack = Instance.new("Frame")
meterTrack.Position = UDim2.fromOffset(14, 31)
meterTrack.Size = UDim2.new(1, -28, 0, 16)
meterTrack.BackgroundColor3 = COLORS.panelLight
meterTrack.ClipsDescendants = true
meterTrack.Parent = meter
addCorner(meterTrack, 8)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(0, 0, 1, 0)
meterFill.BackgroundColor3 = COLORS.lime
meterFill.Parent = meterTrack
addCorner(meterFill, 8)

local sweetSpot = Instance.new("Frame")
sweetSpot.AnchorPoint = Vector2.new(0.5, 0)
sweetSpot.Position = UDim2.new(0.82, 0, 0, 0)
sweetSpot.Size = UDim2.new(0, 3, 1, 0)
sweetSpot.BackgroundColor3 = COLORS.orange
sweetSpot.ZIndex = 3
sweetSpot.Parent = meterTrack

local toast = makePanel(gui, "Toast", UDim2.fromOffset(360, 42), UDim2.new(0.5, -180, 0, 22))
toast.BackgroundTransparency = 0.05
local toastText = makeLabel(toast, "ToastText", "E TREINA  •  SEGURE F PARA CARREGAR O CHUTE", 12, Enum.Font.GothamBold, COLORS.white)
toastText.Position = UDim2.fromOffset(14, 0)
toastText.Size = UDim2.new(1, -28, 1, 0)
toastText.TextXAlignment = Enum.TextXAlignment.Center

local charging = false
local chargeStarted = 0
local chargeDuration = 1.15
local currentPower = 0
local toastToken = 0

local function refreshStats()
	local strength = player:GetAttribute("Strength") or 0
	local cash = player:GetAttribute("Coins") or 0
	local record = player:GetAttribute("BestDistance") or 0
	strengthValue.Text = string.format("%d / 100", strength)
	strengthFill:TweenSize(UDim2.new(strength / 100, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.25, true)
	coins.Text = "◈  " .. tostring(cash)
	best.Text = "RECORDE  " .. tostring(record) .. " STUDS"
end

local function showToast(message, duration)
	toastToken += 1
	local token = toastToken
	toastText.Text = tostring(message)
	toast.BackgroundTransparency = 0.02
	if duration then
		task.delay(duration, function()
			if token == toastToken then
				toastText.Text = "E TREINA  •  SEGURE F PARA CARREGAR O CHUTE"
			end
		end)
	end
end

local function train()
	trainRemote:FireServer()
end

local function beginCharge()
	if charging then return end
	charging = true
	chargeStarted = os.clock()
	kickButton.Text = "CARREGANDO..."
end

local function releaseKick()
	if not charging then return end
	charging = false
	local camera = workspace.CurrentCamera
	if not camera then return end

	local heldFor = math.clamp(os.clock() - chargeStarted, 0, chargeDuration)
	currentPower = math.clamp(heldFor / chargeDuration, 0.18, 1)
	local look = camera.CFrame.LookVector
	local direction = Vector3.new(look.X, 0, look.Z)
	if direction.Magnitude < 0.01 then
		direction = Vector3.new(0, 0, -1)
	end

	kickRemote:FireServer(direction.Unit, currentPower)
	kickButton.Text = "SEGURE PARA CHUTAR  [F]"
	meterFill.Size = UDim2.new(0, 0, 1, 0)
end

trainButton.Activated:Connect(train)
kickButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginCharge()
	end
end)
kickButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		releaseKick()
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E then
		train()
	elseif input.KeyCode == Enum.KeyCode.F then
		beginCharge()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.F then
		releaseKick()
	end
end)

RunService.RenderStepped:Connect(function()
	if not charging then return end
	local elapsed = os.clock() - chargeStarted
	local progress = math.clamp(elapsed / chargeDuration, 0, 1)
	meterFill.Size = UDim2.new(progress, 0, 1, 0)
	meterFill.BackgroundColor3 = progress >= 0.76 and progress <= 0.9 and COLORS.lime or COLORS.blue
end)

for _, attribute in ipairs({"Strength", "Coins", "BestDistance"}) do
	player:GetAttributeChangedSignal(attribute):Connect(refreshStats)
end
refreshStats()

feedbackRemote.OnClientEvent:Connect(function(message)
	showToast(message, 3)
end)

player.CharacterAdded:Connect(function()
	charging = false
	kickButton.Text = "SEGURE PARA CHUTAR  [F]"
	meterFill.Size = UDim2.new(0, 0, 1, 0)
end)
