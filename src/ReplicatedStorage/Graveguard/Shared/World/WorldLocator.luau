-- ReplicatedStorage/Graveguard/Shared/World/WorldLocator
local CollectionService = game:GetService("CollectionService")

local Tags = require(script.Parent.Parent.Constants.Tags)

local WorldLocator = {}

local function getSinglePart(tagName: string): BasePart
	local tagged = CollectionService:GetTagged(tagName)

	local parts = {}
	for _, inst in ipairs(tagged) do
		if inst:IsA("BasePart") then
			table.insert(parts, inst)
		else
			warn(("[Graveguard][WorldLocator] Tag '%s' is on non-BasePart: %s (%s)")
				:format(tagName, inst:GetFullName(), inst.ClassName))
		end
	end

	if #parts == 0 then
		error(("[Graveguard][WorldLocator] Missing BasePart with tag: %s"):format(tagName))
	end

	if #parts > 1 then
		warn(("[Graveguard][WorldLocator] More than one BasePart tagged '%s'. Using first. Count=%d")
			:format(tagName, #parts))
	end

	return parts[1]
end

function WorldLocator.GetSpawnGrave(): BasePart
	return getSinglePart(Tags.SpawnGrave)
end

function WorldLocator.GetGateZone(): BasePart
	return getSinglePart(Tags.GateZone)
end

function WorldLocator.GetBurialPit(): BasePart
	return getSinglePart(Tags.BurialPit)
end

return WorldLocator
