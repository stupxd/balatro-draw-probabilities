
local ref_table = { input = nil, output = nil }
local prev_input = nil
G.FUNCS.calculator_update_output = function (e)
    if ref_table.input and ref_table.input ~= prev_input then
        prev_input = ref_table.input

        local res = BalatroCalculator.calculate(ref_table.input)
        if type(res) == "number" then
            ref_table.output = number_format(res)
        else
            ref_table.output = res
        end
    end
end

G.FUNCS.calculator_toggle_ui = function (e)
    assert(G.deck, "Cannot toggle calculator :(")

    if G.deck.children.calculator_ui then
        G.deck.children.calculator_ui:remove()
        G.deck.children.calculator_ui = nil

        return
    end

    ref_table.input = ref_table.input or ""
    ref_table.output = ref_table.output or ""

    -- Input node

    local input = create_text_input({
        max_length = 999,
        all_caps = false,
        keep_zeroes = true,
        extended_corpus = true,
        ref_table = ref_table,
        ref_value = 'input',
        prompt_text = "14 + floor(pi)^2 + 1e2"
    })

    local output = DynaText {
        string = {{ref_table = ref_table, ref_value = "output"}},
        colours = {G.C.WHITE},
        shadow = true,
        float = false,
        silent = true,
        scale = 0.65,
        non_recalc = true
    }

    local ui = {
        n=G.UIT.ROOT,
        config = {
            func = 'calculator_update_output',
            minh = 1.95,
            minw = 3.1,
            align = 'cm',
            colour = G.C.GREY,
            shadow = true,
            r = 0.08,
        }, nodes = {

        {n=G.UIT.C, config = {align = 'cm'}, nodes={
            {n=G.UIT.R, config = {align = 'cm', maxw = 2.5}, nodes={
              input
            }},
            {n=G.UIT.R, config = {align = 'cm', minh = 0.3}, nodes={
            }},
            {n=G.UIT.R, config = {align = 'cm', maxw = 2.5, minh = 0.95}, nodes={
                {n = G.UIT.O, config = { object = output }}
            }},
        }}
    }}

    G.deck.children.calculator_ui = UIBox{
      definition = ui,
      config = {
        align="tm",
        offset = {x=0,y=-0.3},
        major = G.deck,
        bond = 'Strong',
        parent = G.deck
      }
    }
end


function BalatroCalculator.remove_calculator_button()
    if G and G.deck and G.deck.children.calculator_toggle then
        G.deck.children.calculator_toggle:remove()
        G.deck.children.calculator_toggle = nil
    end
end

function BalatroCalculator.add_calculator_button()

    local button = {
        n=G.UIT.ROOT,
        config = {
            minh = 0.55,
            minw = 1.,
            align = 'cm',
            colour = G.C.GREY,
            shadow = true,
            r = 0.08,
            button = 'calculator_toggle_ui',
            hover = true
        }, nodes = {

        {n=G.UIT.C, config = {align = 'cm'}, nodes={
            {n=G.UIT.R, config = {align = 'cm', maxw = 1.}, nodes={
              {n=G.UIT.T, config={text = "2+2",colour = G.C.WHITE, scale = 0.33}}
            }},
        }}
    }}

    G.deck.children.calculator_toggle = UIBox {
      definition = button,
      config = {
        align = "lb",
        offset = {x = 1.2, y = 0.05},
        bond = 'Strong',
        parent = G.deck
      }
    }
    
end

function BalatroCalculator.draw()
    if G.deck.children.calculator_toggle then
        G.deck.children.calculator_toggle:draw()
    end
    if G.deck.children.calculator_ui then
        G.deck.children.calculator_ui:draw()
    end
end

local game_start_run = Game.start_run
function Game:start_run(args)
    local ret = game_start_run(self, args)

    BalatroCalculator.add_calculator_button()
    return ret
end

local game_main_menu = Game.main_menu
function Game:main_menu(change_context)
    BalatroCalculator.remove_calculator_button()

    return game_main_menu(self, change_context)
end

