local github = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

local art = {
  -- Рамка и заливка (красный фон, белый треугольник)
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Верхняя рамка
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Верх пустоты
  { "\128\128\128\128\128\128\128\128\128\128\128", "ffffff0ffff", "ccccccccccc" }, -- Центр (носик треугольника)
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Низ пустоты
  { "\128\128\128\128\128\128\128\128\128\128\128", "fffffffffff", "ccccccccccc" }, -- Нижняя рамка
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

for y = 1, #art do
    term.setCursorPos(1, y)
    term.blit(art[y][1], art[y][2], art[y][3])
end

-- Текст под печенькой
print("")
print("Удачного пользования")
print("CubeTube")

sleep(3)
shell.run("clear")

if fs.exists("install.lua") then
    fs.delete("install.lua")
end