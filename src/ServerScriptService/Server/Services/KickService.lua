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
	ball.Position = config.World.BallSpawn.Position
	ball.Anchored = false
	ball.CanCollide = true
	ball.Parent = Workspace
	ball:SetNetworkOwner(nil)
	return ball
end

function KickService.Init(gameConfig, kickRemote, resultRemote)
	config = gameConfig
	feedbackRemote = resultRemote
	local ball = getOrCreateBall()

	kickRemote.OnServerEvent:Connect(function(player, aimDirection, timingPower)
		if typeof(aimDirection) ~= "Vector3" or typeof(timingPower) ~= "number" then
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - ball.Position).Magnitude > config.Kick.MaxDistanceFromBall then
			feedbackRemote:FireClient(player, "Chegue mais perto da bola.")
			return
		end

		local now = os.clock()
		if now - (lastKick[player] or 0) < config.Kick.Cooldown then
			return
		end
		lastKick[player] = now

		local strength = math.clamp(player:GetAttribute("Strength") or 0, 0, 100)
		local power = math.clamp(timingPower, 0.1, 1)
		local direction = aimDirection.Magnitude > 0.01 and aimDirection.Unit or root.CFrame.LookVector
		local impulse = config.Kick.BaseImpulse + strength * config.Kick.StrengthImpulse
		local timingBonus = 0.65 + power * 0.7

		ball.AssemblyLinearVelocity = Vector3.zero
		ball:ApplyImpulse((direction * impulse * timingBonus + Vector3.yAxis * impulse * config.Kick.UpwardImpulse) * ball.AssemblyMass)
		ball:SetNetworkOwner(player)

		player:SetAttribute("TotalKicks", (player:GetAttribute("TotalKicks") or 0) + 1)
		feedbackRemote:FireClient(player, "CHUTE!")
		task.delay(3, function()
			if ball.Parent and ball.AssemblyLinearVelocity.Magnitude < 2 then
				ball.AssemblyLinearVelocity = Vector3.zero
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastKick[player] = nil
	end)
end

return KickService
