local Players = game:GetService("Players")

local PlayerDataService = {}
local config
local lastTrain = {}

function PlayerDataService.Init(gameConfig)
	config = gameConfig

	local function setupPlayer(player)
		player:SetAttribute("Strength", 0)
		player:SetAttribute("TotalKicks", 0)
	end

	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player)
		lastTrain[player] = nil
	end)

	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Strength") == nil then
			setupPlayer(player)
		end
	end
end

function PlayerDataService.Train(player)
	local now = os.clock()
	local previous = lastTrain[player] or 0
	if now - previous < config.Training.TrainCooldown then
		return false
	end
	lastTrain[player] = now

	local current = player:GetAttribute("Strength") or 0
	local nextValue = math.clamp(current + config.Training.StrengthPerTrain, 0, config.Training.MaxStrength)
	player:SetAttribute("Strength", nextValue)
	return true
end

return PlayerDataService
