local USES_PER_ROUND = 2

local function in_run()
    return G and G.GAME and G.STAGE == G.STAGES.RUN and not G.OVERLAY_MENU
end

local function roll_tarot(card)
    local pool = {}
    local ok, current = pcall(get_current_pool, 'Tarot')
    if ok and type(current) == 'table' then
        for _, key in ipairs(current) do
            if key ~= 'UNAVAILABLE' and G.P_CENTERS[key] then pool[#pool + 1] = key end
        end
    end
    if #pool == 0 then pool[1] = 'c_strength' end
    card.ability.extra.tarot = pseudorandom_element(pool, pseudoseed('vr_8ball_tarot'))
end

local function shown_tarot(card)
    local key = card.ability.extra.tarot
    if (not key or not G.P_CENTERS[key]) and in_run() then
        roll_tarot(card)
        key = card.ability.extra.tarot
    end
    return G.P_CENTERS[key] and key or nil
end

local function tarot_name(key)
    if not key then return 'a random Tarot' end
    local ok, name = pcall(localize, { type = 'name_text', set = 'Tarot', key = key })
    if ok and type(name) == 'string' and name ~= '' and name ~= 'ERROR' then return name end
    return G.P_CENTERS[key].name or key
end

local function uses_for(card, context)
    local owner = (context.blueprint and context.blueprint_card) or card
    local store = owner.ability
    local round = G.GAME.round or 0
    if store.vr_8ball_round ~= round then
        store.vr_8ball_round = round
        store.vr_8ball_used = 0
    end
    return store
end

local function has_scoring_eight(scoring_hand)
    for _, c in ipairs(scoring_hand or {}) do
        if not c.debuff and c:get_id() == 8 then return true end
    end
    return false
end

SMODS.Joker:take_ownership('8_ball', {
    loc_txt = {
        name = '8 Ball',
        text = {
            'If played hand has a scoring {C:attention}8{},',
            'create {C:tarot}#1#{}',
            'The {C:tarot}Tarot{} card changes',
            'after every played hand',
            '{C:inactive}(Up to #2# times per round){}',
            '{C:inactive}(Must have room){}'
        }
    },
    config = { extra = {} },
    loc_vars = function(self, info_queue, card)
        local key = card and card.ability and card.ability.extra and shown_tarot(card)
        if key and info_queue then info_queue[#info_queue + 1] = G.P_CENTERS[key] end
        return { vars = { tarot_name(key), USES_PER_ROUND } }
    end,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra = type(card.ability.extra) == 'table' and card.ability.extra or {}
        if not card.ability.extra.tarot and in_run() then roll_tarot(card) end
    end,
    calculate = function(self, card, context)
        if context.after then
            if not context.blueprint then roll_tarot(card) end
            return nil
        end

        if context.individual then return {} end

        if context.joker_main and has_scoring_eight(context.scoring_hand) then
            local store = uses_for(card, context)
            if store.vr_8ball_used >= USES_PER_ROUND then return nil end
            local reserved = G.GAME.consumeable_buffer or 0
            if #G.consumeables.cards + reserved >= G.consumeables.config.card_limit then return nil end

            local key = shown_tarot(card)
            if not key then return nil end
            store.vr_8ball_used = store.vr_8ball_used + 1
            G.GAME.consumeable_buffer = reserved + 1
            return {
                message = 'Created!',
                colour = G.C.PURPLE,
                func = function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            local tarot = create_card('Tarot', G.consumeables, nil, nil, nil, nil, key, '8ba')
                            tarot:add_to_deck()
                            G.consumeables:emplace(tarot)
                            G.GAME.consumeable_buffer = math.max(0, (G.GAME.consumeable_buffer or 0) - 1)
                            return true
                        end
                    }))
                    return true
                end
            }
        end
    end
})
