local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Lighting=game:GetService("Lighting")
local WS=game:GetService("Workspace")
local Players=game:GetService("Players")
local M={}
local poses={
 Windup={RightHip=-57,LeftHip=15,RightShoulder=43,LeftShoulder=-38,Waist=18,Root=10},
 Contact={RightHip=83,LeftHip=-16,RightShoulder=-52,LeftShoulder=44,Waist=-20,Root=-14},
 Follow={RightHip=53,LeftHip=9,RightShoulder=-32,LeftShoulder=30,Waist=-10,Root=-6},
 Rest={RightHip=0,LeftHip=0,RightShoulder=0,LeftShoulder=0,Waist=0,Root=0},
}
local names={
 RightHip={"RightHip","Right Hip"},LeftHip={"LeftHip","Left Hip"},
 RightShoulder={"RightShoulder","Right Shoulder"},LeftShoulder={"LeftShoulder","Left Shoulder"},
 Waist={"Waist"},Root={"RootJoint","Root"},
 RightKnee={"RightKnee"},LeftKnee={"LeftKnee"},
 RightElbow={"RightElbow"},LeftElbow={"LeftElbow"},
}
local rigs=setmetatable({},{__mode="k"})
local function rig(char)
 if not char then return end
 if rigs[char] then return rigs[char] end
 local r={joints={}}
 for key,aliases in pairs(names) do
  for _,name in ipairs(aliases) do
   local joint=char:FindFirstChild(name,true)
   if joint and joint:IsA("Motor6D") then
    r.joints[key]={joint=joint,base=joint.C0}
    break
   end
  end
 end
 rigs[char]=r
 return r
end
local function apply(r,a,b,t)
 if not r then return end
 local smooth=t*t*(3-2*t)
 for key,j in pairs(r.joints) do
  if j.joint.Parent then
   local x=(poses[a][key] or 0)*(1-smooth)+(poses[b][key] or 0)*smooth
   j.angle=x
   j.joint.C0=j.base*CFrame.Angles(math.rad(x),0,0)
  end
 end
end
local function restore(r)
 if not r then return end
 for _,j in pairs(r.joints) do
  j.angle=0
  if j.joint.Parent then j.joint.C0=j.base end
 end
end
local function animate(char,charging)
 local r=rig(char)
 if not r then return end
 r.mode=charging and "charge" or "strike"
 r.start=os.clock()
 r.syncStrike=nil
 r.initial={}
 for key,j in pairs(r.joints) do r.initial[key]=j.angle or 0 end
end
function M.Charge(char) animate(char,true) end
function M.Strike(char) animate(char,false) end
function M.RunUp(char,startTime,duration)
 local r=rig(char)
 if not r then return end
 r.mode="run"; r.runStart=startTime; r.duration=duration
end
function M.Cancel(char)
 local r=rigs[char]
 if r then r.mode=nil; restore(r); rigs[char]=nil end
end
Run.PreSimulation:Connect(function()
 for char,r in pairs(rigs) do
  if not char.Parent then restore(r); rigs[char]=nil
  elseif r.mode then
   local t=r.syncStrike and math.max(0,WS:GetServerTimeNow()-r.syncStrike) or os.clock()-r.start
   if r.mode=="run" then
    local elapsed=math.max(0,WS:GetServerTimeNow()-r.runStart)
    if elapsed>=r.duration-0.18 then
     animate(char,false)
     r.syncStrike=r.runStart+r.duration-0.18
    else
     local u=elapsed/(r.duration-0.18)
     local stride=math.sin(u*math.pi*5)
     local envelope=math.min(1,u*9,(1-u)*8)
     local angles={RightHip=48*stride*envelope,LeftHip=-48*stride*envelope,
      RightShoulder=-40*stride*envelope,LeftShoulder=40*stride*envelope,
      RightKnee=-math.max(0,-stride)*42*envelope,LeftKnee=-math.max(0,stride)*42*envelope,
      RightElbow=18*envelope,LeftElbow=18*envelope,Waist=14*envelope,Root=7*envelope}
     for key,j in pairs(r.joints) do
      if j.joint.Parent then
       local x=angles[key] or 0
       j.angle=x; j.joint.C0=j.base*CFrame.Angles(math.rad(x),0,0)
      end
     end
    end
   elseif r.mode=="charge" then
    apply(r,"Rest","Windup",math.min(t/0.38,1))
   elseif t<0.07 then
    local u=t/0.07; u=u*u*(3-2*u)
    for key,j in pairs(r.joints) do
     if j.joint.Parent then
      local x=(r.initial[key] or 0)*(1-u)+(poses.Windup[key] or 0)*u
      j.angle=x; j.joint.C0=j.base*CFrame.Angles(math.rad(x),0,0)
     end
    end
   elseif t<0.18 then apply(r,"Windup","Contact",(t-0.07)/0.11)
   elseif t<0.36 then apply(r,"Contact","Follow",(t-0.18)/0.18)
   elseif t<0.78 then apply(r,"Follow","Rest",(t-0.36)/0.42)
   else r.mode=nil; restore(r) end
  end
 end
end)
local function tween(o,d,props,style)
 local t=Tween:Create(o,TweenInfo.new(d,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 t:Play()
end
function M.Impact(pos)
 if not pos then return end
 local folder=Instance.new("Folder"); folder.Name="LocalKickImpact"; folder.Parent=WS
 Debris:AddItem(folder,2)
 local function piece(size,cf,col)
  local p=Instance.new("Part"); p.Size=size; p.CFrame=cf; p.Color=col
  p.Material=Enum.Material.Neon; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
  p.Parent=folder
  return p
 end
 local lime=Color3.fromRGB(196,255,100)
 local blue=Color3.fromRGB(70,170,255)
 for layer=1,2 do
  local ring=piece(Vector3.new(0.12,1,1),CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),layer==1 and lime or blue)
  ring.Shape=Enum.PartType.Cylinder
  ring.Transparency=0.45
  tween(ring,0.42+layer*0.12,{Size=Vector3.new(0.08,8+layer*4,8+layer*4),Transparency=1})
 end
 for n=1,22 do
  local angle=n*math.pi*2/22
  local dir=Vector3.new(math.cos(angle),math.sin(angle)*0.6,-0.4)
  local p=piece(Vector3.new(0.09,0.09,0.8),CFrame.lookAt(pos,pos+dir),n%3==0 and blue or lime)
  tween(p,0.3+0.15*(n%3),{CFrame=CFrame.lookAt(pos+dir*(4+n%4),pos+dir*(5+n%4)),Transparency=1})
 end
 local light=Instance.new("PointLight"); light.Color=lime; light.Brightness=8; light.Range=20
 light.Parent=piece(Vector3.new(0.2,0.2,0.2),CFrame.new(pos),lime)
 light.Parent.Transparency=1
 tween(light,0.3,{Brightness=0,Range=5})
end
local shot,cam,priorType,priorSubject,priorFov,started,impact
local binding="FootballCinematicCamera"
function M.StopCamera()
 if not shot then return end
 Run:UnbindFromRenderStep(binding)
 if cam then
  cam.CameraType=priorType or Enum.CameraType.Custom
  cam.CameraSubject=priorSubject
  cam.FieldOfView=priorFov or 70
 end
 shot,cam=nil,nil
end
function M.RunCamera(character,ballPos,startTime,duration)
 M.StopCamera()
 cam=WS.CurrentCamera
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not cam or not root then return false end
 priorType,priorSubject,priorFov=cam.CameraType,cam.CameraSubject,cam.FieldOfView
 shot=character
 local initial=cam.CFrame
 cam.CameraType=Enum.CameraType.Scriptable
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function()
  if not root.Parent or shot~=character then M.StopCamera(); return end
  local u=math.clamp((WS:GetServerTimeNow()-startTime)/duration,0,1)
  if u>=1 then M.StopCamera(); return end
  local blend=math.min(1,u*5)
  blend=blend*blend*(3-2*blend)
  local offset=Vector3.new(6.5-2*u,1.1+1.4*(1-u),7-3*u)
  local focus=root.Position:Lerp(ballPos,0.35)
  local angle=CFrame.lookAt(root.Position+offset,focus)
  cam.CFrame=initial:Lerp(angle,blend)
  cam.FieldOfView=priorFov+(59-priorFov)*blend
 end)
 return true
end
function M.Follow(ball,character,impactPosition)
 M.StopCamera()
 cam=WS.CurrentCamera
 if not cam or not ball then return false end
 priorType,priorSubject,priorFov=cam.CameraType,cam.CameraSubject,cam.FieldOfView
 shot=ball; started=os.clock()
 local root=character and character:FindFirstChild("HumanoidRootPart")
 impact=impactPosition or ball.Position
 M.Impact(impact)
 local grade=Instance.new("ColorCorrectionEffect")
 grade.Name="KickImpactGrade"; grade.Contrast=0.16; grade.Saturation=0.15; grade.Brightness=0.06; grade.Parent=Lighting
 tween(grade,0.6,{Contrast=0,Saturation=0,Brightness=0})
 Debris:AddItem(grade,0.7)
 local blur=Instance.new("BlurEffect"); blur.Size=3; blur.Parent=Lighting
 tween(blur,0.22,{Size=0}); Debris:AddItem(blur,0.3)
 cam.CameraType=Enum.CameraType.Scriptable
 local followPos
 Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function(dt)
  if not shot or not shot.Parent or not cam then M.StopCamera(); return end
  local elapsed=os.clock()-started
  local pos=shot.Position
  local fov=priorFov+12*math.exp(-elapsed*3)
  cam.FieldOfView=fov
  if elapsed<0.27 then
   local anchor=impact+Vector3.new(0,1.5,5)
   local offset=Vector3.new(7-elapsed*5,2.7,7)
   cam.CFrame=CFrame.lookAt(anchor+offset,impact+Vector3.new(0,0,-2))
  else
   local desired=pos+Vector3.new(8,5,15)
   followPos=followPos and followPos:Lerp(desired,1-math.exp(-dt*12)) or desired
   local shake=math.exp(-math.max(0,elapsed-0.27)*16)*0.15
   local j=Vector3.new(math.sin(elapsed*75),math.cos(elapsed*91),0)*shake
   cam.CFrame=CFrame.lookAt(followPos+j,pos+Vector3.new(0,0,-2))
  end
 end)
 return true
end
return M
