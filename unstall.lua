local github = "https://raw.githack.com/fima81019-afk/CubeTube/main/"

local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbbbbbbbbb", "bbbbbbbbbbbb" },
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbb0000bbb", "bbbbb0000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbb000000bbb", "bbb000000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbb0000bbb", "bbbbb0000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbbbbbbbbb", "bbbbbbbbbbbb" },
}

shell.run("clear")

local w, h = term.getSize()
local logoW = 12
local logoH = #art

local startX = math.floor((w - logoW) / 2) + 1
local startY = math.floor((h - logoH) / 2) - 1

for y = 1, logoH do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(art[y][1], art[y][2], art[y][3])
end

local text1 = "Удаление CubeTube..."
local text2 = "Пожалуйста, подождите"

term.setCursorPos(math.floor((w - #text1) / 2) + 1, startY + logoH + 2)
term.write(text1)

term.setCursorPos(math.floor((w - #text2) / 2) + 1, startY + logoH + 3)
term.write(text2)

term.setCursorPos(1, h)
term.setCursorBlink(false)

sleep(2)

-- --- ПРОЦЕСС УДАЛЕНИЯ ---
shell.run("clear")

-- Проверка токена
local keepToken = true
if fs.exists("token.txt") then
    print("Найден файл token.txt")
    write("Оставить токен? [Y/n]: ")
    
    -- Читаем ввод пользователя
    local input = read()
    
    -- Если ввели 'n' или 'N', то удаляем (то есть keepToken = false)
    if input == "n" or input == "N" then
        keepToken = false
    end
    print("") -- Пустая строка для красоты
else
    print("Файл token.txt не найден, пропускаем...")
    sleep(1)
end

print("Удаление файлов CubeTube...")
sleep(1)

local filesToDelete = {
    "play.lua",
    "gui.lua",
    "startup",
    "status.txt",
    "config.txt"
}

-- Если пользователь решил НЕ оставлять токен, добавляем его в список на удаление
if not keepToken then
    table.insert(filesToDelete, "token.txt")
end

for _, file in ipairs(filesToDelete) do
    if fs.exists(file) then
        fs.delete(file)
        print("Удален: " .. file)
        sleep(0.5)
    end
end

-- Удаление папок
local dirsToDelete = {
    "videos",
    "music",
    "images",
    "temp"
}

for _, dir in ipairs(dirsToDelete) do
    if fs.exists(dir) and fs.isDir(dir) then
        fs.delete(dir)
        print("Удалена папка: " .. dir)
        sleep(0.5)
    end
end

sleep(1)
shell.run("clear")

print("CubeTube успешно удален!")
print("Спасибо за использование!")
sleep(3)

if fs.exists("uninstall.lua") then
    fs.delete("uninstall.lua")
end

shell.run("clear")