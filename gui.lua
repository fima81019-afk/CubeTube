-- gui.lua
local mon = peripheral.find("monitor")
if not mon then return end
mon.setTextScale(0.5)
term.redirect(mon)

local dots = 0
local is_error = false
local current_msg = "Ожидание..."
local sub_msg = ""

-- Функция обновления экрана
local function draw()
  local bg = is_error and "4" or "0"
  if is_error then term.setBackgroundColor(colors.red) else term.setBackgroundColor(colors.black) end
  term.setTextColor(colors.white)
  term.clear()
  
  local w, h = term.getSize()
  local art = {
    { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
    { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
    { "\128\128\128\128\128\128\128\128\128\128\128\128", "eee000000eee", "eee000000eee" }, 
    { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeee0000eee", "eeeee0000eee" }, 
    { "\128\128\128\128\128\128\128\128\128\128\128\128", "eeeeeeeeeeee", "eeeeeeeeeeee" },
  }
  
  local startX = math.floor((w - 10) / 2) + 1
  local startY = math.floor(h / 3) - 2
  for y = 1, 5 do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(table.unpack(art[y]))
  end
  
  local stepY = startY + 5 + 2
  local function printCenter(text, y)
    term.setCursorPos(math.floor((w - #text) / 2) + 1, y)
    term.write(text)
  end
  
  printCenter(current_msg, stepY)
  printCenter(sub_msg, stepY + 2)
end

-- Цикл анимации
while true do
  -- Читаем статус из файла (который пишет основной скрипт)
  if fs.exists("status.txt") then
    local f = fs.open("status.txt", "r")
    local status = f.readAll()
    f.close()
    
    if status == "ERROR" then
      is_error = true
      current_msg = "[!] ОШИБКА"
      sub_msg = "Проверьте логи"
    elseif status == "DONE" then
      break -- Выходим из цикла, когда всё готово
    elseif status == "WAIT_PC" then
      current_msg = "ПК скачивает"
    elseif status == "WAIT_GIT" then
      current_msg = "Конвертация на сервере"
    end
  end
  
  dots = dots + 1
  if dots > 3 then dots = 1 end
  draw()
  sleep(0.5)
end

-- Возвращаем терминал обратно
term.restore()