local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local Tags = require(GG.Shared.Constants.Tags)
local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)

local Factory = {}

local function runtimeMonstersFolder(): Folder
	local rt = workspace:WaitForChild("GG_Runtime")
	return rt:WaitForChild("Monsters")
end

local function ensurePrimaryPart(mob: Model)
	local hrp = mob:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		mob.PrimaryPart = hrp
	end
	if not mob.PrimaryPart then
		error("[Graveguard][MonsterFactory] Shambler template missing HumanoidRootPart / PrimaryPart")
	end
end

local function ensureUnanchored(mob: Model)
	for _, d in ipairs(mob:GetDescendants()) do
		if d:IsA("BasePart") and d.Anchored then
			error(("[Graveguard][MonsterFactory] '%s' has Anchored parts. Set Anchored=false for all parts.")
				:format(mob.Name))
		end
	end
end

function Factory.Spawn(templateName: string, spawnCFrame: CFrame): Model
	local templates = GG.Assets:WaitForChild("Monsters")
	local template = templates:WaitForChild(templateName)

	local mob = template:Clone()
	mob.Name = templateName
	
	local humanoid = mob:FindFirstChildOfClass("Humanoid")
	if humanoid then
		-- подготовить constraints заранее
		if humanoid.AddTag then
			humanoid:AddTag("Ragdollable")
		else
			game:GetService("CollectionService"):AddTag(humanoid, "Ragdollable")
		end
	end

	ensurePrimaryPart(mob)
	ensureUnanchored(mob)

	mob:PivotTo(spawnCFrame)
	mob.Parent = runtimeMonstersFolder()

	-- Сет-ап сети: сервер владеет физикой (стабильнее для NPC)
	local pp = mob.PrimaryPart
	if pp and pp:IsA("BasePart") then
		pp:SetNetworkOwner(nil)
	end

	-- Атрибуты состояния (MVP)
	mob:SetAttribute(Attr.MobId, HttpService:GenerateGUID(false))
	mob:SetAttribute(Attr.MobState, States.Monster.Alive)
	mob:SetAttribute(Attr.IsProcessing, false)
	mob:SetAttribute(Attr.BreachCounted, false)

	-- Тег "это моб"
	CollectionService:AddTag(mob, Tags.Monster)

	return mob
end

return Factory
