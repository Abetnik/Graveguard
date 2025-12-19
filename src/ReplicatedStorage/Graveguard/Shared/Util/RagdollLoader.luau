-- ReplicatedStorage/Graveguard/Shared/Util/RagdollLoader
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = {}
local inited = false
local tempExt = nil

local function findRagdollEntry(): ModuleScript
	local inst = ReplicatedStorage:WaitForChild("RagdollService")

	if inst:IsA("ModuleScript") then
		return inst
	end

	-- если кто-то импортнул RagdollService как Folder
	if inst:IsA("Folder") then
		-- 1) самый частый вариант: внутри лежит ModuleScript с таким же именем
		local direct = inst:FindFirstChild("RagdollService")
		if direct and direct:IsA("ModuleScript") then
			return direct
		end

		-- 2) либо ищем ModuleScript, у которого есть Server/Client/Shared как у entrypoint-а
		for _, child in ipairs(inst:GetChildren()) do
			if child:IsA("ModuleScript") then
				if child:FindFirstChild("Server") and child:FindFirstChild("Client") and child:FindFirstChild("Shared") then
					return child
				end
			end
		end
	end

	error(("[Graveguard][RagdollLoader] ReplicatedStorage.RagdollService must be a ModuleScript. Got: %s (%s)")
		:format(inst:GetFullName(), inst.ClassName))
end

local function findTempExtension(ragdollServiceRoot: Instance): ModuleScript
	-- по доку: ReplicatedStorage.RagdollServiceTempExtension :contentReference[oaicite:2]{index=2}
	local m = ReplicatedStorage:FindFirstChild("RagdollServiceTempExtension")
	if m and m:IsA("ModuleScript") then
		return m
	end

	-- запасной вариант: если extension положили внутрь папки
	if ragdollServiceRoot and ragdollServiceRoot.Parent and ragdollServiceRoot.Parent:IsA("Folder") then
		local inside = ragdollServiceRoot.Parent:FindFirstChild("RagdollServiceTempExtension")
		if inside and inside:IsA("ModuleScript") then
			return inside
		end
	end

	error("[Graveguard][RagdollLoader] Missing ModuleScript: ReplicatedStorage.RagdollServiceTempExtension")
end

function Loader.Init()
	if inited then return end

	local entry = findRagdollEntry()
	require(entry)

	local tempModule = findTempExtension(entry)
	tempExt = require(tempModule)

	inited = true
end

function Loader.GetTempExtension()
	if not inited then
		Loader.Init()
	end
	return tempExt
end

return Loader
