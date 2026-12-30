local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local KickService = {}
local lastKick = {}
local config
local feedbackRemote

local function getOrCreateBall()
	local ball = Workspace:FindFirstChild("MatchBall")
	if ball and ball:IsA("BasePart") then
		return ball
	end

	ball = Instance.new("Part")
	ball.Name = "MatchBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(2.2, 2.2, 2.2)
	ball.Material = Enum.Material.SmoothPlastic
	ball.Color = Color3.fromRGB(250, 250, 250)
	ball.Anchored = false
	ball.CanCollide = true
	ball.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.45, 0.35, 1, 1)
	ball.Parent = Workspace
	ball:SetNetworkOwner(nil)
	return ball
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
	ball.CFrame = CFrame.new(root.Position + forward * 5 + Vector3.new(0, 1.2, 0))
end

function KickService.Init(gameConfig, kickRemote, resultRemote)
	config = gameConfig
	feedbackRemote = resultRemote
	local ball = getOrCreateBall()

	-- Put the ball near each player when they spawn, so the first kick is reachable.
	local function setupCharacter(character)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root and ball.Parent then
			placeBallInFrontOfPlayer(ball, root)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(setupCharacter)
		if player.Character then
			task.spawn(setupCharacter, player.Character)
		end
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(setupCharacter)
		if player.Character then
			task.spawn(setupCharacter, player.Character)
		end
	end

	kickRemote.OnServerEvent:Connect(function(player, aimDirection, timingPower)
		if typeof(aimDirection) ~= "Vector3" or typeof(timingPower) ~= "number" then
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or not ball.Parent then
			feedbackRemote:FireClient(player, "A bola ainda está carregando.")
			return
		end

		local now = os.clock()
		if now - (lastKick[player] or 0) < config.Kick.Cooldown then
			return
		end
		lastKick[player] = now

		-- Keep the prototype playable even if the ball rolled far away.
		-- The ball is reset to the player's feet instead of making the player chase it across the empty Baseplate.
		if (root.Position - ball.Position).Magnitude > config.Kick.MaxDistanceFromBall then
			placeBallInFrontOfPlayer(ball, root)
		end

		local strength = math.clamp(player:GetAttribute("Strength") or 0, 0, 100)
		local power = math.clamp(timingPower, 0.1, 1)

		local direction = Vector3.new(aimDirection.X, 0, aimDirection.Z)
		if direction.Magnitude < 0.01 then
			direction = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		end
		direction = direction.Unit

		local impulse = config.Kick.BaseImpulse + strength * config.Kick.StrengthImpulse
		local timingBonus = 0.65 + power * 0.7
		local launch = direction * impulse * timingBonus + Vector3.new(0, impulse * 0.16, 0)

		ball.Anchored = false
		ball.AssemblyLinearVelocity = Vector3.zero
		ball.AssemblyAngularVelocity = Vector3.zero
		ball:SetNetworkOwner(nil)
		ball:ApplyImpulse(launch * ball.AssemblyMass)

		player:SetAttribute("TotalKicks", (player:GetAttribute("TotalKicks") or 0) + 1)
		feedbackRemote:FireClient(player, "CHUTE!")

		-- Reset the ball after it comes to rest, ready for the next attempt.
		task.delay(4, function()
			if ball.Parent and ball.AssemblyLinearVelocity.Magnitude < 3 then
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
	end)
end

return KickService
