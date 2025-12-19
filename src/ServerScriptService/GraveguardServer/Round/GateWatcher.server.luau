local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local WorldLocator = require(GG.Shared.World.WorldLocator)
local Tags = require(GG.Shared.Constants.Tags)

local BreachService = require(script.Parent.BreachService)

local gate = WorldLocator.GetGateZone()
gate.CanTouch = true

local function getMobFromHit(hit: Instance): Model?
	if not hit then return nil end
	local model = hit:FindFirstAncestorOfClass("Model")
	if not model then return nil end
	if CollectionService:HasTag(model, Tags.Monster) then
		return model
	end
	return nil
end

gate.Touched:Connect(function(hit)
	local mob = getMobFromHit(hit)
	if mob then
		BreachService.OnGateTouch(mob)
	end
end)

print("[Graveguard] GateWatcher ready:", gate:GetFullName())
