SMODS.Joker:take_ownership('stuntman', {
    loc_txt = {
        name = 'Stuntman',
        text = {
            '{C:chips}+#1#{} Chips',
            '{C:attention}-#2#{} hand size',
            '{C:blue}-#3#{} hand each round',
        }
    },
    config = { extra = { chip_mod = 300, h_size = 1, h_plays = 1 } },
    loc_vars = function(self, info_queue, card)
        return { vars = {
            card.ability.extra.chip_mod,
            card.ability.extra.h_size,
            card.ability.extra.h_plays
        } }
    end,
    add_to_deck = function(self, card, from_debuff)
        local h_plays = card.ability.extra.h_plays
        local cr = G.GAME.current_round
        local hands_before = cr and cr.hands_left
        G.GAME.round_resets.hands = G.GAME.round_resets.hands - h_plays
        if from_debuff and G.GAME.blind and G.GAME.blind.in_blind then return end
        VanillaRedux.remove_hands_this_round(h_plays)
        if G.GAME.blind and G.GAME.blind.in_blind and type(hands_before) == 'number' and type(cr.hands_left) == 'number' then
            card.ability.vr_hands_taken = { round = G.GAME.round, amount = hands_before - cr.hands_left }
        else
            card.ability.vr_hands_taken = nil
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        local h_plays = card.ability.extra.h_plays
        G.GAME.round_resets.hands = G.GAME.round_resets.hands + h_plays
        if from_debuff and G.GAME.blind and G.GAME.blind.in_blind then return end
        if G.GAME.current_round and G.GAME.current_round.hands_left then
            local give_back = h_plays
            local taken = card.ability.vr_hands_taken
            if taken and taken.round == G.GAME.round and G.GAME.blind and G.GAME.blind.in_blind then
                give_back = taken.amount
            end
            G.GAME.current_round.hands_left = G.GAME.current_round.hands_left + give_back
        end
        card.ability.vr_hands_taken = nil
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            return {
                chips = card.ability.extra.chip_mod
            }
        end
    end,
    blueprint_compat = true,
})
