local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Lighting=game:GetService("Lighting")
local WS=game:GetService("Workspace")
local Players=game:GetService("Players")
local Motion=require(game:GetService("ReplicatedStorage").Shared.FlightMotion)
local M={}
local Avatar=require(script.Parent.AvatarKickMotion)
M.RunUp=Avatar.RunUp
M.Charge=Avatar.Charge
M.Cancel=Avatar.Cancel
M.Train=Avatar.Train
local function smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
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
local landingAt,landingPos,landingFrom
function M.Landing(pos,ball,venue)
 if typeof(pos)~="Vector3" then return end
 landingPos=pos
 landingFrom=ball and ball.Position or pos
 landingAt=os.clock()
 if ball then
  local trail=ball:FindFirstChildOfClass("Trail")
  if trail then trail.Enabled=false end
 end
 local folder=Instance.new("Folder"); folder.Name="LandingShow"; folder.Parent=WS
 Debris:AddItem(folder,3)
 local accent=venue and venue.Color or cyan
 local ground=Vector3.new(pos.X,pos.Y-1.03,pos.Z)
 ringEffect(folder,ground,Vector3.xAxis,Vector3.zAxis,8,accent,0.7,24)
 ringEffect(folder,ground,Vector3.xAxis,Vector3.zAxis,12,gold,1,24)
 local rng=Random.new(441)
 for i=1,20 do
  local a=i*math.pi*2/20
  local dir=Vector3.new(math.cos(a),0,math.sin(a))
  local p=effectPart(folder,Vector3.new(0.1,0.1,rng:NextNumber(0.4,1.2)),CFrame.lookAt(pos,pos+dir),i%3==0 and gold or accent)
  tween(p,rng:NextNumber(0.45,0.9),{Position=pos+dir*rng:NextNumber(3,11)+Vector3.new(0,rng:NextNumber(1,6),0),Transparency=1})
 end
 local holder=effectPart(folder,Vector3.one*0.1,CFrame.new(pos),accent); holder.Transparency=1
 local light=Instance.new("PointLight"); light.Color=accent; light.Brightness=8; light.Range=22
 light.Parent=holder; tween(light,0.65,{Brightness=0})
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
 landingAt,landingPos,landingFrom=nil,nil,nil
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
-- A short establishing shot on first spawn. Any input can dismiss it.
function M.Arrival(char)
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root or not acquire("arrival") then return end
 local original=cam.CFrame
 local started=os.clock()
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function()
  if not root.Parent then M.StopCamera(); return end
  local t=(os.clock()-started)/2.2
  if t>=1 then M.StopCamera(); return end
  local p=root.Position
  local wide=CFrame.lookAt(p+Vector3.new(17-5*t,12-5*t,17-3*t),p+Vector3.new(0,1,-9))
  cam.CFrame=wide:Lerp(original,smooth((t-0.63)/0.37))
  cam.FieldOfView=64+(priorFov-64)*smooth((t-0.63)/0.37)
 end)
end
function M.SkipArrival()
 if mode=="arrival" then M.StopCamera() end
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
  local close=smooth((u-0.58)/0.42)
  local offset=Vector3.new(7-2*u,2.2-0.7*u,6-2*u):Lerp(Vector3.new(8,0.25,1.8),close)
  local eased=u*u*(3-2*u)
  local predicted=Vector3.new(ballPos.X+0.35*eased,4.2,ballPos.Z+13-10.9*eased)
  local focus=predicted:Lerp(ballPos,0.30+0.20*close)-Vector3.new(0,0.65*close,0)
  local target=CFrame.lookAt(predicted+offset,focus)
  cam.CFrame=initial:Lerp(target,blend)
  cam.FieldOfView=priorFov+(57-5*close-priorFov)*blend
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
 local landingOffset
 if initialOffset.Magnitude>18 then initialOffset=Vector3.new(6,3,12) end
 M.Impact(pos)
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function(dt)
  if not proxy or not proxy.Parent or not cam then M.StopCamera(); return end
  local synced=false
  if pendingSync and not landingAt then
   pos=pendingSync.pos; velocity=pendingSync.velocity; start=pendingSync.time
   elapsed=0; pendingSync=nil; synced=true
  end
  local age=start and math.max(0,WS:GetServerTimeNow()-start) or elapsed+dt
  local shotAge=spinStart and math.max(0,WS:GetServerTimeNow()-spinStart) or age
  if landingAt and landingPos then
   pendingSync=nil
   local u=smooth((os.clock()-landingAt)/0.10)
   local at=landingFrom:Lerp(landingPos,u)
   proxy.CFrame=CFrame.new(at)*CFrame.Angles(shotAge*7,0,0)
  elseif velocity and center and config then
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
   if not landingOffset then
    landingOffset=cam.CFrame.Position-p
    if landingOffset.Magnitude>18 then landingOffset=Vector3.new(6,3,12) end
   end
   local a=0.4+t*1.4
   local orbit=Vector3.new(math.cos(a)*12,4+t,math.sin(a)*12)
   local offset=landingOffset:Lerp(orbit,smooth(t/0.4))
   desired=CFrame.lookAt(p+offset,p+Vector3.new(0,0.5,0))
   cam.FieldOfView=59
  end
  cam.CFrame=desired
  if not landingAt then cam.FieldOfView=priorFov+(59-priorFov)*math.exp(-shotAge*2) end
 end)
 return true
end
return M
