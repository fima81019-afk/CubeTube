local art = {
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbbbbbbbbb", "bbbbbbbbbbbb" },
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbb0000bbb", "bbbbb0000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbb000000bbb", "bbb000000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbb0000bbb", "bbbbb0000bbb" }, 
  { "\128\128\128\128\128\128\128\128\128\128\128\128", "bbbbbbbbbbbb", "bbbbbbbbbbbb" },
}

shell.run("clear")
local w, h = term.getSize()
local startX = math.floor((w - 12) / 2) + 1
local startY = math.floor((h - #art) / 2) - 1

for y = 1, #art do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(art[y][1], art[y][2], art[y][3])
end
term.setCursorPos(1, h)
term.setCursorBlink(false)
sleep(2)

shell.run("clear")

-- Удаление основных файлов
local filesToDelete = {"play.lua", "gui.lua", "startup"}
for _, f in ipairs(filesToDelete) do
    if fs.exists(f) then
        fs.delete(f)
        print("Удален: " .. f)
        sleep(0.5)
    end
end

-- Проверка и подтверждение удаления токена
if fs.exists("token.txt") then
    print("\nВнимание: Найден файл токена (token.txt).")
    write("Удалить токен? [y/N]: ")
    
    local input = read()
    
    -- Если ввели 'y' или 'Y', удаляем. Иначе (в том числе если нажали Enter) — оставляем.
    if input == "y" or input == "Y" then
        fs.delete("token.txt")
        print("Токен удален.")
    else
        print("Токен сохранен.")
    end
    sleep(1)
end

shell.run("clear")
print("CubeTube полностью удален!")
sleep(2)

if fs.exists("uninstall.lua") then
    fs.delete("uninstall.lua")
end
shell.run("clear")