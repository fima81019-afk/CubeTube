local github = "https://raw.githack.com/fima81019-afk/CubeTube/main/"

local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eee000000eee", "eee000000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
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

-- Проверяем, есть ли уже токен
if fs.exists("token.txt") then
    print("Токен уже существует.")
    print("Пропускаем настройку токена.")
else
    print("Настройка токена")
    print("Введи свой GitHub токен (ghp_...):")
    
    local token = read("*") -- Звездочка скрывает символы при вводе
    
    if token and token ~= "" then
        local f = fs.open("token.txt", "w")
        f.write(token)
        f.close()
        print("\nТокен сохранен!")
    else
        print("\nТокен не введен. Плеер не будет работать.")
    end
end

sleep(2)
shell.run("clear")

-- Отрисовка логотипа
local w, h = term.getSize()
local logoW = 12
local logoH = #art
local startX = math.floor((w - logoW) / 2) + 1
local startY = math.floor((h - logoH) / 2) - 1

for y = 1, logoH do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(art[y][1], art[y][2], art[y][3])
end

local text1 = "Удачного пользования"
local text2 = "CubeTube"

term.setCursorPos(math.floor((w - #text1) / 2) + 1, startY + logoH + 2)
term.write(text1)
term.setCursorPos(math.floor((w - #text2) / 2) + 1, startY + logoH + 3)
term.write(text2)

term.setCursorPos(1, h)
term.setCursorBlink(false)

sleep(3)
shell.run("clear")

if fs.exists("install.lua") then
    fs.delete("install.lua")
end