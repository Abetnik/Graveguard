local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GG = ReplicatedStorage:WaitForChild("Graveguard")

local WorldLocator = require(GG.Shared.World.WorldLocator)
local Config = require(GG.Shared.Config.GameConfig)

local Factory = require(script.Parent.Parent.Monsters.MonsterFactory)
local ShamblerAI = require(script.Parent.Parent.Monsters.ShamblerAI)

local MonsterSpawner = {}

local running = false
local spawnerThread: thread? = nil

local function activeMonsterCount(): number
	local folder = workspace:WaitForChild("GG_Runtime"):WaitForChild("Monsters")
	return #folder:GetChildren()
end

function MonsterSpawner.Start()
	if running then return end
	running = true

	spawnerThread = task.spawn(function()
		while running do
			local count = activeMonsterCount()
			if count < Config.MaxActiveMonsters then
				local spawnGrave = WorldLocator.GetSpawnGrave()
				local spawnCFrame = spawnGrave.CFrame * CFrame.new(0, 3, 0)

				local mob = Factory.Spawn("Shambler", spawnCFrame)
				ShamblerAI.Start(mob)
			end

			task.wait(Config.SpawnIntervalSec)
		end
	end)
end

function MonsterSpawner.Stop()
	running = false
	-- thread сам завершится на следующем цикле
end

function MonsterSpawner.IsRunning(): boolean
	return running
end

return MonsterSpawner
