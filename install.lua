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

term.blit(art[1][1], art[1][2], art[1][3])
term.blit(art[2][1], art[2][2], art[2][3])
term.blit(art[3][1], art[3][2], art[3][3])
term.blit(art[4][1], art[4][2], art[4][3])
term.blit(art[5][1], art[5][2], art[5][3])

print("")
print("Удачного пользования")
print("CubeTube")
sleep(2)

shell.run("clear")


if fs.exists("install.lua") then
    fs.delete("install.lua")
end
