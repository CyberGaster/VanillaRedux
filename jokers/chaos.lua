
local function is_chaos(card)
    return card and card.ability and card.ability.name == 'Chaos the Clown'
end

local function chaos_rerolls(card)
    local ex = card and card.ability and card.ability.extra
    if type(ex) ~= 'number' or ex <= 0 then ex = 1 end
    return ex
end

local function extra_rerolls(card)
    return chaos_rerolls(card) - 1
end

local function adopt_saved_chaos(card)
    if not is_chaos(card) or not card.added_to_deck or card.ability.vr_chaos_applied ~= nil then return end
    if not (rawget(_G, 'G') and G.GAME and G.GAME.round_resets) then return end
    local n = extra_rerolls(card)
    card.ability.vr_chaos_applied = n
    if n > 0 then
        G.GAME.round_resets.free_rerolls = (G.GAME.round_resets.free_rerolls or 0) + n
    end
end

SMODS.Joker:take_ownership('chaos', {
    config = { extra = 1 },
    loc_txt = {
        name = 'Chaos the Clown',
        text = {
            '{C:attention}#1#{} free {C:green}Reroll{} per shop',
            'Gains {C:attention}+1{} free {C:green}Reroll{} when',
            '{C:attention}Boss Blind{} defeated',
            '{C:inactive}(resets when sold)'
        }
    },
    loc_vars = function(self, info_queue, card)
        local extra = card and card.ability and card.ability.extra or 1
        return { vars = { extra } }
    end,
    update = function(self, card, dt)
        adopt_saved_chaos(card)
    end,
})

if not rawget(_G, 'VR_CHAOS_REMOVE_PATCHED_V2') and rawget(_G, 'Card') and Card.remove_from_deck then
    local old_remove_from_deck = Card.remove_from_deck
    function Card:remove_from_deck(from_debuff)
        local was_chaos = is_chaos(self) and self.added_to_deck
        local res = old_remove_from_deck(self, from_debuff)
        if was_chaos then
            local n = self.ability.vr_chaos_applied or 0
            self.ability.vr_chaos_applied = 0
            if n > 0 then SMODS.change_free_rerolls(-n) end
        end
        return res
    end
    _G.VR_CHAOS_REMOVE_PATCHED_V2 = true
end

if not rawget(_G, 'VR_CHAOS_ADD_PATCHED_V2') and rawget(_G, 'Card') and Card.add_to_deck then
    local old_add_to_deck = Card.add_to_deck
    function Card:add_to_deck(from_debuff)
        local first_time = is_chaos(self) and not self.added_to_deck
        local res = old_add_to_deck(self, from_debuff)
        if first_time and self.added_to_deck then
            local n = extra_rerolls(self)
            self.ability.vr_chaos_applied = n
            if n > 0 then SMODS.change_free_rerolls(n) end
        end
        return res
    end
    _G.VR_CHAOS_ADD_PATCHED_V2 = true
end

if not rawget(_G, 'VR_CHAOS_CALC_PATCHED_V2') and rawget(_G, 'Card') and Card.calculate_joker then
    local old_calc = Card.calculate_joker
    function Card:calculate_joker(context)
        if is_chaos(self) and not self.debuff then
            if type(self.ability.extra) ~= 'number' or self.ability.extra <= 0 then self.ability.extra = 1 end
            if context.end_of_round and not context.individual and not context.repetition then
                if G.GAME and G.GAME.round_resets and G.GAME.round_resets.blind then
                    local b = G.GAME.round_resets.blind
                    if b and b ~= G.P_BLINDS.bl_small and b ~= G.P_BLINDS.bl_big then
                        local function gain_reroll()
                            adopt_saved_chaos(self)
                            self.ability.extra = self.ability.extra + 1
                            self.ability.vr_chaos_applied = (self.ability.vr_chaos_applied or 0) + 1
                            SMODS.change_free_rerolls(1)
                        end
                        if context.game_over then
                            VanillaRedux.when_round_survived(function()
                                if self.removed or not self.added_to_deck then return end
                                gain_reroll()
                                card_eval_status_text(self, 'extra', nil, nil, nil, { message = "+1 Reroll", colour = G.C.GREEN })
                            end)
                            return nil
                        end
                        gain_reroll()
                        return { message = "+1 Reroll", colour = G.C.GREEN, card = self }
                    end
                end
            end
            if context.selling_self then
                self.ability.extra = 1
            end
            return nil
        end
        return old_calc(self, context)
    end
    _G.VR_CHAOS_CALC_PATCHED_V2 = true
end
