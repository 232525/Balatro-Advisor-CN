local mod = arg[1]
local FastSim = assert(loadfile(mod .. "/fast_sim.lua"))()
local Engine = assert(loadfile(mod .. "/advisor_engine.lua"))()
Engine.set_fast_sim(FastSim)
Engine.set_yield_enabled(false)

local NOM = { [11] = 10, [12] = 10, [13] = 10, [14] = 11 }
local BASE = { ["High Card"] = { 5, 1 }, ["Pair"] = { 10, 2 }, ["Two Pair"] = { 20, 2 }, ["Three of a Kind"] = { 30, 3 },
    ["Straight"] = { 30, 4 }, ["Flush"] = { 35, 4 }, ["Full House"] = { 40, 4 }, ["Four of a Kind"] = { 60, 7 },
    ["Straight Flush"] = { 100, 8 }, ["Five of a Kind"] = { 120, 12 }, ["Flush House"] = { 140, 14 }, ["Flush Five"] = { 160, 16 } }

local function setup(o)
    local hands = {}
    for name, v in pairs(BASE) do
        hands[name] = { chips = v[1], mult = v[2], played = 0, level = 1, l_chips = 10, l_mult = 1, visible = true, played_this_round = 0 }
    end
    local all, deck, hand = {}, {}, {}
    local want = {}
    for _, h in ipairs(o.hand) do want[h] = true end
    local x = 0
    for _, s in ipairs({ "Spades", "Hearts", "Clubs", "Diamonds" }) do
        for id = 2, 14 do
            x = x + 1
            local name = tostring(id) .. s:sub(1, 1)
            local c = { base = { id = id, suit = s, nominal = NOM[id] or id, value = tostring(id) }, ability = { effect = "Base" }, facing = "back", T = { x = x }, name = name }
            all[#all + 1] = c
            if want[name] then c.facing = "front"; hand[#hand + 1] = c else deck[#deck + 1] = c end
        end
    end
    assert(#hand == #o.hand, "hand card names must look like 14S, 7H, 10C")
    G = {
        deck = { cards = deck }, playing_cards = all,
        hand = { cards = hand, config = { card_limit = 8, highlighted_limit = 5 } },
        jokers = { cards = o.jokers or {}, config = { card_limit = 5 } },
        consumeables = { cards = {}, config = { card_limit = 2 } },
        GAME = { hands = hands, hands_played = 0, starting_deck_size = 52, dollars = 4, chips = 0,
            blind = { name = o.blind or "Small Blind", chips = o.needed or 300 },
            current_round = { hands_left = o.hands_left or 4, discards_left = o.discards_left or 3, discards_used = 0, hands_played = 0 },
            round_resets = { ante = 1 }, used_vouchers = {}, round = 1, pseudorandom = { seed = "TEST" } },
    }
    Engine.reseed()
end

return Engine, setup
