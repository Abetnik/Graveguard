local Players = game:GetService("Players")

local ShiftService = require(script.Parent.ShiftService)

local INTERMISSION = 6

local function waitForPlayers()
	while #Players:GetPlayers() == 0 do
		task.wait(0.25)
	end
end

task.spawn(function()
	while true do
		waitForPlayers()
		ShiftService.Start()

		-- ждём окончания
		while ShiftService.IsRunning() do
			task.wait(0.5)
		end

		-- короткая пауза и новая смена (бесконечный цикл gameplay)
		task.wait(INTERMISSION)
	end
end)

print("[Graveguard] ShiftRunner ready")
