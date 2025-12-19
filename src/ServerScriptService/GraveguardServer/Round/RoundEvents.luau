-- ServerScriptService/GraveguardServer/Round/RoundEvents
local RoundEvents = {}

local lostListeners = {}

function RoundEvents.OnLost(fn)
	table.insert(lostListeners, fn)
	return function()
		local idx = table.find(lostListeners, fn)
		if idx then table.remove(lostListeners, idx) end
	end
end

function RoundEvents.FireLost(payload)
	for _, fn in ipairs(lostListeners) do
		task.spawn(fn, payload)
	end
end

return RoundEvents
