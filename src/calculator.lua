local globals = [[
log = math.log
log10 = math.log10
max = math.max
min = math.min
sin = math.sin
cos = math.cos
asin = math.asin
acos = math.acos
tan = math.tan
atan = math.atan
ceil = math.ceil
floor = math.floor
mod = math.mod
sqrt = math.sqrt
pow = math.pow
abs = math.abs
pi = math.pi
]]

function BalatroCalculator.calculate(str)
    local func = load(globals.."return "..str, "calc")
    local success, result = pcall(func)

    if success then
        if type(result) ~= "number" then
            return ""
        end
        
        return result
    end
    
    return ""
    -- return "error: "..tostring(result)
end

