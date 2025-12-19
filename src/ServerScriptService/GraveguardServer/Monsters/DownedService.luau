local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GG = ReplicatedStorage:WaitForChild("Graveguard")

local Config = require(GG.Shared.Config.GameConfig)
local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)

local RagdollBridge = require(script.Parent.RagdollBridge)

local DownedService = {}

local DRAG_TAG = "Draggable"
local DOWNED_TOKEN_ATTR = "GG_DownedToken" -- внутренний токен, чтобы не было гонок

local function getPrimaryPart(mob: Model): BasePart?
	return (mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart")) :: any
end

local function isHeldByPlayer(mob: Model): boolean
	local pp = getPrimaryPart(mob)
	if not pp then return false end
	local v = pp:FindFirstChild("Draggeby")
	return (v and v:IsA("IntValue") and v.Value ~= 0) == true
end

function DownedService.Apply(mob: Model, seconds: number)
	if not mob or not mob.Parent then return end

	-- применяем только из Alive
	if mob:GetAttribute(Attr.MobState) ~= States.Monster.Alive then
		return
	end

	-- state + таймер
	mob:SetAttribute(Attr.MobState, States.Monster.Downed)
	mob:SetAttribute(Attr.DownedUntil, os.clock() + seconds)

	-- токен на этот downed-процесс (чтобы старые таски не “поднимали” уже другого состояния)
	local token = HttpService:GenerateGUID(false)
	mob:SetAttribute(DOWNED_TOKEN_ATTR, token)

	-- разрешаем драгать
	if not CollectionService:HasTag(mob, DRAG_TAG) then
		CollectionService:AddTag(mob, DRAG_TAG)
	end

	-- ragdoll (temp / reference-count)
	RagdollBridge.Ragdoll(mob)

	-- восстановление
	task.spawn(function()
		while mob.Parent do
			-- если токен изменился — значит моб заново “перезадоунили” другой системой или перевели состояние
			if mob:GetAttribute(DOWNED_TOKEN_ATTR) ~= token then
				return
			end

			local state = mob:GetAttribute(Attr.MobState)
			if state ~= States.Monster.Downed then
				return
			end

			-- пока игрок держит — НЕ поднимаем (иначе начинается “перетягивание” с AlignPosition)
			if isHeldByPlayer(mob) then
				task.wait(0.15)
				continue
			end

			local untilT = mob:GetAttribute(Attr.DownedUntil)
			if typeof(untilT) ~= "number" then
				task.wait(0.15)
				continue
			end

			if os.clock() >= untilT then
				-- снять ragdoll + draggable, вернуть Alive
				RagdollBridge.Unragdoll(mob)

				if CollectionService:HasTag(mob, DRAG_TAG) then
					CollectionService:RemoveTag(mob, DRAG_TAG)
				end

				mob:SetAttribute(Attr.MobState, States.Monster.Alive)
				return
			end

			task.wait(0.15)
		end
	end)
end

return DownedService
