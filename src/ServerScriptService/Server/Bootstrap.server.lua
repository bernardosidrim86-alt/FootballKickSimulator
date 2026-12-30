local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = ReplicatedStorage:WaitForChild("Shared")
local config = require(shared:WaitForChild("Config"):WaitForChild("GameConfig"))

local remotes = ReplicatedStorage:FindFirstChild("GameRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "GameRemotes"
	remotes.Parent = ReplicatedStorage
end

local function getRemote(name)
	local remote = remotes:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotes
	end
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
	local trained = PlayerDataService.Train(player)
	if trained then
		feedbackRemote:FireClient(player, "FORÇA +1  •  MOEDA +1")
	end
end)

print("[FootballKickSimulator] Core systems initialized")
