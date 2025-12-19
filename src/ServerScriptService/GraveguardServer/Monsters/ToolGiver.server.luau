-- ServerScriptService/GraveguardServer/Monsters/ToolGiver
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local toolsFolder = GG.Assets:WaitForChild("Tools")
local toolTemplate = toolsFolder:WaitForChild("StunWand")

local function ensureTool(plr: Player)
	local backpack = plr:WaitForChild("Backpack")
	if backpack:FindFirstChild(toolTemplate.Name) then return end

	local t = toolTemplate:Clone()
	t.Parent = backpack
end

local function hook(plr: Player)
	plr.CharacterAdded:Connect(function()
		ensureTool(plr)
	end)

	-- если игрок уже в игре и Character уже есть
	task.defer(function()
		if plr.Parent then
			ensureTool(plr)
		end
	end)
end

Players.PlayerAdded:Connect(hook)
for _, plr in ipairs(Players:GetPlayers()) do
	hook(plr)
end

print("[Graveguard] ToolGiver ready")
