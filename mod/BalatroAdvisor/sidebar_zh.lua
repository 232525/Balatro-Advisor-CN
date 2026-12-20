-- Desktop Simplified Chinese sidebar. Read the current decision without mutating it.
local P = {}
function P.enabled()
    return G and G.SETTINGS and G.SETTINGS.language == "zh_CN"
end
function P.gamepad()
    return G.CONTROLLER and G.CONTROLLER.HID and G.CONTROLLER.HID.controller == true or false
end
local words = {
    ["Enable Balatro Advisor"]="启用出牌助手", ["Strategy Goal Mode [M]"]="策略目标 [M]",
    ["Ante 8 Win"]="通关底注 8", ["Endless High-Score"]="无尽冲分",
    ["[Space] confirms the preselected step"]="用空格确认预选操作",
    ["Safe-to-Farm Pre-Win Advice"]="能过关时提示额外收益",
    ["Blueprint / Brainstorm Phase Micro"]="提示蓝图和头脑风暴的摆放位置",
    ["Live Score Calculator [P]"]="实时算分 [P]", ["[A] STOP AUTO"]="[A] 停止自动",
    ["START A RUN FIRST"]="请先开始一局", ["Auto Play works inside a run"]="进入对局后可以开启自动操作",
    ["AUTO PLAY: ON"]="已开启自动操作", ["Press [A] or click STOP AUTO anytime"]="按 A 或点击停止即可接管",
    ["AUTO PLAY: OFF"]="已关闭自动操作", ["Manual control restored"]="已恢复手动操作",
    ["Run ended"]="对局结束", ["AUTO PAUSED"]="自动操作已暂停", ["Manual step needed"]="请手动完成这一步",
    ["ANTE 8 WON! AUTO PAUSED"]="底注 8 已通关，自动操作暂停",
    ["Click Endless & turn Auto back ON to keep going"]="进入无尽模式后可重新开启自动操作",
    ["MODE: ENDLESS HIGH-SCORE"]="无尽冲分", ["MODE: ANTE 8 WIN"]="以通关底注 8 为目标",
    ["Chasing billions/trillions  |  [M] to switch"]="以高分为目标，按 M 切换",
    ["Consistent Ante 8 / Stake wins  |  [M] to switch"]="优先稳定过关，按 M 切换",
    ["SYNCING STEAM SAVE..."]="正在同步存档…",
}
function P.tr(s)
    if P.enabled() and P.gamepad() and s=="Press [A] or click STOP AUTO anytime" then
        return "长按右摇杆 0.8 秒即可停止"
    end
    return P.enabled() and words[s] or s
end
local bosses = {
    bl_hook="出牌后随机弃掉两张", bl_ox="打指定牌型会清空现金", bl_house="首轮手牌全部盖住",
    bl_wall="过关分数特别高", bl_wheel="部分抽到的牌会盖住", bl_arm="打出的牌型会降级",
    bl_club="梅花牌被削弱", bl_fish="出牌后补的牌会盖住", bl_psychic="每次必须打五张",
    bl_goad="黑桃牌被削弱", bl_water="本轮不能弃牌", bl_window="方块牌被削弱",
    bl_manacle="手牌上限减一", bl_eye="同一牌型只能打一次", bl_mouth="只能打同一种牌型",
    bl_plant="人头牌被削弱", bl_serpent="出牌或弃牌后只补三张", bl_pillar="本底注打过的牌被削弱",
    bl_needle="只有一次出牌机会", bl_head="红桃牌被削弱", bl_tooth="每打出一张扣 $1",
    bl_flint="基础筹码和倍率减半", bl_mark="人头牌会盖住", bl_final_acorn="小丑牌盖住并打乱",
    bl_final_leaf="卖一张小丑牌解除削弱", bl_final_vessel="过关分数极高",
    bl_final_heart="每手禁用一张小丑牌", bl_final_bell="强制选中一张手牌"
}
local tags = {
    tag_coupon="下家商店首批牌和包免费", tag_negative="商店送负片小丑牌", tag_foil="商店送闪箔小丑牌",
    tag_holo="商店送镭射小丑牌",tag_polychrome="商店送多彩小丑牌", tag_investment="击败首领后获得 $25",
    tag_uncommon="商店送罕见小丑牌",tag_rare="商店送稀有小丑牌",tag_voucher="下家商店多一张优惠券",
    tag_boss="更换首领盲注",tag_standard="免费超级标准包",tag_charm="免费超级秘术包",
    tag_meteor="免费超级天体包",tag_buffoon="免费超级小丑包",tag_ethereal="免费幻灵包",
    tag_double="复制下个非双倍标签",tag_juggle="下轮手牌上限加三",tag_d_six="下家商店首次刷新免费",
    tag_top_up="最多获得两张普通小丑牌",tag_orbital="指定牌型升三级",tag_economy="资金翻倍，最多增加 $40"
}
local effects = {
    c_black_hole="所有牌型升一级",c_soul="获得传奇小丑牌",c_immolate="随机毁五张手牌得 $20",
    c_trance="添加蓝色蜡封",c_deja_vu="添加红色蜡封",c_talisman="添加金色蜡封",c_medium="添加紫色蜡封",
    c_cryptid="复制两张所选牌",c_aura="赋予特殊版本",c_ectoplasm="获得负片，手牌上限降低",
    c_ankh="复制一张，摧毁其他小丑",c_hex="多彩化一张，摧毁其他小丑",c_wraith="获得稀有小丑，现金清零",
    c_sigil="统一为随机花色",c_ouija="统一点数，手牌上限减一",c_hermit="现金翻倍，最多增加 $20",
    c_temperance="根据小丑牌售价获得现金",c_death="左边的牌变成右边的牌",c_hanged_man="移除不想再抽到的牌",
    c_justice="变为玻璃牌",c_chariot="变为钢铁牌",c_devil="变为黄金牌",c_empress="增加倍率",
    c_heirophant="增加筹码",c_magician="变为幸运牌",c_strength="点数加一",c_star="改成方块",
    c_moon="改成梅花",c_sun="改成红桃",c_world="改成黑桃",c_lovers="变为万能牌",c_tower="变为石头牌",
    c_emperor="生成两张塔罗牌",c_high_priestess="生成两张星球牌",c_fool="复制上次用的塔罗或星球牌",
    c_judgement="生成随机小丑牌",c_wheel_of_fortune="有机会强化小丑牌版本",
    c_familiar="毁一张，添三张强化人头牌",c_grim="毁一张，添两张强化 A",c_incantation="毁一张，添四张强化数字牌"
}
local function loc(set,key,fallback)
    local d = G.localization and G.localization.descriptions
    local entry = d and d[set] and d[set][key]
    local name = entry and entry.name
    if type(name) == "table" then name = table.concat(name) end
    if type(name) == "string" then return (name:gsub("{[^}]*}","")) end
    return fallback
end
local function hand(h)
    if h=='None' then return '无牌型' end
    local m=G.localization and G.localization.misc
    return m and m.poker_hands and m.poker_hands[h] or h or "当前牌型"
end
local suits={Spades="♠",Hearts="♥",Diamonds="♦",Clubs="♣"}
local alt={Spades="黑桃",Hearts="红桃",Diamonds="方块",Clubs="梅花"}
local ranks={[14]="A",[13]="K",[12]="Q",[11]="J",Ace="A",King="K",Queen="Q",Jack="J"}
local function face(c)
    if c.facing=="back" then
        for i,v in ipairs(G.hand and G.hand.cards or {}) do if v==c then return "暗"..i end end
        return "暗牌"
    end
    if c.ability and c.ability.effect=="Stone Card" then return "石头" end
    local b=c.base or {}
    local icon=suits[b.suit]
    local f=G.LANG.font.FONT
    if icon and f.hasGlyphs and not f:hasGlyphs(icon) then icon=nil end
    return (icon or alt[b.suit] or "")..tostring(ranks[b.id] or ranks[b.value] or b.id or b.value or "?")
end
local function cards(list)
    local t={}
    for _,c in ipairs(list or {}) do t[#t+1]=face(c) end
    return table.concat(t,"  ")
end
local function center(c) return c and c.config and c.config.center or {} end
local function name(c)
    if not c then return "所选牌" end
    if c.base and c.base.suit then return face(c) end
    local z=center(c)
    return loc(z.set or (c.ability and c.ability.set),z.key,z.name or (c.ability and c.ability.name) or "所选牌")
end
local function pct(x) return math.floor(math.min(1,math.max(0,x))*100+0.5).."%" end
local function fmt(x) return BALATRO_ADVISOR.engine.format_num(x) end
local function score(b)
    if b.has_face_down then return "约"..fmt(b.ev) end
    if b.max and b.max~=b.min then return fmt(b.min).."–"..fmt(b.max) end
    return fmt(b.min)
end
local function effect(c)
    local z=center(c)
    local con=c and c.ability and c.ability.consumeable
    local h=(type(con)=="table" and con.hand_type) or (type(z.config)=="table" and z.config.hand_type)
    if h and G.GAME.hands and G.GAME.hands[h] and G.GAME.hands[h].level then
        local lv=G.GAME.hands[h].level
        return hand(h).."  "..lv.." 级升到 "..(lv+1).." 级"
    end
    return effects[z.key] or (h and ("升级"..hand(h)))
end
local function target(rows,rec)
    local t=rec.targets or {}
    if rec.is_death and #t==2 then
        rows("将"..face(t[1]).."变成"..face(t[2]),G.C.GOLD)
    elseif #t>0 then rows("选中  "..cards(t),G.C.GOLD) end
end
local function blind(r,title,line,bar)
    local game=G.GAME
    local rr=game.round_resets or {}
    local which=game.blind_on_deck
    local b=(rr.blind_choices or {}).Boss
    local tag=(rr.blind_tags or {})[which]
    local danger=r.action=="WARN_BOSS" or r.action=="REROLL_BOSS"
    if which=="Boss" then
        title(r.action=="REROLL_BOSS" and "建议花 $10 换首领" or danger and "谨慎挑战首领" or "建议挑战首领",danger and G.C.RED or G.C.GREEN)
    else
        local skip=r.action=="SKIP_TAG"
        title((skip and "建议跳过" or "建议挑战")..(which=="Small" and "小盲注" or "大盲注"),skip and G.C.ORANGE or G.C.GREEN)
        local h=r.headline or ""
        if not skip then
            line(h:find("scaling") and "进商店并培养小丑牌" or h:find("interest") and "拿利息，再进商店" or
                h:find("beat Boss") and "先逛商店，备战首领" or "过关拿钱、逛商店更划算")
        end
        if tag then
            local mult=h:match("%(x(%d+) w/")
            line("跳过可得  "..loc("Tag",tag,"标签")..(mult and (" ×"..mult) or ""),G.C.GOLD)
            local gain=(r.subline or ""):match("Instant %+(%$%d+)")
            local orbs=(game.orbital_choices or {})[rr.ante]
            local orbital=tag=="tag_orbital" and orbs and orbs[which]
            line(gain and "立即获得 "..gain or (orbital and (hand(orbital).."升三级")) or tags[tag])
        end
    end
    if b then
        line("首领  "..loc("Blind",b,"首领盲注"),G.C.GOLD)
        line(bosses[b])
    end
    if which=="Boss" and r.boss_target then line("目标分数  "..fmt(r.boss_target)) end
    if r.boss_clear_p then bar("首领过关率",r.boss_clear_p) end
end
local function playing(r,title,line,bar,columns,quick)
    local b,cr,d,a=r.best_play,r.cons_rec,r.best_discard,r.action
    if not b then title("正在分析",G.C.BLUE) return end
    local best=b.ordered_cards or b.cards
    if r.boss_sell then
        title("建议先卖小丑牌",G.C.ORANGE)
        line(name(r.boss_sell),G.C.GOLD)
        line("解除首领的限制")
    elseif cr and (a=="USE_CONSUMABLE" or cr.deck_improve) then
        title("先用"..name(cr.consumable),G.C.PURPLE)
        if not cr.is_death then line(cr.is_rng_last_resort and "最后机会，效果随机" or effect(cr.consumable)) end
        target(line,cr)
        if cr.score then line("使用后  "..hand(cr.score.hand_name).." "..score(cr.score)) end
        if not cr.is_rng_last_resort and not cr.deck_improve then line("再出  "..cards(cr.score and cr.score.cards or best)) end
    elseif a=="DISCARD" and d then
        title("建议弃掉 "..#d.discards.." 张",G.C.ORANGE)
        line(cards(d.discards),G.C.WHITE,0.285)
        if not r.discard_options then line("换牌后预计  "..fmt(d.avg_ev).." 分",G.C.GOLD) end
        line("直接出"..hand(b.hand_name).."  "..score(b).." 分")
    elseif a=="DIG_PLAY" and r.best_dig then
        title("先打杂牌换牌",G.C.PURPLE)
        line(cards(r.best_dig.cards),G.C.WHITE,0.28)
        line("直接出"..hand(b.hand_name).."  "..score(b).." 分")
    elseif (a=="FARM_PLAY" or a=="FARM_DISCARD") and r.farm_rec then
        title(a=="FARM_PLAY" and "先出牌赚额外收益" or "先弃牌赚额外收益",G.C.ORANGE)
        line(cards(r.farm_rec.cards),G.C.WHITE,0.28)
        line("也可直接出"..hand(b.hand_name))
        line("直接出牌  "..score(b).." 分")
    else
        title("建议出"..hand(b.hand_name),r.beats_blind and G.C.GREEN or G.C.BLUE)
        line(cards(best),G.C.WHITE,0.285)
        line("预计得分  "..score(b),G.C.GOLD)
        if b.dumped and #b.dumped>0 then line("含顺带换掉的牌  "..cards(b.dumped))
        elseif d and not r.discard_options and (r.discards_left or 0)>0 then line("改弃 "..#d.discards.." 张预计 "..fmt(d.avg_ev).." 分") end
    end
    local options, active = quick.discard_rows(r)
    if options then
        local round = d.clear_p ~= nil
        if a=="DISCARD" then
            if r.hands_left==1 and b.max and b.max<r.needed then
                line("最后一手，直接出牌分不够",G.C.ORANGE,0.225)
            elseif round and r.play_p and d.clear_p>=r.play_p+0.04 then
                line("直接出牌过关率约 "..pct(r.play_p),G.C.ORANGE,0.225)
            elseif (d.label or ""):find("flush draw") then
                line("留同花色，争取凑同花",G.C.ORANGE,0.225)
            elseif (d.label or ""):find("Straight") then
                line("留下相近点数，争取凑顺子",G.C.ORANGE,0.225)
            elseif (d.joker_bonus or 0)>=0.20 then
                line("弃牌还有额外收益",G.C.ORANGE,0.225)
            else
                line("先换牌，保留出牌次数",G.C.ORANGE,0.225)
            end
        elseif r.play_p then
            line("直接出牌过关率约 "..pct(r.play_p),G.C.GREEN,0.225)
        end
        line("还差 "..fmt(r.needed).." 分",nil,0.22)
        columns("弃哪些牌","换后均分",round and "过关率" or "达标率",G.C.UI.TEXT_LIGHT)
        for i, opt in ipairs(options) do
            local rate = opt.clear_p or opt.win_rate
            local list = cards(opt.discards):gsub("  "," ")
            columns(list,fmt(opt.avg_ev),rate and pct(rate) or "—",
                i==active and G.C.GOLD or G.C.WHITE,i)
        end
    else
        if r.needed then line("过关还差  "..fmt(r.needed).." 分") end
        if r.clear_p and not r.boss_sell and a~="USE_CONSUMABLE" and not (cr and cr.deck_improve) then bar("本轮过关率",r.clear_p) end
    end
    if (r.boss_tip or ""):find("Slots FULL") then line("建议腾出消耗牌槽",G.C.GOLD) end
    if r.joker_opt and (r.joker_opt.gain or 0)>0 and not r.boss_tip then line("调整小丑顺序约加 "..fmt(r.joker_opt.gain).." 分") end
end
local function shop(r,title,line,bar)
    local a,b,s=r.action,r.buy_card,r.sell_card
    local h=r.headline or ""
    if r.use_consumable then line("先用"..name(r.use_consumable),G.C.GOLD) end
    if a=="SWAP" then
        title("建议更换小丑牌",G.C.ORANGE)
        line("先卖  "..name(s))
        line((r.is_pack and "再选  " or "再买  ")..name(b),G.C.GOLD)
    elseif a=="SELL" then
        title("建议卖出",G.C.RED)
        line(name(s),G.C.GOLD,0.29)
        if b then line("再考虑  "..name(b)) end
    elseif a=="REROLL" then
        title("建议刷新商店",G.C.ORANGE)
        local cost=h:match("%$(%d+)") or (G.GAME.current_round or {}).reroll_cost
        if cost then line("刷新需要 $"..cost) end
    elseif a=="SKIP" then
        title(r.is_pack and "建议跳过此包" or "建议去下一回合",G.C.BLUE)
        line(r.is_pack and "手里的小丑牌更合适" or "暂不购买，保留现金")
    elseif b then
        title(r.is_pack and "建议选择" or center(b).set=="Booster" and "建议开包" or center(b).set=="Voucher" and "建议兑换" or "建议购买",G.C.GREEN)
        line(name(b),G.C.GOLD,0.30)
        line(effect(b))
    end
    if r.is_pack and a~="SKIP" and b then
        for i,v in ipairs(G.pack_cards and G.pack_cards.cards or {}) do
            if v==b then line("从左数第 "..i.." 张") break end
        end
    end
    if not r.is_pack and b and b.cost and a~="SELL" then line("售价 $"..b.cost..(s and s.sell_cost and "   卖出得 $"..s.sell_cost or "")) end
    local gain=h:match("%+(%d+)%% score")
    if gain then line("预计得分提高 "..gain.."%",G.C.GOLD)
    elseif a=="REROLL" and r.kc_status=="BEHIND" then line("当前得分偏低，需要补强")
    elseif h:find("Dagger food") then line("供仪式匕首提升倍率")
    elseif h:find("net profit") then line("使用后可赚取差价")
    elseif h:find("Destroys one") then line("每轮会摧毁一张小丑牌",G.C.GOLD)
    elseif h:find("Skip for Red Card") then line("跳过可让红牌增加倍率") end
    local loss=(r.subline or ""):match("Costs %-%$(%d+) interest")
    if loss then line("每轮少收 $"..loss.." 利息") end
    local floor=h:match("Floor:? %$(%d+)")
    if floor then line("建议留 $"..floor.." 备用") end
    if not r.is_pack and G.GAME.dollars then line("现有现金  $"..G.GAME.dollars) end
    if r.boss_clear_p then bar("首领过关率",r.boss_clear_p)
    elseif r.est_round and r.boss_target then line("预计 "..fmt(r.est_round).." / 目标 "..fmt(r.boss_target)) end
end
local function pack(r,title,line)
    local h=r.headline or ""
    if r.action=="SKIP" then
        title("建议跳过此包",G.C.BLUE)
        line(h:find("Red Card") and "红牌获得 3 倍率" or r.pack_type=="STANDARD" and "避免稀释常用牌型" or "收益有限或代价过高")
        return
    end
    local c=r.pick_card
    title(r.pack_type=="STANDARD" and "建议加入牌组" or "建议选择",G.C.PURPLE)
    if r.sell_card then line("先卖  "..name(r.sell_card)) end
    line(name(c),G.C.GOLD,0.31)
    for i,v in ipairs(G.pack_cards and G.pack_cards.cards or {}) do
        if v==c then line("从左数第 "..i.." 张") break end
    end
    line(effect(c))
    target(line,r)
    if r.pack_type=="STANDARD" then
        local z=center(c)
        if z.set=="Enhanced" then line(loc("Enhanced",z.key,z.name)) end
        local seal=({Gold="金色",Purple="紫色",Red="红色",Blue="蓝色"})[c and c.seal]
        local ed=c and c.edition
        if seal then line(seal.."蜡封") end
        if ed then line(ed.polychrome and "多彩  ×1.5 倍率" or ed.holo and "镭射  +10 倍率" or ed.foil and "闪箔  +50 筹码") end
        if h:find("Hologram") then line("可提升全息影像倍率") end
    end
    local primary=(r.subline or ""):match("Primary[^:]*: ([%a ]+)")
    if primary then line("主打牌型  "..hand(primary:gsub("%s+$",""))) end
end

local actions={play="出牌",discard="弃牌",use="使用",buy="购买",sell="卖出",pick="选牌",reroll="刷新",
    leave="下一轮",skip_pack="跳过",skip_blind="跳过",select_blind="挑战",reroll_boss="换首领"}
local function controls(A,mode,r,add)
    local q=A.quick
    local o=q.options(mode,r)
    local pad=P.gamepad()
    local manual=not (A.auto and A.auto.is_enabled())
    local seen={}
    local function put(step,key)
        if not step or seen[step.src] then return end
        local src=step.src
        seen[src]=true
        local armed=q.armed and q.armed.src==src
        local label=actions[step.kind] or "选择"
        if step.kind=="buy" then
            local set=center(step.card).set
            if set=="Booster" then label="开包" elseif set=="Voucher" then label="兑换" end
        elseif src=="second" and step.kind=="play" then label=r.action=="FARM_PLAY" and "赚收益" or "打杂牌"
        elseif src=="cons" and key~="1" then label=name(step.card) end
        local prefix=armed and (A.config.space_confirm~=false and "[空格] " or "已选 ") or (key and "["..key.."] " or "")
        if pad then
            prefix=""
            if manual and armed then
                prefix="[R3] 确认"
            elseif manual and not q.armed and key=="1" then
                prefix="[R3] "
            end
        end
        local col=armed and G.C.GREEN or step.kind=="discard" and G.C.RED or key=="1" and G.C.BLUE or G.C.GREY
        add(prefix..label,"advisor_arm_"..(src=="extra" and "recommended" or src),col)
    end
    if o then
        put(o.k1[1],"1")
        put(o.k2,"2")
        put(o.k4,"4")
        for _,src in ipairs({"play","second","cons","sell","buy","pick"}) do put(o.by_src[src]) end
    end
    if r.joker_opt then add(pad and "排小丑" or "[3] 排小丑","advisor_sort_jokers",G.C.ORANGE) end
    if A.save_sync and A.save_sync.is_configured() then add("同步","advisor_sync_now",G.C.BLUE) end
    add(pad and "[长按L3] 收起" or "[H] 收起","advisor_toggle_collapse",G.C.GREY)
end

local function box(n,c,k) return {n=n,config=c,nodes=k} end
function P.build(A,mode)
    local U,C=G.UIT,G.C
    local f=G.LANG.font
    local width=2.92
    local function text(s,scale,w,col)
        local units=f.FONT:getWidth(s)*f.squish*f.FONTSCALE/G.TILESIZE
        return box(U.T,{text=s,scale=math.min(scale,w/math.max(units,0.01)),colour=col or C.UI.TEXT_LIGHT,shadow=true})
    end
    local function root(rows)
        local pad=#rows>=11 and 0.026 or #rows>=10 and 0.045 or 0.065
        return box(U.ROOT,{align="cm",padding=pad,minw=A.collapsed and 2.08 or 3.05,r=0.14,colour={0.075,0.105,0.125,0.96},emboss=0.04,maxh=4.28},rows)
    end
    local function button(s,fn,col,w)
        return box(U.C,{align="cm",minw=w,minh=0.35,colour=col,r=0.075,padding=0.035,button=fn,hover=true,emboss=0.035},
            {text(s,0.255,w-0.10)})
    end
    if A.collapsed then
        return root({box(U.R,{align="cm",padding=0},{button(P.gamepad() and "[长按L3] 展开助手" or "[H] 展开助手","advisor_toggle_collapse",C.BLUE,1.95)})})
    end
    local r=A.result or {}
    local body,rows,buttons={},{},{}
    local heading,tint="正在分析",C.BLUE
    local function title(s,c) heading,tint=s,c end
    local function line(s,col,scale)
        if not s or s=="" then return end
        body[#body+1]=box(U.R,{align="cm",padding=0.01},{text(s,scale or 0.242,width-0.08,col)})
    end
    local function columns(discard,avg,rate,col,index)
        if not index and P.gamepad() and not (A.auto and A.auto.is_enabled()) then
            discard="[L3] 换一组"
        end
        local function cell(s,w)
            return box(U.C,{align="cm",minw=w,padding=0},{text(s,0.22,w-0.03,col)})
        end
        local row = {align="cm",padding=0.01}
        if index and not (A.auto and A.auto.is_enabled()) then
            row.button="advisor_discard_row_"..index
            row.hover=true
            row.r=0.04
            row.colour={0.105,0.145,0.16,1}
        end
        body[#body+1]=box(U.R,row,
            {cell(discard,1.56),cell(avg,0.70),cell(rate,0.58)})
    end
    local function bar(s,p)
        line(s.."  "..pct(p),C.GOLD,0.255)
        local parts={}
        p=math.min(1,math.max(0,p))
        local function fill(n,c)
            if n>0 then parts[#parts+1]=box(U.B,{w=(width-0.12)*n,h=0.066,colour=c,r=0.02}) end
        end
        fill(p,p>=0.8 and C.GREEN or p>=0.5 and C.ORANGE or C.RED)
        fill(1-p,{0.24,0.31,0.34,1})
        body[#body+1]=box(U.R,{align="cm",padding=0},parts)
    end
    if r.error then title("暂时无法分析",C.RED)
    elseif r.is_blind_select then blind(r,title,line,bar)
    elseif r.is_shop then shop(r,title,line,bar)
    elseif r.is_pack then pack(r,title,line)
    elseif mode=="HAND" then playing(r,title,line,bar,columns,A.quick) end
    local labels={HAND="出牌助手",BLIND_SELECT="盲注建议",SHOP="商店建议",BUFFOON_PACK="小丑包",TAROT_PACK="秘术包",PLANET_PACK="天体包",STANDARD_PACK="标准包",SPECTRAL_PACK="幻灵包"}
    rows[1]=box(U.R,{align="cm",padding=0.005},{text(labels[mode] or "出牌助手",0.23,width,C.UI.TEXT_LIGHT)})
    rows[2]=box(U.R,{align="cm",r=0.085,minw=width,minh=0.39,padding=0.04,colour=tint},{text(heading,0.305,width-0.13)})
    for _,row in ipairs(body) do rows[#rows+1]=row end
    controls(A,mode,r,function(s,fn,col) buttons[#buttons+1]={s,fn,col} end)
    for i=1,#buttons,2 do
        local pair={}
        local w=buttons[i+1] and (width-0.095)/2 or width-0.075
        for j=i,math.min(i+1,#buttons) do
            local t=buttons[j]
            pair[#pair+1]=button(t[1],t[2],t[3],w)
        end
        rows[#rows+1]=box(U.R,{align="cm",padding=0.024},pair)
    end
    return root(rows)
end
-- Tiles relative to the game room, clear of the right edge of the hand (17.15)
-- and the deck (top at 8.89). The narrowest desktop layout has 1 tile of padding.
function P.mount(A,mode)
    local hud=UIBox{definition=P.build(A,mode),config={align="tri",offset={x=0.55,y=3.62},major=G.ROOM_ATTACH,bond="Weak"}}
    hud.advisor_side=true
    hud.pad_hints=P.gamepad()
    A.hud=hud
    P.visibility(hud)
end
function P.visibility(hud)
    if not hud or not hud.advisor_side then return end
    local ctl=G.CONTROLLER
    local hide=G.OVERLAY_MENU or G.deck_preview or G.ACTIVE_MOD_UI
    if not hide and G.consumeables then
        for _,c in ipairs(G.consumeables.cards or {}) do
            if (c.states and c.states.hover and c.states.hover.is) or (c.children and c.children.h_popup) or
                (ctl and ctl.focused and ctl.focused.target==c) then hide=true break end
        end
    end
    if not hide and G.I and type(G.I.POPUP)=="table" then
        local t=hud.T
        for _,p in ipairs(G.I.POPUP) do
            local b=p.T
            if b and p.states and p.states.visible and b.x<t.x+t.w and b.x+b.w>t.x and b.y<t.y+t.h and b.y+b.h>t.y then
                hide=true break
            end
        end
    end
    hud.states.visible=not hide
    hud.states.collide.can=not hide
end
return P
