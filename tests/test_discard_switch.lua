-- Exercise real Advisor input wrappers with synthetic game state, no live input.
local shift, alt, commits = false, false, 0
love={keyboard={isDown=function(k) return (k=="lshift" and shift) or (k=="lalt" and alt) end}}
Controller={button_release_update=function() end, key_press_update=function() end, button_press_update=function() end}
Game={update=function() end}
SMODS={current_mod={path=arg[1].."/",config={}}}
local _,setup=dofile("tests/hand_fixture.lua")
setup({hand={"13S","12D","11D","9S","8H","5S","5H","3C"},needed=450,discards_left=4})
G.CONTROLLER=Controller
G.STATE="HAND"
G.STATES={SELECTING_HAND="HAND"}
G.FUNCS={discard_cards_from_highlighted=function() commits=commits+1 end}
G.SETTINGS={language="zh_CN"}
G.ROOM_ATTACH={}
G.C={UI={TEXT_LIGHT={}},GOLD={},WHITE={}}
G.LANG={font={FONT={getWidth=function() return 20 end},squish=1,FONTSCALE=1}}
G.UIT={ROOT=1,C=2,R=3,T=4,B=5}
G.TILESIZE=20
function UIBox(args)
    return {definition=args.definition,states={collide={}},remove=function() end}
end
function play_sound() end
function G.hand:unhighlight_all() self.highlighted={} end
function G.hand:add_to_highlighted(c) table.insert(self.highlighted,c) end
function G.hand:parse_highlighted() end
assert(loadfile(arg[1].."/main.lua"))()
local a=BALATRO_ADVISOR
local qa=a.quick
Game:update(0.01)
assert(a.last_sig)
a.result_sig=a.last_sig
a.delay_timer=0
local h=G.hand.cards
local rows={{discards={h[2],h[3]},avg_ev=150,clear_p=.9},
            {discards={h[4]},avg_ev=140,clear_p=.85},
            {discards={h[5],h[6],h[7]},avg_ev=110,clear_p=.8}}
a.result={action="DISCARD",best_play={hand_name="Pair",cards={h[1]},min=40,max=40},
    best_discard=rows[1],discard_options=rows,discards_left=4,needed=450}
a.render_hud()
local function check(index)
    assert(qa.armed.discard_index==index and a.result.best_discard==rows[1])
    assert(#G.hand.highlighted==#rows[index].discards)
    for i,c in ipairs(rows[index].discards) do assert(G.hand.highlighted[i]==c) end
    local found=0
    for _,row in ipairs(a.hud.definition.nodes) do
        local i=tonumber((row.config.button or ""):match("advisor_discard_row_(%d)"))
        if i then
            found=found+1
            assert(row.nodes[1].nodes[1].config.colour==(i==index and G.C.GOLD or G.C.WHITE))
        end
    end
    assert(found==#rows and commits==0)
end
local function tab() Controller:key_press_update("tab",.016) end
local function space() Controller:key_press_update("space",.016) end
tab(); check(2)
tab(); check(3)
tab(); check(1)
shift=true; tab(); check(3); shift=false
alt=true; tab(); check(3); alt=false
for i=1,3 do
    assert(G.FUNCS["advisor_discard_row_"..i]()); check(i)
end
G.FUNCS.advisor_discard_row_3(); check(3)
a.collapsed=true; tab(); check(3); a.collapsed=false
G.OVERLAY_MENU={}; tab(); check(3); G.OVERLAY_MENU=nil
a.co={}; tab(); check(3); a.co=nil
G.hand.highlighted={h[1],h[2],h[3]}
space()
assert(not qa.armed and commits==0)
a.result.action="PLAY"
tab(); check(1)
a.auto.set_enabled(true)
assert(not qa.armed and not G.FUNCS.advisor_discard_row_2())
a.auto.set_enabled(false)
G.FUNCS.advisor_discard_row_2(); check(2)
G.GAME.chips=100; space()
assert(not qa.armed and commits==0)
G.GAME.chips=0
G.FUNCS.advisor_discard_row_2(); space(); space()
assert(commits==1 and not qa.armed and G.hand.highlighted[1]==h[4])
print("discard switching tests passed")
-- Read the callback from the rendered green button, just as an actual UI click would.
local function confirm_button()
    for _,row in ipairs(a.hud.definition.nodes) do
        for _,cell in ipairs(row.nodes or {}) do
            local label=cell.nodes and cell.nodes[1] and cell.nodes[1].config.text
            if label and label:find("[空格]",1,true) then
                local callback=assert(G.FUNCS[cell.config.button])
                return function() callback(cell) end
            end
        end
    end
    error("expected a confirmation button")
end
qa.block=nil
G.FUNCS.advisor_discard_row_3()
local clicked=confirm_button()
clicked()
assert(commits==2 and not qa.armed and #G.hand.highlighted==3 and G.hand.highlighted[1]==h[5],
    "click must confirm the selected third discard rather than reselect the first")
qa.block=nil
local plays=0
G.FUNCS.play_cards_from_highlighted=function() plays=plays+1 end
G.FUNCS.advisor_arm_play()
assert(plays==0 and qa.armed.kind=="play")
confirm_button()()
assert(plays==1 and not qa.armed)
qa.block=nil
G.FUNCS.advisor_discard_row_2()
G.GAME.chips=123
confirm_button()()
assert(not qa.armed and commits==2)
G.GAME.chips=0
-- Shop actions use the separate "extra" callback. Check a real two-click flow.
local hand_result=a.result
local leaves=0
G.STATES.SHOP="SHOP"
G.STATE="SHOP"
G.shop_jokers={cards={}}
G.shop={}
G.FUNCS.toggle_shop=function() leaves=leaves+1 end
Game:update(.001)
a.result_sig=a.last_sig
a.delay_timer=0
a.result={action="SKIP",is_shop=true}
a.render_hud()
G.FUNCS.advisor_arm_recommended()
assert(leaves==0 and qa.armed.src=="extra")
confirm_button()()
assert(leaves==1 and not qa.armed)
qa.block=nil

-- Test in-game A polling without sending physical input or taking a game action.
G.STAGES={RUN=1}
G.STAGE=1
G.C.DYN_UI={DARK={}}
local down,focus=false,true
love.window={hasFocus=function() return focus end}
love.keyboard.isScancodeDown=function(k) return k=="a" and down end
local function frame(held)
    down=held
    Game:update(.001)
end
local function press_a() Controller:key_press_update("a",.001) end
local auto=a.auto
frame(false)
frame(true); assert(auto.is_enabled(),"missing keyboard event should use physical A")
frame(true); press_a(); frame(true); assert(auto.is_enabled(),"held A must not toggle twice")
frame(false); down=true; press_a(); frame(true); assert(not auto.is_enabled(),"one event and poll must toggle once")
frame(false)
Controller.text_input_hook={}
frame(true); Controller.text_input_hook=nil; frame(true); assert(not auto.is_enabled())
frame(false); G.OVERLAY_MENU={}; frame(true); G.OVERLAY_MENU=nil; frame(true); assert(not auto.is_enabled())
frame(false); focus=false; frame(true); focus=true; frame(true); assert(not auto.is_enabled())
frame(false); alt=true; frame(true); alt=false; frame(true); assert(not auto.is_enabled())
frame(false); press_a(); frame(false); assert(auto.is_enabled(),"short key tap")
press_a(); frame(false); assert(not auto.is_enabled())
print("mouse confirmation and A input tests passed")

-- Simulate native stick clicks using a real-time clock independent of game dt.
local t=10
love.timer={getTime=function() return t end}
local R,L="rightstick","leftstick"
local ctl=Controller
ctl.HID={controller=true}
ctl.held_buttons={}
local function press(b)
    ctl.held_buttons[b]=true
    ctl:button_press_update(b,.016)
end
local function release(b)
    ctl.held_buttons[b]=nil
    ctl:button_release_update(b,.016)
end
local function tap(b)
    press(b)
    t=t+.06
    release(b)
end
local function contains(node,str)
    if (node.config.text or ""):find(str,1,true) then return true end
    for _,child in ipairs(node.nodes or {}) do if contains(child,str) then return true end end
end
local function hint(str) assert(contains(a.hud.definition,str),str) end
frame(false)
hint("[R3] 下一轮")
assert(contains(a.auto_pill.definition,"[长按R3] 自动"))
local oldhud,oldpill=a.hud,a.auto_pill
frame(false)
assert(oldhud==a.hud and oldpill==a.auto_pill)
press(R)
assert(not qa.armed)
release(R)
assert(qa.armed and leaves==1)
hint("[R3] 确认下一轮")
tap(R)
assert(leaves==2 and not qa.armed)
qa.block=nil

G.STATE="HAND"
frame(false)
a.result_sig=a.last_sig
a.delay_timer=0
a.result=hand_result
a.config.space_confirm=false
a.render_hud()
hint("[L3] 换一组")
hint("[长按L3] 收起")
hint("[R3] 出牌")
tap(R)
assert(qa.armed.kind=="play" and plays==1)
hint("[R3] 确认出牌")
G.hand.highlighted={h[2]}
tap(R)
assert(not qa.armed and plays==1,"do not submit a modified selection")
tap(R); tap(R)
assert(plays==2 and not qa.armed)
qa.block=nil
a.result.action="DISCARD"
a.render_hud()
tap(R)
assert(qa.armed.kind=="discard" and commits==2)
tap(L); assert(qa.armed.discard_index==2)
tap(L); assert(qa.armed.discard_index==3)
tap(L); assert(qa.armed.discard_index==1)
tap(L); hint("[R3] 确认弃牌")
tap(R)
assert(commits==3 and not qa.armed and G.hand.highlighted[1]==h[4])
qa.block=nil
tap(L)
local selected=qa.armed
press(L); t=t+.79; frame(false); assert(not a.collapsed)
t=t+.02; frame(false); assert(a.collapsed)
hint("[长按L3] 展开助手")
t=t+1; frame(false); release(L)
assert(a.collapsed and qa.armed==selected)
press(L); t=t+.85; release(L)
assert(not a.collapsed and qa.armed==selected)

press(R); t=t+.79; frame(false)
assert(not auto.is_enabled() and commits==3)
t=t+.02; frame(false)
assert(auto.is_enabled() and not qa.armed and commits==3)
assert(contains(a.auto_pill.definition,"[长按R3] 停止"))
t=t+1; frame(false); release(R)
tap(L); tap(R)
assert(auto.is_enabled() and not qa.armed and commits==3)
assert(qa.press("1"))
press(R)
for i=1,7 do t=t+.1; Game:update(.1) end
assert(auto.is_enabled() and commits==3,"auto must wait while R3 is held")
t=t+.11; frame(false); release(R)
assert(not auto.is_enabled() and not qa.armed and commits==3)
auto.set_enabled(true)
ctl.locked=true
press(R); t=t+.81; frame(false); release(R)
assert(not auto.is_enabled() and not qa.armed and commits==3)
tap(R); assert(not qa.armed and not qa.want)
ctl.locked=false
press(R); G.OVERLAY_MENU={}; frame(false); G.OVERLAY_MENU=nil; t=t+1; release(R)
press(R); focus=false; frame(false); focus=true; release(R)
press(R); press(L); release(L); release(R)
ctl.button_registry={[R]={{}}}; tap(R); ctl.button_registry=nil
ctl.text_input_hook={}; tap(R); ctl.text_input_hook=nil
ctl.GAMEPAD={object={isConnected=function() return false end}}
press(R); t=t+1; frame(false); release(R); ctl.GAMEPAD=nil
press(R); G.GAME.chips=20; release(R); G.GAME.chips=0
assert(not qa.armed and not qa.want and not auto.is_enabled())
-- A pending preselection becoming ready between press and release cannot confirm itself.
a.delay_timer=.03; tap(R); assert(qa.want)
press(R); a.delay_timer=0; frame(false); release(R)
assert(qa.armed and commits==3)
ctl.HID.controller=false; frame(false)
hint("[H] 收起")
assert(contains(a.auto_pill.definition,"[A] 自动"))
print("native gamepad gesture and hint tests passed")
