local GameConfig = {}

GameConfig.Training = {
	StrengthPerTrain = 1,
	MaxStrength = 100,
	TrainCooldown = 0.8,
}

GameConfig.Kick = {
	Cooldown = 1.25,
	MaxDistanceFromBall = 18,
	BaseImpulse = 85,
	StrengthImpulse = 1.65,
	UpwardImpulse = 0.28,
}

GameConfig.World = {
	BallName = "MatchBall",
	BallSpawn = CFrame.new(0, 3, -12),
}

return GameConfig
