local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local KickService = {}
local lastKick = {}
local playerBalls = {}
local config
local feedbackRemote
local dataService

local function getBallName(player)
	return config.World.BallNamePrefix .. tostring(player.UserId)
end

local function placeBallInFrontOfPlayer(ball, root)
	local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if forward.Magnitude < 0.01 then
		forward = Vector3.new(0, 0, -1)
	else
		forward = forward.Unit
	end

	ball.AssemblyLinearVelocity = Vector3.zero
	ball.AssemblyAngularVelocity = Vector3.zero
	local offset = config.World.BallSpawnOffset
	ball.CFrame = CFrame.new(root.Position + forward * math.abs(offset.Z) + Vector3.new(0, offset.Y, 0))
end

local function createBall(player)
	local ball = Instance.new("Part")
	ball.Name = getBallName(player)
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(config.World.BallSize, config.World.BallSize, config.World.BallSize)
	ball.Material = Enum.Material.SmoothPlastic
	ball.Color = Color3.fromRGB(250, 250, 246)
	ball.TopSurface = Enum.SurfaceType.Smooth
	ball.BottomSurface = Enum.SurfaceType.Smooth
	ball.CustomPhysicalProperties = PhysicalProperties.new(0.72, 0.38, 0.42, 1, 1)
	ball.Anchored = false
	ball.CanCollide = true
	ball.Parent = Workspace
	ball:SetNetworkOwner(nil)
	playerBalls[player] = ball
	return ball
end

local function setupCharacter(player, character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end
	local ball = playerBalls[player]
	if not ball or not ball.Parent then
		ball = createBall(player)
	end
	placeBallInFrontOfPlayer(ball, root)
end

function KickService.Init(gameConfig, kickRemote, resultRemote, playerDataService)
	config = gameConfig
	feedbackRemote = resultRemote
	dataService = playerDataService

	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
		if player.Character then
			task.spawn(setupCharacter, player, player.Character)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end)

	kickRemote.OnServerEvent:Connect(function(player, aimDirection, timingPower)
		if typeof(aimDirection) ~= "Vector3" or typeof(timingPower) ~= "number" then
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local ball = playerBalls[player]
		if not root or not ball or not ball.Parent then
			feedbackRemote:FireClient(player, "Sua bola está carregando. Tente novamente.")
			return
		end

		local now = os.clock()
		if now - (lastKick[player] or 0) < config.Kick.Cooldown then
			return
		end

		if (root.Position - ball.Position).Magnitude > config.Kick.MaxDistanceFromBall then
			placeBallInFrontOfPlayer(ball, root)
		end

		lastKick[player] = now
		local power = math.clamp(timingPower, config.Kick.MinPower, config.Kick.MaxPower)
		local direction = Vector3.new(aimDirection.X, 0, aimDirection.Z)
		if direction.Magnitude < 0.01 then
			direction = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		end
		direction = direction.Unit

		local strength = math.clamp(player:GetAttribute("Strength") or 0, 0, config.Training.MaxStrength)
		local impulse = config.Kick.BaseImpulse + strength * config.Kick.StrengthImpulse
		local lift = impulse * config.Kick.UpwardImpulse * (0.65 + power * 0.35)
		local launch = direction * impulse * power + Vector3.new(0, lift, 0)
		local startPosition = ball.Position

		ball.Anchored = false
		ball.AssemblyLinearVelocity = Vector3.zero
		ball.AssemblyAngularVelocity = Vector3.zero
		ball:SetNetworkOwner(nil)
		ball:ApplyImpulse(launch * ball.AssemblyMass)

		feedbackRemote:FireClient(player, "CHUTE!")
		task.delay(0.8, function()
			if not ball.Parent then
				return
			end
			local currentPosition = ball.Position
			local distance = (Vector3.new(currentPosition.X, 0, currentPosition.Z) - Vector3.new(startPosition.X, 0, startPosition.Z)).Magnitude
			local reward = dataService.AddKickReward(player, distance)
			feedbackRemote:FireClient(player, string.format("%.0f STUDS  •  +%d MOEDAS", distance, reward))
		end)

		task.delay(config.Kick.ResetAfterSeconds, function()
			if not ball.Parent then
				return
			end
			if ball.AssemblyLinearVelocity.Magnitude <= config.Kick.ResetSpeedThreshold then
				local currentCharacter = player.Character
				local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
				if currentRoot then
					placeBallInFrontOfPlayer(ball, currentRoot)
				end
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastKick[player] = nil
		local ball = playerBalls[player]
		if ball then
			ball:Destroy()
		end
		playerBalls[player] = nil
	end)
end

return KickService
