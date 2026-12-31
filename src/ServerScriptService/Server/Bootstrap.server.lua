local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local Players=game:GetService("Players")
local config=require(ReplicatedStorage.Shared.Config.GameConfig)
if game:GetService("RunService"):IsStudio() then
 require(script.Parent.Services.GameplayTests).Run(config)
end
local Data=require(script.Parent.Services.PlayerDataService)
local Kick=require(script.Parent.Services.KickService)
local folder=Instance.new("Folder"); folder.Name="GameRemotes"; folder.Parent=ReplicatedStorage
local action=Instance.new("RemoteEvent"); action.Name="Action"; action.Parent=folder
local feedback=Instance.new("RemoteEvent"); feedback.Name="Feedback"; feedback.Parent=folder
Data.Init(config)
Kick.Init(config,Data,feedback)
local training, lastTrain={},{}
local function begin(player,stat)
 local p=Data.Get(player)
 if not p or p.Stats[stat]==nil then return end
 local t=Workspace:GetServerTimeNow()
 if lastTrain[player] and t-lastTrain[player]<config.Training.Cooldown then return end
 training[player]={Stat=stat,Start=t}
 feedback:FireClient(player,"TrainStart",stat,t)
end
local function finish(player)
 local session=training[player]; training[player]=nil
 if not session then return end
 local t=Workspace:GetServerTimeNow()
 local elapsed=t-session.Start
 if elapsed<0.15 or elapsed>8 then return end
 lastTrain[player]=t
 local phase=(elapsed/config.Training.Duration)%2
 local value=phase<=1 and phase or 2-phase
 local perfect=math.abs(value-0.84)<=0.1
 local gain=Data.Train(player,session.Stat,perfect)
 if gain then feedback:FireClient(player,"TrainResult",session.Stat,gain,perfect)
 else feedback:FireClient(player,"Message","Atributo no máximo.") end
end
action.OnServerEvent:Connect(function(player,kind,value)
 if kind=="TrainStart" and type(value)=="string" then begin(player,value)
 elseif kind=="TrainEnd" then finish(player)
 elseif kind=="KickStart" then Kick.Begin(player)
 elseif kind=="KickEnd" then Kick.Release(player,value)
 elseif kind=="KickTap" then Kick.Tap(player,value)
 elseif kind=="Visit" then Kick.Visit(player,value)
 elseif kind=="Claim" and type(value)=="string" then
  feedback:FireClient(player,"Message",Data.Claim(player,value) and "Recompensa do desafio recebida!" or "Desafio indisponível.")
 elseif kind=="Buy" and type(value)=="string" then
  feedback:FireClient(player,"Message",Data.Buy(player,value) and "Melhoria adquirida!" or "Compra indisponível.")
 elseif kind=="Pack" then
  local card=Data.Pack(player,value)
  if card then feedback:FireClient(player,"Reward",card.Stadium,card.Rarity,card.Level,card.Evolved)
  else feedback:FireClient(player,"Message","Recompensa indisponível.") end
 elseif kind=="Equip" and type(value)=="string" then
  feedback:FireClient(player,"Message",Data.Equip(player,value) and "Jogador equipado!" or "Jogador indisponível.")
 end
end)
local ProximityPromptService=game:GetService("ProximityPromptService")
ProximityPromptService.PromptTriggered:Connect(function(prompt,player)
 local stat=prompt:GetAttribute("TrainingStat")
 if stat then begin(player,stat) end
end)
Players.PlayerRemoving:Connect(function(p) training[p],lastTrain[p]=nil,nil end)
print("[FootballKickSimulator] Systems online")

