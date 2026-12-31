local C = {}
C.Data = { StoreName = "FootballKickSimulator_PlayerData_v1", AutosaveSeconds = 60 }
C.Training = { Duration = 1.4, Cooldown = 0.45, MaxStat = 5000, Stats = {"Strength", "Power", "Precision", "Control"} }
C.Kick = { Cooldown = 1, Radius = 1.1, Gravity = 95, BaseSpeed = 330, StrengthScale = 1.05, MaxSpeed = 6000, MaxSeconds = 28, RollDrag = 0.75 }
C.World = { Spacing = 420, RunwayLength = 80000, Width = 66, BallY = 2.15 }
C.MetersPerStud = 0.28
C.Monetization = {Gamepasses={}, Products={}} -- Add published IDs before implementing purchases.
C.Audio = {} -- Configure Kick, Train, Unlock and Purchase with licensed rbxassetid strings.
function C.PackCost(stadium) return 100 + 100 * stadium end
C.Rarities = {
 {Name="Comum", Weight=52, Bonus=0.06, Color=Color3.fromRGB(161,181,196)},
 {Name="Incomum", Weight=25, Bonus=0.10, Color=Color3.fromRGB(90,211,140)},
 {Name="Raro", Weight=14, Bonus=0.16, Color=Color3.fromRGB(70,155,255)},
 {Name="Épico", Weight=6, Bonus=0.23, Color=Color3.fromRGB(186,110,255)},
 {Name="Lendário", Weight=2.5, Bonus=0.34, Color=Color3.fromRGB(255,192,70)},
 {Name="Mítico", Weight=0.5, Bonus=0.48, Color=Color3.fromRGB(255,95,150)},
}
C.Stadiums = {
 {Name="Academia de Treino", Club="Academia", Distance=0, Color=Color3.fromRGB(44,151,219), Style=1},
 {Name="Vila Belmiro", Club="Santos FC", Distance=100, Color=Color3.fromRGB(38,180,204), Style=2},
 {Name="Maracanã", Club="Flamengo", Distance=250, Color=Color3.fromRGB(215,65,66), Style=3},
 {Name="Allianz Parque", Club="Palmeiras", Distance=500, Color=Color3.fromRGB(41,177,112), Style=4},
 {Name="Santiago Bernabéu", Club="Real Madrid", Distance=1000, Color=Color3.fromRGB(202,167,75), Style=5},
 {Name="Spotify Camp Nou", Club="FC Barcelona", Distance=1800, Color=Color3.fromRGB(151,79,198), Style=6},
 {Name="Etihad Stadium", Club="Manchester City", Distance=2800, Color=Color3.fromRGB(87,194,242), Style=7},
 {Name="Anfield", Club="Liverpool", Distance=4000, Color=Color3.fromRGB(232,67,73), Style=8},
 {Name="Old Trafford", Club="Manchester United", Distance=5500, Color=Color3.fromRGB(222,95,54), Style=9},
 {Name="Allianz Arena", Club="Bayern Munich", Distance=7500, Color=Color3.fromRGB(225,72,125), Style=10},
 {Name="Parc des Princes", Club="Paris Saint-Germain", Distance=10000, Color=Color3.fromRGB(77,109,225), Style=11},
 {Name="Allianz Stadium", Club="Juventus", Distance=14000, Color=Color3.fromRGB(163,172,191), Style=12},
}
C.Upgrades = {
 {Id="Strength", Name="Força", Description="+ potência física", Base=35},
 {Id="Power", Name="Potência", Description="+ velocidade de saída", Base=45},
 {Id="Precision", Name="Precisão", Description="+ tolerância no timing", Base=40},
 {Id="Control", Name="Controle", Description="+ estabilidade lateral", Base=40},
 {Id="Speed", Name="Velocidade", Description="+ velocidade da bola", Base=65},
 {Id="Coins", Name="Moedas", Description="+ 10% nas recompensas", Base=80},
 {Id="Training", Name="Treino", Description="+ 1 ponto por sessão", Base=90},
}
function C.UpgradeCost(base, level) return math.floor(base * 1.55 ^ level) end
C.Challenges={
 {Id="FirstKick",Name="Estreia",Metric="Kicks",Goal=1,Reward=75},
 {Id="QuarterPitch",Name="Chute de 250 m",Metric="Distance",Goal=250,Reward=120},
 {Id="Kilometer",Name="Um quilômetro",Metric="Distance",Goal=1000,Reward=400},
 {Id="TenKicks",Name="Artilheiro",Metric="Kicks",Goal=10,Reward=250},
 {Id="ThreeVenues",Name="Circuito inicial",Metric="Venues",Goal=3,Reward=180},
 {Id="Strength",Name="Treino de força",Metric="Strength",Goal=10,Reward=120},
}
function C.ChallengeProgress(profile,challenge)
 if challenge.Metric=="Kicks" then return profile.TotalKicks or 0 end
 if challenge.Metric=="Distance" then return profile.BestDistance or 0 end
 if challenge.Metric=="Venues" then return profile.Unlocked or 1 end
 if challenge.Metric=="Strength" then return profile.Stats.Strength or 0 end
 return 0
end
-- Historical club players, ordered from the first to the sixth card tier.
-- Card IDs remain stable so existing collections and equipped cards still work.
local playerNames = {
 {"Garrincha","Kaká","Ronaldinho","Rivaldo","Romário","Pelé"},
 {"Robinho","Diego Ribas","Elano","Giovanni","Neymar Jr.","Pelé"},
 {"Adílio","Andrade","Zico","Júnior","Gabigol","Zagallo"},
 {"Ademir da Guia","Dudu","Marcos","Alex","César Sampaio","Evair"},
 {"Lucas Vázquez","Raúl","Luka Modrić","Zinedine Zidane","Cristiano Ronaldo","Alfredo Di Stéfano"},
 {"Pedro","Xavi","Andrés Iniesta","Johan Cruyff","Ronaldinho","Lionel Messi"},
 {"Micah Richards","David Silva","Yaya Touré","Kevin De Bruyne","Sergio Agüero","Vincent Kompany"},
 {"Ian Rush","Kenny Dalglish","Steven Gerrard","Mohamed Salah","Virgil van Dijk","Fernando Torres"},
 {"Paul Scholes","Wayne Rooney","Ryan Giggs","Eric Cantona","Cristiano Ronaldo","Bobby Charlton"},
 {"Philipp Lahm","Thomas Müller","Bastian Schweinsteiger","Arjen Robben","Franck Ribéry","Gerd Müller"},
 {"Pauleta","Raí","Thiago Silva","Marco Verratti","Neymar Jr.","Kylian Mbappé"},
 {"Alessandro Del Piero","Gianluigi Buffon","Pavel Nedvěd","Michel Platini","Zinedine Zidane","David Trezeguet"},
}
function C.Card(stadium, rarity)
 local s, r = C.Stadiums[stadium], C.Rarities[rarity]
 local overall = 40 + stadium * 3 + rarity * 5
 return {Id=tostring(stadium)..":"..tostring(rarity), Name=playerNames[stadium][rarity],
  Club=s.Club, Stadium=stadium, Rarity=rarity, Overall=overall, Strength=overall+rarity,
  Precision=overall+2, Control=overall+1, Multiplier=1+r.Bonus}
end
return C
