local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")

local Config = require(GG.Shared.Config.GameConfig)
local Remotes = require(GG.Shared.Net.Remotes)
local Attr = require(GG.Shared.Constants.Attributes)
local Tags = require(GG.Shared.Constants.Tags)

local HudBroadcaster = require(script.Parent.HudBroadcaster)
local MonsterSpawner = require(script.Parent.MonsterSpawner)
local BreachService = require(script.Parent.BreachService)
local RoundEvents = require(script.Parent.RoundEvents)

local ShiftService = {}

local running = false
local timeLeft = 0

-- для итогов: базовые значения на старт смены
local baseline = {} -- [player] = {coins=number, buried=number}

local function runtimeMonstersFolder(): Folder
	return workspace:WaitForChild("GG_Runtime"):WaitForChild("Monsters")
end

local function wipeAllMonsters()
	local folder = runtimeMonstersFolder()
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("Model") then
			-- безопасно убираем “захват”
			local pp = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")
			if pp and pp:IsA("BasePart") then
				local dragger = pp:FindFirstChild("Draggeby")
				if dragger then dragger:Destroy() end
				pcall(function() pp:SetNetworkOwner(nil) end)
			end
			m:Destroy()
		end
	end
end

local function snapshotPlayer(plr: Player)
	baseline[plr] = {
		coins = plr:GetAttribute(Attr.Coins) or 0,
		buried = plr:GetAttribute(Attr.BuriedCount) or 0,
	}
end

local function pushHudAll()
	HudBroadcaster.SetRoundState(BreachService.Get(), timeLeft)
	HudBroadcaster.PushToAll()
end

local function fireShiftStart()
	Remotes.ShiftState:FireAllClients({
		phase = "Start",
		duration = Config.ShiftDurationSec,
		timeLeft = timeLeft,
		breach = BreachService.Get(),
	})
end

local function fireShiftEndToEach(result: string, reason: string)
	for _, plr in ipairs(Players:GetPlayers()) do
		local b = baseline[plr]
		local coinsNow = plr:GetAttribute(Attr.Coins) or 0
		local buriedNow = plr:GetAttribute(Attr.BuriedCount) or 0

		local coinsEarned = 0
		local buriedDone = 0
		if b then
			coinsEarned = coinsNow - b.coins
			buriedDone = buriedNow - b.buried
		end

		Remotes.ShiftState:FireClient(plr, {
			phase = "End",
			result = result,         -- "Won" / "Lost"
			reason = reason,         -- "TimeUp" / "BreachMeter"
			coinsEarned = coinsEarned,
			buried = buriedDone,
			breach = BreachService.Get(),
		})
	end
end

local function endShift(result: string, reason: string)
	if not running then return end
	running = false

	MonsterSpawner.Stop()
	wipeAllMonsters()

	-- timeLeft оставляем как есть; breach уже в BreachService
	pushHudAll()
	fireShiftEndToEach(result, reason)

	print(("[Graveguard] SHIFT END: %s (%s)"):format(result, reason))
end

function ShiftService.IsRunning()
	return running
end

function ShiftService.Start()
	if running then return end
	running = true

	-- стартовые значения
	timeLeft = Config.ShiftDurationSec

	-- reset breach + HUD
	BreachService.Reset()

	-- baseline игрокам
	baseline = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		snapshotPlayer(plr)
	end

	-- запуск спавнера
	MonsterSpawner.Start()

	-- уведомление + HUD
	fireShiftStart()
	pushHudAll()

	-- таймер
	task.spawn(function()
		while running and timeLeft > 0 do
			task.wait(1)
			timeLeft -= 1
			pushHudAll()
		end

		if running then
			endShift("Won", "TimeUp")
		end
	end)
end

-- слушаем поражение от BreachService
RoundEvents.OnLost(function(payload)
	if running then
		endShift("Lost", payload.reason or "BreachMeter")
	end
end)

-- новые игроки в середине смены
Players.PlayerAdded:Connect(function(plr)
	snapshotPlayer(plr)
	task.defer(function()
		if running and plr.Parent then
			-- синк HUD + можно сообщить о текущей фазе
			HudBroadcaster.SetRoundState(BreachService.Get(), timeLeft)
			HudBroadcaster.PushToPlayer(plr)

			Remotes.ShiftState:FireClient(plr, {
				phase = "Start",
				duration = Config.ShiftDurationSec,
				timeLeft = timeLeft,
				breach = BreachService.Get(),
			})
		end
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	baseline[plr] = nil
end)

return ShiftService
