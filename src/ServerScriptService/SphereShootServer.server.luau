local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local remote = ReplicatedStorage:WaitForChild("SphereShoot")

-- ================== НАСТРОЙКИ ==================
local SPHERE_SIZE = 1.4
local LIFETIME = 4

-- скорость, к которой импульсом будем разгонять шар (studs/sec)
local DESIRED_SPEED = 140

-- "вес" (по факту плотность). Чем больше DENSITY, тем тяжелее шар при том же размере.
-- Roblox не даёт ставить массу напрямую, но даёт PhysicalProperties (Density).
local DENSITY = 2.0
local FRICTION = 0.3
local ELASTICITY = 0.15

-- защита от спама
local COOLDOWN = 0.12
local lastShotAt = {}
-- ===============================================

local function clampDir(dir: Vector3)
	if typeof(dir) ~= "Vector3" then
		return Vector3.new(0, 0, -1)
	end
	if dir.Magnitude < 0.001 then
		return Vector3.new(0, 0, -1)
	end
	return dir.Unit
end

remote.OnServerEvent:Connect(function(player, originPos, lookDir)
	local now = os.clock()
	local prev = lastShotAt[player] or 0
	if now - prev < COOLDOWN then
		return
	end
	lastShotAt[player] = now

	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- простая валидация: originPos должен быть рядом с игроком
	if typeof(originPos) ~= "Vector3" then return end
	if (originPos - hrp.Position).Magnitude > 12 then
		originPos = hrp.Position
	end

	local dir = clampDir(lookDir)

	-- создаём сферу
	local ball = Instance.new("Part")
	ball.Name = "ImpulseSphere"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(SPHERE_SIZE, SPHERE_SIZE, SPHERE_SIZE)
	ball.CanCollide = true
	ball.Anchored = false
	ball.Massless = false
	ball.TopSurface = Enum.SurfaceType.Smooth
	ball.BottomSurface = Enum.SurfaceType.Smooth

	-- "вес" через PhysicalProperties (плотность)
	ball.CustomPhysicalProperties = PhysicalProperties.new(
		DENSITY,
		FRICTION,
		ELASTICITY
	)

	-- позиция спавна чуть впереди и чуть выше
	ball.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 1.2, 0) + dir * 3)

	-- чтобы сервер держал физику стабильно
	ball.Parent = workspace
	ball:SetNetworkOwner(nil)
	Debris:AddItem(ball, LIFETIME)

	-- даём импульс: impulse = mass * desiredVelocity
	local impulse = dir * (ball.AssemblyMass * DESIRED_SPEED)
	ball:ApplyImpulse(impulse)
end)

Players.PlayerRemoving:Connect(function(plr)
	lastShotAt[plr] = nil
end)
