--!strict
--!native
--!optimize 2

local ragdollServiceTempExtension = {}

function ragdollServiceTempExtension:Ragdoll(character: Model)
	local humanoid = character:FindFirstChildOfClass('Humanoid')
	assert(humanoid, `{script.Name}: Provided character doesn't has a humanoid`)
	
	humanoid:AddTag('Ragdoll')
	
	character:SetAttribute('RagdollCount', (character:GetAttribute('RagdollCount') or 0) + 1)
end

function ragdollServiceTempExtension:Unragdoll(character: Model)
	local humanoid = character:FindFirstChildOfClass('Humanoid')
	assert(humanoid, `{script.Name}: Provided character doesn't has a humanoid`)

	character:SetAttribute('RagdollCount', math.clamp((character:GetAttribute('RagdollCount') or 0) - 1, 0, math.huge))
	if character:GetAttribute('RagdollCount') <= 0 then
		humanoid:RemoveTag('Ragdoll')
	end
end

return ragdollServiceTempExtension