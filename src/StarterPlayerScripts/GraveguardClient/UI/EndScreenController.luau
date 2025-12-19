local Players = game:GetService("Players")

local EndScreenController = {}

local function getEndScreen()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	return pg:WaitForChild("EndScreen", 10)
end

function EndScreenController.Show(payload)
	local ui = getEndScreen()
	if not ui then return end

	local panel = ui:FindFirstChild("Panel")
	if not panel then return end

	local title = panel:FindFirstChild("Title")
	local subtitle = panel:FindFirstChild("Subtitle")
	local stats = panel:FindFirstChild("Stats")

	ui.Enabled = true

	if title then
		title.Text = (payload.result == "Won") and "SHIFT COMPLETE" or "SHIFT FAILED"
	end
	if subtitle then
		subtitle.Text = ("Reason: %s | Breach: %d/100"):format(payload.reason or "-", payload.breach or 0)
	end
	if stats then
		stats.Text = ("Buried: %d\nCoins earned: %d"):format(payload.buried or 0, payload.coinsEarned or 0)
	end

	-- автоскрытие
	task.delay(5, function()
		if ui and ui.Parent then
			ui.Enabled = false
		end
	end)
end

return EndScreenController
