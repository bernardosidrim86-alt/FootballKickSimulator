local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Collection=game:GetService("CollectionService")
local Context=game:GetService("ContextActionService")
local Cinematic=require(script.Parent.CinematicKick)
local RewardCinema=require(script.Parent.RewardCinema)
local AimGuide=require(script.Parent.AimGuide)
local Tween=game:GetService("TweenService")
local Http=game:GetService("HttpService")
local WS=game:GetService("Workspace")
local player=Players.LocalPlayer
local C=require(RS.Shared.Config.GameConfig)
local rem=RS:WaitForChild("GameRemotes")
local action=rem:WaitForChild("Action")
local feedback=rem:WaitForChild("Feedback")
local colors={ink=Color3.fromRGB(9,19,31),panel=Color3.fromRGB(18,34,49),
 raised=Color3.fromRGB(29,51,69),white=Color3.fromRGB(243,249,251),
 muted=Color3.fromRGB(159,183,198),blue=Color3.fromRGB(62,137,248),lime=Color3.fromRGB(91,238,177),
 violet=Color3.fromRGB(142,115,239),pink=Color3.fromRGB(238,101,151),gold=Color3.fromRGB(255,202,101),
 cyan=Color3.fromRGB(63,224,205)}
local pg=player:WaitForChild("PlayerGui")
local prior=pg:FindFirstChild("FootballHUD"); if prior then prior:Destroy() end
local gui=Instance.new("ScreenGui"); gui.Name="FootballHUD"; gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true; gui.DisplayOrder=20; gui.Parent=pg
local root=Instance.new("Frame"); root.BackgroundTransparency=1; root.Size=UDim2.fromScale(1,1); root.Parent=gui
local scale=Instance.new("UIScale"); scale.Parent=root
local function resize()
 local cam=WS.CurrentCamera
 if not cam then return end
 local v=cam.ViewportSize
 if v.X<1 or v.Y<1 then return end
 local k=math.min(1,v.X/430,v.Y/540)
 scale.Scale=k
 root.Size=UDim2.fromOffset(v.X/k,v.Y/k)
end
resize()
local camera=WS.CurrentCamera
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
local function round(o,n)
 local u=Instance.new("UICorner"); u.CornerRadius=UDim.new(0,n); u.Parent=o
end
local function frame(parent,size,pos,col)
 local f=Instance.new("Frame"); f.Size=size; f.Position=pos; f.BackgroundColor3=col or colors.panel
 f.BorderSizePixel=0; f.Parent=parent; round(f,14)
 local stroke=Instance.new("UIStroke"); stroke.Color=colors.muted; stroke.Transparency=0.76; stroke.Parent=f
 return f
end
local function flat(parent,size,pos,col,radius)
 local f=Instance.new("Frame"); f.BorderSizePixel=0; f.BackgroundColor3=col
 f.Size=size; f.Position=pos; f.Parent=parent
 if radius then round(f,radius) end
 return f
end
local function label(parent,txt,size,col,pos,dim,font)
 local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Text=txt
 l.TextColor3=col or colors.white; l.TextSize=size; l.Font=font or Enum.Font.GothamMedium
 l.TextXAlignment=Enum.TextXAlignment.Left; l.Position=pos; l.Size=dim; l.Parent=parent
 return l
end
local function button(parent,txt,pos,dim,col,fn)
 local b=Instance.new("TextButton"); b.Position=pos; b.Size=dim; b.BackgroundColor3=col or colors.raised
 b.TextColor3=colors.white; b.Font=Enum.Font.GothamBold; b.TextSize=16; b.Text=txt; b.Parent=parent
 b.AutoButtonColor=false
 round(b,10)
 local edge=Instance.new("UIStroke"); edge.Color=colors.muted; edge.Transparency=0.75; edge.Parent=b
 local function highlight(on)
  Tween:Create(edge,TweenInfo.new(0.16),{Color=on and colors.cyan or colors.muted,Transparency=on and 0.12 or 0.75}):Play()
 end
 b.MouseEnter:Connect(function() highlight(true) end)
 b.MouseLeave:Connect(function() highlight(false) end)
 b.SelectionGained:Connect(function() highlight(true) end)
 b.SelectionLost:Connect(function() highlight(false) end)
 if fn then b.Activated:Connect(fn) end
 return b
end
local function tween(o,t,props)
 Tween:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function gradient(o,a,b,rotation)
 if o:IsA("TextButton") then
  local caption=Instance.new("TextLabel")
  caption.BackgroundTransparency=1; caption.Size=UDim2.fromScale(1,1)
  caption.Font=o.Font; caption.TextSize=o.TextSize; caption.TextColor3=colors.white
  caption.Text=o.Text; caption.Parent=o
  o:GetPropertyChangedSignal("Text"):Connect(function() caption.Text=o.Text end)
  o.TextTransparency=1
 end
 o.BackgroundColor3=Color3.new(1,1,1)
 local g=Instance.new("UIGradient")
 g.Color=ColorSequence.new(a,b); g.Rotation=rotation or 0; g.Parent=o
 return g
end
local hud=frame(root,UDim2.fromOffset(326,155),UDim2.fromOffset(16,52),colors.ink)
hud.BackgroundTransparency=0.06
local hudAccent=frame(hud,UDim2.fromOffset(298,3),UDim2.fromOffset(14,3),colors.cyan)
gradient(hudAccent,colors.cyan,colors.lime)
local crest=frame(hud,UDim2.fromOffset(46,43),UDim2.fromOffset(14,14),colors.blue)
local crestInset=flat(crest,UDim2.fromOffset(27,27),UDim2.new(0.5,-13,0.5,-13),colors.ink,6)
crestInset.Rotation=45; crestInset.BackgroundTransparency=0.65
local crestText=label(crest,"",19,colors.white,UDim2.new(),UDim2.fromScale(1,1),Enum.Font.GothamBlack)
crestText.TextXAlignment=Enum.TextXAlignment.Center
local clubLabel=label(hud,"CENTRAL DE CAMPO",10,colors.cyan,UDim2.fromOffset(70,10),UDim2.fromOffset(240,17),Enum.Font.GothamBold)
local venueLabel=label(hud,"",19,colors.white,UDim2.fromOffset(70,27),UDim2.fromOffset(242,29),Enum.Font.GothamBlack)
local statLabel=label(hud,"",13,colors.muted,UDim2.fromOffset(14,61),UDim2.fromOffset(298,22))
local record=label(hud,"",12,colors.white,UDim2.fromOffset(14,82),UDim2.fromOffset(298,19))
local equippedLabel=label(hud,"",11,colors.muted,UDim2.fromOffset(14,100),UDim2.fromOffset(298,17))
local bar=frame(hud,UDim2.fromOffset(298,7),UDim2.fromOffset(14,122),colors.raised)
local fill=frame(bar,UDim2.fromScale(0,1),UDim2.fromScale(0,0),colors.lime)
gradient(fill,colors.cyan,colors.lime)
for i=1,9 do
 flat(bar,UDim2.fromOffset(1,7),UDim2.fromScale(i/10,0),colors.ink)
end
local nextLabel=label(hud,"",10,colors.muted,UDim2.fromOffset(14,134),UDim2.fromOffset(298,17))
local wallet=frame(root,UDim2.fromOffset(170,54),UDim2.new(1,-186,0,16),colors.ink)
local coinIcon=flat(wallet,UDim2.fromOffset(30,30),UDim2.fromOffset(12,12),colors.gold,30)
flat(coinIcon,UDim2.fromOffset(20,20),UDim2.fromOffset(5,5),colors.ink,20)
flat(coinIcon,UDim2.fromOffset(3,10),UDim2.fromOffset(14,10),colors.gold,2)
local walletLabel=label(wallet,"CARTEIRA",9,colors.muted,UDim2.fromOffset(52,6),UDim2.fromOffset(108,17),Enum.Font.GothamBold)
local coins=label(wallet,"",17,colors.white,UDim2.fromOffset(52,23),UDim2.fromOffset(108,25),Enum.Font.GothamBlack)
local menu=frame(root,UDim2.fromOffset(200,330),UDim2.new(1,-216,0,124))
menu.BackgroundTransparency=0.08
label(menu,"CENTRAL DE JOGO",11,colors.cyan,UDim2.fromOffset(14,8),UDim2.fromOffset(170,22),Enum.Font.GothamBlack)
local menuToggle=button(root,"CENTRAL  −",UDim2.new(1,-216,0,74),UDim2.fromOffset(200,40),colors.panel)
local menuTouched=false
local function setMenu(open)
 menu.Visible=open
 menuToggle.Text=open and "CENTRAL  −" or "CENTRAL  +"
end
setMenu(camera and camera.ViewportSize.X>=900 or false)
menuToggle.Activated:Connect(function() menuTouched=true; setMenu(not menu.Visible) end)
local modal, shade, list, title, filter
local profile
local landingIndex=nil
local function read()
 local raw=player:GetAttribute("Profile")
 if raw then local ok,p=pcall(function() return Http:JSONDecode(raw) end); if ok then profile=p end end
end
local function refresh()
 read()
 if not profile then return end
 local venue=landingIndex or player:GetAttribute("Venue") or 1
 local s=C.Stadiums[venue] or C.Stadiums[1]
 venueLabel.Text=s.Name
 venueLabel.TextScaled=true
 clubLabel.Text=s.Club
 crestText.Text=string.upper(string.sub(s.Club,1,2))
 crest.BackgroundColor3=s.Color
 clubLabel.TextColor3=s.Color
 statLabel.Text=string.format("Força %d   •   Estádios %d/%d",profile.Stats.Strength,profile.Unlocked,#C.Stadiums)
 record.Text=string.format("Recorde  %.0f m",profile.BestDistance)
 local si,ri=profile.Equipped:match("^(%d+):(%d+)$")
 if si and ri then equippedLabel.Text="Em campo  /  "..C.Card(tonumber(si),tonumber(ri)).Name end
 local amount=tostring(math.floor(profile.Coins))
 local formatted=amount:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
 coins.Text=formatted
 local n=C.Stadiums[profile.Unlocked+1]
 local progress=n and math.clamp(profile.BestDistance/n.Distance,0,1) or 1
 tween(fill,0.25,{Size=UDim2.fromScale(progress,1)})
 nextLabel.Text=n and ("Próximo marco  •  "..n.Distance.." m") or "Todos os estádios liberados"
end
local toast=frame(root,UDim2.fromOffset(350,42),UDim2.new(0.5,-175,0,18),colors.ink)
local toastText=label(toast,"",13,colors.white,UDim2.fromOffset(10,0),UDim2.new(1,-20,1,0),Enum.Font.GothamBold)
toastText.TextXAlignment=Enum.TextXAlignment.Center; toast.Visible=false
local toastId=0
local function notify(msg)
 toastId+=1; local id=toastId
 toastText.Text=tostring(msg); toast.Visible=true
 task.delay(3,function() if id==toastId then toast.Visible=false end end)
end
local sequence=frame(root,UDim2.fromOffset(300,48),UDim2.new(0.5,-150,0,18),colors.ink)
gradient(sequence,Color3.fromRGB(22,72,130),Color3.fromRGB(94,35,151),10)
local sequenceText=label(sequence,"",15,colors.white,UDim2.fromOffset(8,0),UDim2.new(1,-16,1,0),Enum.Font.GothamBlack)
sequenceText.TextXAlignment=Enum.TextXAlignment.Center
sequence.Visible=false
local sequenceId=0
local function showSequence(text,seconds)
 sequenceId+=1; local id=sequenceId
 sequenceText.Text=text; sequence.Visible=true
 task.delay(seconds,function() if sequenceId==id then sequence.Visible=false end end)
end
local selected="Strength"
local training, charge, chargeHeld, trainPending=false,nil,false,false
local follow=false
local flightActive=false
local inFlight=false
local flightSpeed=0
local compactHud=false
local runAwaiting=false
local lastStrike=0
local activePage
local function close()
 if modal then modal:Destroy(); modal=nil; list=nil end
 if shade then shade:Destroy(); shade=nil end
 activePage=nil
end
local function page(name)
 close(); activePage=name
 shade=Instance.new("TextButton"); shade.Text=""; shade.AutoButtonColor=false
 shade.BackgroundColor3=colors.ink; shade.BackgroundTransparency=0.35; shade.BorderSizePixel=0
 shade.Size=UDim2.fromScale(1,1); shade.Parent=root; shade.Activated:Connect(close)
 modal=frame(root,UDim2.new(1,-28,0,430),UDim2.fromScale(0.5,0.5),colors.ink)
 modal.AnchorPoint=Vector2.new(0.5,0.5)
 local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(530,430); limit.Parent=modal
 flat(modal,UDim2.new(1,-32,0,3),UDim2.fromOffset(16,3),colors.cyan,3)
 label(modal,"FOOTBALL KICK  /  CENTRAL",10,colors.cyan,UDim2.fromOffset(18,10),UDim2.fromOffset(240,17),Enum.Font.GothamBold)
 title=label(modal,name,21,colors.white,UDim2.fromOffset(18,27),UDim2.new(1,-78,0,32),Enum.Font.GothamBlack)
 title.TextTruncate=Enum.TextTruncate.AtEnd
 button(modal,"×",UDim2.new(1,-50,0,17),UDim2.fromOffset(34,34),colors.raised,close)
 flat(modal,UDim2.new(1,-32,0,1),UDim2.fromOffset(16,65),colors.raised)
 list=Instance.new("ScrollingFrame"); list.Position=UDim2.fromOffset(14,76); list.Size=UDim2.new(1,-28,1,-90)
 list.BackgroundTransparency=1; list.BorderSizePixel=0; list.ScrollBarThickness=4
 list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.CanvasSize=UDim2.new(); list.Parent=modal
 local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.Parent=list
end
local function row(heading,detail,col,caption,fn)
 local r=frame(list,UDim2.new(1,-8,0,65),UDim2.new(),colors.panel)
 local stripe=frame(r,UDim2.fromOffset(4,43),UDim2.fromOffset(8,11),col or colors.blue)
 local headingLabel=label(r,heading,15,colors.white,UDim2.fromOffset(20,7),UDim2.new(1,caption and -136 or -32,0,24),Enum.Font.GothamBold)
 headingLabel.TextTruncate=Enum.TextTruncate.AtEnd
 local detailLabel=label(r,detail,12,colors.muted,UDim2.fromOffset(20,32),UDim2.new(1,caption and -136 or -32,0,23))
 detailLabel.TextTruncate=Enum.TextTruncate.AtEnd
 if caption then button(r,caption,UDim2.new(1,-114,0,13),UDim2.fromOffset(104,39),colors.raised,fn) end
end
local statNames={Strength="Força",Power="Potência",Precision="Precisão",Control="Controle"}
local function trainingPage()
 page("Treinamento")
 for _,stat in ipairs(C.Training.Stats) do
  local id=stat
  row(statNames[id], "Nível "..(profile and profile.Stats[id] or 0),colors.lime,"Treinar",function()
   selected=id; close(); action:FireServer("TrainStart",id); trainPending=true
  end)
 end
end
local function upgradesPage()
 page("Melhorias")
 if not profile then return end
 for _,u in ipairs(C.Upgrades) do
  local id=u.Id; local level=profile.Upgrades[id]; local cost=C.UpgradeCost(u.Base,level)
  row(u.Name.."  ·  "..level,u.Description,colors.blue,level>=20 and "Máximo" or tostring(cost).." ◆",function()
   action:FireServer("Buy",id)
  end)
 end
end
local function stadiumDetail(index)
 page(C.Stadiums[index].Name)
 local s=C.Stadiums[index]
 row(s.Club,"Marco "..s.Distance.." m",s.Color,nil,nil)
 row("Viagem","Entre em campo nesta arena",s.Color,"Visitar",function()
  action:FireServer("Visit",index); close()
 end)
 if profile and index<=profile.Unlocked then
  row("Recompensa","Chance conforme raridade",s.Color,C.PackCost(index).." ◆",function()
   action:FireServer("Pack",index)
  end)
 else
  row("Recompensa bloqueada","Atinja o marco para liberar os cards",s.Color,nil,nil)
 end
 for _,r in ipairs(C.Rarities) do row(r.Name,tostring(r.Weight).."% de chance",r.Color,nil,nil) end
end
local function stadiumPage()
 page("Estádios")
 for i,s in ipairs(C.Stadiums) do
  local index=i
  local unlocked=profile and i<=profile.Unlocked
  row(s.Club,s.Name.."  ·  "..s.Distance.." m"..(unlocked and "" or "  ·  Cards bloqueados"),s.Color,
   "Abrir",function() stadiumDetail(index) end)
 end
end
local function collectionPage()
 page("Coleção")
 button(modal,filter and C.Rarities[filter].Name or "Todas",UDim2.new(1,-188,0,19),UDim2.fromOffset(130,32),colors.raised,function()
  filter=(filter or 0)+1
  if filter>#C.Rarities then filter=nil end
  collectionPage()
 end)
 if not profile then return end
 for i=1,#C.Stadiums do
  for rarity=1,#C.Rarities do
   local card=C.Card(i,rarity)
   if profile.Cards[card.Id] and (not filter or filter==rarity) then
    local col=C.Rarities[rarity].Color
    local r=frame(list,UDim2.new(1,-8,0,90),UDim2.new(),colors.panel)
    local badge=frame(r,UDim2.fromOffset(53,68),UDim2.fromOffset(9,11),col)
    local shirt=frame(badge,UDim2.fromOffset(29,30),UDim2.fromOffset(12,22),colors.ink)
    frame(shirt,UDim2.fromOffset(8,13),UDim2.fromOffset(-5,1),colors.ink)
    frame(shirt,UDim2.fromOffset(8,13),UDim2.fromOffset(26,1),colors.ink)
    local playerName=label(r,card.Name,14,colors.white,UDim2.fromOffset(72,6),UDim2.new(1,-174,0,21),Enum.Font.GothamBold)
    playerName.TextTruncate=Enum.TextTruncate.AtEnd
    label(r,string.format("%s  ·  OVR %d  ·  ×%.2f",C.Rarities[rarity].Name,card.Overall,card.Multiplier),
     11,col,UDim2.fromOffset(72,30),UDim2.new(1,-174,0,18))
    label(r,string.format("Nível %d  ·  F %d  P %d  C %d",profile.CardLevels[card.Id] or 1,card.Strength,card.Precision,card.Control),
     11,colors.muted,UDim2.fromOffset(72,51),UDim2.new(1,-174,0,18))
    button(r,profile.Equipped==card.Id and "Ativo" or "Equipar",UDim2.new(1,-98,0,24),UDim2.fromOffset(88,39),colors.raised,function()
     action:FireServer("Equip",card.Id)
    end)
   end
  end
 end
end
local function navIcon(parent,index,accent)
 local icon=flat(parent,UDim2.fromOffset(28,28),UDim2.fromOffset(7,6),colors.ink,7)
 if index==1 then
  local ring=flat(icon,UDim2.fromOffset(17,17),UDim2.fromOffset(5,5),accent,20)
  flat(ring,UDim2.fromOffset(11,11),UDim2.fromOffset(3,3),colors.ink,20)
  flat(ring,UDim2.fromOffset(5,5),UDim2.fromOffset(6,6),accent,10)
 elseif index==2 then
  local back=flat(icon,UDim2.fromOffset(13,17),UDim2.fromOffset(5,4),accent,3)
  back.Rotation=-12
  local card=flat(icon,UDim2.fromOffset(13,17),UDim2.fromOffset(10,7),accent,3)
  flat(card,UDim2.fromOffset(7,5),UDim2.fromOffset(3,3),colors.ink,2)
 elseif index==3 then
  for i=1,3 do
   flat(icon,UDim2.fromOffset(4,5+i*4),UDim2.fromOffset(4+i*6,22-(5+i*4)),accent,2)
  end
 elseif index==4 then
  flat(icon,UDim2.fromOffset(19,3),UDim2.fromOffset(4,7),accent,2)
  for i=0,2 do flat(icon,UDim2.fromOffset(3,12),UDim2.fromOffset(5+i*7,10),accent,2) end
 elseif index==5 then
  local medal=flat(icon,UDim2.fromOffset(15,15),UDim2.fromOffset(6,5),accent,20)
  flat(medal,UDim2.fromOffset(7,7),UDim2.fromOffset(4,4),colors.ink,10)
  flat(icon,UDim2.fromOffset(5,7),UDim2.fromOffset(11,19),accent,2)
 else
  local question=label(icon,"?",18,accent,UDim2.new(),UDim2.fromScale(1,1),Enum.Font.GothamBlack)
  question.TextXAlignment=Enum.TextXAlignment.Center
 end
end
local function nav(text,index,accent,fn)
 local b=button(menu,"",UDim2.fromOffset(9,34+(index-1)*48),UDim2.fromOffset(182,43),colors.raised,function()
  setMenu(false); fn()
 end)
 navIcon(b,index,accent)
 label(b,text,14,colors.white,UDim2.fromOffset(43,0),UDim2.fromOffset(113,43),Enum.Font.GothamBold)
 label(b,"›",18,accent,UDim2.fromOffset(159,0),UDim2.fromOffset(16,43),Enum.Font.GothamBold)
end
local function challengesPage()
 page("Desafios")
 if not profile then return end
 for _,challenge in ipairs(C.Challenges) do
  local id=challenge.Id
  local progress=C.ChallengeProgress(profile,challenge)
  local claimed=profile.Claimed and profile.Claimed[id]
  local ready=progress>=challenge.Goal
  local detail=string.format("%d / %d  ·  +%d ◆",math.min(progress,challenge.Goal),challenge.Goal,challenge.Reward)
  row(challenge.Name,detail,ready and colors.lime or colors.blue,
   claimed and "Recebido" or (ready and "Resgatar" or nil),
   not claimed and ready and function() action:FireServer("Claim",id) end or nil)
 end
end
local function helpPage()
 page("Como jogar")
 row("01  /  Mire","Arraste a barra de mira ou use Q e R.",colors.cyan,nil,nil)
 row("02  /  Prepare o chute","Segure F ou o botão CHUTAR.",colors.blue,nil,nil)
 row("03  /  Solte no verde","O marcador verde melhora a potência.",colors.lime,nil,nil)
 row("04  /  Explore","A câmera acompanha a bola até o estádio.",colors.gold,nil,nil)
 row("05  /  Evolua","Treine, equipe cartas e resgate desafios.",colors.violet,nil,nil)
end
nav("Treinos",1,colors.cyan,trainingPage)
nav("Coleção",2,colors.violet,collectionPage)
nav("Melhorias",3,colors.lime,upgradesPage)
nav("Estádios",4,colors.gold,stadiumPage)
nav("Desafios",5,colors.cyan,challengesPage)
nav("Como jogar",6,colors.gold,helpPage)
local function redraw()
 if activePage=="Melhorias" then upgradesPage()
 elseif activePage=="Coleção" then collectionPage()
 elseif activePage=="Estádios" then stadiumPage()
 elseif activePage=="Desafios" then challengesPage()
 elseif activePage=="Como jogar" then helpPage()
 elseif activePage=="Treinamento" then trainingPage() end
end
local controls=frame(root,UDim2.fromOffset(354,78),UDim2.new(0.5,-177,1,-96))
local train=button(controls,"Treinar [E]",UDim2.fromOffset(8,8),UDim2.fromOffset(128,62),colors.raised)
local kick=button(controls,"Segure para chutar [F]",UDim2.fromOffset(143,8),UDim2.fromOffset(203,62),colors.blue)
gradient(kick,Color3.fromRGB(22,151,143),Color3.fromRGB(26,105,150),15)
for _,child in ipairs(kick:GetChildren()) do
 if child:IsA("TextLabel") then
  child.Position=UDim2.fromOffset(0,-7); child.Size=UDim2.new(1,0,1,0)
  child.TextSize=19
 end
end
local kickHint=label(kick,"F  /  SEGURE E SOLTE",9,colors.white,UDim2.new(0,0,1,-23),UDim2.new(1,0,0,15),Enum.Font.GothamBold)
kickHint.TextXAlignment=Enum.TextXAlignment.Center
local aim=0
local aimPanel=frame(root,UDim2.fromOffset(320,48),UDim2.new(0.5,-160,1,-155),colors.ink)
local aimText=label(aimPanel,"MIRA  /  CENTRO",10,colors.cyan,UDim2.fromOffset(12,2),UDim2.fromOffset(240,18),Enum.Font.GothamBlack)
local aimHint=label(aimPanel,"Q / R",9,colors.muted,UDim2.new(1,-54,0,2),UDim2.fromOffset(42,18),Enum.Font.GothamBold)
local aimTrack=frame(aimPanel,UDim2.fromOffset(232,8),UDim2.fromOffset(44,29),colors.raised)
aimTrack.Active=true
local aimKnob=frame(aimTrack,UDim2.fromOffset(10,14),UDim2.new(0.5,-5,0.5,-7),colors.cyan)
local aimLeft=button(aimPanel,"‹",UDim2.fromOffset(8,20),UDim2.fromOffset(30,23),colors.raised)
local aimRight=button(aimPanel,"›",UDim2.fromOffset(282,20),UDim2.fromOffset(30,23),colors.raised)
local function setAim(value)
 aim=math.clamp(value,-1,1)
 aimKnob.Position=UDim2.new((aim+1)/2,-5,0.5,-7)
 local dir=math.abs(aim)<0.05 and "CENTRO" or (aim<0 and "ESQUERDA" or "DIREITA")
 aimText.Text=string.format("MIRA  /  %s  ·  %d%%",dir,math.floor(math.abs(aim)*100+0.5))
end
local function aimAt(x)
 local width=aimTrack.AbsoluteSize.X
 if width>0 then setAim((x-aimTrack.AbsolutePosition.X)/width*2-1) end
end
aimLeft.Activated:Connect(function() setAim(aim-0.2) end)
aimRight.Activated:Connect(function() setAim(aim+0.2) end)
local dragging
aimTrack.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
  dragging=i; aimAt(i.Position.X)
 end
end)
UIS.InputChanged:Connect(function(i)
 if dragging and (i==dragging or (dragging.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
  aimAt(i.Position.X)
 end
end)
UIS.InputEnded:Connect(function(i)
 if dragging and (i==dragging or
  (dragging.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)) then dragging=nil end
end)
setAim(0)
local meter=frame(root,UDim2.fromOffset(320,58),UDim2.new(0.5,-160,1,-216),colors.ink)
local meterText=label(meter,"",11,colors.muted,UDim2.fromOffset(12,3),UDim2.fromOffset(295,20),Enum.Font.GothamBold)
local track=frame(meter,UDim2.fromOffset(296,11),UDim2.fromOffset(12,32),colors.raised)
local meterFill=frame(track,UDim2.fromScale(0,1),UDim2.fromScale(0,0),colors.blue)
local target=frame(track,UDim2.fromOffset(3,15),UDim2.new(0.84,-1,0,-2),colors.lime)
meter.Visible=false
local function animate(kind)
 if kind=="Train" then Cinematic.Train(player.Character) end
end
local function burst(pos,col)
 for i=1,12 do
  local p=Instance.new("Part"); p.Size=Vector3.new(0.18,0.18,0.65); p.Material=Enum.Material.Neon
  p.Color=col; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CFrame=CFrame.new(pos)
  p.Parent=WS
  local d=Vector3.new(math.random(-8,8),math.random(2,10),math.random(-8,8))
  tween(p,0.45,{Position=pos+d,Transparency=1})
  task.delay(0.5,function() p:Destroy() end)
 end
end
local function trainAction()
 if flightActive or chargeHeld then return end
 if training then action:FireServer("TrainEnd"); training=false; trainPending=false; meter.Visible=charge~=nil
 elseif not trainPending then
  trainPending=true; action:FireServer("TrainStart",selected)
  task.delay(2,function() trainPending=false end)
 end
end
local function startKick()
 if chargeHeld or flightActive or training or trainPending then return end
 if not profile then notify("Carregando perfil..."); return end
 chargeHeld=true
 Cinematic.Charge(player.Character)
 action:FireServer("KickStart")
end
local function endKick()
 if not chargeHeld then return end
 chargeHeld=false; charge=nil
 lastStrike=os.clock()
 action:FireServer("KickEnd",aim)
 task.delay(1.5,function()
  if not flightActive and not chargeHeld then Cinematic.Cancel(player.Character) end
 end)
 meter.Visible=training~=false
end
train.Activated:Connect(trainAction)
kick.Text="CHUTAR"
local pointerKick
local lastPointerRelease=-math.huge
kick.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
  startKick()
  if chargeHeld then pointerKick=i end
 end
end)
UIS.InputEnded:Connect(function(i)
 if pointerKick and (i==pointerKick or
  (pointerKick.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)) then
  pointerKick=nil; lastPointerRelease=os.clock(); endKick()
 end
end)
kick.Activated:Connect(function()
 if os.clock()-lastPointerRelease<0.5 or flightActive or training or trainPending or not profile then return end
 if chargeHeld then
  pointerKick=nil; lastPointerRelease=os.clock(); endKick()
 else
  lastStrike=os.clock()
  action:FireServer("KickTap",aim)
 end
end)
Context:BindActionAtPriority("FootballKick",function(_,state)
 if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then startKick()
 elseif state==Enum.UserInputState.End then endKick()
 elseif state==Enum.UserInputState.Cancel then
  chargeHeld=false; charge=nil; Cinematic.Cancel(player.Character)
 end
 return Enum.ContextActionResult.Sink
end,false,Enum.ContextActionPriority.High.Value,Enum.KeyCode.F,Enum.KeyCode.ButtonR2)
UIS.InputBegan:Connect(function(i,processed)
 Cinematic.SkipArrival()
 if processed then return end
 if i.KeyCode==Enum.KeyCode.E then trainAction()
 elseif i.KeyCode==Enum.KeyCode.Q then setAim(aim-0.2)
 elseif i.KeyCode==Enum.KeyCode.R then setAim(aim+0.2)
 elseif i.KeyCode==Enum.KeyCode.Escape then close() end
end)
local followExit=button(root,"Voltar câmera",UDim2.new(0.5,-70,0,68),UDim2.fromOffset(140,34),colors.raised,function()
 -- The camera is restored by the handler installed below.
end)
followExit.Visible=false
local function stopFollow()
 Cinematic.StopCamera()
 follow=false; followExit.Visible=false
end
followExit.Activated:Connect(stopFollow)
local function sound(kind)
 local id=C.Audio[kind]
 if type(id)~="string" or id=="" then return end
 local s=Instance.new("Sound"); s.SoundId=id; s.Volume=0.65; s.Parent=gui
 s:Play(); game:GetService("Debris"):AddItem(s,10)
end
local function rewardCard(index,rarity,discovery,level,evolved)
 local card=C.Card(index,rarity)
 local r=C.Rarities[rarity]
 page(discovery and "Estádio descoberto!" or (evolved and "Jogador evoluiu!" or "Recompensa"))
 local banner=frame(list,UDim2.new(1,-8,0,175),UDim2.new(),r.Color)
 local headline=label(banner,discovery and C.Stadiums[index].Name or r.Name,23,colors.ink,
  UDim2.fromOffset(16,12),UDim2.new(1,-32,0,36),Enum.Font.GothamBlack)
 label(banner,card.Name..(level and ("  ·  Nível "..level) or ""),17,colors.ink,UDim2.fromOffset(16,53),UDim2.new(1,-32,0,27),Enum.Font.GothamBold)
 label(banner,string.format("%s  ·  OVR %d  ·  ×%.2f",r.Name,card.Overall,card.Multiplier),14,colors.ink,
  UDim2.fromOffset(16,84),UDim2.new(1,-32,0,24))
 button(banner,"Equipar jogador",UDim2.fromOffset(16,122),UDim2.fromOffset(160,39),colors.ink,function()
  action:FireServer("Equip",card.Id); close()
 end)
 banner.Size=UDim2.new(1,-8,0,120)
 tween(banner,0.3,{Size=UDim2.new(1,-8,0,175)})
 sound("Unlock")
end
feedback.OnClientEvent:Connect(function(kind,a,b,c,d)
 if kind=="Message" then
  if a=="Melhoria adquirida!" then sound("Purchase") end
  notify(a)
 elseif kind=="TrainStart" then
  selected=a; training=b; trainPending=false; meter.Visible=true; train.Text="Finalizar [E]"
 elseif kind=="TrainResult" then
  training=false; train.Text="Treinar [E]"; meter.Visible=charge~=nil
  sound("Train"); if not flightActive then animate("Train") end
  notify(statNames[a].." +"..b..(c and "  •  Timing perfeito!" or ""))
  local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if r then burst(r.Position,colors.lime) end
 elseif kind=="Charge" then
  if chargeHeld then charge=a; meter.Visible=true end
 elseif kind=="RunUp" then
  if player.Character then
   landingIndex=nil
   flightActive=true; runAwaiting=true; chargeHeld=false; charge=nil; meter.Visible=training~=false
   Cinematic.RunUp(player.Character,b,c)
   Cinematic.RunCamera(player.Character,a,b,c)
   task.delay(c+2,function()
    if runAwaiting then
     runAwaiting=false; flightActive=false
     stopFollow(); Cinematic.Cancel(player.Character)
     notify("Chute cancelado. Tente novamente.")
    end
   end)
  end
 elseif kind=="Flight" then
  flightActive=true; inFlight=true; runAwaiting=false; charge=nil; chargeHeld=false; meter.Visible=training~=false; sound("Kick")
  flightSpeed=type(d)=="table" and typeof(d.Velocity)=="Vector3" and d.Velocity.Magnitude or 0
  local ball=WS:FindFirstChild(a)
  if ball and not ball:IsA("BasePart") then ball=nil end
  if ball or d then
   follow=Cinematic.Follow(ball,player.Character,c,d,C)
   followExit.Visible=follow
  end
  if b then notify("Chute perfeito!") end
 elseif kind=="FlightSync" then
  if typeof(b)=="Vector3" then flightSpeed=b.Magnitude end
  Cinematic.SyncFlight(a,b,c)
 elseif kind=="Landing" then
  landingIndex=C.Stadiums[c] and c or nil
  local venue=landingIndex and C.Stadiums[landingIndex]
  refresh()
  if venue then showSequence("ATERRISSAGEM  /  "..venue.Name,2.1) end
  if follow then Cinematic.Landing(a,Cinematic.GetFlightBall(),venue) end
 elseif kind=="KickVisual" then
  if a==player.UserId then return end
  local who=Players:GetPlayerByUserId(a)
  if who and who.Character and typeof(b)=="Vector3" and type(c)=="number" and type(d)=="number" then
   local cam=WS.CurrentCamera
   if who==player or (cam and (cam.CFrame.Position-b).Magnitude<180) then
    Cinematic.RunUp(who.Character,c,d)
   end
  end
 elseif kind=="Result" then
  inFlight=false
  local venue=C.Stadiums[d] or (landingIndex and C.Stadiums[landingIndex])
  -- Keep the landing shot visible behind the reward reveal. The next kick
  -- explicitly resets the ball on the server.
  close(); flightActive=true
  RewardCinema.Play(pg,{distance=a,coins=b,cards=c,venue=venue and venue.Name},C,function()
  stopFollow(); flightActive=false; landingIndex=nil; refresh()
  page("Resultado do chute")
  row("Distância",string.format("%.0f metros",a),colors.lime,nil,nil)
  if venue then row("Estádio da queda",venue.Name.."  /  "..venue.Club,venue.Color,nil,nil) end
  row("Recompensa","+"..b.." moedas",colors.blue,nil,nil)
  if c then
   for _,card in ipairs(c) do
    row(C.Stadiums[card.Stadium].Name,"Estádio descoberto",C.Stadiums[card.Stadium].Color,"Ver card",function()
     rewardCard(card.Stadium,card.Rarity,true,card.Level,card.Evolved)
    end)
   end
   if #c>0 then sound("Unlock") end
  end
  end)
 elseif kind=="Reward" then
  close(); flightActive=true
  RewardCinema.Play(pg,{cards={{Stadium=a,Rarity=b}}},C,function()
   flightActive=false; rewardCard(a,b,false,c,d)
  end)
 elseif kind=="Venue" then
  refresh(); showSequence(C.Stadiums[a].Name.."  /  "..C.Stadiums[a].Club,2.5)
 end
end)
local flags={}
local function addFlag(f) if f:IsA("BasePart") then flags[f]=f.CFrame end end
for _,f in ipairs(Collection:GetTagged("VenueFlag")) do addFlag(f) end
Collection:GetInstanceAddedSignal("VenueFlag"):Connect(addFlag)
Collection:GetInstanceRemovedSignal("VenueFlag"):Connect(function(f) flags[f]=nil end)
local flagClock=0
Run.RenderStepped:Connect(function(dt)
 controls.Visible=not flightActive
 aimPanel.Visible=not flightActive and not training
 local guideVenue=player:GetAttribute("Venue") or 1
 local guideOrigin=Vector3.new((guideVenue-1)*C.World.Spacing+(player.UserId%5-2)*1.8,C.World.BallY,12)
 local stability=1
 if profile then
  local si,ri=profile.Equipped:match("^(%d+):(%d+)$")
  local card=C.Card(tonumber(si) or 1,tonumber(ri) or 1)
  stability=1/(1+0.015*profile.Upgrades.Control+0.002*profile.Stats.Control+card.Control*0.001)
 end
 AimGuide.Update(guideOrigin,Vector3.new(aim*0.22*stability,0,-1),profile~=nil and not flightActive and not training and not trainPending)
 flagClock+=dt
 if flagClock>=0.08 then
  flagClock=0
  local cam=WS.CurrentCamera
  if cam then
   for flag,base in pairs(flags) do
    if (cam.CFrame.Position-base.Position).Magnitude<220 then
     flag.CFrame=base*CFrame.Angles(0,math.sin(os.clock()*3+base.Position.X)*0.12,0)
    end
   end
  end
 end
 local t=WS:GetServerTimeNow()
 local value
 if charge and chargeHeld then
  local phase=((t-charge)/1.2)%2; value=phase<=1 and phase or 2-phase
  meterText.Text="CHUTE  /  solte no marcador"
 elseif training then
  local phase=((t-training)/C.Training.Duration)%2; value=phase<=1 and phase or 2-phase
  meterText.Text="TREINO  /  finalize no marcador"
 end
 if value then
  meterFill.Size=UDim2.fromScale(value,1)
  local tolerance=0.1
  if charge and chargeHeld and profile then
   local si,ri=profile.Equipped:match("^(%d+):(%d+)$")
   local card=C.Card(tonumber(si) or 1,tonumber(ri) or 1)
   tolerance=math.min(0.22,0.08+0.002*profile.Upgrades.Precision+0.001*profile.Stats.Precision+card.Precision*0.0003)
  end
  meterFill.BackgroundColor3=math.abs(value-0.84)<=tolerance and colors.lime or colors.blue
 elseif not charge and not training then meter.Visible=false end
 if inFlight then
  meter.Visible=true
  meter.Position=UDim2.new(0.5,-160,1,compactHud and -132 or -82)
  local distance=player:GetAttribute("FlightMeters") or 0
  meterText.Text=string.format("VÔO  /  %d m     •     %.0f km/h",distance,flightSpeed*C.MetersPerStud*3.6)
  local nextVenue=profile and C.Stadiums[profile.Unlocked+1]
  meterFill.Size=UDim2.fromScale(nextVenue and math.clamp(distance/nextVenue.Distance,0.02,1) or 1,1)
  meterFill.BackgroundColor3=colors.cyan
 else
  meter.Position=UDim2.new(0.5,-160,1,compactHud and -266 or -216)
 end
end)
player:GetAttributeChangedSignal("Profile"):Connect(function() refresh(); redraw() end)
player:GetAttributeChangedSignal("Venue"):Connect(refresh)
player:GetAttributeChangedSignal("SessionOnly"):Connect(function()
 if player:GetAttribute("SessionOnly") then notify("Progresso disponível apenas nesta sessão.") end
end)
player.CharacterRemoving:Connect(function(char)
 RewardCinema.Stop(); stopFollow(); Cinematic.Cancel(char)
 runAwaiting=false; flightActive=false; inFlight=false; landingIndex=nil; refresh()
end)
player.CharacterAdded:Connect(function()
 RewardCinema.Stop()
 stopFollow(); Cinematic.Cancel(player.Character); flightActive=false; charge=nil; chargeHeld=false; training=false; trainPending=false
 train.Text="Treinar [E]"; meter.Visible=false
end)
task.spawn(function()
 local char=player.Character or player.CharacterAdded:Wait()
 local rootPart=char:WaitForChild("HumanoidRootPart",10)
 local world=WS:WaitForChild("FootballWorld",20)
 if not rootPart or not world then return end
 local deadline=os.clock()+12
 while world:GetAttribute("RouteReady_1")~=true and os.clock()<deadline do task.wait(0.2) end
 if player.Character==char and not flightActive and not chargeHeld and not training
  and char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").MoveDirection.Magnitude==0
  and world:GetAttribute("RouteReady_1")==true then
  showSequence("DIA DE JOGO  /  ACADEMIA",2.2)
  Cinematic.Arrival(char)
 end
end)
-- Keep the pitch visible on small screens and leave room for Roblox touch controls.
local function arrangeHud()
 local cam=WS.CurrentCamera
 if not cam then return end
 local compact=cam.ViewportSize.X<800
 compactHud=compact
 if compact then
  hud.Size=UDim2.fromOffset(244,125); hud.Position=UDim2.fromOffset(12,52)
  hudAccent.Size=UDim2.fromOffset(216,3)
  crest.Size=UDim2.fromOffset(36,34); crest.Position=UDim2.fromOffset(12,13)
  crestText.TextSize=14; crestInset.Visible=false
  clubLabel.Position=UDim2.fromOffset(55,8); clubLabel.Size=UDim2.fromOffset(180,15)
  venueLabel.Position=UDim2.fromOffset(55,23); venueLabel.Size=UDim2.fromOffset(178,24)
  statLabel.Position=UDim2.fromOffset(12,49); statLabel.Size=UDim2.fromOffset(220,20)
  record.Position=UDim2.fromOffset(12,68); record.Size=UDim2.fromOffset(220,19)
  equippedLabel.Visible=false
  bar.Position=UDim2.fromOffset(12,91); bar.Size=UDim2.fromOffset(220,7)
  nextLabel.Position=UDim2.fromOffset(12,101); nextLabel.Size=UDim2.fromOffset(220,18)
  wallet.Size=UDim2.fromOffset(118,48); wallet.Position=UDim2.new(1,-130,0,16)
  coinIcon.Size=UDim2.fromOffset(25,25); coinIcon.Position=UDim2.fromOffset(8,11)
  walletLabel.Position=UDim2.fromOffset(39,5); walletLabel.Size=UDim2.fromOffset(73,16)
  coins.Position=UDim2.fromOffset(39,22); coins.Size=UDim2.fromOffset(73,21); coins.TextSize=14
  menuToggle.Size=UDim2.fromOffset(118,36); menuToggle.Position=UDim2.new(1,-130,0,74)
  menu.Position=UDim2.new(1,-212,0,116)
  controls.Position=UDim2.new(0.5,-177,1,-146)
  aimPanel.Position=UDim2.new(0.5,-160,1,-205)
  if not inFlight then meter.Position=UDim2.new(0.5,-160,1,-266) end
  toast.Position=UDim2.new(0.5,-175,0.36,0)
  sequence.Position=UDim2.new(0.5,-150,0.30,0)
  followExit.Position=UDim2.new(0.5,-70,0.30,52)
  if not menuTouched then setMenu(false) end
 else
  hud.Size=UDim2.fromOffset(326,155); hud.Position=UDim2.fromOffset(16,52)
  hudAccent.Size=UDim2.fromOffset(298,3)
  crest.Size=UDim2.fromOffset(46,43); crest.Position=UDim2.fromOffset(14,14)
  crestText.TextSize=19; crestInset.Visible=true
  clubLabel.Position=UDim2.fromOffset(70,10); clubLabel.Size=UDim2.fromOffset(240,17)
  venueLabel.Position=UDim2.fromOffset(70,27); venueLabel.Size=UDim2.fromOffset(242,29)
  statLabel.Position=UDim2.fromOffset(14,61); statLabel.Size=UDim2.fromOffset(298,22)
  record.Position=UDim2.fromOffset(14,82); record.Size=UDim2.fromOffset(298,19)
  equippedLabel.Visible=true
  bar.Position=UDim2.fromOffset(14,122); bar.Size=UDim2.fromOffset(298,7)
  nextLabel.Position=UDim2.fromOffset(14,134); nextLabel.Size=UDim2.fromOffset(298,17)
  wallet.Size=UDim2.fromOffset(170,54); wallet.Position=UDim2.new(1,-186,0,16)
  coinIcon.Size=UDim2.fromOffset(30,30); coinIcon.Position=UDim2.fromOffset(12,12)
  walletLabel.Position=UDim2.fromOffset(52,6); walletLabel.Size=UDim2.fromOffset(108,17)
  coins.Position=UDim2.fromOffset(52,23); coins.Size=UDim2.fromOffset(108,25); coins.TextSize=17
  menuToggle.Size=UDim2.fromOffset(200,40); menuToggle.Position=UDim2.new(1,-216,0,74)
  menu.Position=UDim2.new(1,-216,0,124)
  controls.Position=UDim2.new(0.5,-177,1,-96)
  aimPanel.Position=UDim2.new(0.5,-160,1,-155)
  if not inFlight then meter.Position=UDim2.new(0.5,-160,1,-216) end
  toast.Position=UDim2.new(0.5,-175,0,18)
  sequence.Position=UDim2.new(0.5,-150,0,18)
  followExit.Position=UDim2.new(0.5,-70,0,68)
  if not menuTouched then setMenu(cam.ViewportSize.X>=900) end
 end
end
arrangeHud()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(arrangeHud) end
refresh()

-- Present the field while the server constructs the stadium and loads the profile.
local arrival=Instance.new("CanvasGroup")
arrival.Name="ArrivalPresentation"; arrival.Size=UDim2.fromScale(1,1)
arrival.BackgroundColor3=colors.ink; arrival.BorderSizePixel=0; arrival.ZIndex=50; arrival.Parent=gui
local card=frame(arrival,UDim2.new(1,-40,0,170),UDim2.fromScale(0.5,0.5),colors.panel)
card.AnchorPoint=Vector2.new(0.5,0.5)
local cardLimit=Instance.new("UISizeConstraint"); cardLimit.MaxSize=Vector2.new(400,170); cardLimit.Parent=card
flat(card,UDim2.new(1,-32,0,3),UDim2.fromOffset(16,4),colors.cyan,3)
label(card,"FOOTBALL KICK SIMULATOR",11,colors.cyan,UDim2.fromOffset(18,17),UDim2.new(1,-36,0,20),Enum.Font.GothamBold)
label(card,"Entrada em campo",26,colors.white,UDim2.fromOffset(18,40),UDim2.new(1,-36,0,39),Enum.Font.GothamBlack)
local arrivalStatus=label(card,"Preparando o estádio...",13,colors.muted,UDim2.fromOffset(18,85),UDim2.new(1,-36,0,24))
local arrivalTrack=flat(card,UDim2.new(1,-36,0,6),UDim2.fromOffset(18,126),colors.raised,4)
local arrivalFill=flat(arrivalTrack,UDim2.fromScale(0.08,1),UDim2.new(),colors.cyan,4)
task.spawn(function()
 local deadline=os.clock()+30
 local progress=0
 while arrival.Parent do
  local world=WS:FindFirstChild("FootballWorld")
  local fieldReady=world and world:GetAttribute("RouteReady_1")==true
  local characterReady=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local profileReady=player:GetAttribute("Profile")~=nil
  progress=0.08+(characterReady and 0.24 or 0)+(profileReady and 0.28 or 0)+(fieldReady and 0.40 or 0)
  arrivalStatus.Text=fieldReady and (profileReady and "Entrando em campo..." or "Carregando seu perfil...") or "Preparando o estádio..."
  tween(arrivalFill,0.2,{Size=UDim2.fromScale(progress,1)})
  if (fieldReady and characterReady and profileReady) or os.clock()>=deadline then break end
  task.wait(0.25)
 end
 if arrival.Parent then
  tween(arrival,0.45,{GroupTransparency=1})
  task.wait(0.46); arrival:Destroy()
 end
end)
