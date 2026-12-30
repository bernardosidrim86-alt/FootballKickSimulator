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
 {Name="Academia Kick", Club="Academia", Distance=0, Color=Color3.fromRGB(44,151,219), Style=1},
 {Name="Costa Azul", Club="Atlântico FC", Distance=100, Color=Color3.fromRGB(38,180,204), Style=2},
 {Name="Caldeirão Rubro", Club="Rubro da Guanabara", Distance=250, Color=Color3.fromRGB(215,65,66), Style=3},
 {Name="Parque Esmeralda", Club="Verde Paulista", Distance=500, Color=Color3.fromRGB(41,177,112), Style=4},
 {Name="Coroa Castellana", Club="Castela Blanco", Distance=1000, Color=Color3.fromRGB(202,167,75), Style=5},
 {Name="Mosaico Catalão", Club="Catalunha Azul", Distance=1800, Color=Color3.fromRGB(151,79,198), Style=6},
 {Name="Horizonte Celeste", Club="Manchester Sky", Distance=2800, Color=Color3.fromRGB(87,194,242), Style=7},
 {Name="Porto Escarlate", Club="Liverpool Red", Distance=4000, Color=Color3.fromRGB(232,67,73), Style=8},
 {Name="Fortaleza de Manchester", Club="United North", Distance=5500, Color=Color3.fromRGB(222,95,54), Style=9},
 {Name="Órbita Bávara", Club="Bavária 04", Distance=7500, Color=Color3.fromRGB(225,72,125), Style=10},
 {Name="Paris Lumière", Club="Lumière Paris", Distance=10000, Color=Color3.fromRGB(77,109,225), Style=11},
 {Name="Torino Notte", Club="Torino Nero", Distance=14000, Color=Color3.fromRGB(163,172,191), Style=12},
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
function C.Card(stadium, rarity)
 local s, r = C.Stadiums[stadium], C.Rarities[rarity]
 local first = {"Caio", "Luca", "Davi", "Noah", "Enzo", "Ícaro"}
 local overall = 40 + stadium * 3 + rarity * 5
 return {Id=tostring(stadium)..":"..tostring(rarity), Name=first[rarity].." "..s.Club,
  Club=s.Club, Stadium=stadium, Rarity=rarity, Overall=overall, Strength=overall+rarity,
  Precision=overall+2, Control=overall+1, Multiplier=1+r.Bonus}
end
return C
