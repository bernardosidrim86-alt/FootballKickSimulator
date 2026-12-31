local CollectionService=game:GetService("CollectionService")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local C=require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig)
local old=Workspace:FindFirstChild("FootballWorld")
if old then old:Destroy() end
local world=Instance.new("Folder"); world.Name="FootballWorld"; world.Parent=Workspace
local navy=Color3.fromRGB(13,28,48)
local steel=Color3.fromRGB(37,56,76)
local white=Color3.fromRGB(236,245,243)
local lime=Color3.fromRGB(185,249,82)
local grass=Color3.fromRGB(38,128,71)
local clubSecondary={
 Color3.fromRGB(185,255,75),Color3.fromRGB(245,245,245),Color3.fromRGB(25,25,30),
 Color3.fromRGB(245,245,245),Color3.fromRGB(249,198,76),Color3.fromRGB(35,55,145),
 Color3.fromRGB(245,245,245),Color3.fromRGB(245,245,245),Color3.fromRGB(245,190,55),
 Color3.fromRGB(245,245,245),Color3.fromRGB(220,45,65),Color3.fromRGB(245,245,245),
}
local function part(parent,name,size,cf,color,material,solid)
 local p=Instance.new("Part")
 p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic
 p.Anchored=true; p.CanCollide=solid==true; p.CanTouch=false; p.CanQuery=solid==true
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=parent
 return p
end
local function sign(parent,cf,title,subtitle,color,size)
 local p=part(parent,"Display",size or Vector3.new(26,8,0.6),cf,navy,Enum.Material.Metal)
 local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Back; gui.CanvasSize=Vector2.new(800,240)
 gui.LightInfluence=0; gui.AlwaysOnTop=false; gui.MaxDistance=350; gui.Parent=p
 local a=Instance.new("TextLabel"); a.Size=UDim2.fromScale(1,0.62); a.BackgroundTransparency=1
 a.Text=title; a.TextColor3=color; a.Font=Enum.Font.GothamBlack; a.TextScaled=true; a.Parent=gui
 local b=Instance.new("TextLabel"); b.Position=UDim2.fromScale(0,0.62); b.Size=UDim2.fromScale(1,0.32)
 b.BackgroundTransparency=1; b.Text=subtitle; b.TextColor3=white; b.Font=Enum.Font.GothamBold; b.TextScaled=true; b.Parent=gui
end
Lighting.ClockTime=16.8; Lighting.Brightness=2.1
Lighting.Ambient=Color3.fromRGB(105,126,150); Lighting.OutdoorAmbient=Color3.fromRGB(130,148,164)
Lighting.EnvironmentDiffuseScale=0.35; Lighting.EnvironmentSpecularScale=0.55
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density=0.16; atmosphere.Haze=1; atmosphere.Color=Color3.fromRGB(205,226,240); atmosphere.Parent=Lighting
local bloom=Lighting:FindFirstChild("KickBloom") or Instance.new("BloomEffect")
bloom.Name="KickBloom"; bloom.Intensity=0.18; bloom.Size=24; bloom.Threshold=1.35; bloom.Parent=Lighting
local grade=Lighting:FindFirstChild("MatchdayGrade") or Instance.new("ColorCorrectionEffect")
grade.Name="MatchdayGrade"; grade.Brightness=0.015; grade.Contrast=0.08; grade.Saturation=0.12
grade.TintColor=Color3.fromRGB(255,248,237); grade.Parent=Lighting
local rays=Lighting:FindFirstChild("MatchdaySun") or Instance.new("SunRaysEffect")
rays.Name="MatchdaySun"; rays.Intensity=0.045; rays.Spread=0.75; rays.Parent=Lighting

local spawn=Instance.new("SpawnLocation"); spawn.Name="AcademySpawn"; spawn.Size=Vector3.new(8,1,8)
spawn.Position=Vector3.new(0,3,32); spawn.Transparency=1; spawn.CanCollide=false
spawn.Anchored=true; spawn.Neutral=true; spawn.Parent=world
for _,obj in ipairs(Workspace:GetDescendants()) do
 if obj:IsA("SpawnLocation") and obj~=spawn then obj.Enabled=false end
end

for index,s in ipairs(C.Stadiums) do
 local folder=Instance.new("Folder"); folder.Name=string.format("%02d_%s",index,s.Name); folder.Parent=world
 local x=(index-1)*C.World.Spacing
 local color=s.Color
 local trim=clubSecondary[index] or white
 local function at(dx,y,z) return CFrame.new(x+dx,y,z) end
 local function point(dx,y,z) return Vector3.new(x+dx,y,z) end
 local function block(name,size,cf,col,mat,solid) return part(folder,name,size,cf,col,mat,solid) end
 -- A raised city plaza anchors the stadium and its surrounding buildings.
 block("StadiumFoundation",Vector3.new(316,2,244),at(0,-2,12),steel,Enum.Material.Concrete,true)
 for _,side in ipairs({-1,1}) do
  block("PlazaWalk",Vector3.new(23,0.18,218),at(side*78,-0.91,12),navy,Enum.Material.Concrete)
  block("PlazaEdge",Vector3.new(0.45,0.15,218),at(side*89,-0.78,12),color,Enum.Material.Neon)
  local city=Random.new(index*117+side+100)
  for n=0,4 do
   local z=-77+n*43
   local height=city:NextInteger(18,42)
   local x=side*city:NextInteger(113,135)
   local width=city:NextInteger(17,24)
   block("CityBuilding",Vector3.new(width,height,28),at(x,height/2-1,z),
    n%2==0 and steel or navy,Enum.Material.Concrete)
   block("CityCrown",Vector3.new(width+1,1.3,29),at(x,height-0.4,z),trim,Enum.Material.Metal)
   for floor=1,4 do
    block("CityWindows",Vector3.new(0.22,0.8,24),at(x-side*(width/2+0.12),height*floor/5-1,z),
     floor%2==0 and color or trim,Enum.Material.Neon)
   end
  end
 end
 block("Pitch",Vector3.new(76,2,120),at(0,0,13),grass,Enum.Material.Grass,true)
 -- Entry terrace and open tunnel behind the launch position.
 block("ArrivalDeck",Vector3.new(18,0.24,11),at(0,1.15,33),navy,Enum.Material.Metal)
 for _,side in ipairs({-1,1}) do
  block("DeckEdge",Vector3.new(0.28,0.08,10.5),at(side*8.7,1.31,33),color,Enum.Material.Neon)
  block("ArrivalColumn",Vector3.new(1.2,10,2),at(side*14,6,26),steel,Enum.Material.Metal)
  block("ArrivalLight",Vector3.new(0.25,8,2.1),at(side*13.35,6,26),color,Enum.Material.Neon)
  sign(folder,at(side*17,10.8,25.4),s.Name,string.upper(s.Club),color,Vector3.new(8,3,0.6))
  block("BenchBase",Vector3.new(4,1.1,9),at(side*17,1.6,32),steel,Enum.Material.Metal)
  block("BenchSeat",Vector3.new(4,0.45,9),at(side*17,2.35,32),color)
  block("BenchBack",Vector3.new(0.5,2.3,9),at(side*19,3.2,32),navy,Enum.Material.Metal)
 end
 -- Keep the view from the arrival platform to the ball and goal unobstructed.
 for z=29,37,4 do
  for _,side in ipairs({-1,1}) do
   block("ArrivalChevron",Vector3.new(0.22,0.045,2.7),
    at(side*5,1.30,z)*CFrame.Angles(0,side*0.55,0),color,Enum.Material.Metal)
  end
 end
 for n=0,9 do
  block("MownGrass",Vector3.new(65,0.04,11.8),at(0,1.02,-40+n*11.8),
   n%2==0 and Color3.fromRGB(46,144,78) or grass,Enum.Material.Grass)
 end
 for _,dx in ipairs({-32,32}) do block("Touchline",Vector3.new(0.25,0.05,112),at(dx,1.06,10),white) end
 for _,z in ipairs({-45,12,66}) do block("PitchLine",Vector3.new(64,0.05,0.25),at(0,1.06,z),white) end
 for _,z in ipairs({-27,48}) do
  block("PenaltyLine",Vector3.new(42,0.05,0.24),at(0,1.09,z),white)
 end
 for _,side in ipairs({-1,1}) do
  for _,z in ipairs({-36,57}) do
   block("PenaltySide",Vector3.new(0.24,0.05,18),at(side*21,1.09,z),white)
  end
 end
 for _,z in ipairs({-34,55}) do
  block("PenaltySpot",Vector3.new(0.7,0.05,0.7),at(0,1.1,z),white)
 end
 for n=0,23 do
  local a=n*math.pi/12
  block("CenterCircle",Vector3.new(2.1,0.05,0.22),at(8*math.cos(a),1.07,12+8*math.sin(a))*CFrame.Angles(0,-a-math.pi/2,0),white)
 end
 -- Pitch markings and corner flags distinguish the playing surface at spawn.
 for _,side in ipairs({-1,1}) do
  for _,z in ipairs({-42,64}) do
   block("CornerFlagPole",Vector3.new(0.18,5,0.18),at(side*31,3.6,z),white,Enum.Material.Metal)
   block("CornerPennant",Vector3.new(2,1.15,0.12),at(side*31+1,5.5,z),color)
  end
  block("TechnicalArea",Vector3.new(0.2,0.06,16),at(side*28,1.08,33),white)
 end
 -- Seating bowls are built in curved bays around the playing surface.
 -- Each venue has its own tier count, roof coverage and structural rhythm.
 local style=s.Style or index
 local secondary=trim
 local accent=Color3.fromRGB(245,194,83)
 local tiersByVenue={3,4,4,4,5,4,4,4,5,4,4,4}
 local roofModes={"open","canopy","ring","glass","fins","open","masts","gable","truss","glass","ring","truss"}
 local tiers=tiersByVenue[index] or 4
 local roofMode=roofModes[index] or "canopy"
 local bayCount=6
 local zStart,zEnd=-47,70
 local bayLength=(zEnd-zStart)/bayCount
 local function structuralBeam(name,a,b,width,col)
  if (b-a).Magnitude>0.01 then
   block(name,Vector3.new(width,width,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),col,Enum.Material.Metal)
  end
 end
 for _,side in ipairs({-1,1}) do
  for bay=0,bayCount-1 do
   local z=zStart+(bay+0.5)*bayLength
   local angle=(bay+0.5)*math.pi/bayCount
   -- The shallow elliptical side wall widens at midfield.
   local baseX=side*(36.8+4*math.sin(angle))
   local slope=side*4*math.cos(angle)*math.pi/(zEnd-zStart)
   local yaw=math.atan(slope)
   local base=at(baseX,0,z)*CFrame.Angles(0,yaw,0)
   for tier=0,tiers-1 do
    local dx=side*tier*4.15
    local y=2.05+tier*2.65
    local slab=base*CFrame.new(dx,y,0)
    block("BowlConcrete",Vector3.new(5.1,1.7,bayLength-2.6),slab,
     tier%2==0 and steel or navy,Enum.Material.Concrete,true)
    block("SeatRow",Vector3.new(3.9,0.32,bayLength-3.2),slab*CFrame.new(-side*0.2,1.01,0),
     (bay+index+tier)%4==0 and secondary or color,Enum.Material.SmoothPlastic)
    -- Backrests are grouped into short runs with visible gaps between sections.
    for seat=0,3 do
     local along=(seat-1.5)*(bayLength-3.8)/4
     local seatCF=slab*CFrame.new(side*1.5,1.58,along)
     block("SeatBack",Vector3.new(0.34,0.85,(bayLength-5.4)/4),seatCF,
      (seat+bay+index)%5==0 and secondary or color,Enum.Material.SmoothPlastic)
    end
    if tier==0 or tier==2 then
     block("TierFascia",Vector3.new(0.34,0.85,bayLength-2.4),slab*CFrame.new(-side*2.55,0.1,0),
      tier==0 and color or secondary,Enum.Material.Metal)
    end
   end
   if roofMode~="open" then
    local roofY=4+tiers*2.65+4
    local roofX=side*(5+tiers*2.2)
    local roof=base*CFrame.new(roofX,roofY,0)*CFrame.Angles(0,0,side*(roofMode=="glass" and 0.14 or 0.085))
    local roofMat=roofMode=="glass" and Enum.Material.Glass or Enum.Material.Metal
    local roofColor=roofMode=="glass" and Color3.fromRGB(92,141,158) or navy
    local canopy=block("SegmentedCanopy",Vector3.new(15,0.75,bayLength+0.5),roof,roofColor,roofMat)
    if roofMode=="glass" then canopy.Transparency=0.22 end
    block("CanopyFascia",Vector3.new(0.4,0.8,bayLength+0.3),roof*CFrame.new(-side*7.4,0,0),color,Enum.Material.Metal)
    if bay%2==0 then
     local back=base*CFrame.new(side*(tiers*4.15+2.4),0,0)
     local foot=back.Position+Vector3.new(0,0,0)
     local top=(roof*CFrame.new(side*5,0,0)).Position
     structuralBeam("RoofSupport",foot,top,0.75,steel)
     structuralBeam("RoofStrut",foot+Vector3.new(0,roofY*0.55,0),(roof*CFrame.new(-side*6,0,0)).Position,0.43,secondary)
    end
    if roofMode=="fins" or roofMode=="truss" or roofMode=="masts" then
     local edge=(roof*CFrame.new(side*5,0,0)).Position
     local peak=edge+Vector3.new(side*2,roofMode=="masts" and 9 or 4,0)
     structuralBeam("RoofRib",edge,peak,0.7,secondary)
     structuralBeam("RoofRib",peak,(roof*CFrame.new(-side*6,0,0)).Position,0.55,color)
    end
   end
  end
  -- Aisles separate bays and make the seating tiers legible at field level.
  for aisle=1,bayCount-1 do
   local z=zStart+aisle*bayLength
   local a=aisle*math.pi/bayCount
   local x0=side*(36.8+4*math.sin(a))
   for tier=0,tiers-1 do
    block("AisleStep",Vector3.new(4.8,1.1,2.25),at(x0+side*tier*4.15,2.15+tier*2.65,z),white,Enum.Material.Concrete,true)
   end
  end
 end
 -- Curved end terraces wrap the goal. The central opening is kept clear for kicks.
 for _,endSide in ipairs({-1,1}) do
  local edgeZ=endSide==-1 and -45 or 67
  local segments=10
  for segment=0,segments-1 do
   local a0=segment*math.pi/segments
   local a1=(segment+1)*math.pi/segments
   for tier=0,tiers-1 do
    local radiusX=37+tier*3.3
    local radiusZ=18+tier*3.1
    local p0=point(radiusX*math.cos(a0),2.05+tier*2.65,edgeZ+endSide*radiusZ*math.sin(a0))
    local p1=point(radiusX*math.cos(a1),2.05+tier*2.65,edgeZ+endSide*radiusZ*math.sin(a1))
    local mid=(p0+p1)/2
    local opening=math.abs(mid.X-x)<13 and tier<tiers-1 and endSide==-1
    if not opening then
     local cf=CFrame.lookAt(mid,p1)
     local len=(p1-p0).Magnitude+0.45
     block("EndBowlTier",Vector3.new(5.2,1.7,len),cf,tier%2==0 and steel or navy,Enum.Material.Concrete,true)
     block("EndBowlSeats",Vector3.new(4,0.34,math.max(1,len-1.3)),cf*CFrame.new(0,1,0),
      (segment+tier+index)%4==0 and secondary or color)
     block("EndBowlBack",Vector3.new(0.3,0.85,math.max(1,len-1.5)),cf*CFrame.new(1.6,1.55,0),color)
    end
   end
   if roofMode=="ring" or roofMode=="glass" or roofMode=="gable" or (endSide==1 and roofMode~="open") then
    local radiusX=39+tiers*3.3
    local radiusZ=21+tiers*3.1
    local y=5+tiers*2.65+4
    local p0=point(radiusX*math.cos(a0),y,edgeZ+endSide*radiusZ*math.sin(a0))
    local p1=point(radiusX*math.cos(a1),y,edgeZ+endSide*radiusZ*math.sin(a1))
    local cf=CFrame.lookAt((p0+p1)/2,p1)
    block("EndCanopy",Vector3.new(11,0.8,(p1-p0).Magnitude+0.5),cf,steel,Enum.Material.Metal)
    block("EndCanopyTrim",Vector3.new(0.4,0.45,(p1-p0).Magnitude),cf*CFrame.new(-4.8,0,0),color,Enum.Material.Metal)
   end
  end
 end
 -- The display sits above the goal and faces the player.
 block("ScoreboardFrame",Vector3.new(26,6.5,1.3),at(0,20,-68),steel,Enum.Material.Metal)
 sign(folder,at(0,20,-67.2),s.Name,string.upper(s.Club).."  /  ARENA",color,Vector3.new(25,6,0.6))
 for _,dx in ipairs({-11,11}) do
  block("ScoreboardMount",Vector3.new(0.9,8,1.1),at(dx,16,-68.3),steel,Enum.Material.Metal)
 end
 for side=-1,1,2 do
  for n=1,5 do
   local cf=at(side*(13.6+n*1.2),20,-67.2)
   block("ScoreboardPixels",Vector3.new(0.7,1.5,0.4),cf,n%2==0 and secondary or color,Enum.Material.Metal)
  end
 end

 -- Goal frame and side netting leave the launch corridor open.
 for _,dx in ipairs({-12,12}) do
  block("GoalPost",Vector3.new(0.55,12,0.55),at(dx,7,-44),white,Enum.Material.Metal)
  block("GoalDepth",Vector3.new(0.35,0.35,5),at(dx,12.7,-46.5),white,Enum.Material.Metal)
  for h=2,12,2 do
   block("NetCord",Vector3.new(0.08,0.08,5),at(dx,h,-46.5),white)
  end
 end
 block("GoalCrossbar",Vector3.new(24.5,0.55,0.55),at(0,12.7,-44),white,Enum.Material.Metal)
 for dx=-12,12,2 do
  block("BackNetVertical",Vector3.new(0.09,11,0.09),at(dx,7,-49),white)
 end
 for y=2,12,2 do
  block("BackNetHorizontal",Vector3.new(24,0.09,0.09),at(0,y,-49),white)
 end
 sign(folder,at(0,19,65),s.Name,string.upper(s.Club).."  /  KICK ACADEMY",color)
 for _,dx in ipairs({-37,37}) do
  for _,z in ipairs({-42,61}) do
   local height=29+index%4*3
   block("FloodlightMast",Vector3.new(1.1,height,1.1),at(dx,height/2,z),steel,Enum.Material.Metal)
   local head=block("Floodlight",Vector3.new(8,1.4,3),at(dx,height,z),white,Enum.Material.Neon)
   local light=Instance.new("PointLight"); light.Color=white; light.Brightness=1.5; light.Range=35; light.Parent=head
  end
 end
 -- Training stations with distinct targets and equipment.
 for slot,stat in ipairs(C.Training.Stats) do
  local dx=-24+(slot-1)*16
  block("TrainingDeck",Vector3.new(11,0.35,10),at(dx,1.2,40),steel,Enum.Material.Metal)
  block("DeckStripe",Vector3.new(10,0.08,0.5),at(dx,1.42,35.5),color,Enum.Material.Neon)
  block("TargetPost",Vector3.new(0.6,5,0.6),at(dx,4,43),white,Enum.Material.Metal)
  local target=block("Target",Vector3.new(1,5,5),at(dx,6,43)*CFrame.Angles(0,math.pi/2,0),color,Enum.Material.SmoothPlastic)
  target.Shape=Enum.PartType.Cylinder; target.CanQuery=true
  local prompt=Instance.new("ProximityPrompt")
  prompt.ActionText="Treinar"; prompt.ObjectText=({"Força","Potência","Precisão","Controle"})[slot]
  prompt.KeyboardKeyCode=Enum.KeyCode.R; prompt.MaxActivationDistance=10
  prompt:SetAttribute("TrainingStat",stat); prompt.Parent=target
 end
 -- Each venue has its own roof supports and entrance silhouette.
 local function beam(name,a,b,width,col)
  local delta=b-a
  if delta.Magnitude>0 then
   block(name,Vector3.new(width,width,delta.Magnitude),CFrame.lookAt((a+b)/2,b),col,Enum.Material.Metal)
  end
 end
 -- Architectural features inspired by each venue's silhouette.
 local trim=Color3.fromRGB(236,188,83)
 local function arc(name,radius,height,rise,z,width,col)
  local previous
  for n=0,16 do
   local a=n*math.pi/16
   local current=point(-radius*math.cos(a),height+rise*math.sin(a),z)
   if previous then beam(name,previous,current,width,col) end
   previous=current
  end
 end
 if index==1 then
  arc("AcademyArch",43,18,13,-73,0.9,color)
 elseif index==2 then
  for _,dx in ipairs({-40,40}) do
   beam("VilaTower",point(dx,8,-70),point(dx,34,-70),1.3,white)
   block("VilaFloodlight",Vector3.new(9,3,2),at(dx,35,-70),white,Enum.Material.Neon)
  end
  block("ClassicRoof",Vector3.new(72,1,12),at(0,24,-74),steel,Enum.Material.Metal)
 elseif index==3 then
  arc("MaracanaRing",50,20,10,-74,1.8,white)
  arc("MaracanaLight",50,18,10,-74,0.5,color)
 elseif index==4 or index==10 then
  for n=-5,5 do
   local tilt=(n%2==0 and 1 or -1)*0.42
   block("FacetedFacade",Vector3.new(7,10,2),at(n*8,24,-74)*CFrame.Angles(0,0,tilt),
    index==10 and Color3.fromRGB(220,59,117) or color,Enum.Material.Glass)
   beam("FacadeBrace",point(n*8-3,19,-72),point(n*8+3,29,-72),0.5,white)
  end
 elseif index==5 then
  for n=-5,5 do
   local dx=n*8
   beam("BernabeuRib",point(dx,14,-76),point(dx,35+math.cos(n*0.4)*3,-72),1.1,white)
  end
  arc("BernabeuCrown",45,33,6,-72,1.1,trim)
 elseif index==6 then
  for tier=0,3 do
   block("CampTerrace",Vector3.new(92-tier*4,1.2,9),at(0,18+tier*3.3,-72-tier*2),
    tier%2==0 and color or steel,Enum.Material.Metal)
  end
 elseif index==7 then
  for _,dx in ipairs({-42,-22,22,42}) do
   beam("EtihadMast",point(dx,12,-78),point(dx+5,38,-73),1.1,white)
   beam("EtihadCable",point(dx+5,38,-73),point(dx-9,22,-69),0.45,color)
  end
 elseif index==8 then
  beam("AnfieldGable",point(-46,23,-74),point(0,37,-74),1.5,white)
  beam("AnfieldGable",point(0,37,-74),point(46,23,-74),1.5,white)
  block("AnfieldFascia",Vector3.new(90,2,3),at(0,22,-72),color,Enum.Material.Metal)
 elseif index==9 then
  for n=-5,4 do
   beam("UnitedTruss",point(n*8,23,-72),point(n*8+4,31,-72),0.8,white)
   beam("UnitedTruss",point(n*8+4,31,-72),point(n*8+8,23,-72),0.8,color)
  end
 elseif index==11 then
  arc("ParisVault",48,20,15,-74,2,white)
  arc("ParisVaultLight",48,18,15,-74,0.6,color)
 elseif index==12 then
  for _,side in ipairs({-1,1}) do
   beam("JuventusWing",point(side*46,21,-74),point(side*15,35,-74),1.6,white)
   beam("JuventusWing",point(side*15,35,-74),point(0,24,-74),1.1,steel)
  end
 end
 -- Club-colored pennants on both sides of the launch portal.
 for _,side in ipairs({-1,1}) do
  for n=0,2 do
   local dx=side*(37+n*4)
   block("ClubBanner",Vector3.new(3.2,10,0.45),at(dx,17+n*1.5,-49-n*1.5),
    n%2==0 and color or secondary,Enum.Material.SmoothPlastic)
   block("BannerStripe",Vector3.new(3.25,1.1,0.5),at(dx,15+n*1.5,-49-n*1.5),
    n%2==0 and secondary or color,Enum.Material.Neon)
  end
 end
 if index>1 then
  for _,side in ipairs({-1,1}) do
   local dx=side*62
   if index==2 or index==7 then
    for z=-35,55,30 do
     beam("SailMast",point(dx,15,z),point(dx+side*8,37,z+9),1.1,white)
     beam("SailRib",point(dx+side*8,37,z+9),point(dx-side*13,24,z-8),0.65,color)
    end
   elseif index==3 or index==8 then
    for z=-38,58,16 do
     block("TerraceFin",Vector3.new(1.2,8,1.2),at(dx,25,z),color,Enum.Material.Metal)
    end
   elseif index==4 or index==10 then
    for z=-36,60,24 do
     beam("BowlArch",point(dx-side*12,23,z),point(dx,35,z),1.1,color)
     beam("BowlArch",point(dx,35,z),point(dx+side*9,23,z),1.1,white)
    end
   elseif index==5 or index==9 then
    for _,z in ipairs({-40,62}) do
     block("GateTower",Vector3.new(8,34,8),at(dx,17,z),steel,Enum.Material.Concrete)
     block("TowerCap",Vector3.new(10,1.2,10),at(dx,34,z),color,Enum.Material.Neon)
     block("TowerSpire",Vector3.new(1,7,1),at(dx,38,z),white,Enum.Material.Metal)
    end
   elseif index==6 or index==11 then
    for z=-36,60,12 do
     block("MosaicRib",Vector3.new(2,3,7),at(dx,28,z),
      z%24==0 and white or color,Enum.Material.Neon)
    end
   else
    for z=-36,60,24 do
     beam("DiagonalTruss",point(dx,20,z-8),point(dx,31,z+8),1.2,color)
    end
   end
  end
 end
 for _,side in ipairs({-1,1}) do
  for z=-34,54,22 do
   local ad=block("PitchAdvertising",Vector3.new(0.5,2.2,16),at(side*36,2.2,z),navy,Enum.Material.Metal)
   local surface=Instance.new("SurfaceGui")
   surface.Face=side==1 and Enum.NormalId.Left or Enum.NormalId.Right
   surface.CanvasSize=Vector2.new(800,110); surface.Parent=ad
   local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1
   text.Font=Enum.Font.GothamBlack; text.TextScaled=true; text.TextColor3=color
   local brands={"VÉRTICE SPORT","PULSO LAB","NEXO ARENA","ALTA LINHA"}
   text.Text=brands[(index+math.floor(z+34)/22-1)%#brands+1]; text.Parent=surface
   block("AdvertisingLight",Vector3.new(0.55,0.25,14),at(side*36,3.4,z),color,Enum.Material.Neon)
  end
 end
 for _,dx in ipairs({-31,31}) do
  block("FlagPole",Vector3.new(0.35,10,0.35),at(dx,6,60),white,Enum.Material.Metal)
  local flag=block("Flag",Vector3.new(5,3,0.15),at(dx+2.5,9,60),color)
  CollectionService:AddTag(flag,"VenueFlag")
 end
 -- The runway is continuous and flat. Markers indicate real horizontal distance.
 local length=C.World.RunwayLength
 local cursor=-47
 while cursor> -47-length do
  local seg=math.min(2000,cursor-(-47-length))
  local z=cursor-seg/2
  block("Runway",Vector3.new(66,2,seg),at(0,0,z),grass,Enum.Material.Grass,true)
  for _,dx in ipairs({-32,32}) do
   block("RunwayEdge",Vector3.new(0.45,0.07,seg),at(dx,1.05,z),color,Enum.Material.SmoothPlastic)
  end
  cursor-=seg
  if math.floor((-cursor)/2000)%10==0 then task.wait() end
 end
 local marks={100,250,500}
 for meters=1000,math.floor(length*C.MetersPerStud),1000 do table.insert(marks,meters) end
 for _,meters in ipairs(marks) do
  local z=12-meters/C.MetersPerStud
  block("DistanceMark",Vector3.new(64,0.05,0.55),at(0,1.06,z),white)
 end
 -- The route is a continuous, physical stadium district. Each milestone opens
 -- a named arena; its stands and banners continue until the next milestone.
 local route=Instance.new("Folder"); route.Name="StadiumRoute"; route.Parent=folder
 local function routeBlock(name,size,cf,col,mat)
  return part(route,name,size,cf,col,mat,false)
 end
 local function marker(i) return 12-C.Stadiums[i].Distance/C.MetersPerStud end
 local function routeSign(i,dx,y,z,rotation)
  local venue=C.Stadiums[i]
  sign(route,at(dx,y,z)*CFrame.Angles(0,rotation or 0,0),
   venue.Name,string.upper(venue.Club).."  /  ARENA",venue.Color)
 end
 -- Straight sections use long parts to keep the route inexpensive to render.
 local function corridor(i,nearZ,farZ)
  local venue=C.Stadiums[i]
  local col=venue.Color
  local cursor=nearZ
  local sections=0
  while cursor>farZ do
   local length=math.min(1900,cursor-farZ)
   local mid=cursor-length/2
   for _,side in ipairs({-1,1}) do
    -- Mown strips run the length of each terrace section.
    if side==1 then
     for stripe=-2,2 do
      routeBlock("RouteMowing",Vector3.new(12.8,0.035,length),at(stripe*12.8,1.025,mid),
       stripe%2==0 and Color3.fromRGB(43,134,75) or Color3.fromRGB(36,123,66),Enum.Material.Grass)
     end
    end
    for tier=0,2 do
     local dx=side*(40+tier*4)
     routeBlock("ContinuousTerrace",Vector3.new(10,2.1,length),at(dx,2+tier*3.2,mid),
      tier%2==0 and steel or navy,Enum.Material.Concrete)
     -- Leave a clear stair aisle through the center of each seating section.
     if length>20 then
      local seatLength=(length-5)/2
      for _,half in ipairs({-1,1}) do
       routeBlock("ContinuousSeats",Vector3.new(7,0.45,seatLength),
        at(dx,3.25+tier*3.2,mid+half*(seatLength/2+2.5)),
        tier==1 and col or Color3.fromRGB(47,66,90))
      end
      routeBlock("TerraceAisle",Vector3.new(8,0.55,4.7),at(dx,3.25+tier*3.2,mid),
       Color3.fromRGB(103,119,127),Enum.Material.Concrete)
     else
      routeBlock("ContinuousSeats",Vector3.new(7,0.45,length),at(dx,3.25+tier*3.2,mid),
       tier==1 and col or Color3.fromRGB(47,66,90))
     end
    end
    routeBlock("RouteCanopy",Vector3.new(17,1.1,length),at(side*50,13.2,mid),navy,Enum.Material.Metal)
    routeBlock("RouteRoofFascia",Vector3.new(0.5,0.8,length),at(side*42,12.65,mid),col,Enum.Material.Metal)
    if length>20 then
     routeBlock("CanopyColumn",Vector3.new(0.85,13,0.85),at(side*57,6.5,mid),steel,Enum.Material.Metal)
     local foot=point(side*57,7,mid)
     local top=point(side*43,12.7,mid)
     routeBlock("CanopyStrut",Vector3.new(0.55,0.55,(top-foot).Magnitude),
      CFrame.lookAt((foot+top)/2,top),steel,Enum.Material.Metal)
    end
   end
   cursor-=length
   sections+=1
   if sections%4==0 then task.wait() end
  end
  -- Repeated boards identify the active venue even between entrances.
  local z=nearZ-120
  local boards=0
  while z>farZ+30 do
   for _,side in ipairs({-1,1}) do
    routeSign(i,side*35.5,8,z,-side*math.pi/2)
    routeBlock("RouteSupport",Vector3.new(0.8,12,0.8),at(side*55,6,z),steel,Enum.Material.Metal)
   end
   z-=1400
   boards+=1
   if boards%16==0 then task.wait() end
  end
 end
 local function arena(i,z)
  local venue=C.Stadiums[i]
  local col=venue.Color
  local venueFolder=Instance.new("Folder")
  venueFolder.Name=string.format("%02d_%s",i,venue.Name)
  venueFolder:SetAttribute("StadiumIndex",i)
  venueFolder:SetAttribute("StadiumDistance",venue.Distance)
  venueFolder.Parent=route
  local function localBlock(name,size,cf,c,mat)
   return part(venueFolder,name,size,cf,c,mat,false)
  end
  -- Marked playing surfaces and open entrances make each milestone a real venue.
  localBlock("ArenaMidline",Vector3.new(64,0.05,0.3),at(0,1.09,z),white)
  for n=0,23 do
   local angle=n*math.pi/12
   local cf=at(math.cos(angle)*8,1.10,z+math.sin(angle)*8)*CFrame.Angles(0,-angle-math.pi/2,0)
   localBlock("ArenaCenterCircle",Vector3.new(2.1,0.05,0.22),cf,white)
  end
  for _,endSide in ipairs({-1,1}) do
   local endZ=z+endSide*84
   for _,side in ipairs({-1,1}) do
    localBlock("EntrancePylon",Vector3.new(2,19,2),at(side*33,9.5,endZ),steel,Enum.Material.Metal)
    localBlock("PylonLight",Vector3.new(0.5,17,2.1),at(side*31.8,9.5,endZ),col,Enum.Material.Neon)
    for tier=1,3 do
     localBlock("EndTerrace",Vector3.new(20,2.2,8),at(side*23,2+tier*3.2,endZ+endSide*tier*2),
      tier%2==0 and steel or navy,Enum.Material.Concrete)
     localBlock("EndTerraceSeats",Vector3.new(18,0.5,5),at(side*23,3.4+tier*3.2,endZ+endSide*tier*2),col)
    end
   end
   localBlock("EntranceLintel",Vector3.new(68,1.2,2),at(0,19,endZ),navy,Enum.Material.Metal)
   sign(venueFolder,at(0,23,endZ+0.8),venue.Name,string.upper(venue.Club),col,Vector3.new(20,5,0.6))
  end
  -- Open ends preserve the flight corridor. Curved side stands give each
  -- milestone an identifiable silhouette without obstructing the ball.
  for _,side in ipairs({-1,1}) do
   for section=0,5 do
    local z0=z+90-section*30
    local z1=z0-30
    local zm=(z0+z1)/2
    local a=(section+0.5)/6*math.pi
    local swell=math.sin(a)
    for tier=0,2 do
     local dx=side*(38+tier*4+3*swell)
     local y=2+tier*3.4
     local cf=at(dx,y,zm)*CFrame.Angles(0,side*math.cos(a)*0.10,0)
     localBlock("BowlTier",Vector3.new(11,2.2,30.5),cf,tier%2==0 and steel or navy,Enum.Material.Concrete)
     localBlock("ClubSeats",Vector3.new(7.5,0.55,27),cf*CFrame.new(-side*0.6,1.4,0),
      (section+i+tier)%3==0 and white or col,Enum.Material.SmoothPlastic)
    end
    local roof=at(side*(50+3*swell),14+2*math.sin(a)+i%3,zm)
     *CFrame.Angles(0,side*math.cos(a)*0.10,side*(0.06+(i%4)*0.025))
    localBlock("SignatureCanopy",Vector3.new(18,1,30.8),roof,i%2==0 and steel or navy,Enum.Material.Metal)
    localBlock("CanopyLight",Vector3.new(0.5,0.45,28.8),roof*CFrame.new(-side*8.5,-0.45,0),col,Enum.Material.Neon)
    if (section+i)%3==0 then
     local h=5+(i%4)*1.5
     localBlock("RoofFin",Vector3.new(1.1,h,3),roof*CFrame.new(side*5,h/2,0)
      *CFrame.Angles(0,0,side*0.15),col,Enum.Material.Metal)
    end
   end
   -- Boards face the incoming ball and repeat on both inner stands.
   sign(venueFolder,at(side*22,16,z+72),venue.Name,string.upper(venue.Club).."  /  ARENA",col)
   sign(venueFolder,at(side*35,9,z)*CFrame.Angles(0,-side*math.pi/2,0),
    venue.Name,string.upper(venue.Club),col)
  end
 end
 local endZ=-47-length
 local firstBoundary=math.max(endZ,marker(2)+90)
 if #C.Stadiums==1 then
  corridor(1,-90,endZ)
 else
  corridor(1,-90,firstBoundary)
  for i=2,#C.Stadiums do
   local z=marker(i)
   if z-90>=endZ then
    arena(i,z)
    local nextBoundary=i<#C.Stadiums and math.max(endZ,marker(i+1)+90) or endZ
    corridor(i,z-90,nextBoundary)
   end
  end
 end
 world:SetAttribute("RouteReady_"..index,true)
 task.wait()
end
print("[FootballWorld] Venues ready")

