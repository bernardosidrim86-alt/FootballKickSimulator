local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local M={}
local active
local function animate(obj,d,props,style)
 local t=Tween:Create(obj,TweenInfo.new(d,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 t:Play()
 return t
end
local function frame(parent,size,pos,color,trans)
 local f=Instance.new("Frame"); f.BorderSizePixel=0; f.Size=size; f.Position=pos
 f.BackgroundColor3=color; f.BackgroundTransparency=trans or 0; f.Parent=parent
 return f
end
local function text(parent,value,size,pos,dim,color)
 local t=Instance.new("TextLabel"); t.BackgroundTransparency=1; t.Text=value
 t.Font=Enum.Font.GothamBlack; t.TextSize=size; t.TextColor3=color
 t.Position=pos; t.Size=dim; t.Parent=parent
 return t
end
local function round(o,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o
end
function M.Stop()
 if active then active.cancel() end
end
function M.Play(parent,data,config,done)
 M.Stop()
 local gui=Instance.new("ScreenGui"); gui.Name="RewardCinema"; gui.IgnoreGuiInset=true
 gui.ResetOnSpawn=false; gui.DisplayOrder=100; gui.Parent=parent
 local dark=Color3.fromRGB(7,12,29)
 local white=Color3.fromRGB(244,250,255)
 local cards=data.cards or {}
 local card=cards[1]
 local rarity=card and config.Rarities[card.Rarity]
 local accent=rarity and rarity.Color or Color3.fromRGB(65,205,255)
 local bg=frame(gui,UDim2.fromScale(1,1),UDim2.new(),dark,1)
 animate(bg,0.32,{BackgroundTransparency=0.42})
 local top=frame(gui,UDim2.new(1,0,0.09,0),UDim2.new(0,0,-0.1,0),dark)
 local bottom=frame(gui,UDim2.new(1,0,0.09,0),UDim2.new(0,0,1,0),dark)
 animate(top,0.42,{Position=UDim2.new(0,0,0,0)})
 animate(bottom,0.42,{Position=UDim2.new(0,0,0.91,0)})
 local stage=frame(bg,UDim2.new(0,440,0,340),UDim2.fromScale(0.5,0.5),dark,1)
 stage.AnchorPoint=Vector2.new(0.5,0.5)
 local scale=Instance.new("UIScale"); scale.Parent=stage
 local function resize()
  local cam=workspace.CurrentCamera
  if cam then scale.Scale=math.min(1,cam.ViewportSize.X/480,cam.ViewportSize.Y/390) end
 end
 resize()
 local decor={}
 for n=1,12 do
  local ray=frame(stage,UDim2.fromOffset(8,340),UDim2.fromOffset(216,0),accent,0.80)
  ray.Rotation=n*15; decor[n]=ray
 end
 for n=1,3 do
  local ring=frame(stage,UDim2.fromOffset(210+n*24,210+n*24),UDim2.new(0.5,-(210+n*24)/2,0.5,-(210+n*24)/2),accent,1)
  local stroke=Instance.new("UIStroke"); stroke.Color=accent; stroke.Thickness=1.5; stroke.Transparency=0.35; stroke.Parent=ring
  round(ring,24); ring.Rotation=n*12
 end
 local heading=text(stage,data.venue and ("ATERRISSAGEM / "..string.upper(data.venue)) or "RECOMPENSA DESCOBERTA",13,UDim2.new(0,0,0,0),UDim2.new(1,0,0,28),accent)
 local panel=frame(stage,UDim2.fromOffset(200,220),UDim2.new(0.5,-100,0.5,-108),white,0)
 panel.ClipsDescendants=true; round(panel,18)
 local outline=Instance.new("UIStroke"); outline.Color=accent; outline.Thickness=3; outline.Parent=panel
 local gradient=Instance.new("UIGradient")
 gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,accent),ColorSequenceKeypoint.new(0.48,Color3.fromRGB(24,39,74)),ColorSequenceKeypoint.new(1,dark)})
 gradient.Rotation=115; gradient.Parent=panel
 local emblem=text(panel,card and "★" or "◆",70,UDim2.new(0,0,0,20),UDim2.new(1,0,0,85),white)
 local name=card and config.Card(card.Stadium,card.Rarity).Name or "MOEDAS"
 local nameLabel=text(panel,name,17,UDim2.new(0,5,0,112),UDim2.new(1,-10,0,34),white)
 local rarityLabel=text(panel,rarity and string.upper(rarity.Name) or "RECOMPENSA",12,UDim2.new(0,0,0,152),UDim2.new(1,0,0,25),accent)
 text(panel,"+"..tostring(data.coins or 0).." ◆",16,UDim2.new(0,0,0,182),UDim2.new(1,0,0,26),white)
 local shine=frame(panel,UDim2.fromOffset(30,330),UDim2.fromOffset(-90,-50),white,0.65)
 shine.Rotation=25
 local caption=text(stage,string.format("%.0f m  •  +%d moedas",data.distance or 0,data.coins or 0),18,
  UDim2.new(0,0,1,-34),UDim2.new(1,0,0,30),white)
 panel.Size=UDim2.fromOffset(2,220); panel.Position=UDim2.new(0.5,-1,0.5,-108); panel.Rotation=-12
 heading.TextTransparency=1; caption.TextTransparency=1
 local skip=Instance.new("TextButton"); skip.Text="Continuar  ›"; skip.Font=Enum.Font.GothamBold; skip.TextSize=14
 skip.TextColor3=white; skip.BackgroundColor3=Color3.fromRGB(36,52,85); round(skip,10)
 skip.Size=UDim2.fromOffset(120,36); skip.Position=UDim2.new(1,-140,1,-60); skip.Parent=gui
 local finished=false
 local conn
 local function finish(cancelled)
  if finished then return end
  finished=true
  if conn then conn:Disconnect() end
  gui:Destroy(); active=nil
  if done and not cancelled then done() end
 end
 active={cancel=function() finish(true) end}
 skip.Activated:Connect(function() finish(false) end)
 conn=Run.RenderStepped:Connect(function(dt)
  for i,ray in ipairs(decor) do ray.Rotation+=dt*(i%2==0 and 8 or -8) end
 end)
 task.delay(0.22,function()
  if finished then return end
  animate(heading,0.3,{TextTransparency=0})
  animate(panel,0.55,{Size=UDim2.fromOffset(200,220),Position=UDim2.new(0.5,-100,0.5,-108),Rotation=0},Enum.EasingStyle.Back)
 end)
 task.delay(0.75,function()
  if finished then return end
  animate(shine,0.65,{Position=UDim2.fromOffset(260,-50)})
  animate(caption,0.4,{TextTransparency=0})
 end)
 for i=2,#cards do
  task.delay((i-1)*2.2,function()
   if finished then return end
   local nextCard=cards[i]
   local nextRarity=config.Rarities[nextCard.Rarity]
   local col=nextRarity.Color
   nameLabel.Text=config.Card(nextCard.Stadium,nextCard.Rarity).Name
   rarityLabel.Text=string.upper(nextRarity.Name); rarityLabel.TextColor3=col
   outline.Color=col; heading.Text=string.format("RECOMPENSA %d / %d",i,#cards)
   gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,col),
    ColorSequenceKeypoint.new(0.48,Color3.fromRGB(24,39,74)),ColorSequenceKeypoint.new(1,dark)})
   panel.Rotation=-10; animate(panel,0.45,{Rotation=0},Enum.EasingStyle.Back)
   shine.Position=UDim2.fromOffset(-90,-50)
   animate(shine,0.65,{Position=UDim2.fromOffset(260,-50)})
  end)
 end
 task.delay(3.2+math.max(0,#cards-1)*2.2,function() finish(false) end)
end
return M
