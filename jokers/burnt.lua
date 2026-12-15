
SMODS.Joker:take_ownership('burnt', {
    config = { extra = 0 },
    loc_txt = {
        name = 'Burnt Joker',
        text = {
            "Upgrade the level of the {C:attention}played hand{}",
            "when score is {C:red}burning{}"
        }
    },
})

local function current_hand_id() return (rawget(_G, 'G') and G.GAME and G.GAME.hands_played) or 0 end

if not rawget(_G, 'VP_BURNT_REWORKED') and rawget(_G, 'Card') and Card.calculate_joker then
    local base_calculate_joker = Card.calculate_joker
    function Card:calculate_joker(context)
        if self.ability and self.ability.name == 'Burnt Joker' and not self.debuff then
            local state_card = context.blueprint_card or self
            state_card.ability._vp_burnt = state_card.ability._vp_burnt or { _hand_id = current_hand_id(), done = false }
            local ses = state_card.ability._vp_burnt
            if context and context.setting_blind then state_card.ability._vp_burnt = { _hand_id = current_hand_id(), done = false }; return nil end
            if not ses or ses._hand_id ~= current_hand_id() then state_card.ability._vp_burnt = { _hand_id = current_hand_id(), done = false }; ses = state_card.ability._vp_burnt end
            if context and context.pre_discard and not context.hook then return nil end
            if context and context.after and context.scoring_name and not ses.done
               and rawget(_G, 'SMODS') and SMODS.last_hand_oneshot
               and rawget(_G, 'G') and G.E_MANAGER and rawget(_G, 'Event') then
                ses.done = true
                local hand_name = context.scoring_name
                G.E_MANAGER:add_event(Event({
                    trigger = 'after', delay = 0.62,
                    func = function()
                        if rawget(_G, 'update_hand_text') and G.GAME and G.GAME.hands and G.GAME.hands[hand_name] then
                            local h = G.GAME.hands[hand_name]
                            update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0}, {handname = localize(hand_name, 'poker_hands'), chips = h.chips, mult = h.mult, level = h.level})
                        end
                        if rawget(_G, 'level_up_hand') then
                            card_eval_status_text(state_card, 'extra', nil, nil, nil, {message = localize('k_upgrade_ex')})
                            level_up_hand(state_card, hand_name, nil, 1)
                        end
                        G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 1.35, func = function() if rawget(_G, 'update_hand_text') then update_hand_text({immediate = true, delay = 0}, {mult = 0, chips = 0, handname = '', level = ''}) end; return true end }))
                        return true
                    end
                }))
            end
            return nil
        end
        return base_calculate_joker(self, context)
    end
    _G.VP_BURNT_REWORKED = true
end
