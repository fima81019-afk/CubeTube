local art = {
  -- Рамка и заливка (красный фон, белый треугольник)
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Верхняя рамка
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Верх пустоты
  { "\128\128\128\128\128\128\128\128\128\128\128", "ffffff0ffff", "ccccccccccc" }, -- Центр (носик треугольника)
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Низ пустоты
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Нижняя рамка
}

shell.run("clear")

print("Удаление play.lua(1/3)")
if fs.exists("play.lua") then
    fs.delete("play.lua")
else
    print("play.lua нет на данном ПК")
end

print("Удаление gui.lua(2/3)")
if fs.exists("gui.lua") then
    fs.delete("gui.lua")
else
    print("gui.lua нет на данном ПК")
end

write("Удалить токен? (Y/n): ")
local answer = read()
-- Если нажали Enter (пусто) или Y/y, то удаляем
if answer == "" or answer == "y" or answer == "Y" then
    if fs.exists("token.txt") then
        fs.delete("token.txt")
        print("Токен удален.")
    else
        print("token.txt нет на данном ПК")
    end
else
    print("Токен оставлен.")
end

print("Удаление завершено!")
sleep(1)
shell.run("clear")

for y = 1, #art do
    term.setCursorPos(1, y)
    term.blit(art[y][1], art[y][2], art[y][3])
end

print("")
print("Удачи!")
sleep(2)

shell.run("clear")


if fs.exists("unstall.lua") then
    fs.delete("unstall.lua")
end