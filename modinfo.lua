local function GetLanguage()
    return locale ~= nil and locale or "zh"
end

local is_chinese = GetLanguage():find("zh") ~= nil

local MOD_VERSION = "2026.2.0.10"

name = is_chinese and "自动堆叠掉落物 2026" or "Auto Stack Items 2026"
description = is_chinese and [[
自动将附近的同类掉落物堆叠在一起，极致的简单极致的性能

稳定版本，功能一定有用，不会随着科雷更新而失效，不会再更新，大小控制在100KB内，且保证可读性，不会搞加密混淆和单行，让玩家随意的进行修改

如果不想要掉落物有黏附感，请自定义堆叠方式的改变和堆叠聚合模式的启用，或者启用新版本，新版本拥有更多的设置方式。
版本: ]]..MOD_VERSION..[[]] or [[
Automatically stacks nearby drops of the same type, with ultimate simplicity and ultimate performance.
A stable version that is guaranteed to be useful, won’t become obsolete with future Klei updates, and won’t receive further updates. It will be kept to within 100 KB while remaining readable, with no encryption, obfuscation, or single-line formatting, so players can modify it freely.
If you don’t want dropped items to feel sticky, customize the changes to stacking behavior and enable the stacking aggregation mode, or enable the new version, which offers more settings options.
Version: ]]..MOD_VERSION..[[]]

author = "橙子（Orange）"
version = MOD_VERSION

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false
hamlet_compatible = true

client_only_mod = false
all_clients_require_mod = true

api_version = 10

icon_atlas = "preview.xml"
icon = "preview.tex"

server_filter_tags = {
    "自动堆叠",
    "Auto Stack",
    "自动清理",
    "Auto Clean",
    "堆叠上限",
    "Stack Limit",
    "Orange",
    "OrangeCat",
    "橙子",
    "橙小幸",
    "SALT510",
    "Popular",
}

local function Title(key, title)
    return {
        name = "SECTION_" .. key,
        label = title,
        hover = "",
        options = {{description = "", data = 0}},
        default = 0,
    }
end

local labels = {
    --  分组标题 
    section_basic    = is_chinese and " 基础设置 " or " Basic Settings ",
    section_stack    = is_chinese and " 堆叠设置 " or " Stack Settings ",
    section_effect   = is_chinese and " 效果设置 " or " Effect Settings ",
    section_clean    = is_chinese and " 清理设置 " or " Cleanup Settings ",
    section_maxstack = is_chinese and " 物品堆叠上限 " or " Item Max Stack ",
    section_dropped  = is_chinese and " 玩家丢弃物 " or " Player Dropped ",
    section_display  = is_chinese and " 相关显示 " or " About Display Settings ",
    section_info     = is_chinese and " 模组信息 " or " Mod Info ",

    --  通用 
    on        = is_chinese and "开启" or "Enable",
    off       = is_chinese and "关闭" or "Disable",
    on_hover  = is_chinese and "可以堆叠" or "Can stack",
    off_hover = is_chinese and "保持原版行为" or "Keep vanilla behavior",
    recommended = is_chinese and "推荐" or "Recommended",
    instant     = is_chinese and "立即" or "Instant",

    seconds = function(n) return is_chinese and n.."秒" or n.." seconds" end,
    tiles   = function(n) return is_chinese and n.."格" or n.." tiles" end,
    minutes = function(n) return is_chinese and n.."分钟" or n.." minutes" end,

    --  基础设置 
    stack_interval       = is_chinese and "堆叠间隔" or "Stack Interval",
    stack_interval_hover = is_chinese and "多久执行一次堆叠操作（秒）" or "How often to perform stacking (seconds)",

    stack_radius       = is_chinese and "堆叠范围" or "Stack Radius",
    stack_radius_hover = is_chinese and "检查多大范围内的物品进行堆叠（格子）" or "How far to check for items to stack (tiles)",

    start_delay       = is_chinese and "启动延迟" or "Start Delay",
    start_delay_hover = is_chinese and "游戏开始后多久开始第一次堆叠（秒）" or "How long to wait before first stack after game starts (seconds)",

    fix_poop_bug       = is_chinese and "修复牛无限拉屎" or "Fix Beefalo Infinite Pooping",
    fix_poop_bug_hover = is_chinese and "修复自动堆叠便便后，牛误以为周围没有便便而无限拉屎的 bug。开启后会统计堆叠数量。" or "Fix the bug where beefalo keep pooping infinitely because auto-stacking merges poop and makes them think there's not enough. Counts stack size when enabled.",
    fix_poop_bug_on    = is_chinese and "修复" or "Fix",
    fix_poop_bug_off   = is_chinese and "不修复" or "Don't Fix",
    fix_poop_bug_on_hover  = is_chinese and "牛会正确识别堆叠便便的数量，不会无限拉屎" or "Beefalo will correctly count stacked poop and stop pooping infinitely",
    fix_poop_bug_off_hover = is_chinese and "保持原版行为（堆叠便便后牛可能会一直拉屎）" or "Keep vanilla behavior (beefalo may keep pooping after poop is stacked)",

    --  堆叠设置 
    sort_method       = is_chinese and "堆叠顺序" or "Stack Order",
    sort_method_hover = is_chinese and "决定如何选择堆叠目标" or "Determines how to choose stacking targets",

    most_first       = is_chinese and "多到少" or "Most to Least",
    most_first_hover = is_chinese and "优先堆叠到数量最多的物品" or "Stack to items with the most quantity first",
    least_first       = is_chinese and "少到多" or "Least to Most",
    least_first_hover = is_chinese and "优先堆叠到数量最少的物品" or "Stack to items with the least quantity first",
    balanced       = is_chinese and "平均分配" or "Balanced",
    balanced_hover = is_chinese and "尝试平均分配物品数量" or "Try to distribute items evenly",
    old_to_new       = is_chinese and "老到新" or "Old to New",
    old_to_new_hover = is_chinese and "优先将旧物品堆叠到新物品上" or "Stack older items onto newer items",
    new_to_old       = is_chinese and "新到老" or "New to Old",
    new_to_old_hover = is_chinese and "优先将新物品堆叠到旧物品上" or "Stack newer items onto older items",
    near_to_far       = is_chinese and "近到远" or "Near to Far",
    near_to_far_hover = is_chinese and "优先堆叠到离玩家最近的物品上，堆完后集中在脚下" or "Stack onto the item nearest to the player, results gather at your feet",
    far_to_near       = is_chinese and "远到近" or "Far to Near",
    far_to_near_hover = is_chinese and "优先堆叠到离玩家最远的物品上，堆完后集中在远处" or "Stack onto the item farthest from the player, results gather far away",

    stack_delay       = is_chinese and "延迟堆叠" or "Stack Delay",
    stack_delay_hover = is_chinese and "开启后物品会逐个堆叠，确保特殊效果能正确触发，比如恶魔人的灵魂治疗。" or "Items will stack one by one to ensure special effects trigger correctly, for example, the soul healing of the demonic beings",
    stack_delay_on    = is_chinese and "开启" or "Enable",
    stack_delay_off   = is_chinese and "关闭" or "Disable",
    stack_delay_on_hover  = is_chinese and "物品会逐个堆叠" or "Items will stack one by one",
    stack_delay_off_hover = is_chinese and "物品会立即堆叠" or "Items will stack instantly",

    allow_mob_stack       = is_chinese and "允许小型生物堆叠" or "Allow Mob Stacking",
    allow_mob_stack_hover = is_chinese and "是否允许小型生物（如萤火虫等）进行堆叠" or "Whether to allow stacking of creatures (like fireflies)",
    allow_mob_stack_on    = is_chinese and "允许" or "Allow",
    allow_mob_stack_off   = is_chinese and "禁止" or "Disallow",
    allow_mob_stack_on_hover  = is_chinese and "小型生物可以堆叠" or "Creatures can be stacked",
    allow_mob_stack_off_hover = is_chinese and "小型生物不会堆叠" or "Creatures will not be stacked",

    stack_mode       = is_chinese and "堆叠模式" or "Stack Mode",
    stack_mode_hover = is_chinese and "选择哪些物品可以堆叠" or "Choose which items can be stacked",
    stack_all        = is_chinese and "堆叠所有物品" or "Stack All Items",
    stack_all_hover  = is_chinese and "堆叠所有可堆叠的物品" or "Stack all stackable items",
    stack_basic      = is_chinese and "仅堆叠基础资源" or "Stack Basic Resources Only",
    stack_basic_hover= is_chinese and "只堆叠木头、石头、草、树枝和石果等基础资源" or "Only stack logs, rocks, grass, twigs, and flint etc.",
    stack_basic_winter       = is_chinese and "基础资源+冬季盛宴物品" or "Basic Resources + Winter Feast Items",
    stack_basic_winter_hover = is_chinese and "堆叠基础资源和冬季盛宴的物品" or "Stack basic resources and Winter Feast items",

    exclude_traps       = is_chinese and "排除陷阱" or "Exclude Traps",
    exclude_traps_hover = is_chinese and "是否排除陷阱类物品的堆叠" or "Whether to exclude traps from stacking",
    exclude_traps_on    = is_chinese and "排除" or "Exclude",
    exclude_traps_off   = is_chinese and "不排除" or "Don't Exclude",
    exclude_traps_on_hover  = is_chinese and "陷阱不会被堆叠" or "Traps will not be stacked",
    exclude_traps_off_hover = is_chinese and "陷阱可以被堆叠" or "Traps can be stacked",

    protect_rare       = is_chinese and "保护稀有物品" or "Protect Rare Items",
    protect_rare_hover = is_chinese and "是否保护稀有物品不被堆叠" or "Whether to protect rare items from stacking",
    protect_rare_on    = is_chinese and "保护" or "Protect",
    protect_rare_off   = is_chinese and "不保护" or "Don't Protect",
    protect_rare_on_hover  = is_chinese and "（巨鹿眼球，熊皮，龙蝇皮等）稀有物品不会被堆叠" or "Rare items will not be stacked",
    protect_rare_off_hover = is_chinese and "（巨鹿眼球，熊皮，龙蝇皮等）稀有物品可以被堆叠" or "Rare items can be stacked",

    stack_different_skin       = is_chinese and "允许不同皮肤堆叠" or "Stack Different Skins",
    stack_different_skin_hover = is_chinese and "开启后，相同物品但不同皮肤的可以堆叠在一起，最终显示堆叠目标的皮肤。关闭时保持原版行为，不同皮肤不会堆叠。" or "Allow items with different skins to stack. The final skin shown is the target item's skin. When off, different skins won't stack.",
    stack_different_skin_on    = is_chinese and "开启" or "Enable",
    stack_different_skin_off   = is_chinese and "关闭" or "Disable",
    stack_different_skin_on_hover  = is_chinese and "不同皮肤可堆叠" or "Different skins can stack",
    stack_different_skin_off_hover = is_chinese and "不同皮肤不堆叠" or "Different skins will not stack",

    cluster_mode       = is_chinese and "堆叠聚合模式" or "Stack Cluster Mode",
    cluster_mode_hover = is_chinese and "开启后，同一范围内的物品会被分成多个小堆，避免地上一大片区域被吸成一坨。关闭时保持原行为，大范围内的同类物品会全部堆到一起。" or "When enabled, items in the same area are split into multiple small piles, avoiding everything being sucked into one big pile. When off, all same items in range stack together.",
    cluster_mode_on    = is_chinese and "开启" or "Enable",
    cluster_mode_off   = is_chinese and "关闭" or "Disable",
    cluster_mode_on_hover  = is_chinese and "物品会形成多个小堆" or "Items form multiple small piles",
    cluster_mode_off_hover = is_chinese and "物品会全部堆成一坨" or "All items stack into one pile",

    cluster_radius       = is_chinese and "聚合距离" or "Cluster Radius",
    cluster_radius_hover = is_chinese and "每一堆物品最多聚合多大范围内的同类物品。越小越容易散落多个小堆，越大越容易堆成大堆。" or "Max range each pile gathers same items. Smaller = more small piles; larger = fewer big piles.",

    --  效果设置 
    smoke_puff       = is_chinese and "堆叠时冒烟" or "Smoke Puff on Stacking",
    smoke_puff_hover = is_chinese and "在堆叠发生的位置显示一团烟雾，让自动堆叠看得见。" or "Show a smoke puff at the stacking location so auto-stacking are visible.",
    smoke_puff_on    = is_chinese and "是" or "Yes",
    smoke_puff_off   = is_chinese and "否" or "No",
    smoke_puff_on_hover  = is_chinese and "堆叠时显示烟雾" or "Show smoke when stacking",
    smoke_puff_off_hover = is_chinese and "堆叠时不显示烟雾" or "No smoke when stacking",

    smoke_puff_type       = is_chinese and "烟雾样式" or "Smoke Puff Style",
    smoke_puff_type_hover = is_chinese and "选择堆叠时冒出的烟雾特效样式。" or "Choose the smoke puff effect style when stacking.",
    smoke_puff_small      = is_chinese and "小白烟（默认）" or "Small Puff (Default)",
    smoke_puff_sand       = is_chinese and "沙尘烟" or "Sand Puff",
    smoke_puff_slide      = is_chinese and "滑行烟" or "Slide Puff",
    smoke_puff_puffin     = is_chinese and "海雀水花" or "Puffin Water",

    smoke_puff_size       = is_chinese and "烟雾大小" or "Smoke Puff Size",
    smoke_puff_size_hover = is_chinese and "堆叠时烟雾特效的大小倍数。仅在「堆叠时冒烟」开启时生效。" or "Scale multiplier for the smoke puff effect. Only effective when Smoke Puff on Stacking is enabled.",

    smoke_per_item       = is_chinese and "每个物品单独冒烟" or "Smoke Per Item",
    smoke_per_item_hover = is_chinese and "开启后，参与合并的每个物品都会在各自位置冒一次烟，然后再合并。关闭时只在合并成功的位置冒一次烟。仅在“堆叠时冒烟”开启时生效。" or "When enabled, each item being merged emits its own smoke puff at its own position before merging. When off, only one puff appears at the merge result. Only effective when Smoke Puff on Stacking is enabled.",
    smoke_per_item_on    = is_chinese and "开启" or "Enable",
    smoke_per_item_off   = is_chinese and "关闭" or "Disable",
    smoke_per_item_on_hover  = is_chinese and "每个物品各冒一次烟" or "Each item emits its own smoke",
    smoke_per_item_off_hover = is_chinese and "合并成功时冒一次烟" or "One puff at merge result",

    enable_sound       = is_chinese and "堆叠音效" or "Stack Sound",
    enable_sound_hover = is_chinese and "堆叠成功时播放音效，让自动堆叠听得见。" or "Play a sound when items stack successfully.",
    enable_sound_on    = is_chinese and "开启" or "Enable",
    enable_sound_off   = is_chinese and "关闭" or "Disable",
    enable_sound_on_hover  = is_chinese and "堆叠时播放音效" or "Play sound when stacking",
    enable_sound_off_hover = is_chinese and "堆叠时不播放音效" or "No sound when stacking",

    sound_type       = is_chinese and "音效类型" or "Sound Type",
    sound_type_hover = is_chinese and "选择堆叠时播放的音效" or "Choose the sound to play when stacking",
    sound_pop        = is_chinese and "啵" or "Pop",
    sound_ding       = is_chinese and "叮" or "Ding",
    sound_whoosh     = is_chinese and "嗖" or "Whoosh",
    sound_click      = is_chinese and "咔" or "Click",

    --  清理设置 
    auto_clean       = is_chinese and "定期清理垃圾" or "Auto Clean Garbage",
    auto_clean_hover = is_chinese and "定期清理散落在地上的垃圾物品。容器、背包中的物品不会被清理。" or "Periodically clean up garbage items on the ground. Items in containers and backpacks are not cleaned.",
    auto_clean_on    = is_chinese and "开启" or "Enable",
    auto_clean_off   = is_chinese and "关闭" or "Disable",
    auto_clean_on_hover  = is_chinese and "定期清理地上的垃圾" or "Periodically clean garbage on the ground",
    auto_clean_off_hover = is_chinese and "不自动清理" or "Do not auto clean",

    clean_interval       = is_chinese and "清理周期" or "Cleanup Interval",
    clean_interval_hover = is_chinese and "多久清理一次垃圾（分钟）" or "How often to clean up garbage (minutes)",

    clean_type       = is_chinese and "清理物品种类" or "Item Types to Clean",
    clean_type_hover = is_chinese and "选择清理哪些类型的物品" or "Choose which item types to clean",
    clean_type_all   = is_chinese and "全部清理" or "Clean All",
    clean_type_all_hover  = is_chinese and "慎重考虑，此选项将清理所有掉在地上的物品！" or "After careful consideration, this option will clean up all the items that have fallen to the ground!",
    clean_type_basic = is_chinese and "仅基础资源" or "Basic Resources Only",
    clean_type_basic_hover= is_chinese and "只清理木头、石头、草、树枝等基础资源" or "Only clean logs, rocks, grass, twigs, etc.",
    clean_type_food  = is_chinese and "仅种子/花瓣/腐烂物" or "Seeds/Petals/Rot Only",
    clean_type_food_hover = is_chinese and "只清理种子、花瓣、腐烂食物等" or "Only clean seeds, petals, rotten food, etc.",
    clean_type_event = is_chinese and "仅节日活动物品" or "Event Items Only",
    clean_type_event_hover= is_chinese and "只清理糖果零食、冬季盛宴装饰、万圣夜装饰和万圣夜小玩具" or "Only clean candy snacks, winter feast ornaments, halloween ornaments, and halloween toys",

    clean_whitelist       = is_chinese and "清理白名单" or "Cleanup Whitelist",
    clean_whitelist_hover = is_chinese and "开启后，白名单内的物品不会被清理，其他所有掉落物都会被清理。默认关闭。注意：白名单开启时，清理类型的选项失效。目前白名单只有两种物品，一是切斯特，二是哈奇，需要玩家自行补充。" or "When enabled, items in the whitelist will not be cleaned, all other dropped items will be cleaned. Off by default. Note: When the whitelist is enabled, the option for cleaning type becomes invalid. Currently, there are only two items on the whitelist, namely Chester and Hachi. Players are required to add more items themselves.",
    clean_whitelist_on    = is_chinese and "开启" or "Enable",
    clean_whitelist_off   = is_chinese and "关闭" or "Disable",
    clean_whitelist_on_hover  = is_chinese and "白名单生效，名单内物品不清理" or "Whitelist active, listed items are kept",
    clean_whitelist_off_hover = is_chinese and "白名单不生效" or "Whitelist inactive",

    clean_notice       = is_chinese and "清理通知" or "Clean Notice",
    clean_notice_hover = is_chinese and "清理前和清理后是否提前公告通知玩家" or "Did we give advance notice to the players before and after the cleanup?",
    clean_notice_on    = is_chinese and "开启" or "Enable",
    clean_notice_off   = is_chinese and "关闭" or "Disable",
    clean_notice_on_hover  = is_chinese and "清理前后会公告通知" or "Notifications will be issued before and after the cleaning process.",
    clean_notice_off_hover = is_chinese and "清理前后不会公告" or "No announcements will be made before and after the cleaning.",

    clean_notice_advance       = is_chinese and "提前通知时间" or "Notice Advance Time",
    clean_notice_advance_hover = is_chinese and "清理前多少秒开始公告通知" or "How many seconds before cleanup to announce",

    clean_notice_style       = is_chinese and "通知风格" or "Notice Style",
    clean_notice_style_hover = is_chinese and "清理公告的文字风格" or "Text style of the cleanup announcement",
    clean_notice_style_formal       = is_chinese and "正式" or "Formal",
    clean_notice_style_formal_hover = is_chinese and "正式的公告文字" or "Formal announcement text",
    clean_notice_style_humor        = is_chinese and "幽默" or "Humorous",
    clean_notice_style_humor_hover  = is_chinese and "幽默搞笑的公告文字" or "Humorous announcement text",

    --  堆叠上限 
    enable_max_stack       = is_chinese and "总开关（堆叠上限修改）" or "Master Switch (Max Stack Override)",
    enable_max_stack_hover = is_chinese and "总开关。关闭时下面所有堆叠相关功能全部不生效，保持原版行为。开启后才会应用自定义堆叠上限、鸟蛋堆叠、鱼堆叠、灵魂堆叠和工具堆叠。" or "Master switch. When off, all stack-related features below are disabled and vanilla behavior is kept. When on, custom max stack size, egg stacking, fish stacking, soul stacking, and tool stacking all take effect.",
    enable_max_stack_on    = is_chinese and "开启" or "Enable",
    enable_max_stack_off   = is_chinese and "关闭" or "Disable",
    enable_max_stack_on_hover  = is_chinese and "启用所有堆叠相关功能" or "Enable all stacking features",
    enable_max_stack_off_hover = is_chinese and "全部堆叠相关功能失效，保持原版" or "All stacking features disabled, keep vanilla",

    max_stack_size       = is_chinese and "最大堆叠上限" or "Max Stack Size",
    max_stack_size_hover = is_chinese and "所有可堆叠物品的堆叠上限。" or "The stack size limit for all stackable items.",

    stack_egg       = is_chinese and "堆叠鸟蛋" or "Stack Eggs",
    stack_egg_hover = is_chinese and "允许所有鸟蛋堆叠，包括普通鸟蛋、熟鸟蛋、高鸟蛋、熟高鸟蛋、裂开的高鸟蛋。" or "Allow all eggs to stack.",
    stack_fish       = is_chinese and "堆叠鱼" or "Stack Fish",
    stack_fish_hover = is_chinese and "允许所有鱼堆叠，包括池塘鱼、鳗鱼、所有海鱼（小/中/大）。鱼的新鲜度会按堆叠数量加权平均。" or "Allow all fish to stack.",
    stack_soul       = is_chinese and "堆叠灵魂" or "Stack Souls",
    stack_soul_hover = is_chinese and "允许沃拓克斯的灵魂堆叠，上限跟随最大堆叠设置。" or "Allow Wortox souls to stack.",
    stack_tool       = is_chinese and "堆叠工具" or "Stack Tools",
    stack_tool_hover = is_chinese and "允许工具堆叠（仅限满耐久的工具）。耐久不满的工具不会堆叠，避免耐久计算混乱。" or "Allow tools to stack (full durability only).",

    --  玩家丢弃物 
    stack_player_dropped       = is_chinese and "堆叠玩家丢弃物" or "Stack Player-Dropped Items",
    stack_player_dropped_hover = is_chinese and "开启后，玩家主动从背包扔到地上的物品也会被自动堆叠。关闭时，玩家刚刚扔下的物品会被保护，不会被堆叠吸走（方便分拣或摆阵）。" or "When enabled, items actively dropped by players will also be auto-stacked. When off, player-dropped items are protected and won't be sucked away immediately.",
    stack_player_dropped_on    = is_chinese and "开启" or "Enable",
    stack_player_dropped_off   = is_chinese and "关闭" or "Disable",

    protect_dropped_time       = is_chinese and "丢弃物免堆叠时间" or "Dropped Item Protect Time",
    protect_dropped_time_hover = is_chinese and "玩家主动扔到地上的物品，在多少秒内不会被自动堆叠。（仅在上一项总开关关闭时生效）" or "How many seconds a player-dropped item is protected from auto-stacking. (Effective only when the master switch is off)",
    time_instant = is_chinese and "不保护（立即堆叠）" or "Instant (Stack immediately)",
    time_3s      = is_chinese and "3秒" or "3 seconds",
    time_5s      = is_chinese and "5秒" or "5 seconds",
    time_10s     = is_chinese and "10秒（默认）" or "10 seconds (Default)",
    time_30s     = is_chinese and "30秒" or "30 seconds",
    time_never   = is_chinese and "永不堆叠" or "Never stack",

    --  显示设置 
    show_real_stack       = is_chinese and "显示真实堆叠数量" or "Show Real Stack Size",
    show_real_stack_hover = is_chinese and "开启后，堆叠数量会显示实际数值（如 1500、9999），最高显示42亿，而不是原版最多显示 999+。" or "When enabled, stack quantities display actual values (e.g., 1500, 9999), displays up to 4.2 billion, instead of vanilla's max 999+.",
    show_real_stack_on    = is_chinese and "开启" or "Enable",
    show_real_stack_off   = is_chinese and "关闭" or "Disable",
    show_real_stack_on_hover  = is_chinese and "显示真实数字（超 999 也能看清），最高显示42亿" or "Show real numbers (over 999), displays up to 4.2 billion",
    show_real_stack_off_hover = is_chinese and "保持原版（最多显示 999+），最高显示42亿" or "Keep vanilla (max 999+), displays up to 4.2 billion",

    --  模组信息 
    version_info = is_chinese and ("版本: "..MOD_VERSION) or ("Version: "..MOD_VERSION),
    author_info  = is_chinese and "作者：橙子（Orange）" or "Author: Orange",
    contact      = is_chinese and "Q群: 1042944194 欢迎交流。" or "QQ Group: 1042944194 Welcome!",
    thanks       = is_chinese and "感谢您的大力支持！" or "Thank you for your support!",
}

configuration_options = {
    -- ===== 基础设置 =====
    Title("basic", labels.section_basic),
    {
        name = "STACK_INTERVAL",
        label = labels.stack_interval,
        hover = labels.stack_interval_hover,
        options = {
            {description = labels.instant,      data = 0,    hover = labels.recommended},
            {description = labels.seconds(0.1),  data = 0.1,  hover = labels.recommended},
            {description = labels.seconds(0.25), data = 0.25},
            {description = labels.seconds(0.5),  data = 0.5},
            {description = labels.seconds(0.75), data = 0.75, hover = labels.recommended},
            {description = labels.seconds(1),    data = 1,    hover = labels.recommended},
            {description = labels.seconds(2),    data = 2},
            {description = labels.seconds(5),    data = 5},
            {description = labels.seconds(10),   data = 10,   hover = labels.recommended},
            {description = labels.seconds(20),   data = 20},
            {description = labels.seconds(30),   data = 30},
            {description = labels.seconds(60),   data = 60},
            {description = labels.seconds(120),  data = 120},
        },
        default = 0,
    },
    {
        name = "STACK_RADIUS",
        label = labels.stack_radius,
        hover = labels.stack_radius_hover,
        options = {
            {description = labels.tiles(3),   data = 3},
            {description = labels.tiles(5),   data = 5},
            {description = labels.tiles(8),   data = 8},
            {description = labels.tiles(10),  data = 10},
            {description = labels.tiles(15),  data = 15},
            {description = labels.tiles(20),  data = 20},
            {description = labels.tiles(25),  data = 25,  hover = labels.recommended},
            {description = labels.tiles(30),  data = 30},
            {description = labels.tiles(50),  data = 50,  hover = labels.recommended},
            {description = labels.tiles(100), data = 100},
            {description = labels.tiles(200), data = 200},
            {description = labels.tiles(500), data = 500},
        },
        default = 50,
    },
    {
        name = "START_DELAY",
        label = labels.start_delay,
        hover = labels.start_delay_hover,
        options = {
            {description = labels.seconds(5),  data = 5,  hover = labels.recommended},
            {description = labels.seconds(10), data = 10},
            {description = labels.seconds(20), data = 20},
            {description = labels.seconds(30), data = 30},
            {description = labels.seconds(60), data = 60},
        },
        default = 5,
    },
    {
        name = "FIX_POOP_BUG",
        label = labels.fix_poop_bug,
        hover = labels.fix_poop_bug_hover,
        options = {
            {description = labels.fix_poop_bug_on,  data = true,  hover = labels.fix_poop_bug_on_hover},
            {description = labels.fix_poop_bug_off, data = false, hover = labels.fix_poop_bug_off_hover},
        },
        default = false,
    },

    -- ===== 堆叠设置 =====
    Title("stack", labels.section_stack),
    {
        name = "SORT_METHOD",
        label = labels.sort_method,
        hover = labels.sort_method_hover,
        options = {
            {description = labels.most_first,  data = "most_first",  hover = labels.most_first_hover},
            {description = labels.least_first, data = "least_first", hover = labels.least_first_hover},
            {description = labels.balanced,    data = "balanced",    hover = labels.balanced_hover},
            {description = labels.old_to_new,  data = "old_to_new",  hover = labels.old_to_new_hover},
            {description = labels.new_to_old,  data = "new_to_old",  hover = labels.new_to_old_hover},
            {description = labels.near_to_far, data = "near_to_far", hover = labels.near_to_far_hover},
            {description = labels.far_to_near, data = "far_to_near", hover = labels.far_to_near_hover},
        },
        default = "near_to_far",
    },
    {
        name = "STACK_DELAY",
        label = labels.stack_delay,
        hover = labels.stack_delay_hover,
        options = {
            {description = labels.stack_delay_on,  data = true,  hover = labels.stack_delay_on_hover},
            {description = labels.stack_delay_off, data = false, hover = labels.stack_delay_off_hover},
        },
        default = false,
    },
    {
        name = "ALLOW_MOB_STACK",
        label = labels.allow_mob_stack,
        hover = labels.allow_mob_stack_hover,
        options = {
            {description = labels.allow_mob_stack_on,  data = true,  hover = labels.allow_mob_stack_on_hover},
            {description = labels.allow_mob_stack_off, data = false, hover = labels.allow_mob_stack_off_hover},
        },
        default = false,
    },
    {
        name = "STACK_MODE",
        label = labels.stack_mode,
        hover = labels.stack_mode_hover,
        options = {
            {description = labels.stack_all,          data = "all",          hover = labels.stack_all_hover},
            {description = labels.stack_basic,        data = "basic",        hover = labels.stack_basic_hover},
            {description = labels.stack_basic_winter, data = "basic_winter", hover = labels.stack_basic_winter_hover},
        },
        default = "all",
    },
    {
        name = "EXCLUDE_TRAPS",
        label = labels.exclude_traps,
        hover = labels.exclude_traps_hover,
        options = {
            {description = labels.exclude_traps_on,  data = true,  hover = labels.exclude_traps_on_hover},
            {description = labels.exclude_traps_off, data = false, hover = labels.exclude_traps_off_hover},
        },
        default = true,
    },
    {
        name = "PROTECT_RARE",
        label = labels.protect_rare,
        hover = labels.protect_rare_hover,
        options = {
            {description = labels.protect_rare_on,  data = true,  hover = labels.protect_rare_on_hover},
            {description = labels.protect_rare_off, data = false, hover = labels.protect_rare_off_hover},
        },
        default = false,
    },
    {
        name = "STACK_DIFFERENT_SKIN",
        label = labels.stack_different_skin,
        hover = labels.stack_different_skin_hover,
        options = {
            {description = labels.stack_different_skin_on,  data = true,  hover = labels.stack_different_skin_on_hover},
            {description = labels.stack_different_skin_off, data = false, hover = labels.stack_different_skin_off_hover},
        },
        default = true,
    },
    {
        name = "CLUSTER_MODE",
        label = labels.cluster_mode,
        hover = labels.cluster_mode_hover,
        options = {
            {description = labels.cluster_mode_on,  data = true,  hover = labels.cluster_mode_on_hover},
            {description = labels.cluster_mode_off, data = false, hover = labels.cluster_mode_off_hover},
        },
        default = false,
    },
    {
        name = "CLUSTER_RADIUS",
        label = labels.cluster_radius,
        hover = labels.cluster_radius_hover,
        options = {
            {description = labels.tiles(3),  data = 3},
            {description = labels.tiles(5),  data = 5},
            {description = labels.tiles(8),  data = 8},
            {description = labels.tiles(12), data = 12},
            {description = labels.tiles(20), data = 20},
        },
        default = 8,
    },

    -- ===== 效果设置 =====
    Title("effect", labels.section_effect),
    {
        name = "SMOKE_PUFF_ON_STACKING",
        label = labels.smoke_puff,
        hover = labels.smoke_puff_hover,
        options = {
            {description = labels.smoke_puff_on,  data = true,  hover = labels.smoke_puff_on_hover},
            {description = labels.smoke_puff_off, data = false, hover = labels.smoke_puff_off_hover},
        },
        default = true,
    },
    {
        name = "SMOKE_PUFF_TYPE",
        label = labels.smoke_puff_type,
        hover = labels.smoke_puff_type_hover,
        options = {
            {description = labels.smoke_puff_small,  data = "small_puff"},
            {description = labels.smoke_puff_sand,   data = "sand_puff"},
            {description = labels.smoke_puff_slide,  data = "slide_puff"},
            {description = labels.smoke_puff_puffin, data = "puffin_water"},
        },
        default = "small_puff",
    },
    {
        name = "SMOKE_PUFF_SIZE",
        label = labels.smoke_puff_size,
        hover = labels.smoke_puff_size_hover,
        options = {
            {description = "0.5x", data = 0.5},
            {description = "0.8x", data = 0.8},
            {description = "1.0x", data = 1.0},
            {description = "1.5x", data = 1.5},
            {description = "2.0x", data = 2.0},
        },
        default = 1.0,
    },
    {
        name = "SMOKE_PER_ITEM",
        label = labels.smoke_per_item,
        hover = labels.smoke_per_item_hover,
        options = {
            {description = labels.smoke_per_item_on,  data = true,  hover = labels.smoke_per_item_on_hover},
            {description = labels.smoke_per_item_off, data = false, hover = labels.smoke_per_item_off_hover},
        },
        default = true,
    },
    {
        name = "ENABLE_SOUND",
        label = labels.enable_sound,
        hover = labels.enable_sound_hover,
        options = {
            {description = labels.enable_sound_on,  data = true,  hover = labels.enable_sound_on_hover},
            {description = labels.enable_sound_off, data = false, hover = labels.enable_sound_off_hover},
        },
        default = false,
    },
    {
        name = "SOUND_TYPE",
        label = labels.sound_type,
        hover = labels.sound_type_hover,
        options = {
            {description = labels.sound_pop,    data = "pop"},
            {description = labels.sound_ding,   data = "ding"},
            {description = labels.sound_whoosh, data = "whoosh"},
            {description = labels.sound_click,  data = "click"},
        },
        default = "pop",
    },

    -- ===== 清理设置 =====
    Title("clean", labels.section_clean),
    {
        name = "AUTO_CLEAN",
        label = labels.auto_clean,
        hover = labels.auto_clean_hover,
        options = {
            {description = labels.auto_clean_on,  data = true,  hover = labels.auto_clean_on_hover},
            {description = labels.auto_clean_off, data = false, hover = labels.auto_clean_off_hover},
        },
        default = false,
    },
    {
        name = "CLEAN_INTERVAL",
        label = labels.clean_interval,
        hover = labels.clean_interval_hover,
        options = {
            {description = labels.minutes(1),  data = 1},
            {description = labels.minutes(2),  data = 2},
            {description = labels.minutes(5),  data = 5},
            {description = labels.minutes(10), data = 10},
            {description = labels.minutes(15), data = 15},
            {description = labels.minutes(30), data = 30},
            {description = labels.minutes(60), data = 60},
        },
        default = 15,
    },
    {
        name = "CLEAN_TYPE",
        label = labels.clean_type,
        hover = labels.clean_type_hover,
        options = {
            {description = labels.clean_type_all,   data = "all",     hover = labels.clean_type_all_hover},
            {description = labels.clean_type_basic, data = "basic",   hover = labels.clean_type_basic_hover},
            {description = labels.clean_type_food,  data = "rotfood", hover = labels.clean_type_food_hover},
            {description = labels.clean_type_event, data = "event",   hover = labels.clean_type_event_hover},
        },
        default = "all",
    },
    {
        name = "CLEAN_WHITELIST",
        label = labels.clean_whitelist,
        hover = labels.clean_whitelist_hover,
        options = {
            {description = labels.clean_whitelist_on,  data = true,  hover = labels.clean_whitelist_on_hover},
            {description = labels.clean_whitelist_off, data = false, hover = labels.clean_whitelist_off_hover},
        },
        default = false,
    },
    {
        name = "CLEAN_NOTICE",
        label = labels.clean_notice,
        hover = labels.clean_notice_hover,
        options = {
            {description = labels.clean_notice_on,  data = true,  hover = labels.clean_notice_on_hover},
            {description = labels.clean_notice_off, data = false, hover = labels.clean_notice_off_hover},
        },
        default = true,
    },
    {
        name = "CLEAN_NOTICE_ADVANCE",
        label = labels.clean_notice_advance,
        hover = labels.clean_notice_advance_hover,
        options = {
            {description = labels.seconds(30),  data = 30},
            {description = labels.seconds(60),  data = 60},
            {description = labels.seconds(120), data = 120},
            {description = labels.seconds(180), data = 180},
            {description = labels.seconds(300), data = 300},
        },
        default = 120,
    },
    {
        name = "CLEAN_NOTICE_STYLE",
        label = labels.clean_notice_style,
        hover = labels.clean_notice_style_hover,
        options = {
            {description = labels.clean_notice_style_formal, data = "formal", hover = labels.clean_notice_style_formal_hover},
            {description = labels.clean_notice_style_humor,  data = "humor",  hover = labels.clean_notice_style_humor_hover},
        },
        default = "formal",
    },

    -- ===== 堆叠上限 =====
    Title("maxstack", labels.section_maxstack),
    {
        name = "ENABLE_MAX_STACK",
        label = labels.enable_max_stack,
        hover = labels.enable_max_stack_hover,
        options = {
            {description = labels.enable_max_stack_on,  data = true,  hover = labels.enable_max_stack_on_hover},
            {description = labels.enable_max_stack_off, data = false, hover = labels.enable_max_stack_off_hover},
        },
        default = false,
    },
    {
        name = "MAX_STACK_SIZE",
        label = labels.max_stack_size,
        hover = labels.max_stack_size_hover,
        options = {
            {description = "40",        data = 40},
            {description = "64",        data = 64},
            {description = "99",        data = 99},
            {description = "100",       data = 100},
            {description = "200",       data = 200},
            {description = "300",       data = 300},
            {description = "500",       data = 500},
            {description = "800",       data = 800},
            {description = "999",       data = 999},
            {description = "9999",      data = 9999},
            {description = "10000",     data = 10000},
            {description = "100000",    data = 100000},
            {description = "1000000",   data = 1000000},
            {description = "10000000",  data = 10000000},
            {description = "100000000", data = 100000000},
            {description = "1000000000",data = 1000000000},
            {description = "4200000000（极限最大值）", data = 4200000000},
        },
        default = 99,
    },
    {
        name = "STACK_EGG",
        label = labels.stack_egg,
        hover = labels.stack_egg_hover,
        options = {
            {description = labels.on,  data = true,  hover = labels.on_hover},
            {description = labels.off, data = false, hover = labels.off_hover},
        },
        default = true,
    },
    {
        name = "STACK_FISH",
        label = labels.stack_fish,
        hover = labels.stack_fish_hover,
        options = {
            {description = labels.on,  data = true,  hover = labels.on_hover},
            {description = labels.off, data = false, hover = labels.off_hover},
        },
        default = true,
    },
    {
        name = "STACK_SOUL",
        label = labels.stack_soul,
        hover = labels.stack_soul_hover,
        options = {
            {description = labels.on,  data = true,  hover = labels.on_hover},
            {description = labels.off, data = false, hover = labels.off_hover},
        },
        default = true,
    },
    {
        name = "STACK_TOOL",
        label = labels.stack_tool,
        hover = labels.stack_tool_hover,
        options = {
            {description = labels.on,  data = true,  hover = labels.on_hover},
            {description = labels.off, data = false, hover = labels.off_hover},
        },
        default = true,
    },

    -- ===== 玩家丢弃物 =====
    Title("dropped", labels.section_dropped),
    {
        name = "STACK_PLAYER_DROPPED",
        label = labels.stack_player_dropped,
        hover = labels.stack_player_dropped_hover,
        options = {
            {description = labels.stack_player_dropped_on,  data = true},
            {description = labels.stack_player_dropped_off, data = false},
        },
        default = false,
    },
    {
        name = "PROTECT_DROPPED_TIME",
        label = labels.protect_dropped_time,
        hover = labels.protect_dropped_time_hover,
        options = {
            {description = labels.time_instant, data = 0},
            {description = labels.time_3s,      data = 3},
            {description = labels.time_5s,      data = 5},
            {description = labels.time_10s,     data = 10},
            {description = labels.time_30s,     data = 30},
            {description = labels.time_never,   data = -1},
        },
        default = 10,
    },

    -- ===== 显示设置 =====
    Title("display", labels.section_display),
    {
        name = "NO999",
        label = labels.show_real_stack,
        hover = labels.show_real_stack_hover,
        options = {
            {description = labels.show_real_stack_on,  data = true,  hover = labels.show_real_stack_on_hover},
            {description = labels.show_real_stack_off, data = false, hover = labels.show_real_stack_off_hover},
        },
        default = true,
    },

    -- ===== 模组信息 =====
    Title("info",         labels.section_info),
    Title("info_version", labels.version_info),
    Title("info_author",  labels.author_info),
    Title("info_contact", labels.contact),
    Title("info_thanks",  labels.thanks),
}