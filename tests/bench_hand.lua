-- Run from the repository root, with a mod directory as arg[1].
local Engine, setup = dofile("tests/hand_fixture.lua")
local cases = {
    {name="pair", hand={"13S","12D","11D","9S","8H","5S","5H","3C"},needed=450,discards_left=4},
    {name="flush", hand={"14H","12H","8H","5H","9S","8S","5C","3C"},needed=500,hands_left=2,discards_left=2},
    {name="last", hand={"14H","12H","8H","5H","9S","8S","5C","3C"},needed=250,hands_left=1,discards_left=1},
    {name="rescue", hand={"14H","12H","8H","5H","9S","8S","5C","3C"},needed=250,hands_left=1,discards_left=2},
    {name="joker", hand={"14H","12H","8H","5H","9S","8S","5C","3C"},needed=1400,hands_left=3,discards_left=3,
     jokers={{config={center={key="j_jolly",rarity=1}},ability={t_mult=8,type="Pair"},sell_cost=2}}},
}
for _, o in ipairs(cases) do
    local times, last = {}, nil
    for i = 0, 12 do
        setup(o)
        for j,c in ipairs(G.playing_cards) do c.sort_id=j end
        Engine.reseed_key("bench-"..i)
        local start = os.clock()
        local r = Engine.analyze()
        if i > 0 then
            times[i] = (os.clock()-start)*1000
        end
        last = r
    end
    table.sort(times)
    local d=last.best_discard
    print(string.format("%s median %.1f ms, max %.1f ms, candidates %s, samples %s, last %s %s, EV %.1f",
        o.name,(times[6]+times[7])/2,times[12],d.candidates or "-",d.samples or "-",last.action,d.label,d.avg_ev))
end
-- Closed-form check: with K and 2, discard the 2. Three of 50 draws
-- make a pair of Kings, the only way to reach 50 in this controlled fixture.
local error_sum, min_p, max_p = 0, 1, 0
for seed = 1, 100 do
    setup({hand={"13H","2S"}, needed=50, hands_left=1, discards_left=1})
    for j,c in ipairs(G.playing_cards) do c.sort_id=j end
    Engine.reseed_key("exact-"..seed)
    local d = Engine.analyze().best_discard
    assert(#d.discards==1 and d.discards[1].base.id==2)
    error_sum = error_sum + math.abs(d.win_rate - 3/50)
    min_p, max_p = math.min(min_p,d.win_rate), math.max(max_p,d.win_rate)
end
print(string.format("K+2, 100 seeds, true 6%%, estimated %.2f%% to %.2f%%, MAE %.2f pp",
    min_p*100,max_p*100,error_sum))
