local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local PlayerDataService = {}
local config
local store
local lastTrain = {}
local saving = {}

local DEFAULT_DATA = {
	Strength = 0,
	TotalKicks = 0,
	BestDistance = 0,
	Coins = 0,
}

local function sanitizeNumber(value, fallback, minimum, maximum)
	if typeof(value) ~= "number" or value ~= value then
		return fallback
	end
	return math.clamp(math.floor(value), minimum, maximum)
end

local function applyData(player, data)
	player:SetAttribute("Strength", sanitizeNumber(data.Strength, DEFAULT_DATA.Strength, 0, config.Training.MaxStrength))
	player:SetAttribute("TotalKicks", sanitizeNumber(data.TotalKicks, 0, 0, 1000000000))
	player:SetAttribute("BestDistance", sanitizeNumber(data.BestDistance, 0, 0, 1000000000))
	player:SetAttribute("Coins", sanitizeNumber(data.Coins, config.Progression.StartingCoins, 0, 1000000000))
end

local function readData(player)
	local key = "player_" .. player.UserId
	local success, data = pcall(function()
		return store:GetAsync(key)
	end)

	if success and typeof(data) == "table" then
		applyData(player, data)
	else
		if not success then
			warn("[FootballKickSimulator] Data load failed for " .. player.Name .. ": " .. tostring(data))
		end
		applyData(player, DEFAULT_DATA)
	end
end

function PlayerDataService.Save(player)
	if not player or not player.Parent or saving[player] then
		return
	end
	saving[player] = true

	local data = {
		Strength = player:GetAttribute("Strength") or 0,
		TotalKicks = player:GetAttribute("TotalKicks") or 0,
		BestDistance = player:GetAttribute("BestDistance") or 0,
		Coins = player:GetAttribute("Coins") or 0,
	}

	local success, err = pcall(function()
		store:UpdateAsync("player_" .. player.UserId, function()
			return data
		end)
	end)

	if not success then
		warn("[FootballKickSimulator] Data save failed for " .. player.Name .. ": " .. tostring(err))
	end
	saving[player] = nil
end

function PlayerDataService.Init(gameConfig)
	config = gameConfig
	store = DataStoreService:GetDataStore(config.Data.StoreName)

	local function setupPlayer(player)
		readData(player)
	end

	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player)
		PlayerDataService.Save(player)
		lastTrain[player] = nil
		saving[player] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(setupPlayer, player)
	end

	task.spawn(function()
		while true do
			task.wait(config.Data.AutosaveSeconds)
			for _, player in ipairs(Players:GetPlayers()) do
				task.spawn(PlayerDataService.Save, player)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for _, player in ipairs(Players:GetPlayers()) do
			pending += 1
			task.spawn(function()
				PlayerDataService.Save(player)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 8
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

function PlayerDataService.Train(player)
	local now = os.clock()
	if now - (lastTrain[player] or 0) < config.Training.TrainCooldown then
		return false
	end
	lastTrain[player] = now

	local current = player:GetAttribute("Strength") or 0
	local nextValue = math.clamp(current + config.Training.StrengthPerTrain, 0, config.Training.MaxStrength)
	if nextValue <= current then
		return false
	end

	player:SetAttribute("Strength", nextValue)
	player:SetAttribute("Coins", (player:GetAttribute("Coins") or 0) + config.Training.CoinsPerTrain)
	return true
end

function PlayerDataService.AddKickReward(player, distance)
	local roundedDistance = math.max(0, math.floor(distance))
	player:SetAttribute("TotalKicks", (player:GetAttribute("TotalKicks") or 0) + 1)
	player:SetAttribute("BestDistance", math.max(player:GetAttribute("BestDistance") or 0, roundedDistance))
	local reward = math.floor(roundedDistance / 10) * config.Progression.CoinsPerTenStuds
	player:SetAttribute("Coins", (player:GetAttribute("Coins") or 0) + reward)
	return reward
end

return PlayerDataService
