local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Ballistics=require(script.Parent.Ballistics)
local S = {}
local config, data, feedback
local balls, flights, charges, venues, lastKick = {}, {}, {}, {}, {}
local RUN_DURATION=1.25
local function now() return Workspace:GetServerTimeNow() end
local function origin(player)
 return ((venues[player] or 1)-1)*config.World.Spacing
end
local function station(player)
 return Vector3.new(origin(player)+(player.UserId%5-2)*1.8,config.World.BallY,12)
end
local function routeReady(index)
 local world=Workspace:FindFirstChild("FootballWorld")
 return world and world:GetAttribute("RouteReady_"..index)==true
end
local function reset(player)
 local ball=balls[player]
 if not ball or not ball.Parent then
  ball=Instance.new("Part")
  ball.Name="KickBall_"..player.UserId
  ball.Shape=Enum.PartType.Ball
  ball.Size=Vector3.new(2.2,2.2,2.2)
  ball.Color=Color3.fromRGB(248,248,239)
  ball.Material=Enum.Material.SmoothPlastic
  ball.Anchored=true
  ball.CanCollide=false
  ball.CanTouch=false
  ball.Parent=Workspace
  for n=0,9 do
   local y=1-2*(n+0.5)/10
   local a=n*math.pi*(3-math.sqrt(5))
   local radial=Vector3.new(math.sqrt(1-y*y)*math.cos(a),y,math.sqrt(1-y*y)*math.sin(a))
   local panel=Instance.new("Part")
   panel.Name="BallPanel"; panel.Shape=Enum.PartType.Ball
   panel.Size=Vector3.new(0.73,0.73,0.16)
   panel.Color=Color3.fromRGB(24,40,57); panel.Material=Enum.Material.SmoothPlastic
   panel.CanCollide=false; panel.CanTouch=false; panel.CanQuery=false; panel.Massless=true
   panel.CFrame=CFrame.lookAt(radial*1.07,radial*2)
   panel.Parent=ball
   local weld=Instance.new("WeldConstraint"); weld.Part0=ball; weld.Part1=panel; weld.Parent=panel
  end
  local top=Instance.new("Attachment"); top.Position=Vector3.new(0,0.7,0); top.Parent=ball
  local bottom=Instance.new("Attachment"); bottom.Position=Vector3.new(0,-0.7,0); bottom.Parent=ball
  local trail=Instance.new("Trail"); trail.Attachment0=top; trail.Attachment1=bottom
  trail.Color=ColorSequence.new(Color3.fromRGB(185,255,75),Color3.fromRGB(45,140,255))
  trail.Lifetime=0.22; trail.Enabled=false; trail.Parent=ball
  local light=Instance.new("PointLight")
  light.Color=Color3.fromRGB(170,220,255); light.Brightness=0.5; light.Range=7; light.Parent=ball
  balls[player]=ball
 end
 ball.CFrame=CFrame.new(station(player))
 local trail=ball:FindFirstChildOfClass("Trail")
 if trail then trail.Enabled=false end
 return ball
end
function S.Visit(player,index)
 local p=data.Get(player)
 if not p or type(index)~="number" or index%1~=0 or index<1 or index>#config.Stadiums then return end
 if flights[player] then return end
 if not routeReady(index) then
  feedback:FireClient(player,"Message","Estádio carregando. Tente novamente em instantes.")
  return
 end
 venues[player]=index
 charges[player]=nil
 local char=player.Character
 if char then char:PivotTo(CFrame.new(origin(player),5,30)) end
 reset(player)
 player:SetAttribute("Venue",index)
 feedback:FireClient(player,"Venue",index)
end
local function prepare(player)
 if not data.Get(player) then
  feedback:FireClient(player,"Message","Carregando perfil. Tente novamente em instantes.")
  return false
 end
 if flights[player] then return false end
 if not routeReady(venues[player] or 1) then
  feedback:FireClient(player,"Message","Carregando a rota dos estádios...")
  return false
 end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not humanoid or humanoid.Health<=0 then return false end
 local spot=station(player)
 local target=Vector3.new(spot.X,4.2,spot.Z+13)
 character:PivotTo(CFrame.lookAt(target,Vector3.new(spot.X,4.2,spot.Z)))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
 reset(player)
 return true
end
function S.Begin(player)
 if not prepare(player) then return end
 charges[player]=now()
 feedback:FireClient(player,"Charge",charges[player])
end
function S.Tap(player,aim)
 if not prepare(player) then return end
 charges[player]=now()-1.2*0.84
 S.Release(player,aim)
end
function S.Release(player,aim)
 local start=charges[player]; charges[player]=nil
 if flights[player] then return end
 if not start then S.Tap(player,aim); return end
 local t=now()
 if lastKick[player] and t-lastKick[player]<config.Kick.Cooldown then return end
 local p=data.Get(player)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not p or not root then return end
 if (root.Position-station(player)).Magnitude>30 and not prepare(player) then return end
 lastKick[player]=t
 local duration=math.max(0,t-start)
 local phase=(duration/1.2)%2
 local charge=phase<=1 and phase or 2-phase
 -- A short tap is the accessible instant-shot input.
 if duration<0.16 then charge=0.84 end
 local equippedStadium,equippedRarity=p.Equipped:match("^(%d+):(%d+)$")
 local equipped=config.Card(tonumber(equippedStadium) or 1,tonumber(equippedRarity) or 1)
 local tolerance=0.08+0.002*p.Upgrades.Precision+0.001*p.Stats.Precision+equipped.Precision*0.0003
 local perfect=math.abs(charge-0.84)<=math.min(tolerance,0.22)
 local mythic=tonumber(equippedRarity)==6
 local timing=0.35+0.65*charge+(perfect and (mythic and 0.20 or 0.12) or 0)
 local stadium,rarity=p.Equipped:match("^(%d+):(%d+)$")
 local card=config.Card(tonumber(stadium) or 1,tonumber(rarity) or 1)
 local cardLevel=p.CardLevels[p.Equipped] or 1
 local speed=(config.Kick.BaseSpeed+p.Stats.Strength*config.Kick.StrengthScale
  +p.Stats.Power*0.5+p.Upgrades.Strength*18+p.Upgrades.Power*22+p.Upgrades.Speed*12+card.Strength*0.4)*timing*card.Multiplier*(1+0.04*(cardLevel-1))
 speed=math.min(speed,config.Kick.MaxSpeed)
 local side=type(aim)=="number" and aim==aim and math.clamp(aim,-1,1) or 0
 local stability=1/(1+0.015*p.Upgrades.Control+0.002*p.Stats.Control+card.Control*0.001)
 local lateral=side*0.22*stability
 local direction=Vector3.new(lateral,0,-1).Unit
 local ball=reset(player)
 local pos=station(player)
 local trail=ball:FindFirstChildOfClass("Trail")
 if trail then
  trail.Enabled=false
  local r=config.Rarities[tonumber(equippedRarity) or 1]
  trail.Color=ColorSequence.new(r.Color,Color3.fromRGB(45,140,255))
 end
 local velocity=direction*speed+Vector3.new(0,speed*0.28,0)
 local flight={Ball=ball, Pos=pos, Start=pos, Velocity=velocity, Elapsed=0, Roll=0, X=origin(player), Armed=false}
 flights[player]=flight
 local character=player.Character
 local startPos=Vector3.new(pos.X,4.2,pos.Z+13)
 local endPos=Vector3.new(pos.X+0.35,4.2,pos.Z+2.1)
 local pivotOffset=root.CFrame:ToObjectSpace(character:GetPivot())
 local wasAnchored=root.Anchored
 root.Anchored=true
 local runStart=now()
 feedback:FireClient(player,"RunUp",pos,runStart,RUN_DURATION)
 feedback:FireAllClients("KickVisual",player.UserId,pos,runStart,RUN_DURATION)
 task.spawn(function()
  while flights[player]==flight and character.Parent and root.Parent and player.Parent do
   local u=math.clamp((now()-runStart)/RUN_DURATION,0,1)
   local eased=u*u*(3-2*u)
   local at=startPos:Lerp(endPos,eased)
   local bounce=math.abs(math.sin(u*math.pi*6))*0.13*math.sin(u*math.pi)
   at+=Vector3.new(0,bounce,0)
   character:PivotTo(CFrame.lookAt(at,at+Vector3.new(0,0,-1))*pivotOffset)
   if u>=1 then break end
   RunService.Heartbeat:Wait()
  end
  if root.Parent then root.Anchored=wasAnchored end
  if flights[player]~=flight then return end
  if not player.Parent or not ball.Parent or not character.Parent then
   flights[player]=nil
   return
  end
  if trail then trail.Enabled=true end
  flight.Armed=true
  feedback:FireClient(player,"Flight",ball.Name,perfect,pos,{Velocity=velocity,StartTime=now(),Center=origin(player)})
 end)
end
local function landingVenue(meters)
 local index=1
 for i,stadium in ipairs(config.Stadiums) do
  -- The named bowl begins 90 studs before its center marker.
  if stadium.Distance-90*config.MetersPerStud>meters then break end
  index=i
 end
 return index
end
local function finishFlight(player,flight,meters)
 if flights[player]~=flight or not player.Parent then return end
 flights[player]=nil
 local reward,unlocked=data.FinishKick(player,meters)
 -- Keep the ball at the landing point until the next explicit prepare/visit.
 -- Resetting here made the ball jump back to the launch pad during the reveal.
 feedback:FireClient(player,"Result",math.floor(meters),reward or 0,unlocked or {},
  flight.LandingIndex or landingVenue(meters))
end
function S.Init(c,d,f)
 config,data,feedback=c,d,f
 local function bind(player)
  venues[player]=1
  player:SetAttribute("Venue",1)
  player.CharacterAdded:Connect(function(character)
   flights[player]=nil; charges[player]=nil; reset(player)
   if (venues[player] or 1)>1 then
    task.defer(function()
     local root=character:WaitForChild("HumanoidRootPart",10)
     if root and character.Parent then character:PivotTo(CFrame.new(origin(player),5,30)) end
    end)
   end
  end)
  if player.Character then reset(player) end
 end
 Players.PlayerAdded:Connect(bind)
 Players.PlayerRemoving:Connect(function(p)
  if balls[p] then balls[p]:Destroy() end
  balls[p],flights[p],charges[p],venues[p],lastKick[p]=nil,nil,nil,nil,nil
 end)
 for _,p in ipairs(Players:GetPlayers()) do bind(p) end
 RunService.Heartbeat:Connect(function(dt)
  for player,flight in pairs(flights) do
   if not flight.Armed or flight.Hold then continue end
   local remaining=math.min(dt,0.2)
   local done=false
   while remaining>0 and not done do
    local step=math.min(remaining,1/60)
    remaining-=step
    flight.Elapsed+=step
    local previous=flight.Pos
    local pos,v=Ballistics.Step(flight.Pos,flight.Velocity,step,flight.X,config)
    if not flight.Landed and previous.Y>config.World.BallY+0.01 and pos.Y<=config.World.BallY+0.01 then
     flight.Landed=true
     local dxz=Vector3.new(pos.X-flight.Start.X,0,pos.Z-flight.Start.Z)
     flight.LandingIndex=landingVenue(dxz.Magnitude*config.MetersPerStud)
     feedback:FireClient(player,"Landing",pos,now(),flight.LandingIndex)
    end
    flight.Pos,flight.Velocity=pos,v
    done=flight.Elapsed>=config.Kick.MaxSeconds or pos.Z<12-config.World.RunwayLength+30
     or flight.Landed==true
     or (Vector3.new(v.X,0,v.Z).Magnitude<2 and pos.Y<=config.World.BallY+0.01)
   end
   local pos=flight.Pos
   flight.Ball.CFrame=CFrame.new(pos)*CFrame.Angles(flight.Elapsed*7,0,0)
   local delta=Vector3.new(pos.X-flight.Start.X,0,pos.Z-flight.Start.Z)
   local meters=delta.Magnitude*config.MetersPerStud
   player:SetAttribute("FlightMeters",math.floor(meters))
   if not done and flight.Elapsed>=(flight.NextSync or 0.25) then
    flight.NextSync=flight.Elapsed+0.25
    feedback:FireClient(player,"FlightSync",pos,flight.Velocity,now())
   end
   if done then
    if flight.Landed then
     flight.Hold=true
     task.delay(2.15,function() finishFlight(player,flight,meters) end)
    else finishFlight(player,flight,meters) end
   end
  end
 end)
end
return S
