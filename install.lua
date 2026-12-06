local github = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

print("1/2 Скачивание play.lua...")
shell.run("wget", github .. "play.lua", "play.lua")

print("2/2 Скачивание gui.lua...")
shell.run("wget", github .. "gui.lua", "gui.lua")

print("Установка завершена!")
sleep(2)

if fs.exists("install.lua") then
    fs.delete("install.lua")
end
