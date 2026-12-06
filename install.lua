local github = "https://raw.githack.com/fima81019-afk/CubeTube/main/"

-- Логотип (Черный треугольник на оранжевом фоне)
local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eee000000eee", "eee000000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
}

shell.run("clear")

-- 1. Скачивание play.lua (если его нет)
if not fs.exists("play.lua") then
    print("1/3 Скачивание play.lua...")
    shell.run("wget", github .. "play.lua", "play.lua")
    sleep(1)
else
    print("1/3 play.lua уже существует. Пропускаем...")
    sleep(1)
end

shell.run("clear")

-- 2. Скачивание gui.lua (если его нет)
if not fs.exists("gui.lua") then
    print("2/3 Скачивание gui.lua...")
    shell.run("wget", github .. "gui.lua", "gui.lua")
    sleep(1)
else
    print("2/3 gui.lua уже существует. Пропускаем...")
    sleep(1)
end

shell.run("clear")

-- 3. Создание token.txt
print("3/3 Настройка токена...")
if not fs.exists("token.txt") then
    -- ВСТАВЬ СВОЙ ТОКЕН СЮДА (из GitHub Secrets)
    local myToken = "ghp_ТВОЙ_ТОКЕН_ЗДЕСЬ"
    
    local file = fs.open("token.txt", "w")
    file.write(myToken)
    file.close()
    print("Файл token.txt успешно создан!")
else
    print("Файл token.txt уже существует. Пропускаем...")
end
sleep(2)

shell.run("clear")

-- Центрируем логотип
local w, h = term.getSize()
local logoW = 12
local logoH = #art

local startX = math.floor((w - logoW) / 2) + 1
local startY = math.floor((h - logoH) / 2) - 1

-- Рисуем логотип
for y = 1, logoH do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(art[y][1], art[y][2], art[y][3])
end

-- Текст под логотипом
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