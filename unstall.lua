local github = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

local art = {
  { "\128\128\143\140\128\143\128\128\128\128", "000f00f000", "0000000000" }, -- Верхний край (с крошкой)
  { "\128\143\128\128\128\128\128\143\128\128", "00f0000f00", "0000000000" }, -- Верхние бока
  { "\143\128\143\128\143\128\143\128\128\143", "f0f0f0f00f", "0000000000" }, -- Середина (глазки/крошки)
  { "\128\143\128\128\128\128\128\143\128\128", "00f0000f00", "0000000000" }, -- Нижние бока
  { "\128\128\128\143\128\143\128\128\143\128", "000f00f00f", "0000000000" }, -- Нижний край
}

shell.run("clear")

print("1/2 Скачивание play.lua...")
shell.run("wget", github .. "play.lua", "play.lua")
sleep(1)

shell.run("clear")

print("2/2 Скачивание gui.lua...")
shell.run("wget", github .. "gui.lua", "gui.lua")
sleep(1)

shell.run("clear")

-- Отрисовка печеньки в левом верхнем углу
for y = 1, #art do
    term.setCursorPos(1, y) -- Жестко ставим курсор в начало каждой строки
    term.blit(art[y][1], art[y][2], art[y][3])
end

-- Вывод текста под печенькой (с отступом в 1 символ, чтобы было красиво)
local textY = #art + 1
term.setCursorPos(2, textY)
print("Удачного пользования")

term.setCursorPos(2, textY + 1)
print("CubeTube")

sleep(3)
shell.run("clear")

if fs.exists("install.lua") then
    fs.delete("install.lua")
end