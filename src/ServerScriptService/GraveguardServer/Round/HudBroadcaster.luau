-- ServerScriptService/GraveguardServer/Round/HudBroadcaster
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local Remotes = require(GG.Shared.Net.Remotes)
local Attributes = require(GG.Shared.Constants.Attributes)
local UiKeys = require(GG.Shared.Constants.UiKeys)

local HudBroadcaster = {}

-- Round state на MVP можно держать прямо тут (позже вынесем в ShiftService)
local roundState = {
	breach = 0,
	timeLeft = 0,
}

function HudBroadcaster.SetRoundState(breachValue, timeLeftValue)
	if breachValue ~= nil then
		roundState.breach = breachValue
	end
	if timeLeftValue ~= nil then
		roundState.timeLeft = timeLeftValue
	end
end

function HudBroadcaster.PushToPlayer(plr)
	local coins = plr:GetAttribute(Attributes.Coins) or 0
	local buried = plr:GetAttribute(Attributes.BuriedCount) or 0

	Remotes.HudSync:FireClient(plr, {
		[UiKeys.Coins] = coins,
		[UiKeys.Buried] = buried,
		[UiKeys.Breach] = roundState.breach,
		[UiKeys.TimeLeft] = roundState.timeLeft,
	})
end

function HudBroadcaster.PushToAll()
	for _, plr in ipairs(Players:GetPlayers()) do
		HudBroadcaster.PushToPlayer(plr)
	end
end

return HudBroadcaster
