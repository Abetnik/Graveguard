-- StarterPlayerScripts/GraveguardClient/UI/HUDController
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local UiKeys = require(GG.Shared.Constants.UiKeys)

local HUDController = {}

local function getHud()
	local plr = Players.LocalPlayer
	local pg = plr:WaitForChild("PlayerGui")
	local hud = pg:WaitForChild("HUD", 10)
	return hud
end

local function clamp01(x)
	if x < 0 then return 0 end
	if x > 1 then return 1 end
	return x
end

function HUDController.Apply(payload)
	local hud = getHud()
	if not hud then return end

	local root = hud:FindFirstChild("Root")
	if not root then return end

	local coinsLbl = root:FindFirstChild("Coins")
	local buriedLbl = root:FindFirstChild("Buried")
	local timeLbl = root:FindFirstChild("TimeLeft")
	local breachFrame = root:FindFirstChild("Breach")

	if coinsLbl then
		coinsLbl.Text = ("Coins: %d"):format(payload[UiKeys.Coins] or 0)
	end
	if buriedLbl then
		buriedLbl.Text = ("Buried: %d"):format(payload[UiKeys.Buried] or 0)
	end
	if timeLbl then
		local t = payload[UiKeys.TimeLeft] or 0
		timeLbl.Text = ("Time: %ds"):format(t)
	end

	if breachFrame then
		local fill = breachFrame:FindFirstChild("Fill")
		local label = breachFrame:FindFirstChild("Label")
		local breach = payload[UiKeys.Breach] or 0
		local ratio = clamp01(breach / 100)

		if fill then
			fill.Size = UDim2.new(ratio, 0, 1, 0)
		end
		if label then
			label.Text = ("Breach: %d/100"):format(breach)
		end
	end
end

return HUDController
