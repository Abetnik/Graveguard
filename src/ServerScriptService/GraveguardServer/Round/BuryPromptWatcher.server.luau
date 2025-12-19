local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local WorldLocator = require(GG.Shared.World.WorldLocator)

local BurialService = require(script.Parent.BurialService)

local pit = WorldLocator.GetBurialPit()
local prompt = pit:FindFirstChild("BuryPrompt")

if not prompt or not prompt:IsA("ProximityPrompt") then
	error("[Graveguard][BuryPromptWatcher] BurialPit has no ProximityPrompt named 'BuryPrompt'")
end

prompt.Triggered:Connect(function(player)
	BurialService.TryBuryAtPit(player, pit)
end)

print("[Graveguard] BuryPromptWatcher ready:", pit:GetFullName())
