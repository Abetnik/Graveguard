local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local CollectionService = game:GetService("CollectionService")

local remote = RS:WaitForChild("DragRequest") -- RemoteFunction

-- ===== Collision Groups =====
local function ensureGroup(name)
	pcall(function()
		PhysicsService:RegisterCollisionGroup(name)
	end)
end

ensureGroup("PickUps")
ensureGroup("Characters")

-- dragged objects don't collide with players, and don't collide with each other
PhysicsService:CollisionGroupSetCollidable("PickUps", "PickUps", false)
PhysicsService:CollisionGroupSetCollidable("PickUps", "Characters", false)

local function setCharacterGroup(char)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Characters"
		end
	end
	char.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			d.CollisionGroup = "Characters"
		end
	end)
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(setCharacterGroup)
	if plr.Character then
		setCharacterGroup(plr.Character)
	end
end)

for _, plr in ipairs(Players:GetPlayers()) do
	if plr.Character then
		setCharacterGroup(plr.Character)
	end
end

-- ===== Helpers =====
local function isDraggable(obj)
	local cur = obj
	for _ = 1, 6 do
		if not cur then break end
		if CollectionService:HasTag(cur, "Draggable") then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function getPrimaryPart(obj)
	if obj:IsA("BasePart") then
		return obj
	end
	if obj:IsA("Model") then
		return obj.PrimaryPart
	end
	return nil
end

-- сохраняем исходные collision groups, чтобы корректно восстановить
local function setGroupAndRemember(obj, newGroup)
	if obj:IsA("BasePart") then
		if not obj:GetAttribute("PrevCG") then
			obj:SetAttribute("PrevCG", obj.CollisionGroup)
		end
		obj.CollisionGroup = newGroup
		return
	end

	if obj:IsA("Model") then
		for _, v in ipairs(obj:GetDescendants()) do
			if v:IsA("BasePart") then
				if not v:GetAttribute("PrevCG") then
					v:SetAttribute("PrevCG", v.CollisionGroup)
				end
				v.CollisionGroup = newGroup
			end
		end
	end
end

local function restoreGroup(obj)
	if obj:IsA("BasePart") then
		local prev = obj:GetAttribute("PrevCG")
		if typeof(prev) == "string" and prev ~= "" then
			obj.CollisionGroup = prev
		else
			obj.CollisionGroup = "Default"
		end
		obj:SetAttribute("PrevCG", nil)
		return
	end

	if obj:IsA("Model") then
		for _, v in ipairs(obj:GetDescendants()) do
			if v:IsA("BasePart") then
				local prev = v:GetAttribute("PrevCG")
				if typeof(prev) == "string" and prev ~= "" then
					v.CollisionGroup = prev
				else
					v.CollisionGroup = "Default"
				end
				v:SetAttribute("PrevCG", nil)
			end
		end
	end
end

local function getOrCreateDraggeby(pp)
	local holder = pp:FindFirstChild("Draggeby")
	if holder and holder:IsA("IntValue") then
		return holder
	end
	if holder then
		holder:Destroy()
	end
	local v = Instance.new("IntValue")
	v.Name = "Draggeby"
	v.Parent = pp
	return v
end

-- ===== Hold tracking (for cleanup on leave) =====
local heldBy = {} -- [player] = object

local function forceRelease(plr)
	local obj = heldBy[plr]
	if not obj or not obj.Parent then
		heldBy[plr] = nil
		return
	end

	local pp = getPrimaryPart(obj)
	if pp and pp:IsA("BasePart") then
		local dragger = pp:FindFirstChild("Draggeby")
		if dragger and dragger:IsA("IntValue") and dragger.Value == plr.UserId then
			dragger:Destroy()
		end
		pcall(function()
			pp:SetNetworkOwner(nil)
		end)
	end

	restoreGroup(obj)
	heldBy[plr] = nil
end

Players.PlayerRemoving:Connect(forceRelease)

-- ===== RemoteFunction =====
remote.OnServerInvoke = function(player, object, requestingPickUp)
	if not object or not object.Parent then return false end
	if not (object:IsA("BasePart") or object:IsA("Model")) then return false end
	if not isDraggable(object) then return false end

	local pp = getPrimaryPart(object)
	if not pp or not pp:IsA("BasePart") then return false end

	-- PICKUP
	if requestingPickUp then
		if pp.Anchored then return false end

		-- если объект уже держит другой игрок — запрещаем
		local existing = pp:FindFirstChild("Draggeby")
		if existing and existing:IsA("IntValue") and existing.Value ~= 0 and existing.Value ~= player.UserId then
			return false
		end

		-- если игрок уже что-то держит — отпускаем старое
		forceRelease(player)

		local Draggeby = getOrCreateDraggeby(pp)
		Draggeby.Value = player.UserId

		pcall(function()
			pp:SetNetworkOwner(player)
		end)

		setGroupAndRemember(object, "PickUps")
		heldBy[player] = object

		return true
	end

	-- DROP
	local dragger = pp:FindFirstChild("Draggeby")
	if not dragger or not dragger:IsA("IntValue") then return false end
	if dragger.Value ~= player.UserId then return false end

	dragger:Destroy()
	pcall(function()
		pp:SetNetworkOwner(nil)
	end)

	restoreGroup(object)
	if heldBy[player] == object then
		heldBy[player] = nil
	end

	return true
end
