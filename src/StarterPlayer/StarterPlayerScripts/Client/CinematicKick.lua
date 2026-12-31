local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Lighting=game:GetService("Lighting")
local WS=game:GetService("Workspace")
local Players=game:GetService("Players")
local Motion=require(game:GetService("ReplicatedStorage").Shared.FlightMotion)
local M={}
local names={
 RH="RightHip",LH="LeftHip",RK="RightKnee",LK="LeftKnee",
 RA="RightAnkle",LA="LeftAnkle",RS="RightShoulder",LS="LeftShoulder",
 RE="RightElbow",LE="LeftElbow",W="Waist",R="Root",N="Neck"
}
local aliases={RH="Right Hip",LH="Left Hip",RS="Right Shoulder",LS="Left Shoulder",R="RootJoint"}
local rest={}
local wind={RH=-66,LH=13,RK=-35,LK=-12,RS=50,LS=-52,RE=18,LE=15,W=-15,R=10,N=-8}
local contact={RH=94,LH=-12,RK=-9,LK=-16,RA=22,RS=-62,LS=48,RE=13,LE=22,W=22,R=-13,N=-9}
local followPose={RH=66,LH=-17,RK=-20,LK=-20,RA=12,RS=-42,LS=35,RE=18,LE=18,W=14,R=-9,N=-4}
local balance={RH=17,LH=-8,RK=-22,LK=-14,RS=-15,LS=18,W=4,R=2}
local rigs=setmetatable({},{__mode="k"})
local function findRig(char)
 if not char then return end
 if rigs[char] then return rigs[char] end
 local r={joints={}}
 local motors={}
 for _,obj in ipairs(char:GetDescendants()) do
  if obj:IsA("Motor6D") then motors[obj.Name]=obj end
 end
 for key,name in pairs(names) do
  local j=motors[name] or motors[aliases[key] or ""]
  if j then r.joints[key]={motor=j,base=j.C0,angle=0} end
 end
 if not (r.joints.RH and r.joints.LH and r.joints.RS and r.joints.LS) then return end
 rigs[char]=r
 return r
end
local function lock(char,r)
 if r.locked then return end
 r.locked=true
 if char==Players.LocalPlayer.Character then
  local animate=char:FindFirstChild("Animate")
  if animate and animate:IsA("LocalScript") then
   r.animate=animate; r.wasDisabled=animate.Disabled; animate.Disabled=true
  end
  local hum=char:FindFirstChildOfClass("Humanoid")
  local animator=hum and hum:FindFirstChildOfClass("Animator")
  if animator then
   for _,track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0.08) end
  end
 end
end
local function restore(r)
 if not r then return end
 for _,j in pairs(r.joints) do
  if j.motor.Parent then j.motor.C0=j.base; j.motor.Transform=CFrame.identity end
 end
 if r.animate and r.animate.Parent then r.animate.Disabled=r.wasDisabled end
 r.locked=false; r.animate=nil; r.mode=nil
end
local function smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function pose(r,a,b,t)
 local u=smooth(t)
 for key,j in pairs(r.joints) do
  if j.motor.Parent then
   local angle=(a[key] or 0)*(1-u)+(b[key] or 0)*u
   j.angle=angle
   -- Rotate in the parent limb's frame so R15 attachment orientations are respected.
   j.motor.C0=CFrame.new(j.base.Position)*CFrame.Angles(math.rad(angle),0,0)*j.base.Rotation
   j.motor.Transform=CFrame.identity
  end
 end
end
function M.Charge(char)
 -- Charging uses the HUD. Keep normal movement active until the server starts the run.
end
function M.RunUp(char,startTime,duration)
 local r=findRig(char)
 if not r then
  task.spawn(function()
   local deadline=WS:GetServerTimeNow()+0.5
   repeat
    Run.Heartbeat:Wait()
    if not char or not char.Parent then return end
    r=findRig(char)
   until r or WS:GetServerTimeNow()>deadline
   if r then lock(char,r); r.mode="run"; r.started=startTime; r.duration=duration end
  end)
  return
 end
 lock(char,r); r.mode="run"; r.started=startTime; r.duration=duration
end
function M.Cancel(char)
 local r=rigs[char]
 if r then restore(r); rigs[char]=nil end
end
Run.PreSimulation:Connect(function()
 for char,r in pairs(rigs) do
  if not char.Parent then restore(r); rigs[char]=nil
  elseif r.mode=="charge" then
   pose(r,rest,{RH=-12,LH=8,RS=10,LS=-10,W=-5},(os.clock()-r.started)/0.3)
  elseif r.mode=="run" then
   local t=WS:GetServerTimeNow()-r.started
   local contactTime=r.duration
   local plantTime=contactTime-0.32
   if t<plantTime then
    local u=math.clamp(t/plantTime,0,1)
    local e=math.min(1,u*10,(1-u)*12)
    local phase=u*math.pi*6
    local s=math.sin(phase)
    local gait={RH=55*s*e,LH=-55*s*e,RK=-52*math.max(0,-s)*e,LK=-52*math.max(0,s)*e,
     RS=-48*s*e,LS=48*s*e,RE=23*e,LE=23*e,W=-13*e,R=8*e,RA=-9*e,LA=-9*e}
    pose(r,gait,gait,1)
   elseif t<contactTime-0.10 then pose(r,rest,wind,(t-plantTime)/0.22)
   elseif t<contactTime then pose(r,wind,contact,(t-contactTime+0.10)/0.10)
   elseif t<contactTime+0.20 then pose(r,contact,followPose,(t-contactTime)/0.20)
   elseif t<contactTime+0.43 then pose(r,followPose,balance,(t-contactTime-0.20)/0.23)
   elseif t<contactTime+0.75 then pose(r,balance,rest,(t-contactTime-0.43)/0.32)
   else restore(r) end
  end
 end
end)
local function tween(o,d,props,style)
 Tween:Create(o,TweenInfo.new(d,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local cyan=Color3.fromRGB(55,215,255)
local gold=Color3.fromRGB(255,199,76)
local lime=Color3.fromRGB(187,255,74)
local function effectPart(parent,size,cf,col)
 local p=Instance.new("Part")
 p.Size=size; p.CFrame=cf; p.Color=col; p.Material=Enum.Material.Neon
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent
 return p
end
local function ringEffect(parent,center,u,v,radius,col,duration,count)
 local normal=u:Cross(v).Unit
 for n=0,count-1 do
  local angle=(n+0.5)*math.pi*2/count
  local radial=u*math.cos(angle)+v*math.sin(angle)
  local tangent=-u*math.sin(angle)+v*math.cos(angle)
  local from=center+radial
  local dest=center+radial*radius
  local p=effectPart(parent,Vector3.new(0.09,0.09,2*math.sin(math.pi/count)*0.82),
   CFrame.lookAt(from,from+tangent,normal),col)
  p.Transparency=0.18
  tween(p,duration,{
   CFrame=CFrame.lookAt(dest,dest+tangent,normal),
   Size=Vector3.new(0.04,0.04,2*radius*math.sin(math.pi/count)*0.82),Transparency=1
  })
 end
end
function M.Impact(pos)
 local folder=Instance.new("Folder"); folder.Name="KickImpact"; folder.Parent=WS
 Debris:AddItem(folder,1.5)
 ringEffect(folder,pos,Vector3.xAxis,Vector3.yAxis,4,lime,0.4,20)
 ringEffect(folder,pos,Vector3.xAxis,Vector3.yAxis,6,cyan,0.55,20)
 local light=Instance.new("PointLight"); light.Color=cyan; light.Brightness=7; light.Range=18
 local holder=effectPart(folder,Vector3.one*0.1,CFrame.new(pos),cyan); holder.Transparency=1
 light.Parent=holder; tween(light,0.35,{Brightness=0})
end
local landingFolder,landingAt,landingPos,ghost
local function landingArena(folder,pos,venue)
 local accent=venue and venue.Color or cyan
 local steel=Color3.fromRGB(24,38,66)
 local pale=Color3.fromRGB(187,211,234)
 local function point(a,rx,rz,y)
  return Vector3.new(pos.X+math.cos(a)*rx,y,pos.Z+math.sin(a)*rz)
 end
 local function block(size,cf,col,mat)
  local p=effectPart(folder,size,cf,col)
  p.Material=mat or Enum.Material.SmoothPlastic
  return p
 end
 for n=0,15 do
  local a=n*math.pi*2/16
  local b=(n+1)*math.pi*2/16
  for tier=0,2 do
   local p=point(a,35+tier*3,43+tier*3,2+tier*2.2)
   local q=point(b,35+tier*3,43+tier*3,2+tier*2.2)
   local mid=(p+q)/2
   local cf=CFrame.lookAt(mid,q)
   block(Vector3.new(4,2.1,(q-p).Magnitude+0.15),cf,tier%2==0 and steel or pale,Enum.Material.Concrete)
   block(Vector3.new(3.6,0.45,(q-p).Magnitude*0.87),cf*CFrame.new(0,1.3,0),
    n%4==0 and pale or accent)
  end
  if n%2==0 then
   local p=point(a,42,50,10)
   block(Vector3.new(0.65,10,0.65),CFrame.new(p),steel,Enum.Material.Metal)
   block(Vector3.new(5,0.75,2),CFrame.new(p+Vector3.new(0,5,0)),pale,Enum.Material.Neon)
  end
 end
 local at=Vector3.new(pos.X,13,pos.Z-49)
 local board=block(Vector3.new(24,6,1),CFrame.lookAt(at,Vector3.new(pos.X,13,pos.Z)),steel,Enum.Material.Metal)
 local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Front; gui.LightInfluence=0
 gui.CanvasSize=Vector2.new(720,180); gui.Parent=board
 local title=Instance.new("TextLabel"); title.BackgroundTransparency=1; title.Size=UDim2.fromScale(1,1)
 title.Font=Enum.Font.GothamBlack; title.TextScaled=true; title.TextColor3=accent
 title.Text=venue and venue.Name or "ARENA"; title.Parent=gui
end
function M.Landing(pos,ball,venue)
 if typeof(pos)~="Vector3" then return end
 local folder=Instance.new("Folder"); folder.Name="LandingShow"; folder.Parent=WS
 landingFolder=folder; Debris:AddItem(folder,4)
 landingArena(folder,pos,venue)
 if ball then
  ghost=ball:Clone(); ghost.Name="LandingBall"; ghost.Parent=folder; ghost.CFrame=CFrame.new(pos)
  for _,v in ipairs(ghost:GetDescendants()) do if v:IsA("Trail") then v.Enabled=false end end
 end
 for i=1,2 do
  ringEffect(folder,Vector3.new(pos.X,1.12+i*0.04,pos.Z),
   Vector3.xAxis,Vector3.zAxis,4+i*4,i%2==0 and gold or cyan,0.6+i*0.22,20)
 end
 local column=effectPart(folder,Vector3.new(0.3,0.3,0.3),CFrame.new(pos),gold)
 column.Shape=Enum.PartType.Cylinder
 column.CFrame=CFrame.new(pos+Vector3.new(0,5,0))*CFrame.Angles(0,0,math.pi/2)
 column.Size=Vector3.new(10,1.2,1.2); column.Transparency=0.55
 tween(column,0.85,{Size=Vector3.new(25,0.1,0.1),Transparency=1})
 for i=1,8 do
  local a=i*math.pi*2/8
  local dir=Vector3.new(math.cos(a),0,math.sin(a))
  local p=effectPart(folder,Vector3.new(0.15,0.12,2.5),
   CFrame.lookAt(pos+dir*3+Vector3.new(0,-1,0),pos+dir*4+Vector3.new(0,-1,0)),i%2==0 and gold or cyan)
  tween(p,0.8,{Position=pos+dir*13+Vector3.new(0,-1,0),Transparency=1})
 end
 local rng=Random.new(441)
 for i=1,24 do
  local a=i*math.pi*2/24
  local dir=Vector3.new(math.cos(a),0,math.sin(a))
  local p=effectPart(folder,Vector3.new(0.12,0.12,rng:NextNumber(0.5,1.8)),CFrame.lookAt(pos,pos+dir),i%3==0 and gold or cyan)
  local dest=pos+dir*rng:NextNumber(5,17)+Vector3.new(0,rng:NextNumber(2,10),0)
  tween(p,rng:NextNumber(0.45,1.2),{Position=dest,Transparency=1})
 end
 local light=Instance.new("PointLight"); light.Color=gold; light.Brightness=12; light.Range=30
 local holder=effectPart(folder,Vector3.one*0.1,CFrame.new(pos+Vector3.new(0,2,0)),gold)
 holder.Transparency=1; light.Parent=holder; tween(light,0.8,{Brightness=0})
 local grade=Instance.new("ColorCorrectionEffect"); grade.Contrast=0.22; grade.Saturation=0.25; grade.Parent=Lighting
 tween(grade,1.1,{Contrast=0,Saturation=0}); Debris:AddItem(grade,1.2)
 landingPos=pos; landingAt=os.clock()
end
local cam,priorType,priorSubject,priorFov,mode,proxy,hidden,flightBall
local pendingSync
local binding="FootballCinematicCamera"
function M.GetFlightBall() return proxy end
function M.SyncFlight(pos,velocity,time)
 if mode=="flight" then pendingSync={pos=pos,velocity=velocity,time=time} end
end
function M.StopCamera()
 Run:UnbindFromRenderStep(binding)
 if cam then
  cam.CameraType=priorType or Enum.CameraType.Custom
  cam.CameraSubject=priorSubject
  cam.FieldOfView=priorFov or 70
 end
 if hidden then for part,value in pairs(hidden) do if part.Parent then part.LocalTransparencyModifier=value end end end
 if proxy then proxy:Destroy() end
 cam,mode,proxy,hidden,flightBall=nil,nil,nil,nil,nil
 pendingSync=nil
 landingAt,landingPos,ghost,landingFolder=nil,nil,nil,nil
end
local function acquire(kind)
 if kind=="flight" and mode=="run" and cam then
  Run:UnbindFromRenderStep(binding)
  mode=kind
  return true
 end
 M.StopCamera()
 cam=WS.CurrentCamera
 if not cam then return false end
 priorType,priorSubject,priorFov=cam.CameraType,cam.CameraSubject,cam.FieldOfView
 mode=kind; cam.CameraType=Enum.CameraType.Scriptable
 return true
end
function M.RunCamera(char,ballPos,startTime,duration)
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root or not acquire("run") then return false end
 local initial=cam.CFrame
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function()
  local age=WS:GetServerTimeNow()-startTime
  if not root.Parent or age>duration+1.5 then M.StopCamera(); return end
  local u=math.clamp(age/duration,0,1)
  local blend=smooth(math.min(1,u*5))
  local offset=Vector3.new(7-2*u,2.2-0.7*u,6-2*u)
  local eased=u*u*(3-2*u)
  local predicted=Vector3.new(ballPos.X+0.35*eased,4.2,ballPos.Z+13-10.9*eased)
  local focus=predicted:Lerp(ballPos,0.30)
  local target=CFrame.lookAt(predicted+offset,focus)
  cam.CFrame=initial:Lerp(target,blend)
  cam.FieldOfView=priorFov+(57-priorFov)*blend
  -- Keep the final run frame until the flight event takes over.
 end)
 return true
end
local function fallbackBall(pos)
 local ball=Instance.new("Part"); ball.Shape=Enum.PartType.Ball; ball.Size=Vector3.one*2.2
 ball.Color=Color3.fromRGB(248,248,239); ball.Anchored=true
 ball.CanCollide=false; ball.CanTouch=false; ball.CanQuery=false; ball.CFrame=CFrame.new(pos)
 for n=0,9 do
  local y=1-2*(n+0.5)/10
  local a=n*math.pi*(3-math.sqrt(5))
  local dir=Vector3.new(math.sqrt(1-y*y)*math.cos(a),y,math.sqrt(1-y*y)*math.sin(a))
  local panel=Instance.new("Part"); panel.Shape=Enum.PartType.Ball
  panel.Size=Vector3.new(0.73,0.73,0.16); panel.Color=Color3.fromRGB(24,40,57)
  panel.CanCollide=false; panel.CanTouch=false; panel.CanQuery=false; panel.Massless=true
  panel.CFrame=CFrame.lookAt(pos+dir*1.07,pos+dir*2); panel.Parent=ball
  local weld=Instance.new("WeldConstraint"); weld.Part0=ball; weld.Part1=panel; weld.Parent=panel
 end
 local a=Instance.new("Attachment"); a.Position=Vector3.new(0,0.7,0); a.Parent=ball
 local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-0.7,0); b.Parent=ball
 local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b
 trail.Color=ColorSequence.new(lime,cyan); trail.Lifetime=0.22; trail.Parent=ball
 return ball
end
function M.Follow(ball,char,impact,info,config)
 if (not ball and not (impact and info)) or not acquire("flight") then return false end
 flightBall=ball
 hidden={}
 local function hide(p)
  if p:IsA("BasePart") then hidden[p]=p.LocalTransparencyModifier; p.LocalTransparencyModifier=1 end
 end
 proxy=ball and ball:Clone() or fallbackBall(impact)
 proxy.Name="LocalFlightBall"; proxy.Parent=WS
 local trail=proxy:FindFirstChildOfClass("Trail")
 if trail then trail.Enabled=true end
 if ball then
  hide(ball); for _,p in ipairs(ball:GetDescendants()) do hide(p) end
 end
 local pos=impact or ball.Position
 local velocity=info and info.Velocity
 local start=info and info.StartTime
 local spinStart=start
 local center=info and info.Center
 local elapsed=0
 local correction=Vector3.zero
 local initialOffset=cam.CFrame.Position-(impact or ball.Position)
 if initialOffset.Magnitude>18 then initialOffset=Vector3.new(6,3,12) end
 M.Impact(pos)
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function(dt)
  if not proxy or not proxy.Parent or not cam then M.StopCamera(); return end
  local synced=false
  if pendingSync then
   pos=pendingSync.pos; velocity=pendingSync.velocity; start=pendingSync.time
   elapsed=0; pendingSync=nil; synced=true
  end
  local age=start and math.max(0,WS:GetServerTimeNow()-start) or elapsed+dt
  local shotAge=spinStart and math.max(0,WS:GetServerTimeNow()-spinStart) or age
  if velocity and center and config then
   local step=1/60
   local count=0
   while elapsed+step<=age and count<240 do
    pos,velocity=Motion.Step(pos,velocity,step,center,config)
    elapsed+=step; count+=1
   end
   local rem=math.clamp(age-elapsed,0,step)
   local renderPos=Motion.Step(pos,velocity,rem,center,config)
   if synced then correction=proxy.Position-renderPos end
   correction*=math.exp(-dt*22)
   proxy.CFrame=CFrame.new(renderPos+correction)*CFrame.Angles(shotAge*7,0,0)
  else
   elapsed=age
   if ball then proxy.CFrame=ball.CFrame end
  end
  local p=proxy.Position
  local blend=smooth(shotAge/0.22)
  local offset=initialOffset:Lerp(Vector3.new(6,3,12),blend)
  local desired=CFrame.lookAt(p+offset,p+Vector3.new(0,0,-2))
  if landingAt and landingPos then
   local t=os.clock()-landingAt
   if t<1.95 then
    local a=0.4+t*2.1
    local focus=landingPos+Vector3.new(0,math.sin(math.min(t/0.75,1)*math.pi)*3,0)
    if ghost and ghost.Parent then ghost.CFrame=CFrame.new(focus)*CFrame.Angles(t*3,0,0) end
    desired=CFrame.lookAt(landingPos+Vector3.new(math.cos(a)*12,4+t*2,math.sin(a)*12),focus)
    cam.FieldOfView=59
   else
    landingAt=nil; landingPos=nil; ghost=nil
   end
  end
  cam.CFrame=desired
  if not landingAt then cam.FieldOfView=priorFov+(59-priorFov)*math.exp(-shotAge*2) end
 end)
 return true
end
return M
