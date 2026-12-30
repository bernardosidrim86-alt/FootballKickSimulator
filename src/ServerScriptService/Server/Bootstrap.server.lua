local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local config = require(shared:WaitForChild("Config"):WaitForChild("GameConfig"))

local remotes = ReplicatedStorage:FindFirstChild("GameRemotes") or Instance.new("Folder")
remotes.Name = "GameRemotes"
remotes.Parent = ReplicatedStorage

local function getRemote(name)
	local remote = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotes
	return remote
end

local trainRemote = getRemote("Train")
local kickRemote = getRemote("Kick")
local feedbackRemote = getRemote("Feedback")
local PlayerDataService = require(script.Parent.Services.PlayerDataService)
local KickService = require(script.Parent.Services.KickService)

PlayerDataService.Init(config)
KickService.Init(config, kickRemote, feedbackRemote, PlayerDataService)

trainRemote.OnServerEvent:Connect(function(player)
	local success, message = PlayerDataService.Train(player)
	feedbackRemote:FireClient(player, message or (success and "TREINO CONCLUÍDO!" or "NÃO FOI POSSÍVEL TREINAR."))
end)

print("[FootballKickSimulator] Systems online")
