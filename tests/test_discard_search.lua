-- Run from repository root. No live game, input events or save files.
local Engine, setup = dofile("tests/hand_fixture.lua")
local base = {"13S","12D","11D","9S","8H","5S","5H","3C"}
local function names(cards)
    local out = {}
    for i,c in ipairs(cards) do out[i] = c.name end
    return table.concat(out, ",")
end

local function run()
    setup({hand=base, needed=450, discards_left=4})
    local before = names(G.deck.cards)
    local r = Engine.analyze()
    assert(r.best_discard == r.discard_options[1] and #r.discard_options == 3)
    assert(r.best_discard.candidates > 9 and r.best_discard.candidates <= 20)
    local unique, result = {}, {}
    for i, d in ipairs(r.discard_options) do
        local key = names(d.discards)
        assert(not unique[key] and #d.discards>0 and #d.discards<=5)
        unique[key] = true
        assert(d.samples == 200 and d.clear_p >= 0 and d.clear_p <= 1)
        result[i] = key .. "/" .. d.avg_ev .. "/" .. d.clear_p
    end
    assert(before == names(G.deck.cards))
    for _, c in ipairs(G.deck.cards) do assert(c.facing == "back") end
    return table.concat(result, ";")
end
assert(run() == run(), "decision should be repeatable")

setup({hand=base, needed=450, discards_left=0})
assert(not Engine.analyze().discard_options)
setup({hand=base, needed=1})
assert(not Engine.analyze().discard_options)
setup({hand=base, needed=450, hands_left=1, discards_left=2, blind="Cerulean Bell"})
local forced = G.hand.cards[3]
forced.ability.forced_selection = true
local r = Engine.analyze()
assert(r.action == "DISCARD")
for _, d in ipairs(r.discard_options) do
    local found = false
    for _, c in ipairs(d.discards) do if c == forced then found = true end end
    assert(found and not d.clear_p and d.win_rate >= 0 and d.win_rate <= 1 and d.samples == 500)
end

-- A shared scenario may contain unused cards, but that does not grant another discard.
setup({hand={"14H","12H","8H","5H","9S","8S","5C","3C"}, needed=250, hands_left=1, discards_left=1})
local calls, original = 0, Engine.find_best_play
Engine.find_best_play = function(...)
    calls = calls + 1
    return original(...)
end
local top, options = Engine.evaluate_discards(G.hand.cards, {max=100}, {}, Engine.get_joker_info({}), 250, 1, 1)
Engine.find_best_play = original
assert(calls <= 20*48 + 4*500)
assert(top.label == "Hearts flush draw" and top.win_rate > 0.5)
for _, choice in ipairs(options) do assert(choice.avg_ev >= choice.win_rate * 250 - 0.001) end

setup({hand={"13H","2S"}, needed=50, hands_left=1, discards_left=1})
local d = Engine.analyze().best_discard
assert(d.exact_draw and d.samples == 50 and d.win_rate == 3/50 and d.discards[1].base.id == 2)

setup({hand=base, needed=650, blind="The House"})
for i=1,3 do G.hand.cards[i].facing = "back" end
local old = Engine.find_best_play
local simulated = 0
Engine.find_best_play = function(cards, jokers, fast, ...)
    if fast then
        simulated = simulated + 1
        local seen = {}
        for _, c in ipairs(cards) do
            assert(not seen[c.base], "duplicate card drawn in simulation")
            seen[c.base] = true
        end
    end
    return old(cards, jokers, fast, ...)
end
d = Engine.evaluate_discards(G.hand.cards, {max=10}, {}, Engine.get_joker_info({}), 650, 1, 2)
assert(d and simulated > 0 and not d.exact_draw)
for i=1,3 do assert(G.hand.cards[i].facing == "back") end
Engine.find_best_play = old

setup({hand=base, needed=450, discards_left=3})
local info = Engine.get_joker_info({})
for _, trials in ipairs({320,2000,320}) do
    local o = Engine.build_outlook({},info,450,4,3,{samples=100,trials=trials,seed=11})
    local p = Engine.outlook_p(o,450,4,3)
    assert(o.n == 100 and o.trials == trials and p >= 0 and p <= 1)
end
print("discard search tests passed")
