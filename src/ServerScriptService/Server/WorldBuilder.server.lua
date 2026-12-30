local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local old = Workspace:FindFirstChild("KickAcademyArena")
if old then old:Destroy() end
local arena = Instance.new("Folder")
arena.Name = "KickAcademyArena"
arena.Parent = Workspace

local function part(name, size, cf, color, material, parent)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic; p.Anchored=true
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent or arena
 return p
end
local navy=Color3.fromRGB(12,26,43); local deep=Color3.fromRGB(20,42,61)
local blue=Color3.fromRGB(37,105,155); local pale=Color3.fromRGB(230,241,244)
local lime=Color3.fromRGB(181,245,83); local grass=Color3.fromRGB(39,133,77)
local white=Color3.fromRGB(245,248,239)

Lighting.ClockTime=17.4; Lighting.Brightness=2.2
Lighting.Ambient=Color3.fromRGB(112,132,151); Lighting.OutdoorAmbient=Color3.fromRGB(130,148,164)
Lighting.EnvironmentDiffuseScale=0.35; Lighting.EnvironmentSpecularScale=0.55
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density=0.18; atmosphere.Offset=0.12; atmosphere.Color=Color3.fromRGB(202,224,235)
atmosphere.Decay=Color3.fromRGB(82,117,139); atmosphere.Glare=0.12; atmosphere.Haze=1.2; atmosphere.Parent=Lighting
local bloom=Lighting:FindFirstChild("KickBloom") or Instance.new("BloomEffect")
bloom.Name="KickBloom"; bloom.Intensity=0.22; bloom.Size=24; bloom.Threshold=1.35; bloom.Parent=Lighting

part("PitchBase",Vector3.new(146,1,94),CFrame.new(0,0.5,0),grass,Enum.Material.Grass)
for i=0,7 do
 local z=-41+i*11.7
 part("MowingStripe",Vector3.new(146,0.035,5.85),CFrame.new(0,1.02,z),i%2==0 and Color3.fromRGB(46,145,83) or Color3.fromRGB(35,126,72),Enum.Material.Grass)
end
local y=1.07
part("TouchlineNorth",Vector3.new(140,0.12,0.35),CFrame.new(0,y,-43),white)
part("TouchlineSouth",Vector3.new(140,0.12,0.35),CFrame.new(0,y,43),white)
part("GoalLineWest",Vector3.new(0.35,0.12,86),CFrame.new(-70,y,0),white)
part("GoalLineEast",Vector3.new(0.35,0.12,86),CFrame.new(70,y,0),white)
part("HalfwayLine",Vector3.new(0.25,0.12,86),CFrame.new(0,y,0),white)
for _,x in ipairs({-70,70}) do
 local sign=x<0 and 1 or -1
 part("PenaltyBox",Vector3.new(18,0.12,48),CFrame.new(x+sign*9,y,0),white)
 part("SixYardBox",Vector3.new(7,0.12,25),CFrame.new(x+sign*3.5,y+0.01,0),white)
end
for i=0,23 do
 local a=math.pi*2*i/24; local x,z=math.cos(a)*10,math.sin(a)*10
 part("CenterCircleSegment",Vector3.new(2.9,0.12,0.24),CFrame.new(x,y+0.015,z)*CFrame.Angles(0,-a,0),white)
end
part("CenterSpot",Vector3.new(0.8,0.12,0.8),CFrame.new(0,y+0.02,0),white)

for _,x in ipairs({-70,70}) do
 local facing=x<0 and -1 or 1; local gx=x+facing*3.8
 part("GoalCrossbar",Vector3.new(0.45,0.45,24),CFrame.new(gx,9,0),white,Enum.Material.Metal)
 for _,z in ipairs({-12,12}) do part("GoalPost",Vector3.new(0.45,16,0.45),CFrame.new(gx,9,z),white,Enum.Material.Metal) end
 for _,z in ipairs({-12,0,12}) do part("GoalNetSide",Vector3.new(0.12,8,0.12),CFrame.new(gx-facing*5,5,z),pale,Enum.Material.Fabric) end
 for yy=2,8,2 do part("GoalNetBack",Vector3.new(0.12,0.12,24),CFrame.new(gx-facing*5,yy,0),pale,Enum.Material.Fabric) end
end

for _,side in ipairs({-1,1}) do
 for tier=1,6 do
  local h=3+tier*3; local x=side*(82+tier*2.1)
  part("SideStandTier",Vector3.new(24,2.2,118),CFrame.new(x,h,0),tier%2==0 and deep or navy,Enum.Material.Concrete)
  part("SeatBand",Vector3.new(21,0.8,114),CFrame.new(x-side*1.5,h+1.45,0),tier%2==0 and blue or Color3.fromRGB(34,83,119))
 end
 part("GrandstandFacade",Vector3.new(2.5,23,120),CFrame.new(side*70,13,0),deep,Enum.Material.Concrete)
 part("RoofCanopy",Vector3.new(34,2.2,126),CFrame.new(side*91,29,0),navy,Enum.Material.Metal)
 part("RoofAccent",Vector3.new(34,0.35,126),CFrame.new(side*91,30.2,0),lime,Enum.Material.Neon)
 for _,z in ipairs({-54,0,54}) do part("RoofPillar",Vector3.new(1.4,25,1.4),CFrame.new(side*77,15,z),pale,Enum.Material.Metal) end
end
for _,endSide in ipairs({-1,1}) do
 for tier=1,5 do
  local h=3+tier*3; local z=endSide*(57+tier*2)
  part("EndStandTier",Vector3.new(112,2.2,19),CFrame.new(0,h,z),tier%2==0 and deep or navy,Enum.Material.Concrete)
  part("EndSeatBand",Vector3.new(108,0.8,16),CFrame.new(0,h+1.45,z-endSide*1.2),blue)
 end
end
for _,x in ipairs({-105,105}) do
 for _,z in ipairs({-62,62}) do
  part("FloodlightMast",Vector3.new(1.5,39,1.5),CFrame.new(x,19.5,z),pale,Enum.Material.Metal)
  local head=part("FloodlightHead",Vector3.new(12,1.2,4),CFrame.new(x,39,z),white,Enum.Material.Metal)
  local light=Instance.new("SurfaceLight"); light.Face=Enum.NormalId.Bottom; light.Brightness=4; light.Range=65; light.Angle=115; light.Parent=head
 end
end
part("ScoreboardFrame",Vector3.new(38,16,2),CFrame.new(0,27,-67),navy,Enum.Material.Metal)
local board=part("ScoreboardScreen",Vector3.new(34,12,0.5),CFrame.new(0,27,-65.7),Color3.fromRGB(8,18,29))
local surface=Instance.new("SurfaceGui"); surface.Face=Enum.NormalId.Front; surface.CanvasSize=Vector2.new(900,300); surface.Parent=board
local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1
txt.Text="KICK ARENA  •  TRAIN. SHOOT. DOMINATE."; txt.TextColor3=lime
txt.Font=Enum.Font.GothamBlack; txt.TextScaled=true; txt.Parent=surface

for _,obj in ipairs(Workspace:GetDescendants()) do
 if obj:IsA("SpawnLocation") and obj.Name~="KickArenaSpawn" then obj.Enabled=false end
end
local spawn=Instance.new("SpawnLocation"); spawn.Name="KickArenaSpawn"; spawn.Size=Vector3.new(9,1,9)
spawn.Position=Vector3.new(0,2,34); spawn.Anchored=true; spawn.Neutral=true
spawn.Transparency=0.15; spawn.Color=lime; spawn.Material=Enum.Material.Neon; spawn.Parent=arena
for _,x in ipairs({-116,116}) do part("OuterWalkway",Vector3.new(10,1,150),CFrame.new(x,1,0),deep,Enum.Material.Concrete) end
for _,z in ipairs({-82,82}) do part("OuterWalkway",Vector3.new(240,1,10),CFrame.new(0,1,z),deep,Enum.Material.Concrete) end
print("[FootballKickSimulator] Kick Arena built successfully")
