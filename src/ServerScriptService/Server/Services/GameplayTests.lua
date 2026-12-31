local Ballistics=require(script.Parent.Ballistics)
local FootballVisual=require(game:GetService("ReplicatedStorage").Shared.FootballVisual)
local Tests={}
function Tests.Run(c)
 local ball=FootballVisual.Create(Vector3.zero,"VisualTest")
 local panels,seams=0,0
 for _,child in ipairs(ball:GetChildren()) do
  if child.Name=="MatchPanel" then panels+=1 end
  if child:IsA("Beam") and child.Name=="BallSeam" then seams+=1 end
 end
 assert(panels==12 and seams==30,"Football panel layout mismatch")
 assert(ball:FindFirstChildOfClass("Trail"),"Football trail missing")
 ball:Destroy()
 local total=0
 for _,r in ipairs(c.Rarities) do total+=r.Weight end
 assert(math.abs(total-100)<0.001,"Rarity weights must sum to 100")
 local previous=-1
 for i,s in ipairs(c.Stadiums) do
  assert(s.Distance>previous,"Stadium distances must increase")
  previous=s.Distance
  for r=1,#c.Rarities do
   local card=c.Card(i,r)
   assert(card.Id==tostring(i)..":"..tostring(r),"Card identity mismatch")
   assert(type(card.Name)=="string" and #card.Name>0,"Player name missing")
  end
 end
 assert(c.World.RunwayLength*c.MetersPerStud>previous,"Runway must reach final stadium")
 local challengeIds={}
 for _,challenge in ipairs(c.Challenges) do
  assert(not challengeIds[challenge.Id] and challenge.Goal>0 and challenge.Reward>0,"Invalid challenge")
  challengeIds[challenge.Id]=true
 end
 for _,u in ipairs(c.Upgrades) do
  assert(c.UpgradeCost(u.Base,1)>c.UpgradeCost(u.Base,0),"Upgrade costs must increase")
 end
 local start=Vector3.new(0,c.World.BallY+10,0)
 local pos,velocity=Ballistics.Step(start,Vector3.new(0,0,-100),0.1,0,c)
 assert(pos.Z<0 and pos.Y<start.Y and velocity.Y<0,"Gravity and forward motion")
 local ground, bounce=Ballistics.Step(Vector3.new(0,c.World.BallY+0.01,0),Vector3.new(0,-30,-20),0.1,0,c)
 assert(math.abs(ground.Y-c.World.BallY)<0.001 and bounce.Y>0,"Ground bounce")
 local edge, reflected=Ballistics.Step(Vector3.new(c.World.Width,10,0),Vector3.new(10,0,-20),0.1,0,c)
 assert(edge.X<c.World.Width and reflected.X<0,"Lane boundary")
 print("[GameplayTests] Configuration and ballistics passed")
end
return Tests
