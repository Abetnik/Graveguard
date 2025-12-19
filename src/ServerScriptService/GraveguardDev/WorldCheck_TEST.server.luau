-- ServerScriptService/GraveguardServer/WorldCheck_TEST
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")
local WorldLocator = require(GG.Shared.World.WorldLocator)

local spawnGrave = WorldLocator.GetSpawnGrave()
local gateZone   = WorldLocator.GetGateZone()
local burialPit  = WorldLocator.GetBurialPit()

print("[Graveguard][WorldCheck] SpawnGrave:", spawnGrave:GetFullName())
print("[Graveguard][WorldCheck] GateZone:", gateZone:GetFullName())
print("[Graveguard][WorldCheck] BurialPit:", burialPit:GetFullName())

-- Быстрый sanity-check настроек GateZone:
if gateZone:IsA("BasePart") then
	if gateZone.CanTouch ~= true then
		warn("[Graveguard][WorldCheck] GateZone.CanTouch must be TRUE")
	end
	if gateZone.CanCollide ~= false then
		warn("[Graveguard][WorldCheck] GateZone.CanCollide recommended FALSE")
	end
end
