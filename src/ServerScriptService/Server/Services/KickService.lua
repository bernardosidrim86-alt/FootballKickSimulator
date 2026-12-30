local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local KickService = {}
local lastKick = {}
local playerBalls = {}
local config
local feedbackRemote
local dataService

local function ballName(player)
	return config.World.BallNamePrefix .. tostring(player.UserId)
end

local function placeBall(ball, root)
	local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if forward.Magnitude < 0.01 then forward = Vector3.new(0, 0, -1) end
	forward = forward.Unit
	ball.AssemblyLinearVelocity = Vector3.zero
	ball.AssemblyAngularVelocity = Vector3.zero
	ball.CFrame = CFrame.new(root.Position + forward * 4.5 + Vector3.new(0, -1.45, 0))
	ball.Transparency = 0
	ball.CanCollide = true
end

local function createBall(player)
	local ball = Instance.new("Part")
	ball.Name = ballName(player)
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(config.World.BallSize, config.World.BallSize, config.World.BallSize)
	ball.Material = Enum.Material.SmoothPlastic
	ball.Color = Color3.fromRGB(248, 249, 245)
	ball.TopSurface = Enum.SurfaceType.Smooth
	ball.BottomSurface = Enum.SurfaceType.Smooth
	ball.CustomPhysicalProperties = PhysicalProperties.new(0.72, 0.42, 0.35, 1, 1)
	ball.Anchored = false
	ball.CanCollide = true
	ball.Parent = Workspace
	pcall(function() ball:SetNetworkOwner(nil) end)
	playerBalls[player] = ball
	return ball
end

local function ensureBall(player, character)
	local root = character:WaitForChild("HumanoidRootPart", 12)
	if not root or not player.Parent then return end
	local ball = playerBalls[player]
	if not ball or not ball.Parent then ball = createBall(player) end
	placeBall(ball, root)
end

function KickService.Init(gameConfig, kickRemote, resultRemote, playerDataService)
	config, feedbackRemote, dataService = gameConfig, resultRemote, playerDataService
	local function bindPlayer(player)
		player.CharacterAdded:Connect(function(character)
			task.wait(0.2)
			ensureBall(player, character)
		end)
		if player.Character then task.spawn(ensureBall, player, player.Character) end
	end
	Players.PlayerAdded:Connect(bindPlayer)
	Players.PlayerRemoving:Connect(function(player)
		lastKick[player] = nil
		local ball = playerBalls[player]
		if ball then ball:Destroy() end
		playerBalls[player] = nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do bindPlayer(player) end

	kickRemote.OnServerEvent:Connect(function(player, aimDirection, timingPower)
		if typeof(aimDirection) ~= "Vector3" or typeof(timingPower) ~= "number" then return end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local ball = playerBalls[player]
		if not root then feedbackRemote:FireClient(player, "AGUARDE SEU PERSONAGEM CARREGAR."); return end
		if not ball or not ball.Parent then
			ensureBall(player, character)
			ball = playerBalls[player]
		end
		if not ball then feedbackRemote:FireClient(player, "RECRIANDO A BOLA... TENTE DE NOVO."); return end
		local now = os.clock()
		local previous = lastKick[player]
		if previous and now - previous < config.Kick.Cooldown then return end
		if (root.Position - ball.Position).Magnitude > config.Kick.MaxDistanceFromBall then placeBall(ball, root) end
		lastKick[player] = now

		local power = math.clamp(timingPower, config.Kick.MinPower, config.Kick.MaxPower)
		local direction = Vector3.new(aimDirection.X, 0, aimDirection.Z)
		if direction.Magnitude < 0.01 then direction = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) end
		direction = direction.Unit
		local strength = math.clamp(player:GetAttribute("Strength") or 0, 0, config.Training.MaxStrength)
		local impulse = config.Kick.BaseImpulse + strength * config.Kick.StrengthImpulse
		local launch = direction * impulse * power + Vector3.new(0, impulse * config.Kick.UpwardImpulse * power, 0)
		local start = ball.Position
		ball.AssemblyLinearVelocity = Vector3.zero
		ball.AssemblyAngularVelocity = Vector3.zero
		pcall(function() ball:SetNetworkOwner(nil) end)
		ball:ApplyImpulse(launch * ball.AssemblyMass)
		feedbackRemote:FireClient(player, "CHUTE!")
		task.delay(0.7, function()
			if not ball.Parent or not player.Parent then return end
			local p = ball.Position
			local distance = (Vector3.new(p.X, 0, p.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude
			local reward = dataService.AddKickReward(player, distance)
			feedbackRemote:FireClient(player, string.format("%.0f STUDS  •  +%d MOEDAS", distance, reward))
		end)
		task.delay(config.Kick.ResetAfterSeconds, function()
			if not ball.Parent or not player.Parent then return end
			if ball.AssemblyLinearVelocity.Magnitude <= config.Kick.ResetSpeedThreshold then
				local current = player.Character
				local currentRoot = current and current:FindFirstChild("HumanoidRootPart")
				if currentRoot then placeBall(ball, currentRoot) end
			end
		end)
	end)
end

return KickService
