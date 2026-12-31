local B={}
function B.Step(pos,velocity,step,center,config)
 local nextPos=pos+velocity*step+Vector3.new(0,-0.5*config.Kick.Gravity*step*step,0)
 local v=velocity+Vector3.new(0,-config.Kick.Gravity*step,0)
 if nextPos.Y<config.World.BallY then
  nextPos=Vector3.new(nextPos.X,config.World.BallY,nextPos.Z)
  if v.Y < -9 then v=Vector3.new(v.X*0.89,-v.Y*0.32,v.Z*0.89)
  else
   local drag=math.exp(-config.Kick.RollDrag*step)
   v=Vector3.new(v.X*drag,0,v.Z*drag)
  end
 end
 local edge=config.World.Width/2-1.1
 if math.abs(nextPos.X-center)>edge then
  nextPos=Vector3.new(center+math.sign(nextPos.X-center)*edge,nextPos.Y,nextPos.Z)
  v=Vector3.new(-v.X*0.45,v.Y,v.Z*0.92)
 end
 return nextPos,v
end
return B

