-- visuals.lua
-- Floating animation function for custom cards
function apply_card_floating(card)
    local time = (G.TIMERS and G.TIMERS.real) or 0
    card.offset.y = math.sin(time * 1.5) * 2
    card.tilt = math.cos(time * 0.8) * 0.03
end
