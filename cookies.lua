local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "cccccccccccc", "444444444444" }, -- Верх
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "cccccccccccc", "44444ffff444" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "ccccfccccccc", "444ffffff444" }, -- Треугольник
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "cccccccccccc", "44444ffff444" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "cccccccccccc", "444444444444" }, -- Низ
}

term.clear()
for y = 1, #art do
    term.setCursorPos(1, y)
    term.blit(art[y][1], art[y][2], art[y][3])
    term.setCursorPos(1, #art + 4)
    term.setCursorBlink(false)

end