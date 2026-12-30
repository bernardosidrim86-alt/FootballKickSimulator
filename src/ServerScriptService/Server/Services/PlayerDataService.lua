local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local PlayerDataService = {}
local config
local store
local lastTrain = {}
local saving = {}
local ready = {}

local DEFAULT_DATA = { Strength = 0, TotalKicks = 0, BestDistance = 0, Coins = 0 }

local function clean(value, fallback, maximum)
	if typeof(value) ~= "number" or value ~= value then return fallback end
	return math.clamp(math.floor(value), 0, maximum)
end

local function applyData(player, data)
	player:SetAttribute("Strength", clean(data.Strength, 0, config.Training.MaxStrength))
	player:SetAttribute("TotalKicks", clean(data.TotalKicks, 0, 1000000000))
	player:SetAttribute("BestDistance", clean(data.BestDistance, 0, 1000000000))
	player:SetAttribute("Coins", clean(data.Coins, config.Progression.StartingCoins, 1000000000))
end

local function loadPlayer(player)
	applyData(player, DEFAULT_DATA)
	local success, data = pcall(function()
		return store:GetAsync("player_" .. player.UserId)
	end)
	if player.Parent and success and typeof(data) == "table" then
		applyData(player, data)
	elseif not success then
		warn("[FootballKickSimulator] DataStore indisponível; usando progresso de sessão: " .. tostring(data))
	end
	ready[player] = true
end

function PlayerDataService.Save(player)
	if not player or not player.Parent or saving[player] or not ready[player] then return end
	saving[player] = true
	local snapshot = {
		Strength = player:GetAttribute("Strength") or 0,
		TotalKicks = player:GetAttribute("TotalKicks") or 0,
		BestDistance = player:GetAttribute("BestDistance") or 0,
		Coins = player:GetAttribute("Coins") or 0,
	}
	local success, err = pcall(function()
		store:UpdateAsync("player_" .. player.UserId, function() return snapshot end)
	end)
	if not success then warn("[FootballKickSimulator] Save falhou: " .. tostring(err)) end
	saving[player] = nil
end

function PlayerDataService.Init(gameConfig)
	config = gameConfig
	store = DataStoreService:GetDataStore(config.Data.StoreName)
	local function onPlayer(player) task.spawn(loadPlayer, player) end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player)
		PlayerDataService.Save(player)
		lastTrain[player], ready[player], saving[player] = nil, nil, nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do onPlayer(player) end
	task.spawn(function()
		while true do
			task.wait(config.Data.AutosaveSeconds)
			for _, player in ipairs(Players:GetPlayers()) do task.spawn(PlayerDataService.Save, player) end
		end
	end)
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do PlayerDataService.Save(player) end
		task.wait(2)
	end)
end

function PlayerDataService.Train(player)
	if not ready[player] then return false, "CARREGANDO SEU PERFIL..." end
	local now = os.clock()
	local previous = lastTrain[player]
	if previous and now - previous < config.Training.TrainCooldown then
		return false, "ESPERE UM INSTANTE PARA TREINAR NOVAMENTE."
	end
	local current = player:GetAttribute("Strength") or 0
	local nextValue = math.clamp(current + config.Training.StrengthPerTrain, 0, config.Training.MaxStrength)
	if nextValue <= current then return false, "FORÇA MÁXIMA ATINGIDA!" end
	lastTrain[player] = now
	player:SetAttribute("Strength", nextValue)
	player:SetAttribute("Coins", (player:GetAttribute("Coins") or 0) + config.Training.CoinsPerTrain)
	return true, "FORÇA +1  •  MOEDA +1"
end

function PlayerDataService.AddKickReward(player, distance)
	local rounded = math.max(0, math.floor(distance))
	player:SetAttribute("TotalKicks", (player:GetAttribute("TotalKicks") or 0) + 1)
	player:SetAttribute("BestDistance", math.max(player:GetAttribute("BestDistance") or 0, rounded))
	local reward = math.floor(rounded / 10) * config.Progression.CoinsPerTenStuds
	player:SetAttribute("Coins", (player:GetAttribute("Coins") or 0) + reward)
	return reward
end

return PlayerDataService
