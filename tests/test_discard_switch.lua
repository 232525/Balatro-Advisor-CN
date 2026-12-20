-- Exercise real Advisor input wrappers with synthetic game state, no live input.
local shift, alt, commits = false, false, 0
love={keyboard={isDown=function(k) return (k=="lshift" and shift) or (k=="lalt" and alt) end}}
Controller={key_press_update=function() end, button_press_update=function() end}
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
Controller:button_press_update("rightstick",.016); check(1)
Controller:button_press_update("leftstick",.016); check(3)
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
