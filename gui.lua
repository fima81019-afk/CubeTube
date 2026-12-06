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
    { "\128\159\140\134\131\131\137\140\144\128", bg.."f0000000"..bg..bg, "f0ffffffff" },
    { "\151\129\159\128\129\144\130\159\130\148", "f0f0000f0"..bg, "0f0ffff0ff" },
    { "\149\128\128\136\128\128\136\128\128\149", "000000000f", "fffffffff0" },
    { "\138\144\129\159\128\129\144\130\159\133", "000f0000f0", "fff0ffff0f" },
    { "\128\130\140\155\143\143\152\140\129\128", "000fff0000", "fff000ffff" },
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