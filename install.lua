local github = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

local art = {
  { "\128\159\140\134\131\131\137\140\144\128", "0f00000000", "f0ffffffff" },
  { "\151\129\159\128\129\144\130\159\130\148", "f0f0000f00", "0f0ffff0ff" },
  { "\149\128\128\136\128\128\136\128\128\149", "000000000f", "fffffffff0" },
  { "\138\144\129\159\128\129\144\130\159\133", "000f0000f0", "fff0ffff0f" },
  { "\128\130\140\155\143\143\152\140\129\128", "000fff0000", "fff000ffff" },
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

print("Установка завершена!")
sleep(2)

shell.run("clear")

-- Вместо term.blit(art) напиши это:
local w, h = term.getSize()
local startX = math.floor((w - 10) / 2) + 1
local startY = math.floor(h / 2) - 2

for y = 1, 5 do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(table.unpack(art[y]))
end
print("")
print("Удачного пользования")
print("CubeTube")
sleep(2)

shell.run("clear")


if fs.exists("install.lua") then
    fs.delete("install.lua")
end
