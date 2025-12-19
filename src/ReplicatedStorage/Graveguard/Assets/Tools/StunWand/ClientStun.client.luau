local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local Remotes = require(GG.Shared.Net.Remotes)

local tool = script.Parent
local plr = Players.LocalPlayer
local mouse = plr:GetMouse()

tool.Activated:Connect(function()
	local target = mouse.Target

	if target then
		print("[GG][ClientStun] Click target:", target:GetFullName(), target.ClassName)
		Remotes.StunMonster:FireServer(target)
	else
		print("[GG][ClientStun] Click target: nil")
	end
end)
