local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local GG = ReplicatedStorage:WaitForChild("Graveguard")

local Config = require(GG.Shared.Config.GameConfig)
local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)
local Tags = require(GG.Shared.Constants.Tags)

local HudBroadcaster = require(script.Parent.HudBroadcaster)
local RoundEvents = require(script.Parent.RoundEvents)

local BreachService = {}

local breach = 0
local lostFired = false

local function runtimeMonstersFolder(): Folder
	return workspace:WaitForChild("GG_Runtime"):WaitForChild("Monsters")
end

function BreachService.Reset()
	breach = 0
	lostFired = false
	HudBroadcaster.SetRoundState(breach, nil)
	HudBroadcaster.PushToAll()
end

function BreachService.Get()
	return breach
end

local function destroyMob(mob: Model)
	if not mob or not mob.Parent then return end

	local pp = mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart")
	if pp and pp:IsA("BasePart") then
		local dragger = pp:FindFirstChild("Draggeby")
		if dragger then dragger:Destroy() end
		pcall(function() pp:SetNetworkOwner(nil) end)
	end

	mob:Destroy()
end

function BreachService.Add(amount: number)
	breach += amount
	if breach < 0 then breach = 0 end

	HudBroadcaster.SetRoundState(breach, nil)
	HudBroadcaster.PushToAll()

	if (not lostFired) and breach >= Config.BreachLoseAt then
		lostFired = true
		RoundEvents.FireLost({ reason = "BreachMeter", breach = breach })
	end
end

function BreachService.OnGateTouch(mob: Model)
	if not mob or not mob.Parent then return end
	if not CollectionService:HasTag(mob, Tags.Monster) then return end

	-- анти-дубликаты от Touched
	if mob:GetAttribute(Attr.BreachCounted) == true then
		return
	end

	-- правило MVP: побег считается только если моб был Alive
	if mob:GetAttribute(Attr.MobState) ~= States.Monster.Alive then
		return
	end

	mob:SetAttribute(Attr.BreachCounted, true)
	mob:SetAttribute(Attr.MobState, States.Monster.Breached)

	destroyMob(mob)
	BreachService.Add(Config.BreachPerEscape)
end

return BreachService
