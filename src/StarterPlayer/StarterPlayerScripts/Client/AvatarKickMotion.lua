-- Procedural R6/R15 kick. RunUp uses the server clock, with contact at startTime + duration.
-- Each client evaluates nearby avatars independently. Motor6D.Transform is applied after Animator.
local RunService=game:GetService("RunService")
local Workspace=game:GetService("Workspace")

local Motion={}
local active={}
local tokens=setmetatable({},{__mode="k"})
local identity=CFrame.identity

local aliases={
 RH={"RightHip","Right Hip"}, LH={"LeftHip","Left Hip"},
 RK={"RightKnee"}, LK={"LeftKnee"}, RA={"RightAnkle"}, LA={"LeftAnkle"},
 RS={"RightShoulder","Right Shoulder"}, LS={"LeftShoulder","Left Shoulder"},
 RE={"RightElbow"}, LE={"LeftElbow"}, W={"Waist"}, R={"Root","RootJoint"}, N={"Neck"},
}
local rest={}
local limbKeys={RightUpperLeg="RH",LeftUpperLeg="LH",RightLowerLeg="RK",LeftLowerLeg="LK",
 RightFoot="RA",LeftFoot="LA",RightUpperArm="RS",LeftUpperArm="LS",RightLowerArm="RE",LeftLowerArm="LE",
 UpperTorso="W",Head="N"}
local blend=1
-- Rotations are in each joint's parent-part axes, in degrees.
local plant={
 RH=-35,RK=-48,RA=8,LH=13,LK=-18,LA=5,
 RS=32,LS=-40,RE=25,LE=28,W=-13,R=-8,N=6,WY=-10,RY=-4,RZ=-3,
}
local wind={
 RH=-72,RK=-55,RA=12,LH=10,LK=-22,LA=12,
 RS=48,LS=-53,RE=28,LE=25,W=-19,R=-11,N=10,WY=-20,RY=-7,RZ=-5,
}
local contact={
 RH=82,RK=-8,RA=-24,LH=-10,LK=-24,LA=27,
 RS=-58,LS=54,RE=20,LE=34,W=20,R=-14,N=-7,WY=23,RY=9,RZ=6,
}
local follow={
 RH=72,RK=-21,RA=-18,LH=-17,LK=-23,LA=40,
 RS=-48,LS=40,RE=26,LE=29,W=15,R=-12,N=-5,WY=17,RY=6,RZ=4,
}
local balance={
 RH=25,RK=-27,RA=4,LH=-10,LK=-19,LA=18,
 RS=-22,LS=20,RE=21,LE=22,W=5,R=-4,N=2,WY=6,RY=2,RZ=2,
}
local function ease(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end

local function findRig(char)
 if not char or not char.Parent then return nil end
 local byName={}
 local byLimb={}
 for _,joint in ipairs(char:GetDescendants()) do
  local part0,part1,frame
  if joint:IsA("Motor6D") then
   part0,part1,frame=joint.Part0,joint.Part1,joint.C0
  elseif joint:IsA("AnimationConstraint") then
   local a0,a1=joint.Attachment0,joint.Attachment1
   part0=a0 and a0.Parent; part1=a1 and a1.Parent
   frame=a0 and a0.CFrame
  end
  if part0 and part1 and frame then
   local key=limbKeys[part1.Name]
   if key then byLimb[key]={motor=joint,rotation=frame.Rotation} end
   byName[joint.Name]={motor=joint,rotation=frame.Rotation}
  end
 end
 local joints={}
 for key,names in pairs(aliases) do
  local record=byLimb[key]
  for _,name in ipairs(names) do
   if not record and byName[name] then record=byName[name]; break end
  end
  if record then
   local rotation=record.rotation
   joints[key]={motor=record.motor,rotation=rotation,inverse=rotation:Inverse()}
  end
 end
 if not (joints.RH and joints.LH and joints.RS and joints.LS) then return nil end
 return joints
end

local function clear(char)
 local state=active[char]
 if not state then return end
 active[char]=nil
 for _,j in pairs(state.joints) do
  if j.motor.Parent then j.motor.Transform=identity end
 end
end

local function apply(joints,a,b,t)
 local u=ease(t)
 for key,j in pairs(joints) do
  if j.motor.Parent then
   local x=(a[key] or 0)*(1-u)+(b[key] or 0)*u
   -- C0 can be rotated arbitrarily on R6 and R15. Convert the parent-space
   -- hinge rotation to the motor's joint space without changing the rig rest pose.
   local y,z=0,0
   if key=="W" or key=="R" then
    local yaw=key=="W" and "WY" or "RY"
    y=(a[yaw] or 0)*(1-u)+(b[yaw] or 0)*u
    if key=="R" then z=(a.RZ or 0)*(1-u)+(b.RZ or 0)*u end
   end
   local rot=CFrame.Angles(math.rad(x),math.rad(y),math.rad(z))
   local target=j.inverse*rot*j.rotation
   j.motor.Transform=(j.base or identity):Lerp(target,blend)
  end
 end
end

-- Charge is intentionally non-invasive. The timing meter owns charge feedback;
-- locomotion remains available until the authoritative RunUp event arrives.
function Motion.Charge(char)
 if not char then return end
end

function Motion.Cancel(char)
 if not char then return end
 tokens[char]=(tokens[char] or 0)+1
 clear(char)
end

function Motion.RunUp(char,startTime,duration)
 if not char or type(startTime)~="number" or type(duration)~="number" or duration<=0.4 then return end
 Motion.Cancel(char)
 local token=tokens[char]
 local function attach()
  if tokens[char]~=token or not char.Parent then return false end
  local joints=findRig(char)
  if not joints then return false end
  active[char]={joints=joints,start=startTime,duration=duration}
  return true
 end
 if attach() then return end
 -- Character replication can finish after the event. Never retain a partial rig.
 task.spawn(function()
  local deadline=math.min(startTime+duration,Workspace:GetServerTimeNow()+0.6)
  repeat
   RunService.Heartbeat:Wait()
   if tokens[char]~=token or not char.Parent then return end
   if attach() then return end
  until Workspace:GetServerTimeNow()>=deadline
 end)
end
function Motion.Train(char)
 if not char then return end
 Motion.Cancel(char)
 local joints=findRig(char)
 if joints then active[char]={joints=joints,start=Workspace:GetServerTimeNow(),duration=0.7,training=true} end
end

-- Remove our previous frame before Animator evaluates the next one.
RunService.PreAnimation:Connect(function()
 for _,state in pairs(active) do
  for _,j in pairs(state.joints) do
   if j.motor.Parent then j.motor.Transform=identity end
  end
 end
end)
RunService.PreSimulation:Connect(function()
 local now=Workspace:GetServerTimeNow()
 for char,state in pairs(active) do
  local t=now-state.start
  local contact=state.duration
  local runEnd=contact-0.56
  blend=math.min(ease(t/0.12),ease((contact+0.84-t)/0.18))
  for _,j in pairs(state.joints) do
   if j.motor.Parent then j.base=j.motor.Transform end
  end
  if state.training then
   if not char.Parent or t>=contact then clear(char)
   else
    blend=math.sin(math.clamp(t/contact,0,1)*math.pi)
    local pose={RH=-30,LH=-30,RK=-45,LK=-45,RA=15,LA=15,RS=40,LS=40,W=-12,R=-8,N=8}
    apply(state.joints,pose,pose,1)
   end
  elseif not char.Parent or t>contact+0.84 then
   clear(char)
  elseif t<0 then
   apply(state.joints,rest,rest,1)
  elseif t<runEnd then
   local u=math.clamp(t/runEnd,0,1)
   local envelope=math.min(1,u*9,(1-u)*15)
   local phase=u*math.pi*7
   local stride=math.sin(phase)
   local bend=math.cos(phase)
   local gait={
    RH=52*stride*envelope,LH=-52*stride*envelope,
    RK=-62*math.max(0,bend)*envelope,LK=-62*math.max(0,-bend)*envelope,
    RA=-12*envelope,LA=-12*envelope,
    RS=-46*stride*envelope,LS=46*stride*envelope,
    RE=26*envelope,LE=26*envelope,W=-15*envelope,R=-7*envelope,N=8*envelope,
    WY=-12*stride*envelope,RY=4*stride*envelope,RZ=3*stride*envelope,
   }
   apply(state.joints,gait,gait,1)
  elseif t<contact-0.40 then
   apply(state.joints,rest,plant,(t-runEnd)/0.16)
  elseif t<contact-0.16 then
   apply(state.joints,plant,wind,(t-(contact-0.40))/0.24)
  elseif t<contact then
   apply(state.joints,wind,contact,(t-(contact-0.16))/0.16)
  elseif t<contact+0.30 then
   apply(state.joints,contact,follow,(t-contact)/0.30)
  elseif t<contact+0.55 then
   apply(state.joints,follow,balance,(t-(contact+0.30))/0.25)
  else
   apply(state.joints,balance,rest,(t-(contact+0.55))/0.29)
  end
 end
end)

return Motion
