--代码可以学习，但别一模一样复制粘贴，最痛恨抄袭行为。
GLOBAL = GLOBAL or _G
local STACK_INTERVAL = GetModConfigData("STACK_INTERVAL")
local STACK_RADIUS = GetModConfigData("STACK_RADIUS")
local START_DELAY = GetModConfigData("START_DELAY")
local SORT_METHOD = GetModConfigData("SORT_METHOD")
local ENABLE_STACK_DELAY = GetModConfigData("STACK_DELAY")
local ALLOW_MOB_STACK = GetModConfigData("ALLOW_MOB_STACK")
local STACK_MODE = GetModConfigData("STACK_MODE")
local EXCLUDE_TRAPS = GetModConfigData("EXCLUDE_TRAPS")
local PROTECT_RARE = GetModConfigData("PROTECT_RARE")
local SMOKE_PUFF_ON_STACKING = GetModConfigData("SMOKE_PUFF_ON_STACKING")
local SMOKE_PUFF_TYPE = GetModConfigData("SMOKE_PUFF_TYPE") or "small_puff"
local SMOKE_PUFF_SIZE = GetModConfigData("SMOKE_PUFF_SIZE") or 1.0
local SMOKE_PER_ITEM = GetModConfigData("SMOKE_PER_ITEM") or false --NEW
local FIX_POOP_BUG = GetModConfigData("FIX_POOP_BUG")
local AUTO_CLEAN = GetModConfigData("AUTO_CLEAN")
local CLEAN_INTERVAL = GetModConfigData("CLEAN_INTERVAL") or 10
local CLEAN_TYPE = GetModConfigData("CLEAN_TYPE") or "all"
local CLEAN_WHITELIST = GetModConfigData("CLEAN_WHITELIST")
local CLEAN_NOTICE = GetModConfigData("CLEAN_NOTICE")
local CLEAN_NOTICE_ADVANCE = GetModConfigData("CLEAN_NOTICE_ADVANCE") or 120
local CLEAN_NOTICE_STYLE = GetModConfigData("CLEAN_NOTICE_STYLE") or "formal"
local ENABLE_SOUND = GetModConfigData("ENABLE_SOUND")
local SOUND_TYPE = GetModConfigData("SOUND_TYPE") or "pop"
local STACK_DIFFERENT_SKIN = GetModConfigData("STACK_DIFFERENT_SKIN")
local CLUSTER_MODE = GetModConfigData("CLUSTER_MODE")
local CLUSTER_RADIUS = GetModConfigData("CLUSTER_RADIUS") or 8
local ENABLE_MAX_STACK = GetModConfigData("ENABLE_MAX_STACK") or false
local MAX_STACK_SIZE = GetModConfigData("MAX_STACK_SIZE") or 99
local STACK_EGG = GetModConfigData("STACK_EGG") or false
local STACK_FISH = GetModConfigData("STACK_FISH") or false
local STACK_SOUL = GetModConfigData("STACK_SOUL") or false
local STACK_TOOL = GetModConfigData("STACK_TOOL") or false

local STACK_PLAYER_DROPPED = GetModConfigData("STACK_PLAYER_DROPPED")
local PROTECT_DROPPED_TIME = GetModConfigData("PROTECT_DROPPED_TIME") or 10
-- test content
local NO999 = GetModConfigData("NO999")
if NO999 == nil then NO999 = true end
-- ========== 物品堆叠上限模组的整合添加 ==========
-- 总开关：关闭时下面所有功能全部不生效
if ENABLE_MAX_STACK then

    -- 全局堆叠上限
    GLOBAL.TUNING.STACK_SIZE_SMALLITEM = MAX_STACK_SIZE
    GLOBAL.TUNING.STACK_SIZE_MEDITEM = MAX_STACK_SIZE
    GLOBAL.TUNING.STACK_SIZE_LARGEITEM = MAX_STACK_SIZE

    -- 鸟蛋堆叠
    if STACK_EGG then
        local egg_prefabs = {
            "bird_egg", "bird_egg_cooked",
            "tallbirdegg", "tallbirdegg_cooked", "tallbirdegg_cracked",
        }
        for _, prefab in ipairs(egg_prefabs) do
            AddPrefabPostInit(prefab, function(inst)
                if inst.components.stackable then return end
                if not inst.components.inventoryitem then return end
                inst:AddComponent("stackable")
                inst.components.stackable.maxsize = MAX_STACK_SIZE
            end)
        end
    end

    -- 鱼堆叠
    if STACK_FISH then
        local fish_prefabs = { "pondfish", "pondeel" }
        for i = 1, 9 do
            table.insert(fish_prefabs, "oceanfish_small_"..i.."_inv")
            table.insert(fish_prefabs, "oceanfish_medium_"..i.."_inv")
            table.insert(fish_prefabs, "oceanfish_large_"..i.."_inv")
        end
        for _, prefab in ipairs(fish_prefabs) do
            AddPrefabPostInit(prefab, function(inst)
                if inst.components.stackable then return end
                if not inst.components.inventoryitem then return end
                inst:AddComponent("stackable")
                inst.components.stackable.maxsize = MAX_STACK_SIZE
            end)
        end
    end

    -- 灵魂堆叠
    if STACK_SOUL then
        AddPrefabPostInit("wortox_soul", function(inst)
            if inst.components.stackable then
                inst.components.stackable.maxsize = MAX_STACK_SIZE
            end
        end)
    end

    -- 工具堆叠（仅满耐久）
    if STACK_TOOL then
        local tool_prefabs = {
            "axe", "goldenaxe", "lucy",
            "pickaxe", "goldenpickaxe",
            "shovel", "goldenshovel",
            "hammer",
            "pitchfork",
            "razor",
            "bugnet",
            "fishingrod",
            "oceanfishingrod",
            "multitool_axe_pickaxe",
            "nightsword",
            "spear",
            "firestaff", "icestaff", "telestaff",
            "orangestaff", "yellowstaff", "greenstaff",
            "purplestaff", "diviningrod",
            "armorgrass", "armorwood", "armormarble",
            "armor_sanity", "armorruins",
            "armordragonfly",
        }
        for _, prefab in ipairs(tool_prefabs) do
            AddPrefabPostInit(prefab, function(inst)
                if inst.components.stackable then return end
                if not inst.components.inventoryitem then return end
                inst:AddComponent("stackable")
                inst.components.stackable.maxsize = MAX_STACK_SIZE
            end)
        end
    end

end  -- ENABLE_MAX_STACK

-- ========== 长数字显示（Show More STACK 整合） ==========
-- 让堆叠数量超过 999 时仍能显示真实数字，而不是被截断为 "999+"
-- 原理：给 stackable_replica 加两个 net_ushortint 分开存储高位和低位，
-- 从而突破 net_ushort 的 65535 上限，最高支持 65536*65536-1 ≈ 42 亿
if NO999 then

    -- 1. 给 stackable_replica 的构造函数追加两个同步变量
    AddClassPostConstruct("components/stackable_replica", function(self, inst)
        self._newstacksizeupper = GLOBAL.net_ushortint(inst.GUID, "stackable._newstacksizeupper", "stacksizedirty")
        self._newstacksize      = GLOBAL.net_ushortint(inst.GUID, "stackable._newstacksize",      "stacksizedirty")
    end)

    -- 2. 覆盖 StackSize / SetStackSize，改用高低位拆分
    local stackable_replica = require("components/stackable_replica")

    stackable_replica.StackSize = function(self)
        return self:GetPreviewStackSize()
            or (self._newstacksizeupper:value() * 65536 + self._newstacksize:value() + 1)
    end

    stackable_replica.SetStackSize = function(self, stacksize)
        stacksize = stacksize - 1
        if stacksize <= 65535 then
            self._newstacksizeupper:set(0)
            self._newstacksize:set_local(stacksize)
            self._newstacksize:set(stacksize)
        else
            local upper = math.floor(stacksize / 65536)
            self._newstacksizeupper:set(upper)
            self._newstacksize:set_local(stacksize - upper * 65536)
            self._newstacksize:set(stacksize - upper * 65536)
        end
    end

    -- 3. 让物品栏格子上的数字根据位数自动缩小字号，保证 9999 也能塞进格子
    AddClassPostConstruct("widgets/controls", function()
        local ItemTile = require("widgets/itemtile")
        local Text = require("widgets/text")

        function ItemTile:SetQuantity(quantity)
            if self.onquantitychangedfn ~= nil and self:onquantitychangedfn(quantity) then
                if self.quantity ~= nil then
                    self.quantity = self.quantity:Kill()
                end
                return
            elseif not self.quantity then
                self.quantity = self:AddChild(Text(GLOBAL.NUMBERFONT, 42))
            end

            local size =
                quantity > 1000000000 and 24 or
                quantity > 100000000  and 26 or
                quantity > 10000000   and 28 or
                quantity > 1000000    and 30 or
                quantity > 100000     and 32 or
                quantity > 10000      and 34 or
                quantity > 1000       and 36 or 42

            self.quantity:SetSize(size)
            self.quantity:SetPosition(2, 16, 0)
            self.quantity:SetString(tostring(quantity))
        end
    end)

end
-- ========== 长数字显示结束 ==========

local BASIC_RESOURCES = {
    -- 基础资源
    "log",           -- 木头
    "rocks",         -- 石头
    "cutgrass",      -- 草
    "twigs",         -- 树枝
    "flint",         -- 燧石
    
    -- 可以根据需要添加更多基础资源

    "rock_avocado_fruit", --石果
    "rock_avocado_fruit_ripe", --熟石果

    "nitre",         -- 硝石
    "goldnugget",    -- 金块
    "cutreeds",      -- 芦苇
    "charcoal",      -- 木炭
    "petals",        -- 花瓣
    "foliage",       -- 蕨叶
    "rope",          -- 绳子
    "boards",        -- 木板
    "cutstone",      -- 石砖
    "papyrus",       -- 莎草纸
    "houndstooth",   -- 狗牙
    "stinger",       -- 蜂刺
    "silk",          -- 蜘蛛丝
    "ash",           -- 灰烬
    "pinecone",      -- 松果
    "acorn",         -- 橡果
    "twiggy_nut",    -- 树枝树种
    "seeds",         -- 种子
    "ice",           -- 冰
    "moonrocknugget" -- 月岩
}

-- 定义冬季盛宴物品列表
local WINTER_FEAST_ITEMS = {
    "winter_food1",      -- 姜饼人
    "winter_food2",      -- 糖果手杖
    "winter_food3",      -- 永恒水果蛋糕
    "winter_food4",      -- 巧克力饼干
    "winter_food5",      -- 冬季浆果塔
    "winter_food6",      -- 胡萝卜蛋糕
    "winter_food7",      -- 布丁
    "winter_food8",      -- 甜甜圈
    "winter_food9",      -- 薄荷糖
    "festive_plant",     -- 节日植物
    "festive_tree_item", -- 节日树
    "festive_tree_planter", -- 节日树盆栽
    "winter_ornament_plain1", -- 普通装饰品1
    "winter_ornament_plain2", -- 普通装饰品2
    "winter_ornament_plain3", -- 普通装饰品3
    "winter_ornament_plain4", -- 普通装饰品4
    "winter_ornament_plain5", -- 普通装饰品5
    "winter_ornament_plain6", -- 普通装饰品6
    "winter_ornament_fancy1", -- 精美装饰品1
    "winter_ornament_fancy2", -- 精美装饰品2
    "winter_ornament_fancy3", -- 精美装饰品3
    "winter_ornament_fancy4", -- 精美装饰品4
    "winter_ornament_fancy5", -- 精美装饰品5
    "winter_ornament_fancy6", -- 精美装饰品6
    "winter_ornament_light1", -- 节日灯1
    "winter_ornament_light2", -- 节日灯2
    "winter_ornament_light3", -- 节日灯3
    "winter_ornament_light4", -- 节日灯4
    "winter_ornament_light5", -- 节日灯5
    "winter_ornament_light6", -- 节日灯6
    "winter_ornament_light7", -- 节日灯7
    "winter_ornament_light8", -- 节日灯8
    "gift",              -- 礼物
    "giftwrap",          -- 礼物包装
    "winter_gingerbreadcookie", -- 姜饼饼干
    "winter_ornamentstar",      -- 星星装饰
    "winter_ornamentbutterfly", -- 蝴蝶装饰
    "winter_ornamentdeerhead",  -- 鹿头装饰
    -- 添加所有boss装饰品
    "winter_ornament_boss_bearger",
    "winter_ornament_boss_deerclops",
    "winter_ornament_boss_moose",
    "winter_ornament_boss_dragonfly",
    "winter_ornament_boss_beequeen",
    "winter_ornament_boss_toadstool",
    "winter_ornament_boss_antlion",
    "winter_ornament_boss_klaus",
    "winter_ornament_boss_fuelweaver",
    "winter_ornament_boss_malbatross",
    "winter_ornament_boss_crabking",
    "winter_ornament_boss_eyeofterror",
    "winter_ornament_boss_twinofterror",
    "winter_ornament_boss_wagstaff",
    "winter_ornament_boss_daywalker",
    "winter_ornament_boss_krampus",
    "winter_ornament_boss_minotaur",
    "winter_ornament_boss_pearl",
    "winter_ornament_boss_celestialchampion",
    "winter_ornament_boss_alterguardian",
    "winter_ornament_boss_stalker"
}

-- 定义稀有物品列表
local RARE_ITEMS = {
    "deerclops_eyeball",    -- 巨鹿眼球
    "dragon_scales",        -- 龙鳞
    "bearger_fur",          -- 熊皮
    "thulecite",           -- 铥矿
    "thulecite_pieces",    -- 铥矿碎片
    "purebrilliance",      -- 纯粹辉煌
    "purehorror",          -- 纯粹恐惧
    "purelight",           -- 纯粹光芒
    "walrus_tusk",         -- 海象牙
    "malbatross_beak",     -- 邪天翁喙
}

-- 将基础资源转换为查找表，以便快速检查
local BASIC_RESOURCES_LOOKUP = {}
for _, prefab in ipairs(BASIC_RESOURCES) do
    BASIC_RESOURCES_LOOKUP[prefab] = true
end

-- 将冬季盛宴物品转换为查找表
local WINTER_FEAST_ITEMS_LOOKUP = {}
for _, prefab in ipairs(WINTER_FEAST_ITEMS) do
    WINTER_FEAST_ITEMS_LOOKUP[prefab] = true
end

-- 将稀有物品转换为查找表
local RARE_ITEMS_LOOKUP = {}
for _, prefab in ipairs(RARE_ITEMS) do
    RARE_ITEMS_LOOKUP[prefab] = true
end

-- 在文件开头添加物品生成时间记录
-- 添加到AddPrefabPostInit之前
local function RecordSpawnTime(inst)
    if inst.components and inst.components.stackable then
        inst.spawn_time = GLOBAL.GetTime()
    end
end

AddPrefabPostInit("", RecordSpawnTime)

-- ========== 玩家丢弃物保护 ==========
-- 监听玩家丢下物品的动作，给物品打个标记
AddPlayerPostInit(function(inst)
    inst:ListenForEvent("dropitem", function(player, data)
        local item = data and data.item
        if item and item:IsValid() then
            -- 如果选择“不保护”，直接跳过，物品不被打标记
            if PROTECT_DROPPED_TIME == 0 then
                return
            end
            
            -- 打上“玩家丢弃”标记
            item.is_player_dropped = true
            
            -- 如果设置了有限的时间（非 -1 永不堆叠），则倒计时解除保护
            if PROTECT_DROPPED_TIME > 0 then
                item:DoTaskInTime(PROTECT_DROPPED_TIME, function()
                    if item and item:IsValid() then
                        item.is_player_dropped = nil
                    end
                end)
            end
            -- 如果配置为 -1（永不堆叠），这里的 DoTaskInTime 不执行，标记永远存在
        end
    end)
end)

-- ========== 定期清理垃圾 ==========
local CLEAN_BASIC_LIST = {
    log = true, rocks = true, cutgrass = true, twigs = true, flint = true,
}

local CLEAN_ROT_FOOD_LIST = {
    seeds = true, petals = true, petals_evil = true,
    spoiled_food = true, spoiled_fish = true,spoiled_fish_small = true,
}

local CLEAN_EVENT_LIST = {
    -- 糖果零食
    winter_food1 = true, winter_food2 = true, winter_food3 = true,
    winter_food4 = true, winter_food5 = true, winter_food6 = true,
    winter_food7 = true, winter_food8 = true, winter_food9 = true,
    halloweencandy_1 = true, halloweencandy_2 = true, halloweencandy_3 = true,
    halloweencandy_4 = true, halloweencandy_5 = true, halloweencandy_6 = true,
    halloweencandy_7 = true, halloweencandy_8 = true, halloweencandy_9 = true,
    halloweencandy_10 = true, halloweencandy_11 = true, halloweencandy_12 = true,
    halloweencandy_13 = true, halloweencandy_14 = true,
    crumbs = true,

    -- 冬季盛宴装饰
    winter_ornament_plain1 = true, winter_ornament_plain2 = true,
    winter_ornament_plain3 = true, winter_ornament_plain4 = true,
    winter_ornament_plain5 = true, winter_ornament_plain6 = true,
    winter_ornament_plain7 = true, winter_ornament_plain8 = true,
    winter_ornament_plain9 = true, winter_ornament_plain10 = true,
    winter_ornament_plain11 = true, winter_ornament_plain12 = true,
    winter_ornament_fancy1 = true, winter_ornament_fancy2 = true,
    winter_ornament_fancy3 = true, winter_ornament_fancy4 = true,
    winter_ornament_fancy5 = true, winter_ornament_fancy6 = true,
    winter_ornament_fancy7 = true, winter_ornament_fancy8 = true,
    winter_ornament_boss_antlion = true,
    winter_ornament_boss_bearger = true,
    winter_ornament_boss_beequeen = true,
    winter_ornament_boss_deerclops = true,
    winter_ornament_boss_dragonfly = true,
    winter_ornament_boss_fuelweaver = true,
    winter_ornament_boss_klaus = true,
    winter_ornament_boss_krampus = true,
    winter_ornament_boss_moose = true,
    winter_ornament_boss_noeyeblue = true,
    winter_ornament_boss_noeyered = true,
    winter_ornament_boss_toadstool = true,
    winter_ornament_boss_toadstool_misery = true,
    winter_ornament_boss_minotaur = true,
    winter_ornament_boss_crabking = true,
    winter_ornament_boss_crabkingpearl = true,
    winter_ornament_boss_hermithouse = true,
    winter_ornament_boss_pearl = true,
    winter_ornament_boss_celestialchampion1 = true,
    winter_ornament_boss_celestialchampion2 = true,
    winter_ornament_boss_celestialchampion3 = true,
    winter_ornament_boss_celestialchampion4 = true,
    winter_ornament_boss_eyeofterror1 = true,
    winter_ornament_boss_eyeofterror2 = true,
    winter_ornament_boss_wagstaff = true,
    winter_ornament_boss_malbatross = true,
    winter_ornament_boss_wormboss = true,
    winter_ornament_boss_sharkboi = true,
    winter_ornament_boss_daywalker = true,
    winter_ornament_boss_daywalker2 = true,
    winter_ornament_boss_mutateddeerclops = true,
    winter_ornament_boss_mutatedbearger = true,
    winter_ornament_boss_mutatedwarg = true,
    winter_ornament_shadowthralls = true,
    winter_ornament_festivalevents1 = true, winter_ornament_festivalevents2 = true,
    winter_ornament_festivalevents3 = true, winter_ornament_festivalevents4 = true,
    winter_ornament_festivalevents5 = true,

    -- 万圣夜装饰
    halloween_ornament_1 = true, halloween_ornament_2 = true,
    halloween_ornament_3 = true, halloween_ornament_4 = true,
    halloween_ornament_5 = true, halloween_ornament_6 = true,

    -- 万圣夜小玩具
    trinket_32 = true, trinket_33 = true, trinket_34 = true,
    trinket_35 = true, trinket_36 = true, trinket_37 = true,
    trinket_38 = true, trinket_39 = true, trinket_40 = true,
    trinket_41 = true, trinket_42 = true, trinket_43 = true,
    trinket_44 = true, trinket_45 = true, trinket_46 = true,
    pumpkincarver1 = true, pumpkincarver2 = true, pumpkincarver3 = true,
}

-- 清理通知文本
local CLEAN_NOTICE_TEXTS = {
    formal = {
        "系统将在 %d 秒后清理地面垃圾，请及时收起您的物品。",
    },
    humor = {
        "喂！地上的破烂要没啦！%d 秒后大扫除，快点捡！",
        "扫地机器人已启动，%d 秒后吞掉地上的所有东西！",
        "%d 秒后地板要干净了，你的宝贝还在外面的快点捡回来！",
        "叮咚！垃圾回收车 %d 秒后到达，请把有用的东西抱紧。",
    },
}

-- 清理完成公告文本
local CLEAN_DONE_TEXTS = {
    formal = {
        "地面垃圾清理完成。",
    },
    humor = {
        "大扫除完毕，地板干净得能照镜子了！",
        "扫地机器人收工，地上的宝贝都进异次元了。",
        "垃圾回收车已离场，地上啥也没剩。",
        "地面清理完毕，下次记得把东西收好哦。",
    },
}

local function GetCleanDoneText()
    local style = CLEAN_NOTICE_STYLE == "humor" and "humor" or "formal"
    local pool = CLEAN_DONE_TEXTS[style]
    return pool[math.random(1, #pool)]
end

local function GetCleanNoticeText()
    local style = CLEAN_NOTICE_STYLE == "humor" and "humor" or "formal"
    local pool = CLEAN_NOTICE_TEXTS[style]
    local text = pool[math.random(1, #pool)]
    return string.format(text, CLEAN_NOTICE_ADVANCE)
end

-- 清理白名单：开启白名单后，这些物品不会被清理
-- 想保护什么就往这里加
local CLEAN_WHITELIST_ITEMS = {
    -- 玩家常用物品
    "chester_eyebone",  -- 切斯特眼骨
    "hutch_fishbowl",   -- 哈奇-星空

    -- 想加什么自己加，严格按照我这个格式来！
}

local CLEAN_WHITELIST_LOOKUP = {}
for _, prefab in ipairs(CLEAN_WHITELIST_ITEMS) do
    CLEAN_WHITELIST_LOOKUP[prefab] = true
end

local function AutoCleanGarbage()
    if not AUTO_CLEAN then return end

    for _, ent in pairs(GLOBAL.Ents) do
        if ent.prefab then
            local should_clean = false

            if CLEAN_WHITELIST then
                --清理白名单模式：除了白名单里的，其他都清
                should_clean = not CLEAN_WHITELIST_LOOKUP[ent.prefab]
            else
                --原有模式：按类型清理
                if CLEAN_TYPE == "basic" then
                    should_clean = CLEAN_BASIC_LIST[ent.prefab] == true
                elseif CLEAN_TYPE == "rotfood" then
                    should_clean = CLEAN_ROT_FOOD_LIST[ent.prefab] == true
                elseif CLEAN_TYPE == "event" then
                    should_clean = CLEAN_EVENT_LIST[ent.prefab] == true
                else
                    should_clean = ent.components.inventoryitem ~= nil
                end
            end

            if should_clean then
                local inv = ent.components.inventoryitem
                if inv and not inv:IsHeld() and inv.owner == nil
                   and not ent:HasTag("INLIMBO") then
                    if not ((ent.components.hunger and ent.components.hunger.current > 0)
                            or (ent.components.domesticatable
                                and ent.components.domesticatable.domestication > 0)) then
                        ent:Remove()
                    end
                end
            end
        end
    end

    if CLEAN_NOTICE then
        GLOBAL.TheNet:Announce(GetCleanDoneText())
    end
end



-- 修复：自动堆叠便便导致牛无限拉屎
--FixBeefaloPoop 里 ps.spawntestfn 覆盖后，没有保存原 spawntestfn 的返回值语义。现在这样其实也没问题，只是提醒一下别的地方别再去改 spawntestfn。
local function FixBeefaloPoop(inst)
    if not inst.components.periodicspawner then return end

    local ps = inst.components.periodicspawner
    local old_test = ps.spawntestfn

    ps.spawntestfn = function(owner)
        -- 先跑原版 CanSpawnPoop，不通过就直接拒绝
        if old_test and not old_test(owner) then
            return false
        end

        -- 再做一次包含 stacksize 的密度检测
        local x, y, z = owner.Transform:GetWorldPosition()
        local range = ps.range or 20
        local density = ps.density or 2
        local target = ps.prefab or "poop"

        local total = 0
        local ents = GLOBAL.TheSim:FindEntities(x, y, z, range)
        for _, ent in ipairs(ents) do
            if ent.prefab == target then
                if ent.components.stackable then
                    total = total + ent.components.stackable.stacksize
                else
                    total = total + 1
                end
            end
        end

        -- 堆叠数量加起来达到上限，就拒绝本次生成
        return total < density
    end
end

if FIX_POOP_BUG then
    AddPrefabPostInit("beefalo", FixBeefaloPoop)
end

-- 堆叠成功时在物品位置生成烟雾特效
local function SpawnStackSmoke(inst)
    if not SMOKE_PUFF_ON_STACKING then return end
    if not inst or not inst:IsValid() then return end
    local x, y, z = inst.Transform:GetWorldPosition()
    local fx = GLOBAL.SpawnPrefab(SMOKE_PUFF_TYPE)
    if fx then
        fx.Transform:SetPosition(x, y, z)
        -- 小白烟原版尺寸偏大，用 0.5 作为基准；其他特效基准为 1.0
        local base = (SMOKE_PUFF_TYPE == "small_puff") and 0.5 or 1.0
        local s = base * SMOKE_PUFF_SIZE
        fx.Transform:SetScale(s, s, s)
    end
end

local function PlayStackSound(player)
    if not ENABLE_SOUND or not player or not player:IsValid() then return end
    
    local sound_map = {
        pop = "dontstarve/common/destroy_wood",
        ding = "dontstarve/wilson/pickup_reeds",
        whoosh = "dontstarve/common/teleportworm/swallow",
        click = "dontstarve/common/together/packaged"
    }
    
    local sound = sound_map[SOUND_TYPE] or sound_map.pop
    player.SoundEmitter:PlaySound(sound)
end

-- 禁止有耐久的工具在玩家背包内堆叠
if STACK_TOOL then
    local Stackable = GLOBAL.require("components/stackable")
    if Stackable then
        local old_CanStackWith = Stackable.CanStackWith
        Stackable.CanStackWith = function(self, item, ...)
            -- 目标有耐久（是工具）
            if self.inst and self.inst.components and self.inst.components.finiteuses then
                local owner = self.inst.components.inventoryitem
                              and self.inst.components.inventoryitem.owner
                -- 目标是玩家持有/背包里的
                if owner and owner:HasTag("player") then
                    -- 被堆的物品也有耐久，拒绝堆叠
                    if item and item.components and item.components.finiteuses then
                        return false
                    end
                end
            end
            return old_CanStackWith(self, item, ...)
        end
    end
end
-- 执行堆叠的优化函数
local function EnhancedStackItems()
    -- 获取世界实例
    local world = GLOBAL.TheWorld
    if not world then return end

    -- 获取所有玩家
    local players = GLOBAL.AllPlayers
    if not players or #players == 0 then return end

    -- 对每个玩家周围的物品进行堆叠
    for _, player in ipairs(players) do
        if player and player:IsValid() then
            -- 获取玩家位置
            local x, y, z = player.Transform:GetWorldPosition()

            -- 修改查找条件，明确只查找掉落物
            local items = GLOBAL.TheSim:FindEntities(x, y, z, STACK_RADIUS,
                {"_inventoryitem"},
                {"INLIMBO", "NOCLICK", "catchable", "fire"}
            )

            -- 分组
            local grouped = {}
            for _, item in ipairs(items) do
                local is_trap_bait = false
                if item and item:IsValid() and item.components.bait then
                    if not item.components.bait:IsFree() then
                        is_trap_bait = true
                    end
                end

                if item and item:IsValid() and item.prefab and
                   item.components and item.components.stackable and
                   not item.components.stackable:IsFull() and
                   item.components.inventoryitem and
                   not item.components.inventoryitem:IsHeld() and
                   -- ★ 新更新的内容：检查是否是玩家刚丢的
                   (STACK_PLAYER_DROPPED or not item.is_player_dropped) and
                   -- 耐久不满的工具不堆叠
                   not (item.components.finiteuses
                        and item.components.finiteuses:GetPercent() < 1) and
                   not item:HasTag("INLIMBO") and
                   not is_trap_bait and
                   (not EXCLUDE_TRAPS or not item:HasTag("trap")) and
                   (not PROTECT_RARE or not RARE_ITEMS_LOOKUP[item.prefab]) and
                   (ALLOW_MOB_STACK or (
                       not item:HasTag("mob") and
                       not item:HasTag("firefly") and
                       not item.components.health and
                       not item.components.locomotor
                   )) and
                   (STACK_MODE == "all" or
                    (STACK_MODE == "basic" and BASIC_RESOURCES_LOOKUP[item.prefab]) or
                    (STACK_MODE == "basic_winter" and (BASIC_RESOURCES_LOOKUP[item.prefab] or WINTER_FEAST_ITEMS_LOOKUP[item.prefab]))) then

                    local key
                    if STACK_DIFFERENT_SKIN then
                        key = item.prefab
                    else
                        key = item.prefab .. "|" .. (item.skinname or "")
                    end
                    if not grouped[key] then
                        grouped[key] = {}
                    end
                    table.insert(grouped[key], item)
                end
            end

            -- 对每种物品类型进行堆叠
            for key, group in pairs(grouped) do
                if #group > 1 then
                    -- ★ 每个物品各冒一次烟
                    if SMOKE_PER_ITEM then
                       for _, item in ipairs(group) do
                           if item and item:IsValid() and not item._stack_smoke_done then
                               item._stack_smoke_done = true
                               SpawnStackSmoke(item)   -- 用 item 自身坐标
                            end
                        end
                    end
                    --分簇：把大范围内的同类物品按聚合距离分成多个小堆
                    local clusters = {}
                    if CLUSTER_MODE then
                        local used = {}
                        local cluster_r2 = CLUSTER_RADIUS * CLUSTER_RADIUS
                        for i = 1, #group do
                            if not used[i] then
                                used[i] = true
                                local cluster = { group[i] }
                                local cx, _, cz = group[i].Transform:GetWorldPosition()
                                for j = i + 1, #group do
                                    if not used[j] then
                                        local jx, _, jz = group[j].Transform:GetWorldPosition()
                                        if (jx - cx)^2 + (jz - cz)^2 < cluster_r2 then
                                            used[j] = true
                                            table.insert(cluster, group[j])
                                        end
                                    end
                                end
                                if #cluster > 1 then
                                    table.insert(clusters, cluster)
                                end
                            end
                        end
                    else
                        -- 关闭聚合：整组当作一簇，行为和以前完全一样
                        clusters = { group }
                    end

                    -- 对每个簇单独排序 + 堆叠
                    for _, cluster in ipairs(clusters) do
                        local group = cluster  -- 让下面的代码不用改

                        -- 根据配置的排序方法进行排序
                        if SORT_METHOD == "most_first" then
                            table.sort(group, function(a, b)
                                return a.components.stackable.stacksize > b.components.stackable.stacksize
                            end)
                        elseif SORT_METHOD == "least_first" then
                            table.sort(group, function(a, b)
                                return a.components.stackable.stacksize < b.components.stackable.stacksize
                            end)
                        elseif SORT_METHOD == "balanced" then
                            local total = 0
                            for _, item in ipairs(group) do
                                total = total + item.components.stackable.stacksize
                            end
                            local average = total / #group
                            table.sort(group, function(a, b)
                                return math.abs(a.components.stackable.stacksize - average) <
                                       math.abs(b.components.stackable.stacksize - average)
                            end)
                        elseif SORT_METHOD == "old_to_new" then
                            table.sort(group, function(a, b)
                                local a_time = a.spawn_time or 0
                                local b_time = b.spawn_time or 0
                                if a_time == b_time then
                                    return false
                                end
                                return b_time < a_time
                            end)
                        elseif SORT_METHOD == "new_to_old" then
                            table.sort(group, function(a, b)
                                local a_time = a.spawn_time or 0
                                local b_time = b.spawn_time or 0
                                if a_time == b_time then
                                    return false
                                end
                                return a_time < b_time
                            end)
                        elseif SORT_METHOD == "near_to_far" then
                            table.sort(group, function(a, b)
                                local ax, _, az = a.Transform:GetWorldPosition()
                                local bx, _, bz = b.Transform:GetWorldPosition()
                                local da = (ax - x)^2 + (az - z)^2
                                local db = (bx - x)^2 + (bz - z)^2
                                return da < db
                            end)
                        elseif SORT_METHOD == "far_to_near" then
                            table.sort(group, function(a, b)
                                local ax, _, az = a.Transform:GetWorldPosition()
                                local bx, _, bz = b.Transform:GetWorldPosition()
                                local da = (ax - x)^2 + (az - z)^2
                                local db = (bx - x)^2 + (bz - z)^2
                                return da > db
                            end)
                        end

                        -- 从第一个物品开始，尝试将其他物品堆叠到它上面
                        local target = group[1]
                        for i = 2, #group do
                            local item = group[i]
                            if target and target:IsValid() and item and item:IsValid() then
                                if target.components and target.components.stackable and
                                   item.components and item.components.stackable then

                                    if ENABLE_STACK_DELAY then
                                        player:DoTaskInTime(0.1 * (i-2), function()
                                            if target and target:IsValid() and item and item:IsValid() then
                                                if target.components.stackable and
                                                   not target.components.stackable:IsFull() then
                                                    local old_skin
                                                    if STACK_DIFFERENT_SKIN and item.skinname ~= target.skinname then
                                                        old_skin = item.skinname
                                                        item.skinname = target.skinname
                                                    end
                                                    target.components.stackable:Put(item)
                                                    if old_skin ~= nil and item and item:IsValid() then
                                                        item.skinname = old_skin
                                                    end
                                                    SpawnStackSmoke(target)
                                                    PlayStackSound(player)
                                                end
                                            end
                                        end)
                                    else
                                        if not target.components.stackable:IsFull() then
                                            local old_skin
                                            if STACK_DIFFERENT_SKIN and item.skinname ~= target.skinname then
                                                old_skin = item.skinname
                                                item.skinname = target.skinname
                                            end
                                            target.components.stackable:Put(item)
                                            if old_skin ~= nil and item and item:IsValid() then
                                                item.skinname = old_skin
                                            end
                                            SpawnStackSmoke(target)
                                            PlayStackSound(player)
                                        end
                                    end
                                end
                            end
                        end
                    end  -- for _, cluster
                end
            end
        end
    end
end

-- 延迟启动定时器
AddSimPostInit(function()
    -- 使用配置的延迟时间
    GLOBAL.TheWorld:DoTaskInTime(START_DELAY, function()
        -- 处理0秒间隔的特殊情况
        if STACK_INTERVAL <= 0 then
            -- 每帧执行一次堆叠
            GLOBAL.TheWorld:DoPeriodicTask(0, EnhancedStackItems)
        else
            -- 使用配置的间隔时间
            GLOBAL.TheWorld:DoPeriodicTask(STACK_INTERVAL, EnhancedStackItems)
        end
            -- 定期清理
        if AUTO_CLEAN then
            local interval = CLEAN_INTERVAL * 60
            -- 清理前的通知（提前 N 秒公告）
            if CLEAN_NOTICE and CLEAN_NOTICE_ADVANCE > 0 
               and CLEAN_NOTICE_ADVANCE < interval then
                GLOBAL.TheWorld:DoPeriodicTask(interval,
                    function()
                        GLOBAL.TheNet:Announce(GetCleanNoticeText())
                    end,
                    interval - CLEAN_NOTICE_ADVANCE)
            end
            -- 清理本体
            GLOBAL.TheWorld:DoPeriodicTask(CLEAN_INTERVAL * 60, AutoCleanGarbage)
        end
    end)
end) 

