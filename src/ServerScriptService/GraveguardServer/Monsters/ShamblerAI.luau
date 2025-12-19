local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local WorldLocator = require(GG.Shared.World.WorldLocator)
local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)

local ShamblerAI = {}

function ShamblerAI.Start(mob: Model)
	local humanoid = mob:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		error("[Graveguard][ShamblerAI] No Humanoid in mob: " .. mob:GetFullName())
	end

	local gate = WorldLocator.GetGateZone()

	task.spawn(function()
		while mob.Parent do
			if mob:GetAttribute(Attr.MobState) == States.Monster.Alive then
				humanoid:MoveTo(gate.Position)
			end
			task.wait(0.35)
		end
	end)
end

return ShamblerAI
