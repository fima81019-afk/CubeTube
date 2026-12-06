term.clear()
term.setCursorPos(1, 1)

-- 1 = тесто, 2 = шоколад, 0 = фон (прозрачный)
local cookie = {
    "0011100",
    "0121120",
    "1212110",
    "0122110",
    "0011200"
}

local bgColor     = colors.white
local cookieColor = colors.orange
local chipColor   = colors.brown

term.setBackgroundColor(bgColor)

for y = 1, 5 do
    for x = 1, 5 do
        local c = cookie[y]:sub(x, x)
        if c == "1" then
            term.setBackgroundColor(cookieColor)
        elseif c == "2" then
            term.setBackgroundColor(chipColor)
        else
            term.setBackgroundColor(bgColor)
        end
        term.write(" ")
    end
    print()
end

term.setBackgroundColor(bgColor)
term.setCursorPos(1, 7)