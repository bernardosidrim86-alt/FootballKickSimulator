local Workspace=game:GetService("Workspace")
local Guide={}
local folder=Instance.new("Folder")
folder.Name="LocalAimGuide"
folder.Parent=Workspace
local pieces={}
local cyan=Color3.fromRGB(65,222,242)
local gold=Color3.fromRGB(255,205,92)
local function piece(color,size)
 local p=Instance.new("Part")
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 p.CastShadow=false; p.Material=Enum.Material.Neon; p.Color=color; p.Size=size; p.Transparency=1
 p.Parent=folder; table.insert(pieces,p)
 return p
end
local arrows={}
for i=1,7 do
 arrows[i]={piece(cyan,Vector3.new(0.18,0.035,1.35)),piece(cyan,Vector3.new(0.18,0.035,1.35))}
end
local ring={}
for i=1,16 do ring[i]=piece(gold,Vector3.new(0.12,0.035,0.72)) end
local visible=false
local lastOrigin,lastDirection
function Guide.Update(origin,direction,show)
 if visible~=show then
  visible=show
  for _,p in ipairs(pieces) do p.Transparency=show and 0.38 or 1 end
 end
 if not show then return end
 if origin==lastOrigin and direction==lastDirection then return end
 lastOrigin,lastDirection=origin,direction
 local dir=Vector3.new(direction.X,0,direction.Z).Unit
 local right=Vector3.new(-dir.Z,0,dir.X)
 local start=Vector3.new(origin.X,1.12,origin.Z)
 for i,pair in ipairs(arrows) do
  local pos=start+dir*(4+i*4)
  for side=1,2 do
   local sign=side==1 and -1 or 1
   local at=pos+right*(sign*0.43)-dir*0.4
   pair[side].CFrame=CFrame.lookAt(at,at+dir)*CFrame.Angles(0,sign*math.rad(38),0)
  end
 end
 local center=start+dir*36
 for i,p in ipairs(ring) do
  local a=i*math.pi*2/#ring
  local at=center+Vector3.new(math.cos(a)*2.1,0,math.sin(a)*2.1)
  local tangent=Vector3.new(-math.sin(a),0,math.cos(a))
  p.CFrame=CFrame.lookAt(at,at+tangent)
 end
end
return Guide
