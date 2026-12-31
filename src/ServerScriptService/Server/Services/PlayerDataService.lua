local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local S = {}
local config, store
local profiles, canSave, saving = {}, {}, {}
local function fresh()
 return {Version=2, Coins=0, Stats={Strength=0,Power=0,Precision=0,Control=0},
  Upgrades={Strength=0,Power=0,Precision=0,Control=0,Speed=0,Coins=0,Training=0},
  Unlocked=1, Cards={["1:1"]=true}, CardLevels={["1:1"]=1}, Equipped="1:1", BestDistance=0, TotalKicks=0, Claimed={}}
end
local function number(v, max)
 if type(v)~="number" or v~=v then return 0 end
 return math.clamp(math.floor(v),0,max)
end
local function migrate(raw)
 local p=fresh()
 if type(raw)~="table" then return p end
 p.Coins=number(raw.Coins,1e12)
 p.BestDistance=number(raw.BestDistance,1e9)
 p.TotalKicks=number(raw.TotalKicks,1e9)
 if type(raw.Claimed)=="table" then
  for _,challenge in ipairs(config.Challenges) do
   if raw.Claimed[challenge.Id]==true then p.Claimed[challenge.Id]=true end
  end
 end
 p.Unlocked=math.max(1,number(raw.Unlocked,#config.Stadiums))
 for _,stat in ipairs(config.Training.Stats) do
  p.Stats[stat]=number(type(raw.Stats)=="table" and raw.Stats[stat] or (stat=="Strength" and raw.Strength or 0),config.Training.MaxStat)
 end
 for _,u in ipairs(config.Upgrades) do
  p.Upgrades[u.Id]=number(type(raw.Upgrades)=="table" and raw.Upgrades[u.Id] or 0,20)
 end
 if type(raw.Cards)=="table" then
  for i=1,p.Unlocked do for r=1,#config.Rarities do
   local id=tostring(i)..":"..tostring(r)
   if raw.Cards[id]==true then p.Cards[id]=true end
  end end
 end
 for id in pairs(p.Cards) do
  local level=type(raw.CardLevels)=="table" and raw.CardLevels[id] or 1
  p.CardLevels[id]=math.max(1,number(level,5))
 end
 if type(raw.Equipped)=="string" and p.Cards[raw.Equipped] then p.Equipped=raw.Equipped end
 return p
end
function S.Get(player) return profiles[player] end
function S.Publish(player)
 local p=profiles[player]
 if not p or not player.Parent then return end
 player:SetAttribute("Profile",HttpService:JSONEncode(p))
 player:SetAttribute("Strength",p.Stats.Strength)
 player:SetAttribute("Coins",p.Coins)
 player:SetAttribute("BestDistance",p.BestDistance)
end
function S.Save(player,waitForCurrent)
 if waitForCurrent then
  local deadline=os.clock()+20
  while saving[player] and os.clock()<deadline do task.wait(0.1) end
 end
 local p=profiles[player]
 if not p or not canSave[player] or saving[player] then return end
 saving[player]=true
 local snapshot=HttpService:JSONDecode(HttpService:JSONEncode(p))
 local ok,err
 for attempt=1,3 do
  ok,err=pcall(function()
   store:UpdateAsync("player_"..player.UserId,function() return snapshot end)
  end)
  if ok then break end
  if attempt<3 then task.wait(attempt) end
 end
 saving[player]=nil
 if not ok then warn("[Data] Save failed",err) end
end
function S.Init(c)
 config=c
 store=nil
 if not RunService:IsStudio() or c.Data.StudioPersistence==true then
  local ok,result=pcall(function() return DataStoreService:GetDataStore(c.Data.StoreName) end)
  if ok then store=result else warn("[Data] Storage unavailable; session only",result) end
 end
 local function load(player)
  if not store then
   if not player.Parent then return end
   profiles[player]=fresh()
   canSave[player]=false
   player:SetAttribute("SessionOnly",true)
   S.Publish(player)
   return
  end
  local ok,raw=pcall(function() return store:GetAsync("player_"..player.UserId) end)
  if not player.Parent then return end
  profiles[player]=migrate(ok and raw or nil)
  canSave[player]=ok
  player:SetAttribute("SessionOnly",not ok)
  if not ok then warn("[Data] Session only; load failed",raw) end
  S.Publish(player)
 end
 Players.PlayerAdded:Connect(function(p) task.spawn(load,p) end)
 Players.PlayerRemoving:Connect(function(p)
  S.Save(p,true)
  profiles[p],canSave[p],saving[p]=nil,nil,nil
 end)
 for _,p in ipairs(Players:GetPlayers()) do task.spawn(load,p) end
 task.spawn(function()
  while task.wait(c.Data.AutosaveSeconds) do
   for _,p in ipairs(Players:GetPlayers()) do task.spawn(S.Save,p) end
  end
 end)
 game:BindToClose(function()
  local pending=0
  for _,p in ipairs(Players:GetPlayers()) do
   pending+=1
   task.spawn(function() S.Save(p,true); pending-=1 end)
  end
  local deadline=os.clock()+25
  while pending>0 and os.clock()<deadline do task.wait(0.1) end
 end)
end
function S.CardReward(p,stadium)
 local roll=Random.new():NextNumber(0,100)
 local cumulative=0
 local rarity=1
 for i,r in ipairs(config.Rarities) do
  cumulative+=r.Weight
  if roll<=cumulative then rarity=i; break end
 end
 local card=config.Card(stadium,rarity)
 if p.Cards[card.Id] then
  local level=p.CardLevels[card.Id] or 1
  if level<5 then
   p.CardLevels[card.Id]=level+1
   card.Evolved=true
  else
   p.Coins+=math.floor(15*stadium*(1+rarity/2))
  end
 else
  p.Cards[card.Id]=true
  p.CardLevels[card.Id]=1
 end
 card.Level=p.CardLevels[card.Id] or 1
 return card
end
function S.Train(player,stat,perfect)
 local p=profiles[player]
 if not p or p.Stats[stat]==nil then return false end
 local gain=(1+p.Upgrades.Training)*(perfect and 2 or 1)
 local before=p.Stats[stat]
 p.Stats[stat]=math.min(config.Training.MaxStat,before+gain)
 if p.Stats[stat]==before then return false end
 p.Coins+=math.max(1,math.floor((p.Stats[stat]-before)*(1+0.1*p.Upgrades.Coins)))
 S.Publish(player)
 return p.Stats[stat]-before
end
function S.Buy(player,id)
 local p=profiles[player]
 if not p then return false end
 for _,u in ipairs(config.Upgrades) do
  if u.Id==id and p.Upgrades[id]<20 then
   local cost=config.UpgradeCost(u.Base,p.Upgrades[id])
   if p.Coins<cost then return false end
   p.Coins-=cost
   p.Upgrades[id]+=1
   S.Publish(player)
   return true
  end
 end
 return false
end
function S.Equip(player,id)
 local p=profiles[player]
 if not p or not p.Cards[id] then return false end
 p.Equipped=id
 S.Publish(player)
 return true
end
function S.Claim(player,id)
 local p=profiles[player]
 if not p or type(id)~="string" or p.Claimed[id] then return false end
 for _,challenge in ipairs(config.Challenges) do
  if challenge.Id==id and config.ChallengeProgress(p,challenge)>=challenge.Goal then
   p.Claimed[id]=true
   p.Coins+=challenge.Reward
   S.Publish(player)
   return true
  end
 end
 return false
end
function S.Pack(player,index)
 local p=profiles[player]
 if not p or type(index)~="number" or index%1~=0 or index<1 or index>p.Unlocked then return nil end
 local cost=config.PackCost(index)
 if p.Coins<cost then return nil end
 p.Coins-=cost
 local card=S.CardReward(p,index)
 S.Publish(player)
 return card
end
function S.FinishKick(player,meters)
 local p=profiles[player]
 if not p then return end
 p.TotalKicks+=1
 p.BestDistance=math.max(p.BestDistance,math.floor(meters))
 local reward=math.floor(meters*0.35*(1+0.1*p.Upgrades.Coins))
 p.Coins+=reward
 local unlocked={}
 for i=p.Unlocked+1,#config.Stadiums do
  if meters<config.Stadiums[i].Distance then break end
  p.Unlocked=i
  table.insert(unlocked,S.CardReward(p,i))
 end
 S.Publish(player)
 return reward,unlocked
end
return S
