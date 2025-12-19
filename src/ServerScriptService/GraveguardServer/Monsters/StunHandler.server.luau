local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local Remotes = require(GG.Shared.Net.Remotes)

local Config = require(GG.Shared.Config.GameConfig)
local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)
local Tags = require(GG.Shared.Constants.Tags)

local DownedService = require(script.Parent.DownedService)

local function getCharacterRoot(plr)
	local char = plr.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
end

local function getMobFromTarget(target: Instance): Model?
	if not target then return nil end
	local model = target:IsA("BasePart") and target:FindFirstAncestorOfClass("Model") or target
	if not model or not model:IsA("Model") then return nil end
	if not CollectionService:HasTag(model, Tags.Monster) then return nil end
	return model
end

Remotes.StunMonster.OnServerEvent:Connect(function(plr, target)
	local root = getCharacterRoot(plr)
	if not root then return end

	local mob = getMobFromTarget(target)
	if not mob then return end

	if mob:GetAttribute(Attr.MobState) ~= States.Monster.Alive then
		return
	end

	local pp = mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart")
	if not pp or not pp:IsA("BasePart") then return end

	local dist = (pp.Position - root.Position).Magnitude
	if dist > Config.StunRangeStuds then
		return
	end

	DownedService.Apply(mob, Config.StunDurationSec)
end)

print("[Graveguard] StunHandler ready (Ragdoll+Draggable)")
