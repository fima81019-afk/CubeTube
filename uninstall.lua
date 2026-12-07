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

local files = {"play.lua", "gui.lua", "token.txt", "startup"}
for _, f in ipairs(files) do
    if fs.exists(f) then
        -- СНИМАЕМ ЗАЩИТУ ПЕРЕД УДАЛЕНИЕМ
        if fs.isReadOnly(f) then
            fs.setReadOnly(f, false) 
        end
        fs.delete(f)
        print("Удален: " .. f)
        sleep(0.5)
    end
end

print("CubeTube полностью удален!")
sleep(2)

if fs.exists("uninstall.lua") then
    fs.delete("uninstall.lua")
end
shell.run("clear")