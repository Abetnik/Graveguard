-- ReplicatedStorage/Graveguard/Shared/Config/GameConfig
local C = {}

-- Длительность смены
C.ShiftDurationSec = 55 --* 60  -- 10–12 минут, ставим 12 для тестов

-- Спавн
C.SpawnIntervalSec     = 6
C.MaxActiveMonsters    = 12

-- Стан
C.StunRangeStuds       = 18
C.StunDurationSec      = 15

-- Захоронение
C.BurialRangeStuds     = 10
C.BurialChannelSec     = 3
C.BurialInterruptReset = true  -- true: прогресс сбрасывается при прерывании

-- Награды
C.CoinsPerBurial       = 5

-- Прорыв (брич)
C.BreachPerEscape      = 20
C.BreachLoseAt         = 100

return C
