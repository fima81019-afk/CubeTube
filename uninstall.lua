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
print("")
for y = 1, #art do
    term.setCursorPos(startX, startY + y - 2)
    term.blit("Удаление CubeTube")
end
print("")
term.setCursorPos(1, h)
term.setCursorBlink(false)
sleep(5)
shell.run("clear")

local files = {"play.lua", "gui.lua", "token.txt"}
for _, f in ipairs(files) do
    if fs.exists(f) then
        fs.delete(f)
        print("Удален: " .. f)
        sleep(0.5)
    end
end

print("CubeTube полностью удален!")
print("Спасибо за использование")
sleep(5)

if fs.exists("uninstall.lua") then
    fs.delete("uninstall.lua")
end
shell.run("clear")
