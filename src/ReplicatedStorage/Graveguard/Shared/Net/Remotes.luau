-- ReplicatedStorage/Graveguard/Shared/Net/Remotes
local RS = game:GetService("ReplicatedStorage")

local GG = RS:WaitForChild("Graveguard")
local RemotesRoot = GG:WaitForChild("Remotes")

local function F(name)
	return RemotesRoot:WaitForChild(name)
end

local Remotes = {}

Remotes.Monsters = F("Monsters")
Remotes.Burial   = F("Burial")
Remotes.Shift    = F("Shift")
Remotes.UI       = F("UI")

-- events
Remotes.StunMonster   = Remotes.Monsters:WaitForChild("StunMonster")
Remotes.RequestBury   = Remotes.Burial:WaitForChild("RequestBury")
Remotes.BuryProgress  = Remotes.Burial:WaitForChild("BuryProgress")

Remotes.ShiftState    = Remotes.Shift:WaitForChild("ShiftState")

Remotes.HudSync       = Remotes.UI:WaitForChild("HudSync")

return Remotes
