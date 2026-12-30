local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local trainRemote = remotes:WaitForChild("Train")
local kickRemote = remotes:WaitForChild("Kick")
local feedbackRemote = remotes:WaitForChild("Feedback")

local C = {
	ink = Color3.fromRGB(10, 22, 34), panel = Color3.fromRGB(18, 38, 54),
	panel2 = Color3.fromRGB(29, 55, 73), white = Color3.fromRGB(247, 250, 252),
	muted = Color3.fromRGB(163, 184, 196), lime = Color3.fromRGB(190, 255, 72),
	blue = Color3.fromRGB(64, 163, 255), orange = Color3.fromRGB(255, 170, 70),
}

local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("FootballHUD")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "FootballHUD", false, true, 30
gui.Parent = pg

local function round(obj, px)
	local x = Instance.new("UICorner")
	x.CornerRadius = UDim.new(0, px)
	x.Parent = obj
end
local function outline(obj)
	local s = Instance.new("UIStroke")
	s.Color, s.Transparency, s.Thickness = Color3.fromRGB(90, 126, 146), 0.45, 1
	s.Parent = obj
end
local function panel(name, size, pos)
	local f = Instance.new("Frame")
	f.Name, f.Size, f.Position = name, size, pos
	f.BackgroundColor3, f.BackgroundTransparency, f.Parent = C.panel, 0.04, gui
	round(f, 17); outline(f)
	return f
end
local function label(parent, name, text, size, color, font)
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.TextSize = name, text, size
	t.Font, t.TextColor3, t.BackgroundTransparency = font or Enum.Font.GothamMedium, color or C.white, 1
	t.TextXAlignment, t.Parent = Enum.TextXAlignment.Left, parent
	return t
end

local profile = panel("Profile", UDim2.fromOffset(270, 112), UDim2.fromOffset(20, 20))
local logo = label(profile, "Logo", "KICK  /  ACADEMY", 12, C.lime, Enum.Font.GothamBlack)
logo.Position, logo.Size = UDim2.fromOffset(16, 10), UDim2.new(1, -32, 0, 18)
local strength = label(profile, "Strength", "POTÊNCIA  0 / 100", 21, C.white, Enum.Font.GothamBlack)
strength.Position, strength.Size = UDim2.fromOffset(16, 34), UDim2.new(1, -32, 0, 30)
local track = Instance.new("Frame")
track.Position, track.Size, track.BackgroundColor3, track.Parent = UDim2.fromOffset(16, 78), UDim2.new(1, -32, 0, 9), C.panel2, profile
round(track, 6)
local fill = Instance.new("Frame")
fill.Size, fill.BackgroundColor3, fill.Parent = UDim2.new(0, 0, 1, 0), C.lime, track
round(fill, 6)

local stats = panel("Stats", UDim2.fromOffset(190, 76), UDim2.new(1, -210, 0, 20))
local coins = label(stats, "Coins", "◆  0 MOEDAS", 18, C.lime, Enum.Font.GothamBlack)
coins.Position, coins.Size = UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 25)
local record = label(stats, "Record", "RECORDE  0 STUDS", 10, C.muted, Enum.Font.GothamBold)
record.Position, record.Size = UDim2.fromOffset(15, 43), UDim2.new(1, -30, 0, 17)

local action = panel("ActionBar", UDim2.fromOffset(354, 74), UDim2.new(0.5, -177, 1, -92))
local train = Instance.new("TextButton")
train.Name, train.Position, train.Size = "Train", UDim2.fromOffset(9, 9), UDim2.fromOffset(126, 56)
train.BackgroundColor3, train.Text = C.lime, "TREINAR  [E]"
train.TextColor3, train.Font, train.TextSize, train.Parent = C.ink, Enum.Font.GothamBlack, 14, action
round(train, 13)
local kick = Instance.new("TextButton")
kick.Name, kick.Position, kick.Size = "Kick", UDim2.fromOffset(144, 9), UDim2.fromOffset(201, 56)
kick.BackgroundColor3, kick.Text = C.blue, "SEGURE PARA CHUTAR  [F]"
kick.TextColor3, kick.Font, kick.TextSize, kick.Parent = C.white, Enum.Font.GothamBold, 12, action
round(kick, 13)

local meter = panel("KickMeter", UDim2.fromOffset(300, 58), UDim2.new(0.5, -150, 1, -160))
local meterTitle = label(meter, "Title", "POTÊNCIA DO CHUTE  •  SOLTE PARA FINALIZAR", 9, C.muted, Enum.Font.GothamBold)
meterTitle.Position, meterTitle.Size = UDim2.fromOffset(13, 6), UDim2.new(1, -26, 0, 14)
local meterTrack = Instance.new("Frame")
meterTrack.Position, meterTrack.Size, meterTrack.BackgroundColor3, meterTrack.Parent = UDim2.fromOffset(13, 29), UDim2.new(1, -26, 0, 15), C.panel2, meter
round(meterTrack, 7)
local meterFill = Instance.new("Frame")
meterFill.Size, meterFill.BackgroundColor3, meterFill.Parent = UDim2.new(0, 0, 1, 0), C.blue, meterTrack
round(meterFill, 7)
local sweet = Instance.new("Frame")
sweet.AnchorPoint, sweet.Position, sweet.Size = Vector2.new(0.5, 0), UDim2.new(0.84, 0, 0, 0), UDim2.new(0, 3, 1, 0)
sweet.BackgroundColor3, sweet.ZIndex, sweet.Parent = C.orange, 4, meterTrack

local toast = panel("Feedback", UDim2.fromOffset(360, 38), UDim2.new(0.5, -180, 0, 112))
local toastLabel = label(toast, "Message", "E TREINA  •  SEGURE F PARA CHUTAR  •  ESPAÇO PULA", 10, C.white, Enum.Font.GothamBold)
toastLabel.Position, toastLabel.Size = UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0)
toastLabel.TextXAlignment = Enum.TextXAlignment.Center

local charge, chargeStart, chargeDuration = false, 0, 1.2
local toastId = 0
local function refresh()
	local s = player:GetAttribute("Strength") or 0
	strength.Text = string.format("POTÊNCIA  %d / 100", s)
	fill:TweenSize(UDim2.new(s / 100, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
	coins.Text = "◆  " .. tostring(player:GetAttribute("Coins") or 0) .. " MOEDAS"
	record.Text = "RECORDE  " .. tostring(player:GetAttribute("BestDistance") or 0) .. " STUDS"
end
local function notify(message)
	toastId += 1
	local thisId = toastId
	toastLabel.Text = tostring(message)
	task.delay(3, function()
		if toastId == thisId then toastLabel.Text = "E TREINA  •  SEGURE F PARA CHUTAR  •  ESPAÇO PULA" end
	end)
end
local function doTrain() trainRemote:FireServer() end
local function startCharge()
	if charge then return end
	charge, chargeStart = true, os.clock()
	kick.Text = "CARREGANDO..."
end
local function fireKick()
	if not charge then return end
	charge = false
	local camera = workspace.CurrentCamera
	if not camera then return end
	local power = math.clamp((os.clock() - chargeStart) / chargeDuration, 0.18, 1)
	local look = camera.CFrame.LookVector
	local dir = Vector3.new(look.X, 0, look.Z)
	if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, -1) end
	kickRemote:FireServer(dir.Unit, power)
	kick.Text = "SEGURE PARA CHUTAR  [F]"
	meterFill.Size = UDim2.new(0, 0, 1, 0)
end

train.Activated:Connect(doTrain)
kick.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then startCharge() end
end)
kick.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then fireKick() end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E then doTrain()
	elseif input.KeyCode == Enum.KeyCode.F then startCharge() end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.F then fireKick() end
end)
RunService.RenderStepped:Connect(function()
	if charge then
		local p = math.clamp((os.clock() - chargeStart) / chargeDuration, 0, 1)
		meterFill.Size = UDim2.new(p, 0, 1, 0)
		meterFill.BackgroundColor3 = (p >= 0.78 and p <= 0.9) and C.lime or C.blue
	end
end)
for _, attr in ipairs({"Strength", "Coins", "BestDistance"}) do player:GetAttributeChangedSignal(attr):Connect(refresh) end
feedbackRemote.OnClientEvent:Connect(notify)
player.CharacterAdded:Connect(function()
	charge = false
	kick.Text = "SEGURE PARA CHUTAR  [F]"
	meterFill.Size = UDim2.new(0, 0, 1, 0)
end)
refresh()
