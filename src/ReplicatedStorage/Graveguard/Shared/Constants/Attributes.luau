-- ReplicatedStorage/Graveguard/Shared/Constants/Attributes
local Attr = {}

-- Мобы
Attr.MobId           = "GG_MobId"
Attr.MobState        = "GG_State"           -- "Alive" / "Downed" / "Buried" / "Breached"
Attr.DownedUntil     = "GG_DownedUntil"     -- timestamp (os.clock())
Attr.IsProcessing    = "GG_IsProcessing"    -- защита от двойных действий (burial/breach)
Attr.BreachCounted   = "GG_BreachCounted"   -- чтобы один моб не дал брич дважды

-- Игрок (минимум для MVP; можно позже перенести в DataStore)
Attr.Coins           = "GG_Coins"
Attr.BuriedCount     = "GG_BuriedCount"

return Attr
