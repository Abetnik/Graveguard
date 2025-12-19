-- ServerScriptService/GraveguardServer/GraveguardInit
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GG = ReplicatedStorage:WaitForChild("Graveguard")

-- Ragdoll system init (ваш Loader)
require(GG.Shared.Util.RagdollLoader).Init()

-- Ensure runtime folders exist (и чистим мусор только в Monsters)
local rt = workspace:FindFirstChild("GG_Runtime")
if not rt then
	rt = Instance.new("Folder")
	rt.Name = "GG_Runtime"
	rt.Parent = workspace
end

local monsters = rt:FindFirstChild("Monsters")
if not monsters then
	monsters = Instance.new("Folder")
	monsters.Name = "Monsters"
	monsters.Parent = rt
end

-- optional: очистка зависших мобов при рестарте студии
for _, c in ipairs(monsters:GetChildren()) do
	c:Destroy()
end



local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GG = ReplicatedStorage:WaitForChild("Graveguard")

require(GG.Shared.Util.RagdollLoader).Init()


local GG = ReplicatedStorage:WaitForChild("Graveguard")
local Shared = GG:WaitForChild("Shared")
local Attributes = require(Shared.Constants.Attributes)

-- ========== ensure remotes exist ==========
local RemotesRoot = GG:WaitForChild("Remotes")

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function ensureRemoteEvent(parent, name)
	local r = parent:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = parent
	end
	return r
end

-- folders
local Monsters = ensureFolder(RemotesRoot, "Monsters")
local Burial   = ensureFolder(RemotesRoot, "Burial")
local Shift    = ensureFolder(RemotesRoot, "Shift")
local UI       = ensureFolder(RemotesRoot, "UI")

-- events
ensureRemoteEvent(Monsters, "StunMonster")

ensureRemoteEvent(Burial, "RequestBury")
ensureRemoteEvent(Burial, "BuryProgress")

ensureRemoteEvent(Shift, "ShiftState")

ensureRemoteEvent(UI, "HudSync")

-- ========== init player baseline ==========
local function initPlayer(plr)
	if plr:GetAttribute(Attributes.Coins) == nil then
		plr:SetAttribute(Attributes.Coins, 0)
	end
	if plr:GetAttribute(Attributes.BuriedCount) == nil then
		plr:SetAttribute(Attributes.BuriedCount, 0)
	end
end

Players.PlayerAdded:Connect(initPlayer)
for _, plr in ipairs(Players:GetPlayers()) do
	initPlayer(plr)
end

print("[Graveguard] Step 1: Remotes + Server init OK")
