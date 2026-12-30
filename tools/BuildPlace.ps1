param([string]$OutputPath = (Join-Path $PSScriptRoot "..\..\FootballKickSimulator.rbxlx"))
$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot -Parent
$builder = [System.Text.StringBuilder]::new()
$script:refId = 0
function Escape-Xml([string]$value) {
    return [System.Security.SecurityElement]::Escape($value)
}
function Add-ItemStart([string]$class, [string]$name, [string]$source = "") {
    $script:refId++
    [void]$builder.Append('<Item class="' + $class + '" referent="RBX' + $script:refId + '"><Properties><string name="Name">' + (Escape-Xml $name) + '</string>')
    if ($source.Length -gt 0) {
        [void]$builder.Append('<ProtectedString name="Source">' + (Escape-Xml $source) + '</ProtectedString>')
    }
    [void]$builder.Append('</Properties>')
}
function Add-ItemEnd { [void]$builder.Append('</Item>') }
function Add-Script([string]$path, [string]$class, [string]$name) {
    $source = [System.IO.File]::ReadAllText((Join-Path $repo $path))
    Add-ItemStart $class $name $source
    Add-ItemEnd
}
[void]$builder.Append('<?xml version="1.0" encoding="utf-8"?><roblox version="4"><External>null</External><External>nil</External>')
Add-ItemStart "ReplicatedStorage" "ReplicatedStorage"
Add-ItemStart "Folder" "Shared"
Add-ItemStart "Folder" "Config"
Add-Script "src/ReplicatedStorage/Shared/Config/GameConfig.lua" "ModuleScript" "GameConfig"
Add-ItemEnd
Add-ItemEnd
Add-ItemEnd
Add-ItemStart "ServerScriptService" "ServerScriptService"
Add-ItemStart "Folder" "Server"
Add-Script "src/ServerScriptService/Server/Bootstrap.server.lua" "Script" "Bootstrap"
Add-Script "src/ServerScriptService/Server/WorldBuilder.server.lua" "Script" "WorldBuilder"
Add-ItemStart "Folder" "Services"
Add-Script "src/ServerScriptService/Server/Services/PlayerDataService.lua" "ModuleScript" "PlayerDataService"
Add-Script "src/ServerScriptService/Server/Services/KickService.lua" "ModuleScript" "KickService"
Add-Script "src/ServerScriptService/Server/Services/Ballistics.lua" "ModuleScript" "Ballistics"
Add-Script "src/ServerScriptService/Server/Services/GameplayTests.lua" "ModuleScript" "GameplayTests"
Add-ItemEnd
Add-ItemEnd
Add-ItemEnd
Add-ItemStart "StarterPlayer" "StarterPlayer"
Add-ItemStart "StarterPlayerScripts" "StarterPlayerScripts"
Add-ItemStart "Folder" "Client"
Add-Script "src/StarterPlayer/StarterPlayerScripts/Client/GameController.client.lua" "LocalScript" "GameController"
Add-Script "src/StarterPlayer/StarterPlayerScripts/Client/CinematicKick.lua" "ModuleScript" "CinematicKick"
Add-ItemEnd
Add-ItemEnd
Add-ItemEnd
[void]$builder.Append('</roblox>')
$full = [System.IO.Path]::GetFullPath($OutputPath)
[System.IO.File]::WriteAllText($full, $builder.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Output $full

