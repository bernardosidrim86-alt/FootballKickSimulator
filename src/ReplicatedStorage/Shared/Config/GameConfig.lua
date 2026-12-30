local GameConfig = {}

GameConfig.Data = {
	StoreName = "FootballKickSimulator_PlayerData_v1",
	AutosaveSeconds = 60,
}

GameConfig.Training = {
	StrengthPerTrain = 1,
	MaxStrength = 100,
	TrainCooldown = 0.55,
	CoinsPerTrain = 1,
}

GameConfig.Kick = {
	Cooldown = 0.85,
	MaxDistanceFromBall = 22,
	BaseImpulse = 105,
	StrengthImpulse = 2.15,
	MinPower = 0.18,
	MaxPower = 1,
	UpwardImpulse = 0.13,
	ResetAfterSeconds = 5,
	ResetSpeedThreshold = 2.5,
}

GameConfig.Progression = {
	StartingCoins = 0,
	CoinsPerTenStuds = 2,
}

GameConfig.World = {
	BallNamePrefix = "MatchBall_",
	BallSpawnOffset = Vector3.new(0, -1.55, -5),
	BallSize = 2.2,
}

return GameConfig
