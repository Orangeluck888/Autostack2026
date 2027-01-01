-- 自动堆叠掉落物 2026
-- 作者: 橙子（Orange）
-- 所有文件已经压缩到100KB
-- 保证可读性

GLOBAL = GLOBAL or _G

-- ========== 配置读取 ==========
local STACK_INTERVAL       = GetModConfigData("STACK_INTERVAL")
local STACK_RADIUS         = GetModConfigData("STACK_RADIUS")
local START_DELAY          = GetModConfigData("START_DELAY")
local SORT_METHOD          = GetModConfigData("SORT_METHOD")
local ENABLE_STACK_DELAY   = GetModConfigData("STACK_DELAY")
local ALLOW_MOB_STACK      = GetModConfigData("ALLOW_MOB_STACK")
local STACK_MODE           = GetModConfigData("STACK_MODE")
local EXCLUDE_TRAPS        = GetModConfigData("EXCLUDE_TRAPS")
local PROTECT_RARE         = GetModConfigData("PROTECT_RARE")
local SMOKE_PUFF_ON_STACKING = GetModConfigData("SMOKE_PUFF_ON_STACKING")
local SMOKE_PUFF_TYPE      = GetModConfigData("SMOKE_PUFF_TYPE") or "small_puff"
local SMOKE_PUFF_SIZE      = GetModConfigData("SMOKE_PUFF_SIZE") or 1.0
local SMOKE_PER_ITEM       = GetModConfigData("SMOKE_PER_ITEM") or false
local FIX_POOP_BUG         = GetModConfigData("FIX_POOP_BUG")
local AUTO_CLEAN           = GetModConfigData("AUTO_CLEAN")
local CLEAN_INTERVAL       = GetModConfigData("CLEAN_INTERVAL") or 10
local CLEAN_TYPE           = GetModConfigData("CLEAN_TYPE") or "all"
local CLEAN_WHITELIST      = GetModConfigData("CLEAN_WHITELIST")
local CLEAN_NOTICE         = GetModConfigData("CLEAN_NOTICE")
local CLEAN_NOTICE_ADVANCE = GetModConfigData("CLEAN_NOTICE_ADVANCE") or 120
local CLEAN_NOTICE_STYLE   = GetModConfigData("CLEAN_NOTICE_STYLE") or "formal"
local ENABLE_SOUND         = GetModConfigData("ENABLE_SOUND")
local SOUND_TYPE           = GetModConfigData("SOUND_TYPE") or "pop"
local STACK_DIFFERENT_SKIN = GetModConfigData("STACK_DIFFERENT_SKIN")
local CLUSTER_MODE         = GetModConfigData("CLUSTER_MODE")
local CLUSTER_RADIUS       = GetModConfigData("CLUSTER_RADIUS") or 8
local ENABLE_MAX_STACK     = GetModConfigData("ENABLE_MAX_STACK") or false
local MAX_STACK_SIZE       = GetModConfigData("MAX_STACK_SIZE") or 99
local STACK_EGG            = GetModConfigData("STACK_EGG") or false
local STACK_FISH           = GetModConfigData("STACK_FISH") or false
local STACK_SOUL           = GetModConfigData("STACK_SOUL") or false
local STACK_TOOL           = GetModConfigData("STACK_TOOL") or false
local STACK_PLAYER_DROPPED = GetModConfigData("STACK_PLAYER_DROPPED")
local PROTECT_DROPPED_TIME = GetModConfigData("PROTECT_DROPPED_TIME") or 10
local NO999                = GetModConfigData("NO999")
if NO999 == nil then NO999 = true end

-- ========== 堆叠上限修改 ==========
if ENABLE_MAX_STACK then
    GLOBAL.TUNING.STACK_SIZE_SMALLITEM = MAX_STACK_SIZE
    GLOBAL.TUNING.STACK_SIZE_MEDITEM   = MAX_STACK_SIZE
    GLOBAL.TUNING.STACK_SIZE_LARGEITEM = MAX_STACK_SIZE

    -- 统一给预制体添加/更新 stackable 组件
    local function AddStackable(prefabs)
        for _, prefab in ipairs(prefabs) do
            AddPrefabPostInit(prefab, function(inst)
                if not inst.components.inventoryitem then return end
                if not inst.components.stackable then
                    inst:AddComponent("stackable")
                end
                inst.components.stackable.maxsize = MAX_STACK_SIZE
            end)
        end
    end

    if STACK_EGG then
        AddStackable({
            "bird_egg", "bird_egg_cooked",
            "tallbirdegg", "tallbirdegg_cooked", "tallbirdegg_cracked",
        })
    end

    if STACK_FISH then
        local fish = { "pondfish", "pondeel" }
        for i = 1, 9 do
            table.insert(fish, "oceanfish_small_"..i.."_inv")
            table.insert(fish, "oceanfish_medium_"..i.."_inv")
            table.insert(fish, "oceanfish_large_"..i.."_inv")
        end
        AddStackable(fish)
    end

    if STACK_SOUL then
        AddStackable({ "wortox_soul" })
    end

    if STACK_TOOL then
        AddStackable({
            "axe", "goldenaxe", "lucy",
            "pickaxe", "goldenpickaxe",
            "shovel", "goldenshovel",
            "hammer", "pitchfork", "razor",
            "bugnet", "fishingrod", "oceanfishingrod",
            "multitool_axe_pickaxe",
            "nightsword", "spear",
            "firestaff", "icestaff", "telestaff",
            "orangestaff", "yellowstaff", "greenstaff", "purplestaff",
            "diviningrod",
            "armorgrass", "armorwood", "armormarble",
            "armor_sanity", "armorruins", "armordragonfly",
        })
    end
end

-- ========== 长数字显示（突破 999+） ==========
-- 给 stackable_replica 加两个 net_ushortint 分别存高低位，最高支持约 42 亿
if NO999 then
    AddClassPostConstruct("components/stackable_replica", function(self, inst)
        self._newstacksizeupper = GLOBAL.net_ushortint(inst.GUID, "stackable._newstacksizeupper", "stacksizedirty")
        self._newstacksize      = GLOBAL.net_ushortint(inst.GUID, "stackable._newstacksize",      "stacksizedirty")
    end)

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

    -- 让物品栏数字随位数自动缩小
    AddClassPostConstruct("widgets/controls", function()
        local ItemTile = require("widgets/itemtile")
        local Text     = require("widgets/text")

        function ItemTile:SetQuantity(quantity)
            if self.onquantitychangedfn ~= nil and self:onquantitychangedfn(quantity) then
                if self.quantity ~= nil then
                    self.quantity = self.quantity:Kill()
                end
                return
            elseif not self.quantity then
                self.quantity = self:AddChild(Text(GLOBAL.NUMBERFONT, 42))
            end

            local size = 42
            if quantity > 1000000000 then size = 24
            elseif quantity > 100000000 then size = 26
            elseif quantity > 10000000 then size = 28
            elseif quantity > 1000000 then size = 30
            elseif quantity > 100000 then size = 32
            elseif quantity > 10000 then size = 34
            elseif quantity > 1000 then size = 36
            end

            self.quantity:SetSize(size)
            self.quantity:SetPosition(2, 16, 0)
            self.quantity:SetString(tostring(quantity))
        end
    end)
end

-- ========== 物品分类数据 ==========
local BASIC_RESOURCES = {
    -- 基础资源
    "log", "rocks", "cutgrass", "twigs", "flint",
    "rock_avocado_fruit", "rock_avocado_fruit_ripe",
    -- 矿物与材料
    "nitre", "goldnugget", "cutreeds", "charcoal",
    "petals", "foliage", "rope", "boards", "cutstone", "papyrus",
    "houndstooth", "stinger", "silk", "ash",
    -- 植物与种子
    "pinecone", "acorn", "twiggy_nut", "seeds", "ice", "moonrocknugget",
}

local WINTER_FEAST_ITEMS = {
    "winter_food1", "winter_food2", "winter_food3",
    "winter_food4", "winter_food5", "winter_food6",
    "winter_food7", "winter_food8", "winter_food9",
    "festive_plant", "festive_tree_item", "festive_tree_planter",
    "winter_ornament_plain1", "winter_ornament_plain2",
    "winter_ornament_plain3", "winter_ornament_plain4",
    "winter_ornament_plain5", "winter_ornament_plain6",
    "winter_ornament_fancy1", "winter_ornament_fancy2",
    "winter_ornament_fancy3", "winter_ornament_fancy4",
    "winter_ornament_fancy5", "winter_ornament_fancy6",
    "winter_ornament_light1", "winter_ornament_light2",
    "winter_ornament_light3", "winter_ornament_light4",
    "winter_ornament_light5", "winter_ornament_light6",
    "winter_ornament_light7", "winter_ornament_light8",
    "gift", "giftwrap",
    "winter_gingerbreadcookie", "winter_ornamentstar",
    "winter_ornamentbutterfly", "winter_ornamentdeerhead",
    -- Boss 装饰
    "winter_ornament_boss_bearger", "winter_ornament_boss_deerclops",
    "winter_ornament_boss_moose", "winter_ornament_boss_dragonfly",
    "winter_ornament_boss_beequeen", "winter_ornament_boss_toadstool",
    "winter_ornament_boss_antlion", "winter_ornament_boss_klaus",
    "winter_ornament_boss_fuelweaver", "winter_ornament_boss_malbatross",
    "winter_ornament_boss_crabking", "winter_ornament_boss_eyeofterror",
    "winter_ornament_boss_twinofterror", "winter_ornament_boss_wagstaff",
    "winter_ornament_boss_daywalker", "winter_ornament_boss_krampus",
    "winter_ornament_boss_minotaur", "winter_ornament_boss_pearl",
    "winter_ornament_boss_celestialchampion", "winter_ornament_boss_alterguardian",
    "winter_ornament_boss_stalker",
}

local RARE_ITEMS = {
    "deerclops_eyeball", "dragon_scales", "bearger_fur",
    "thulecite", "thulecite_pieces",
    "purebrilliance", "purehorror", "purelight",
    "walrus_tusk", "malbatross_beak",
}

local function MakeLookup(list)
    local t = {}
    for _, k in ipairs(list) do t[k] = true end
    return t
end

local BASIC_RESOURCES_LOOKUP      = MakeLookup(BASIC_RESOURCES)
local WINTER_FEAST_ITEMS_LOOKUP   = MakeLookup(WINTER_FEAST_ITEMS)
local RARE_ITEMS_LOOKUP           = MakeLookup(RARE_ITEMS)

-- ========== 记录物品生成时间 ==========
local function RecordSpawnTime(inst)
    if inst.components and inst.components.stackable then
        inst.spawn_time = GLOBAL.GetTime()
    end
end

AddPrefabPostInit("", RecordSpawnTime)

-- ========== 玩家丢弃物保护 ==========
AddPlayerPostInit(function(inst)
    inst:ListenForEvent("dropitem", function(player, data)
        local item = data and data.item
        if not (item and item:IsValid()) then return end
        if PROTECT_DROPPED_TIME == 0 then return end

        item.is_player_dropped = true

        if PROTECT_DROPPED_TIME > 0 then
            item:DoTaskInTime(PROTECT_DROPPED_TIME, function()
                if item and item:IsValid() then
                    item.is_player_dropped = nil
                end
            end)
        end
    end)
end)

-- ========== 定期清理垃圾 ==========
local CLEAN_BASIC_LIST = {
    log = true, rocks = true, cutgrass = true, twigs = true, flint = true,
}

local CLEAN_ROT_FOOD_LIST = {
    seeds = true, petals = true, petals_evil = true,
    spoiled_food = true, spoiled_fish = true, spoiled_fish_small = true,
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

-- 清理白名单
local CLEAN_WHITELIST_ITEMS = {
    "chester_eyebone",  -- 切斯特眼骨
    "hutch_fishbowl",   -- 哈奇-星空
}
local CLEAN_WHITELIST_LOOKUP = MakeLookup(CLEAN_WHITELIST_ITEMS)

local function AutoCleanGarbage()
    if not AUTO_CLEAN then return end

    for _, ent in pairs(GLOBAL.Ents) do
        if ent.prefab then
            local should_clean = false

            if CLEAN_WHITELIST then
                should_clean = not CLEAN_WHITELIST_LOOKUP[ent.prefab]
            elseif CLEAN_TYPE == "basic" then
                should_clean = CLEAN_BASIC_LIST[ent.prefab] == true
            elseif CLEAN_TYPE == "rotfood" then
                should_clean = CLEAN_ROT_FOOD_LIST[ent.prefab] == true
            elseif CLEAN_TYPE == "event" then
                should_clean = CLEAN_EVENT_LIST[ent.prefab] == true
            else
                should_clean = ent.components.inventoryitem ~= nil
            end

            if should_clean then
                local inv = ent.components.inventoryitem
                if inv and not inv:IsHeld() and inv.owner == nil
                   and not ent:HasTag("INLIMBO") then
                    local protected =
                        (ent.components.hunger and ent.components.hunger.current > 0)
                        or (ent.components.domesticatable
                            and ent.components.domesticatable.domestication > 0)
                    if not protected then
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

-- ========== 修复牛无限拉屎 ==========
local function FixBeefaloPoop(inst)
    if not inst.components.periodicspawner then return end

    local ps = inst.components.periodicspawner
    local old_test = ps.spawntestfn

    ps.spawntestfn = function(owner)
        if old_test and not old_test(owner) then
            return false
        end

        local x, y, z = owner.Transform:GetWorldPosition()
        local range   = ps.range or 20
        local density = ps.density or 2
        local target  = ps.prefab or "poop"

        local total = 0
        for _, ent in ipairs(GLOBAL.TheSim:FindEntities(x, y, z, range)) do
            if ent.prefab == target then
                total = total + (ent.components.stackable
                    and ent.components.stackable.stacksize or 1)
            end
        end

        return total < density
    end
end

if FIX_POOP_BUG then
    AddPrefabPostInit("beefalo", FixBeefaloPoop)
end

-- ========== 烟雾与音效 ==========
local function SpawnStackSmoke(inst)
    if not SMOKE_PUFF_ON_STACKING then return end
    if not (inst and inst:IsValid()) then return end

    local x, y, z = inst.Transform:GetWorldPosition()
    local fx = GLOBAL.SpawnPrefab(SMOKE_PUFF_TYPE)
    if fx then
        fx.Transform:SetPosition(x, y, z)
        local base = (SMOKE_PUFF_TYPE == "small_puff") and 0.5 or 1.0
        local s = base * SMOKE_PUFF_SIZE
        fx.Transform:SetScale(s, s, s)
    end
end

local SOUND_MAP = {
    pop    = "dontstarve/common/destroy_wood",
    ding   = "dontstarve/wilson/pickup_reeds",
    whoosh = "dontstarve/common/teleportworm/swallow",
    click  = "dontstarve/common/together/packaged",
}

local function PlayStackSound(player)
    if not ENABLE_SOUND or not (player and player:IsValid()) then return end
    player.SoundEmitter:PlaySound(SOUND_MAP[SOUND_TYPE] or SOUND_MAP.pop)
end

-- ========== 禁止有耐久工具在背包内堆叠 ==========
if STACK_TOOL then
    local Stackable = GLOBAL.require("components/stackable")
    if Stackable then
        local old_CanStackWith = Stackable.CanStackWith
        Stackable.CanStackWith = function(self, item, ...)
            if self.inst and self.inst.components and self.inst.components.finiteuses then
                local owner = self.inst.components.inventoryitem
                              and self.inst.components.inventoryitem.owner
                if owner and owner:HasTag("player") then
                    if item and item.components and item.components.finiteuses then
                        return false
                    end
                end
            end
            return old_CanStackWith(self, item, ...)
        end
    end
end

-- ========== 核心堆叠逻辑 ==========
local function CanStackItem(item)
    if not (item and item:IsValid() and item.prefab) then return false end
    if not (item.components and item.components.stackable
            and not item.components.stackable:IsFull()) then return false end
    if not (item.components.inventoryitem
            and not item.components.inventoryitem:IsHeld()) then return false end

    if not (STACK_PLAYER_DROPPED or not item.is_player_dropped) then return false end

    if item.components.finiteuses
       and item.components.finiteuses:GetPercent() < 1 then
        return false
    end

    if item:HasTag("INLIMBO") then return false end

    if item.components.bait and not item.components.bait:IsFree() then
        return false
    end

    if EXCLUDE_TRAPS and item:HasTag("trap") then return false end
    if PROTECT_RARE and RARE_ITEMS_LOOKUP[item.prefab] then return false end

    if not ALLOW_MOB_STACK then
        if item:HasTag("mob") or item:HasTag("firefly")
           or item.components.health or item.components.locomotor then
            return false
        end
    end

    if STACK_MODE == "basic"
       and not BASIC_RESOURCES_LOOKUP[item.prefab] then
        return false
    end
    if STACK_MODE == "basic_winter"
       and not (BASIC_RESOURCES_LOOKUP[item.prefab]
                or WINTER_FEAST_ITEMS_LOOKUP[item.prefab]) then
        return false
    end

    return true
end

local function SortGroup(group, px, pz)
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
        local avg = total / #group
        table.sort(group, function(a, b)
            return math.abs(a.components.stackable.stacksize - avg)
                 < math.abs(b.components.stackable.stacksize - avg)
        end)
    elseif SORT_METHOD == "old_to_new" then
        table.sort(group, function(a, b)
            local at, bt = a.spawn_time or 0, b.spawn_time or 0
            if at == bt then return false end
            return bt < at
        end)
    elseif SORT_METHOD == "new_to_old" then
        table.sort(group, function(a, b)
            local at, bt = a.spawn_time or 0, b.spawn_time or 0
            if at == bt then return false end
            return at < bt
        end)
    elseif SORT_METHOD == "near_to_far" then
        table.sort(group, function(a, b)
            local ax, _, az = a.Transform:GetWorldPosition()
            local bx, _, bz = b.Transform:GetWorldPosition()
            return (ax - px)^2 + (az - pz)^2 < (bx - px)^2 + (bz - pz)^2
        end)
    elseif SORT_METHOD == "far_to_near" then
        table.sort(group, function(a, b)
            local ax, _, az = a.Transform:GetWorldPosition()
            local bx, _, bz = b.Transform:GetWorldPosition()
            return (ax - px)^2 + (az - pz)^2 > (bx - px)^2 + (bz - pz)^2
        end)
    end
end

local function DoStack(target, item, player)
    if not (target and target:IsValid() and item and item:IsValid()) then return end
    if not (target.components and target.components.stackable) then return end
    if not (item.components and item.components.stackable) then return end
    if target.components.stackable:IsFull() then return end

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

local function EnhancedStackItems()
    local world = GLOBAL.TheWorld
    if not world then return end

    local players = GLOBAL.AllPlayers
    if not players or #players == 0 then return end

    for _, player in ipairs(players) do
        if player and player:IsValid() then
            local x, y, z = player.Transform:GetWorldPosition()
            local items = GLOBAL.TheSim:FindEntities(x, y, z, STACK_RADIUS,
                { "_inventoryitem" },
                { "INLIMBO", "NOCLICK", "catchable", "fire" })

            -- 分组
            local grouped = {}
            for _, item in ipairs(items) do
                if CanStackItem(item) then
                    local key
                    if STACK_DIFFERENT_SKIN then
                        key = item.prefab
                    else
                        key = item.prefab .. "|" .. (item.skinname or "")
                    end
                    grouped[key] = grouped[key] or {}
                    table.insert(grouped[key], item)
                end
            end

            for _, group in pairs(grouped) do
                if #group > 1 then
                    -- 每个物品各冒一次烟
                    if SMOKE_PER_ITEM then
                        for _, item in ipairs(group) do
                            if item and item:IsValid()
                               and not item._stack_smoke_done then
                                item._stack_smoke_done = true
                                SpawnStackSmoke(item)
                            end
                        end
                    end

                    -- 分簇
                    local clusters
                    if CLUSTER_MODE then
                        clusters = {}
                        local used = {}
                        local r2 = CLUSTER_RADIUS * CLUSTER_RADIUS
                        for i = 1, #group do
                            if not used[i] then
                                used[i] = true
                                local cluster = { group[i] }
                                local cx, _, cz = group[i].Transform:GetWorldPosition()
                                for j = i + 1, #group do
                                    if not used[j] then
                                        local jx, _, jz = group[j].Transform:GetWorldPosition()
                                        if (jx - cx)^2 + (jz - cz)^2 < r2 then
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
                        clusters = { group }
                    end

                    -- 每个簇单独排序 + 堆叠
                    for _, cluster in ipairs(clusters) do
                        SortGroup(cluster, x, z)

                        local target = cluster[1]
                        for i = 2, #cluster do
                            local item = cluster[i]
                            if ENABLE_STACK_DELAY then
                                player:DoTaskInTime(0.1 * (i - 2), function()
                                    DoStack(target, item, player)
                                end)
                            else
                                DoStack(target, item, player)
                            end
                        end
                    end
                end
            end
        end
    end
end

-- ========== 定时任务 ==========
AddSimPostInit(function()
    GLOBAL.TheWorld:DoTaskInTime(START_DELAY, function()
        local interval = STACK_INTERVAL <= 0 and 0 or STACK_INTERVAL
        GLOBAL.TheWorld:DoPeriodicTask(interval, EnhancedStackItems)

        if AUTO_CLEAN then
            local clean_interval = CLEAN_INTERVAL * 60

            -- 清理前公告
            if CLEAN_NOTICE and CLEAN_NOTICE_ADVANCE > 0
               and CLEAN_NOTICE_ADVANCE < clean_interval then
                GLOBAL.TheWorld:DoPeriodicTask(clean_interval,
                    function()
                        GLOBAL.TheNet:Announce(GetCleanNoticeText())
                    end,
                    clean_interval - CLEAN_NOTICE_ADVANCE)
            end

            -- 清理本体
            GLOBAL.TheWorld:DoPeriodicTask(clean_interval, AutoCleanGarbage)
        end
    end)
end)