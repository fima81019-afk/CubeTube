-- === ПУБЛИЧНЫЕ НАСТРОЙКИ РЕПОЗИТОРИЯ ===
local API_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/workflows/convert.yml/dispatches"
local RUNS_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/runs?per_page=1"
local RAW_BASE = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"
-- ========================================

local args = { ... }
local mode = args[1]
local url = args[2]
local aspect = args[3] or "4x3"

if (mode ~= "video" and mode ~= "music") or not url then
  print("Использование:")
  print("  play video <ссылка> [3x3]")
  print("  play music <ссылка>")
  return
end

-- 1. Читаем токен
local TOKEN = ""
if fs.exists("token.txt") then
  local f = fs.open("token.txt", "r")
  TOKEN = f.readAll():gsub("%s+", "")
  f.close()
else
  write("Введите токен GitHub (сохранится локально): ")
  TOKEN = read("*")
  local f = fs.open("token.txt", "w")
  f.write(TOKEN)
  f.close()
end

-- 2. Отправляем команду на GitHub Actions
local body = textutils.serializeJSON({
  ref = "main",
  inputs = { url = url, mode = mode, aspect = aspect }
})

local res, err, errRes = http.post(API_URL, body, {
  ["Authorization"] = "Bearer " .. TOKEN,
  ["Accept"] = "application/vnd.github+json",
  ["User-Agent"] = "ComputerCraft"
})

if not res then
  print("Ошибка сети: " .. tostring(err))
  if errRes then
    print("Код: " .. errRes.getResponseCode())
    print(errRes.readAll())
    errRes.close()
  end
  return
end

local code = res.getResponseCode()
res.close()

if code ~= 204 then
  print("Ошибка запуска! Код ответа: " .. code)
  print("Проверьте токен (удалите token.txt чтобы ввести заново).")
  return
end

-- 3. Ждём готовности файла и рисуем дашборд
local mon = peripheral.find("monitor")
local targetTerm = term
local oldTerm = nil

if mon then
  mon.setTextScale(0.5)
  mon.setBackgroundColor(colors.black)
  local oldTerm = term.redirect(mon)
  targetTerm = mon
end

local dots = 0

local function drawDashboard(step1, step2, step3, step4)
  term.clear()
  local w, h = term.getSize()

  -- Рисуем печеньку
  local art = {
    { "\128\159\140\134\131\131\137\140\144\128", "0f00000000", "f0ffffffff" },
    { "\151\129\159\128\129\144\130\159\130\148", "f0f0000f00", "0f0ffff0ff" },
    { "\149\128\128\136\128\128\136\128\128\149", "000000000f", "fffffffff0" },
    { "\138\144\129\159\128\129\144\130\159\133", "000f0000f0", "fff0ffff0f" },
    { "\128\130\140\155\143\143\152\140\129\128", "000fff0000", "fff000ffff" },
  }
  
  local cookieW = 10
  local cookieH = 5
  local startX = math.floor((w - cookieW) / 2) + 1
  local startY = math.floor(h / 3) - 2

  for y = 1, cookieH do
    term.setCursorPos(startX, startY + y - 1)
    term.blit(table.unpack(art[y]))
  end

  -- Рисуем текст под печенькой
  local stepY = startY + cookieH + 2
  local function printCenter(text, y)
    term.setCursorPos(math.floor((w - #text) / 2) + 1, y)
    term.write(text)
  end
  
  printCenter(step1, stepY)
  printCenter(step2, stepY + 2)
  printCenter(step3, stepY + 4)
  printCenter(step4, stepY + 6)
end

drawDashboard("Отправка на GitHub...", "Ожидание...", "", "")

while true do
  local r = http.get(RUNS_URL, {
    ["Authorization"] = "Bearer " .. TOKEN,
    ["Accept"] = "application/vnd.github+json",
    ["User-Agent"] = "ComputerCraft"
  })
  
  if r then
    local data = textutils.unserializeJSON(r.readAll())
    r.close()
    local run = data and data.workflow_runs and data.workflow_runs[1]
    
    if run then
      dots = dots + 1
      if dots > 3 then dots = 1 end
      local dotStr = string.rep(".", dots)
      
      if run.status == "completed" then
        if run.conclusion ~= "success" then
          drawDashboard("[✓] Отправка на GitHub", "[!] ОШИБКА КОНВЕРТАЦИИ", "Проверьте логи на GitHub", "")
          sleep(5)
          if mon then term.redirect(oldTerm) end
          return
        end
        drawDashboard("[✓] Отправка на GitHub", "[✓] Скачивание", "[✓] Конвертация", "[✓] Готово!")
        break
      elseif run.status == "in_progress" then
        drawDashboard("[✓] Отправка на GitHub", "[>] Скачивание и конвертация" .. dotStr, "[ ] Ожидание файла", "")
      else
        drawDashboard("[✓] Отправка на GitHub", "[ ] В очереди" .. dotStr, "", "")
      end
    end
  end
  sleep(5)
end

sleep(1)

-- 4. Воспроизведение
if mode == "music" then
  local tmp = "output.dfpwm"
  if fs.exists(tmp) then fs.delete(tmp) end
  shell.run("wget", RAW_BASE .. "output.dfpwm?t=" .. os.epoch("utc"), tmp)
  if mon then term.redirect(oldTerm) end -- Возвращаем терминал
  shell.run("speaker", "play", tmp)
  return
end

-- Видео
local PLAYER_FILE = "32vid-player-mini.lua"
local VIDEO_FILE = "output.32vid"

if not fs.exists(PLAYER_FILE) then
  shell.run("wget", "https://raw.githubusercontent.com/MCJack123/sanjuuni/master/32vid-player-mini.lua", PLAYER_FILE)
end

if fs.exists(VIDEO_FILE) then fs.delete(VIDEO_FILE) end
shell.run("wget", RAW_BASE .. "output.32vid?t=" .. os.epoch("utc"), VIDEO_FILE)

if mon then
  -- Возвращаем вывод на монитор
  term.redirect(mon) 
  term.clear()
  term.setCursorPos(1, 1)
  
  -- Запускаем плеер на мониторе (32vid-player-mini умеет сам растягиваться)
  shell.run(PLAYER_FILE, VIDEO_FILE)
else
  shell.run(PLAYER_FILE, VIDEO_FILE)
end