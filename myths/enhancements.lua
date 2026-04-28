SMODS.Enhancement {
    key = 'vicious_apple',
    atlas = 'jt_red_apple',
    pos = { x = 0, y = 0 },
    config = { extra_hands = 2, chips = 0 }, 
    
    no_rank = true,
    no_suit = true,
    replace_base_card = true,
    always_scores = true, 

    loc_txt = {
        name = 'Vicious Apple',
        text = {
            "No {C:attention}Suit{} or {C:attention}Rank{}.",
            "When played {C:attention}alone{}:",
            "does not spend a hand and",
            "gives {C:blue}+#1#{} extra hand."
        }
    },

    loc_vars = function(self, info_queue, card)
        return { vars = { (card.ability.extra_hands or self.config.extra_hands) - 1 } }
    end,

    calculate = function(self, card, context)
        -- Срабатывает при подсчете очков
        if context.main_scoring and context.cardarea == G.play then
            
            -- Проверка на Яблоки
            local only_apples = true
            for _, v in ipairs(context.full_hand) do
                local c_key = v.config.center.key or ""
                if not (c_key:find('vicious_apple')) then
                    only_apples = false
                end
            end

            if only_apples then
                -- Чтобы эффект сработал один раз за всю руку
                if card == context.full_hand[1] then
                    local total_to_add = #context.full_hand + 1
                    
                    -- Используем стандартный менеджер событий
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function()
                            -- МАКСИМАЛЬНО ПРЯМОЙ И БЕЗОПАСНЫЙ ВЫЗОВ
                            local func = _G["ease_hands"]
                            if type(func) == 'function' then
                                func(total_to_add)
                            else
                                -- Если функция всё еще nil, пишем в память напрямую
                                G.GAME.current_round.hands_left = G.GAME.current_round.hands_left + total_to_add
                                -- Обновляем визуальный счетчик
                                if G.HUD then 
                                    G.HUD:recalculate() 
                                end
                            end
                            play_sound('chips1', 1, 0.5)
                            return true
                        end
                    }))
                end

                return {
                    message = '+1 hand!',
                    colour = G.C.BLUE,
                    card = card
                }
            end
        end
    end
}