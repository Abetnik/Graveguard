local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GG = ReplicatedStorage:WaitForChild("Graveguard")

local Loader = require(GG.Shared.Util.RagdollLoader)

local RagdollBridge = {}

function RagdollBridge.Ragdoll(character: Model)
	local temp = Loader.GetTempExtension()
	temp:Ragdoll(character)
end

function RagdollBridge.Unragdoll(character: Model)
	local temp = Loader.GetTempExtension()
	temp:Unragdoll(character)
end

return RagdollBridge
