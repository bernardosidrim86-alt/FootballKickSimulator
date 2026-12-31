-- Match ball shared by the authoritative ball and the local flight fallback.
-- The sphere is the only physical part. Panels are welded and seams are Beams.
local FootballVisual={}
local phi=(1+math.sqrt(5))/2
local vertices={}
for _,a in ipairs({-1,1}) do
 for _,b in ipairs({-1,1}) do
  table.insert(vertices,Vector3.new(0,a,b*phi).Unit)
  table.insert(vertices,Vector3.new(a,b*phi,0).Unit)
  table.insert(vertices,Vector3.new(b*phi,0,a).Unit)
 end
end
local seamColor=Color3.fromRGB(65,84,101)
local navy=Color3.fromRGB(18,37,60)
local teal=Color3.fromRGB(24,85,110)
local function attachment(ball,radial,tangent)
 local a=Instance.new("Attachment")
 local side=tangent:Cross(radial).Unit
 a.CFrame=CFrame.fromMatrix(radial*1.114,tangent,radial,side)
 a.Parent=ball
 return a
end
function FootballVisual.Create(pos,name)
 local ball=Instance.new("Part")
 ball.Name=name or "Football"
 ball.Shape=Enum.PartType.Ball
 ball.Size=Vector3.one*2.2
 ball.Color=Color3.fromRGB(242,242,231)
 ball.Material=Enum.Material.SmoothPlastic
 ball.Anchored=true
 ball.CanCollide=false; ball.CanTouch=false; ball.CanQuery=false
 ball.CFrame=CFrame.new(pos)
 for i,dir in ipairs(vertices) do
  -- Bury the outer edge of each curved panel inside the sphere. The visible
  -- face follows the ball instead of floating above it at the silhouette.
  local panel=Instance.new("Part")
  panel.Name="MatchPanel"
  panel.Size=Vector3.new(1,1,0.52)
  local dome=Instance.new("SpecialMesh")
  dome.MeshType=Enum.MeshType.Sphere; dome.Parent=panel
  panel.Color=i%3==0 and teal or navy
  panel.Material=Enum.Material.SmoothPlastic
  panel.CanCollide=false; panel.CanTouch=false; panel.CanQuery=false; panel.Massless=true; panel.CastShadow=false
  panel.CFrame=ball.CFrame*CFrame.lookAt(dir*0.865,dir*2)
  panel.Parent=ball
  local weld=Instance.new("WeldConstraint")
  weld.Part0=ball; weld.Part1=panel; weld.Parent=panel
 end
 -- Edges of the truncated icosahedron join the twelve panels. Curved Beams
 -- follow the surface without adding dozens of physical parts to the ball.
 local nearest=1/math.sqrt(5)
 for i,a in ipairs(vertices) do
  for j=i+1,#vertices do
   local b=vertices[j]
   if math.abs(a:Dot(b)-nearest)<0.001 then
    local p=(a*2+b).Unit
    local q=(b*2+a).Unit
    local dot=math.clamp(p:Dot(q),-1,1)
    local t0=(q-p*dot).Unit
    local t1=(q*dot-p).Unit
    local a0=attachment(ball,p,t0)
    local a1=attachment(ball,q,t1)
    local seam=Instance.new("Beam")
    seam.Name="BallSeam"; seam.Attachment0=a0; seam.Attachment1=a1
    seam.CurveSize0=1.114*4/3*math.tan(math.acos(dot)/4)
    seam.CurveSize1=seam.CurveSize0
    seam.Width0=0.026; seam.Width1=0.026; seam.Segments=3
    seam.Color=ColorSequence.new(seamColor); seam.FaceCamera=true
    seam.LightInfluence=0.6; seam.Parent=ball
   end
  end
 end
 local top=Instance.new("Attachment"); top.Position=Vector3.new(0,0.72,0); top.Parent=ball
 local bottom=Instance.new("Attachment"); bottom.Position=Vector3.new(0,-0.72,0); bottom.Parent=ball
 local trail=Instance.new("Trail")
 trail.Name="FlightTrail"; trail.Attachment0=top; trail.Attachment1=bottom
 trail.Color=ColorSequence.new(Color3.fromRGB(185,255,75),Color3.fromRGB(45,140,255))
 trail.Transparency=NumberSequence.new({
  NumberSequenceKeypoint.new(0,0.12),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(1,1)
 })
 trail.WidthScale=NumberSequence.new({
  NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.7,0.42),NumberSequenceKeypoint.new(1,0)
 })
 trail.Lifetime=0.22; trail.MinLength=0.05; trail.Enabled=false; trail.Parent=ball
 local light=Instance.new("PointLight")
 light.Color=Color3.fromRGB(170,220,255); light.Brightness=0.4; light.Range=7; light.Parent=ball
 return ball
end
return FootballVisual
