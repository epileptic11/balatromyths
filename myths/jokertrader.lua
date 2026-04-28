-- Myths Mod for Balatro
-- Adds Jokers from Myths
-- Author: Amaterasu
-- Compatible with Lovely + Steamodded
--jokers: judas.max.ren.medusa

local mod_path = SMODS.current_mod.path

print("[Myths] Loading mod...")

-- Load modules via Steamodded built-in method
local atlas_file, atlas_err = SMODS.load_file('atlas.lua')
if atlas_file then atlas_file() else print("[Myths] Atlas load error: " .. tostring(atlas_err)) end

local visuals_file, visuals_err = SMODS.load_file('visuals.lua')
if visuals_file then visuals_file() else print("[Myths] Visuals load error: " .. tostring(visuals_err)) end

local sounds_file, sounds_err = SMODS.load_file('sounds.lua')
if sounds_file then sounds_file() else print("[Myths] Sounds load error: " .. tostring(sounds_err)) end

local enhancements_file, enhancements_err = SMODS.load_file('enhancements.lua')
if enhancements_file then enhancements_file() else print("[Myths] Enhancements load error: " .. tostring(enhancements_err)) end

-- Create the Joker
SMODS.Joker({
    key = 'j_judas',
    name = 'Judas',
    rarity = 4, -- Legendary rarity
    cost = 20,
    config = {
        extra = {
            jokers_sold = 0,
            x_mult_per_sell = 1
        }
    },
    atlas = 'jt_judas',
    pos = {x = 0, y = 0},
    soul_pos = {x = 0, y = 0},
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Judas',
        text = {
            "All Jokers sell for",
            "{C:money}-$10{} instead of their",
            "normal sell value",
            "{C:inactive}Gains {X:mult,C:white} X#1# {} Mult per sale",
            "{C:inactive}Currently: {X:mult,C:white} X#2# {} Mult"
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.x_mult_per_sell,
                card.ability.extra.jokers_sold * card.ability.extra.x_mult_per_sell
            }
        }
    end,
    calculate = function(self, card, context)
        -- Modify sell cost when selling any joker
        if context.selling_card and context.card ~= card then
            -- Set sell cost to -10 BEFORE the sale happens
            context.card.sell_cost = -10
            context.card.sell_cost_modifier = -10
            
            -- Track the sale
            card.ability.extra.jokers_sold = card.ability.extra.jokers_sold + 1
            
            return {
                message = 'X' .. card.ability.extra.x_mult_per_sell .. ' Mult',
                colour = G.C.MULT
            }
        end
        
        -- Apply x-mult bonus
        if context.joker_main then
            local x_mult_bonus = card.ability.extra.jokers_sold * card.ability.extra.x_mult_per_sell
            if x_mult_bonus > 0 then
                return {
                    x_mult = x_mult_bonus,
                    message = 'X' .. x_mult_bonus .. ' Mult'
                }
            end
        end
    end,
    set_ability = function(self, card, initial, delay_sprites)
        if initial then
            card.ability.extra.jokers_sold = 0
        end
    end
})

-- Create Ren Joker
SMODS.Joker({
    key = 'j_ren',
    name = 'Ren',
    rarity = 2,
    cost = 6,
    config = {},
    atlas = 'jt_ren',
    pos = {x = 0, y = 0},
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Ren',
        text = {
            "Gives {X:mult,C:white}X2.5{} Mult if",
            "there is exactly one extra card",
            "in the played hand",
            "{C:inactive}(This joker is not related to myths, he's just my friend)"
        }
    },
    calculate = function(self, card, context)
        if context.joker_main then
            local total_played = #context.full_hand
            local scoring_count = #context.scoring_hand
            if total_played == scoring_count + 1 then
                return {
                    message = 'X2.5 Mult',
                    Xmult_mod = 2.5
                }
            end
        end
    end
})

-- Create Medusa Gorgon Joker
SMODS.Joker({
    key = 'j_medusa',
    name = 'Medusa Gorgon',
    rarity = 2,
    cost = 7,
    config = {
        extra = {
            odds = 3
        }
    },
    atlas = 'jt_medusa',
    pos = {x = 0, y = 0},
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Medusa Gorgon',
        text = {
            "{C:green}#1# in #2#{} chance for each",
            "scoring card to become",
            "{C:attention}Stone{}",
            "{C:inactive}(Preserves hand combination)"
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                G.GAME.probabilities.normal,
                card.ability.extra.odds
            }
        }
    end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local target_card = context.other_card
            
            if target_card.config.center ~= G.P_CENTERS.m_stone then
                if pseudorandom('medusa') < G.GAME.probabilities.normal / card.ability.extra.odds then
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.15,
                        func = function()
                            card:juice_up(0.8, 0.5)
                            target_card:set_ability(G.P_CENTERS.m_stone)
                            target_card:juice_up(0.6, 0.3)
                            play_sound('tarot1', 1.2, 0.4)
                            return true
                        end
                    }))
                    
                    return {
                        chips = 50,
                        card = card,
                        message = "Stone!",
                        colour = G.C.GREY
                    }
                end
            end
        end
    end
})

-- Create Perseus Joker
SMODS.Joker({
    key = 'j_perseus',
    name = 'Perseus',
    rarity = 2,
    cost = 6,
    config = {
        extra = {
            odds = 3,
            chips_bonus = 0,      -- Текущий накопленный бонус
            chips_per_card = 25   -- Сколько даем за одну карту
        }
    },
    atlas = 'jt_perseus',
    pos = {x = 0, y = 0},
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Perseus',
        text = {
            "{C:green}#1# in #2#{} chance to turn a played",
            "{C:attention}Stone card{} into a random {C:attention}Face card{}",
            "Gains {C:chips}+#3#{} Chips for each card turned",
            "{C:inactive}Currently: {C:chips}+#4#{} Chips"
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                G.GAME.probabilities.normal,
                card.ability.extra.odds,
                card.ability.extra.chips_per_card,
                card.ability.extra.chips_bonus
            }
        }
    end,
    calculate = function(self, card, context)
        -- 1. Начисление постоянного бонуса при каждом расчете джокера
        if context.joker_main and card.ability.extra.chips_bonus > 0 then
            return {
                chips = card.ability.extra.chips_bonus
            }
        end

        -- 2. Логика превращения и накопления бонуса
        if context.individual and context.cardarea == G.play and context.other_card then
            local target_card = context.other_card

            if target_card.config.center == G.P_CENTERS.m_stone then
                if pseudorandom('perseus') < G.GAME.probabilities.normal / card.ability.extra.odds then
                    
                    local face_ranks = {'J', 'Q', 'K'}
                    local random_rank = face_ranks[math.floor(pseudorandom('per_rank') * #face_ranks) + 1]
                    local card_key = target_card.base.suit .. '_' .. random_rank

                    -- Увеличиваем постоянный бонус
                    card.ability.extra.chips_bonus = card.ability.extra.chips_bonus + card.ability.extra.chips_per_card

                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.5,
                        func = function()
                            target_card:set_ability(G.P_CENTERS.c_base)
                            
                            if G.P_CARDS[card_key] then
                                target_card:set_base(G.P_CARDS[card_key])
                            else
                                local suit_prefix = string.sub(target_card.base.suit, 1, 1)
                                target_card:set_base(G.P_CARDS[suit_prefix .. '_' .. random_rank])
                            end

                            target_card:juice_up(0.7, 0.5)
                            play_sound('tarot1', 1.1, 0.6)
                            
                            -- Золотой текст "Comeback!"
                            attention_text({
                                text = "Comeback!",
                                scale = 0.8, 
                                hold = 1.2,
                                major = target_card,
                                colour = G.C.GOLD,
                                backdrop_col = G.C.BLACK
                            })

                            return true
                        end
                    }))

                    return {
                        quiet = true,
                        card = card
                    }
                end
            end
        end
    end,
    set_ability = function(self, card, initial, delay_sprites)
        if initial then
            card.ability.extra.chips_bonus = 0
        end
    end
})

-- Create Hercules Joker
SMODS.Joker({
    key = 'hercules',
    loc_txt = {
        name = 'Hercules',
        text = {
            "Every {C:attention}12{} cards played",
            "give {X:mult,C:white} X2 {} Mult",
            "{C:inactive}(Progress: {C:attention}#1#/12{C:inactive})"
        }
    },
    config = { extra = { count = 0 } },
    rarity = 1,
    cost = 6,
    atlas = 'jt_hercules',
    pos = {x = 0, y = 0},
    blueprint_compat = true,
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.count % 12 } }
    end,

    calculate = function(self, card, context)
        -- 1. Считаем карты, когда рука только сыграна
        if context.before and not context.blueprint then
            card.ability.extra.count = card.ability.extra.count + #context.full_hand
        end

        -- 2. Даем бонус в самом конце основного цикла джокеров
        if context.joker_main then
            -- Проверяем, перешагнули ли мы порог в 12 карт именно в этой руке
            -- Логика: если текущий счетчик >= 12, вычитаем 12 и даем X2
            if card.ability.extra.count >= 12 then
                card.ability.extra.count = card.ability.extra.count - 12
                
                return {
                    message = 'X2 Mult!',
                    Xmult_mod = 2,
                    card = card
                }
            end
        end
    end
})

-- Create Max Joker
SMODS.Joker({
    key = 'j_max',
    name = 'Max',
    rarity = 1, -- Common
    cost = 4,
    config = {
        extra = {
            mult_bonus = 0
        }
    },
    atlas = 'jt_max',
    pos = {x = 0, y = 0},
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Max',
        text = {
            "If played as {C:attention}High Card{}",
            "with {C:attention}Ace{}, {C:attention}King{}, or {C:attention}Queen{},",
            "gain {C:mult}+2{} Mult",
            "{C:inactive}Currently: {C:mult}+#1#{} Mult",
            "{C:inactive}(Max is not a character from myths, he's my friend)"
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.mult_bonus
            }
        }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            if #context.scoring_hand == 1 then
                local scoring_card = context.scoring_hand[1]
                
                if scoring_card:get_id() >= 12 or scoring_card:get_id() <= 1 then
                    card.ability.extra.mult_bonus = card.ability.extra.mult_bonus + 2
                    return {
                        message = '+' .. card.ability.extra.mult_bonus .. ' Mult',
                        mult = card.ability.extra.mult_bonus
                    }
                end
            end
        end
    end,
    set_ability = function(self, card, initial, delay_sprites)
        if initial then
            card.ability.extra.mult_bonus = 0
        end
    end
})

-- Create Jack the Ripper Joker
SMODS.Joker({
    key = 'j_jack_the_ripper',
    name = 'Jack the Ripper',
    rarity = 4,
    cost = 8,
    config = {
        extra = {
            x_mult = 1,
            gain = 0.66
        }
    },
    atlas = 'jt_jack_the_ripper',
    pos = {x = 0, y = 0},
    blueprint_compat = true,
    update = function(self, card, dt)
        apply_card_floating(card)
    end,
    loc_txt = {
        name = 'Jack the Ripper',
        text = {
            "If played hand has {C:attention}unscored{} cards,",
            "destroy {C:attention}all{} of them and gain {X:mult,C:white}X0.66{} Mult per card.",
            "{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)",
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.x_mult
            }
        }
    end,
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.before and not context.blueprint then
            local destroyed_cards = {}
            for k, v in ipairs(context.full_hand) do
                local is_scoring = false
                for _, scoring_card in ipairs(context.scoring_hand) do
                    if v == scoring_card then is_scoring = true break end
                end
                if not is_scoring then table.insert(destroyed_cards, v) end
            end

            if #destroyed_cards > 0 then
                for i, victim in ipairs(destroyed_cards) do
                    card.ability.extra.x_mult = card.ability.extra.x_mult + card.ability.extra.gain
                    
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.1,
                        func = function()
                            play_sound('myths_jack_kill_sound', 1 + (i*0.1), 0.7)
                            victim:juice_up()
                            victim:start_dissolve({G.C.RED})
                            
                            attention_text({
                                text = 'KILL!',
                                scale = 1.6, 
                                hold = 2.5,
                                major = victim,
                                backdrop_col = G.C.BLACK,
                                align = 'cm',
                                colour = G.C.RED,
                                offset = {x = 0, y = 0}
                            })
                            return true
                        end
                    }))
                end
                
                return {
                    card = card,
                    message = 'X' .. tonumber(card.ability.extra.x_mult),
                    colour = G.C.RED
                }
            end
        end

        if context.final_scoring_step and card.ability.extra.x_mult > 1 then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.x_mult}},
                x_mult = card.ability.extra.x_mult,
                colour = G.C.RED
            }
        end
    end,
    set_ability = function(self, card, initial, delay_sprites)
        if initial then
            card.ability.extra.x_mult = 1
        end
    end
})
--adam
--adam
SMODS.Joker({
    key = 'j_adam',
    name = 'Adam',
    atlas = 'jt_adam',
    pos = { x = 0, y = 0 }, 
    rarity = 2, 
    cost = 8,
    blueprint_compat = true,
    config = { extra = { odds = 5, chip_loss_per = 10, total_loss = 0 } },
    
    loc_txt = {
        name = 'Adam',
        text = {
            "Each played card has a",
            "{C:green}#1# in #2#{} chance to become",
            "a {C:attention}Vicious Apple{} when scored.",
            "Gains {C:red}-#3#{} Chips for each card converted.",
            "{C:inactive}Currently: {C:red}-#4#{} Chips"
        }
    },

    loc_vars = function(self, info_queue, card)
        local apple_center = G.P_CENTERS.m_myths_vicious_apple or G.P_CENTERS.m_vicious_apple
        if apple_center then info_queue[#info_queue+1] = apple_center end
        
        return { vars = { 
            G.GAME.probabilities.normal, 
            card.ability.extra.odds, 
            card.ability.extra.chip_loss_per, 
            card.ability.extra.total_loss 
        } }
    end,

    calculate = function(self, card, context)
        -- Расчет потери чипов
        if context.joker_main and card.ability.extra.total_loss > 0 then
            return {
                chips = -card.ability.extra.total_loss,
                card = card,
                message = '-' .. card.ability.extra.total_loss
            }
        end

        -- Логика превращения в яблоко
        if context.individual and context.cardarea == G.play and context.other_card then
            local target_card = context.other_card
            
            if target_card.config and target_card.config.center then
                if pseudorandom('adam') < G.GAME.probabilities.normal / card.ability.extra.odds then
                    local c_key = target_card.config.center.key or ""
                    
                    if not c_key:find('vicious_apple') then
                        local apple_center = G.P_CENTERS.m_myths_vicious_apple or G.P_CENTERS.m_vicious_apple
                        
                        if apple_center then
                            card.ability.extra.total_loss = card.ability.extra.total_loss + card.ability.extra.chip_loss_per

                            G.E_MANAGER:add_event(Event({
                                trigger = 'after',
                                delay = 0.1,
                                func = function()
                                    target_card:set_ability(apple_center, nil, true)
                                    target_card:set_sprites(apple_center) 
                                    target_card:juice_up()

                                    -- ЗВУК СМЕХА
                                    -- Убедитесь, что 'adam_laugh' зарегистрирован в sounds.lua
                                    play_sound('myths_adam_laugh', 1, 0.9) 
                                    
                                    return true
                                end
                            }))

                            return {
                                extra = { focus = target_card, message = 'Temptation!' },
                                card = card
                            }
                        end
                    end
                end
            end
        end
    end
})
--eve
--eve
SMODS.Joker({
    key = 'j_eve',
    loc_txt = {
        name = 'Eve',
        text = {
            "Each {C:attention}Vicious Apple{} in hand",
            "gives {X:mult,C:white}x1.61{} Mult.",
            "{C:green}#1# in #2#{} chance that",
            "the apple is {C:red}eaten{} after scoring."
        }
    },
    config = { extra = { x_mult = 1.61, odds = 7 } },
    rarity = 3,
    blueprint_compat = true,
    pos = { x = 0, y = 0 },
    atlas = 'jt_eve',
    
    loc_vars = function(self, info_queue, card)
        return { vars = { (G.GAME and G.GAME.probabilities.normal or 1), card.ability.extra.odds } }
    end,
    
    calculate = function(self, card, context)
        -- Добавляем условие: срабатывать ТОЛЬКО во время подсчета очков (scoring)
        -- и игнорировать вызовы в самом конце раунда (end_of_round)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and context.other_card then
            local target = context.other_card
            if target.config and target.config.center then
                local other_card_key = target.config.center.key or ""
                
                if other_card_key:find('vicious_apple') then
                    if pseudorandom('eve_eat') < G.GAME.probabilities.normal / card.ability.extra.odds then
                        
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.2,
                            func = function()
                                target:start_dissolve() 
                                -- ИСПОЛЬЗУЕМ ПРАВИЛЬНЫЙ ПРЕФИКС (myths_ + имя из sounds.lua)
                                play_sound('myths_eve_laugh', 1.0, 0.8) 
                                return true
                            end
                        }))
                        
                        return {
                            x_mult = card.ability.extra.x_mult,
                            card = card,
                            message = 'Eaten!'
                        }
                    else
                        return {
                            x_mult = card.ability.extra.x_mult,
                            card = card
                        }
                    end
                end
            end
        end
    end
})

-- Хук для переопределения цены продажи
local get_sell_price_ref = Card.get_sell_price
function Card.get_sell_price(self)
    -- 1. Проверяем, есть ли Иуда среди активных джокеров игрока
    local judas_found = false
    if G.jokers and G.jokers.cards then
        for _, joker in ipairs(G.jokers.cards) do
            -- Используем полный ключ с префиксом мода
            if joker.config.center.key == 'myths_j_judas' then
                judas_found = true
                break
            end
        end
    end
    
    -- 2. Если Иуда в руке, меняем цену продажи для ВСЕХ остальных джокеров
    -- (включая стандартные, этот мод и любые другие моды)
    if judas_found and self.ability.set == 'Joker' and self.config.center.key ~= 'myths_j_judas' then
        return -10
    end
    
    -- В противном случае возвращаем стандартную цену
    return get_sell_price_ref(self)
end

print("[Myths] Loaded successfully!")
