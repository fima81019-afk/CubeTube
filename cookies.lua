local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" }, -- Верх
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eee000000eee", "eee000000eee" }, -- Треугольник
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" }, -- Низ
}

term.clear()
for y = 1, #art do
    term.setCursorPos(1, y)
    term.blit(art[y][1], art[y][2], art[y][3])
    term.setCursorPos(1, #art + 4)
    term.setCursorBlink(false)

end