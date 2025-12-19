local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GG = ReplicatedStorage:WaitForChild("Graveguard")

require(GG.Shared.Util.RagdollLoader).Init()



local plr = Players.LocalPlayer
if not plr then
	warn("[Graveguard] LocalPlayer is nil (script must be a LocalScript in PlayerScripts)")
	return
end

local pg = plr:WaitForChild("PlayerGui")

local GG = ReplicatedStorage:WaitForChild("Graveguard")

-- === ENSURE HUD EXISTS IN PlayerGui ===
local hud = pg:FindFirstChild("HUD")
if not hud then
	local uiFolder = GG:WaitForChild("Assets"):WaitForChild("UI")
	local hudTemplate = uiFolder:WaitForChild("HUD")
	hud = hudTemplate:Clone()
	hud.Name = "HUD"
	hud.ResetOnSpawn = false
	hud.Enabled = true
	hud.Parent = pg
end

-- === ENSURE ENDSCREEN EXISTS IN PlayerGui ===
local endUi = pg:FindFirstChild("EndScreen")
if not endUi then
	local uiFolder = GG:WaitForChild("Assets"):WaitForChild("UI")
	local tpl = uiFolder:WaitForChild("EndScreen")
	endUi = tpl:Clone()
	endUi.Name = "EndScreen"
	endUi.ResetOnSpawn = false
	endUi.Enabled = false
	endUi.Parent = pg
	endUi = endUi
end


-- network + ui controller
local Remotes = require(GG.Shared.Net.Remotes)
local HUDController = require(script.Parent.UI.HUDController)

Remotes.HudSync.OnClientEvent:Connect(function(payload)
	HUDController.Apply(payload)
end)

local EndScreenController = require(script.Parent.UI.EndScreenController)

Remotes.ShiftState.OnClientEvent:Connect(function(payload)
	if payload.phase == "End" then
		EndScreenController.Show(payload)
	else
		-- phase Start можно оставить без UI (или print)
		-- print("[Graveguard][SHIFT]", payload)
	end
end)


Remotes.BuryProgress.OnClientEvent:Connect(function(payload)
	print("[Graveguard][BURY]", payload)
end)

print("[Graveguard] Step 2: HUD init OK")
