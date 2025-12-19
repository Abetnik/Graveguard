local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")

local Config = require(GG.Shared.Config.GameConfig)
local Remotes = require(GG.Shared.Net.Remotes)

local Attr = require(GG.Shared.Constants.Attributes)
local States = require(GG.Shared.Constants.States)
local Tags = require(GG.Shared.Constants.Tags)

local HudBroadcaster = require(script.Parent.HudBroadcaster)
local RagdollBridge = require(script.Parent.Parent.Monsters.RagdollBridge)

local BurialService = {}

local DRAG_TAG = "Draggable"

-- защита от параллельных каналов одним игроком
local activeByPlayer = {} -- [player] = true

local function runtimeMonstersFolder(): Folder
	return workspace:WaitForChild("GG_Runtime"):WaitForChild("Monsters")
end

local function getPrimaryPart(mob: Model): BasePart?
	return (mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart")) :: any
end

local function heldByOtherPlayer(mob: Model, plr: Player): boolean
	local pp = getPrimaryPart(mob)
	if not pp then return false end
	local dragger = pp:FindFirstChild("Draggeby")
	if dragger and dragger:IsA("IntValue") then
		return dragger.Value ~= 0 and dragger.Value ~= plr.UserId
	end
	return false
end

local function findClosestEligibleMonster(pitPos: Vector3, maxDist: number, plr: Player): Model?
	local best: Model? = nil
	local bestDist = math.huge

	for _, m in ipairs(runtimeMonstersFolder():GetChildren()) do
		if m:IsA("Model") and CollectionService:HasTag(m, Tags.Monster) then
			if m:GetAttribute(Attr.MobState) == States.Monster.Downed
				and m:GetAttribute(Attr.IsProcessing) ~= true then

				-- не даём “воровать” у другого, если он держит
				if not heldByOtherPlayer(m, plr) then
					local pp = getPrimaryPart(m)
					if pp and pp:IsA("BasePart") then
						local d = (pp.Position - pitPos).Magnitude
						if d <= maxDist and d < bestDist then
							best = m
							bestDist = d
						end
					end
				end
			end
		end
	end

	return best
end

-- Канал захоронения: 3 сек, прерывание если:
-- 1) игрок ушёл от ямы
-- 2) моб ушёл от ямы
-- 3) моб перестал быть Downed / удалён
function BurialService.TryBuryAtPit(plr: Player, pitPart: BasePart)
	if activeByPlayer[plr] then
		return
	end
	activeByPlayer[plr] = true

	local function done()
		activeByPlayer[plr] = nil
	end

	local char = plr.Character
	local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
	if not hrp then
		done()
		return
	end

	-- 1) находим ближайшего Downed моба у ямы
	local pitPos = pitPart.Position
	local mob = findClosestEligibleMonster(pitPos, Config.BurialRangeStuds, plr)

	if not mob then
		Remotes.BuryProgress:FireClient(plr, { status = "fail", reason = "NoDownedMonsterNearPit" })
		done()
		return
	end

	-- лочим моба
	mob:SetAttribute(Attr.IsProcessing, true)

	-- канал
	local start = os.clock()
	local duration = Config.BurialChannelSec

	while true do
		-- если игрок/моб пропали
		if not plr.Parent or not pitPart.Parent or not mob.Parent then
			mob:SetAttribute(Attr.IsProcessing, false)
			done()
			return
		end

		-- если моб уже не downed — отменяем
		if mob:GetAttribute(Attr.MobState) ~= States.Monster.Downed then
			mob:SetAttribute(Attr.IsProcessing, false)
			Remotes.BuryProgress:FireClient(plr, { status = "fail", reason = "MonsterNotDowned" })
			done()
			return
		end

		-- дистанция игрока до ямы
		local playerDist = (hrp.Position - pitPos).Magnitude
		if playerDist > Config.BurialRangeStuds then
			mob:SetAttribute(Attr.IsProcessing, false)
			Remotes.BuryProgress:FireClient(plr, { status = "fail", reason = "PlayerLeftPitRange" })
			done()
			return
		end

		-- дистанция моба до ямы
		local pp = getPrimaryPart(mob)
		if not pp then
			mob:SetAttribute(Attr.IsProcessing, false)
			done()
			return
		end

		local mobDist = (pp.Position - pitPos).Magnitude
		if mobDist > Config.BurialRangeStuds then
			mob:SetAttribute(Attr.IsProcessing, false)
			Remotes.BuryProgress:FireClient(plr, { status = "fail", reason = "MonsterLeftPitRange" })
			done()
			return
		end

		local t = os.clock() - start
		local progress = math.clamp(t / duration, 0, 1)

		-- прогресс можно выводить в UI (у вас сейчас печать — ок для MVP)
		Remotes.BuryProgress:FireClient(plr, { status = "progress", value = progress })

		if t >= duration then
			break
		end

		task.wait(0.1)
	end

	-- 2) успех — bury
	mob:SetAttribute(Attr.MobState, States.Monster.Buried)

	-- снять draggable / ragdoll (на всякий случай), потом удалить
	if CollectionService:HasTag(mob, DRAG_TAG) then
		CollectionService:RemoveTag(mob, DRAG_TAG)
	end
	-- temp-based unragdoll безопасен, даже если уже не в ragdoll
	pcall(function()
		RagdollBridge.Unragdoll(mob)
	end)

	-- убрать “захват” драга, если был
	do
		local pp = getPrimaryPart(mob)
		if pp and pp:IsA("BasePart") then
			local dragger = pp:FindFirstChild("Draggeby")
			if dragger then dragger:Destroy() end
			pcall(function() pp:SetNetworkOwner(nil) end)
		end
	end

	-- награда
	local coins = (plr:GetAttribute(Attr.Coins) or 0) + Config.CoinsPerBurial
	local buried = (plr:GetAttribute(Attr.BuriedCount) or 0) + 1

	plr:SetAttribute(Attr.Coins, coins)
	plr:SetAttribute(Attr.BuriedCount, buried)

	-- HUD обновление
	HudBroadcaster.PushToPlayer(plr)

	Remotes.BuryProgress:FireClient(plr, { status = "ok", coins = coins, buried = buried })

	-- удалить моба
	task.defer(function()
		if mob and mob.Parent then
			mob:Destroy()
		end
	end)

	done()
end

return BurialService
