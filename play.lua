-- === ПУБЛИЧНЫЕ НАСТРОЙКИ РЕПОЗИТОРИЯ ===
local API_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/workflows/convert.yml/dispatches"
local ISSUE_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/issues"
local RUNS_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/runs?per_page=1"
local RAW_BASE = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"
-- ========================================

local args = { ... }
local mode = args[1]
local url = args[2]
local aspect = args[3] or "4x3"

if (mode ~= "video" and mode ~= "music" and mode ~= "image") or not url then
  print("Использование:")
  print("  play video <ссылка> [3x3]")
  print("  play music <ссылка>")
  print("  play image <имя_файла>")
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

-- 2. Создаем Issue для ПК
print("Отправка задачи на ПК (через GitHub)...")
local body = textutils.serializeJSON({
  title = "Task: " .. mode .. " " .. aspect,
  body = "URL: " .. url .. " | MODE: " .. mode .. " | ASPECT: " .. aspect,
  labels = {"convert"}
})

local res, err = http.post(ISSUE_URL, body, {
  ["Authorization"] = "Bearer " .. TOKEN,
  ["Accept"] = "application/vnd.github+json",
  ["User-Agent"] = "ComputerCraft"
})

if not res then
  print("Ошибка сети: " .. tostring(err))
  return
end

local code = 0
pcall(function()
  code = res.getResponseCode()
  res.close()
end)

if code ~= 201 then
  print("Ошибка создания задачи! Код: " .. code)
  return
end

-- Получаем номер созданного Issue (самый свежий)
local issue_number = 0
local r_issue = http.get(ISSUE_URL .. "?state=open&labels=convert", {
  ["Authorization"] = "Bearer " .. TOKEN,
  ["User-Agent"] = "ComputerCraft"
})
if r_issue then
  local issues = textutils.unserializeJSON(r_issue.readAll())
  r_issue.close()
  if issues and #issues > 0 then
    issue_number = issues[1].number
  end
end

-- 3. Дашборд
local mon = peripheral.find("monitor")
local oldTerm = term.current()

if mon then
  mon.setTextScale(0.5)
  term.redirect(mon)
end

local dots = 0

local function drawScreen(isError, step1, step2, step3, step4)
  if isError then
    term.setBackgroundColor(colors.red)
    term.setTextColor(colors.white)
  else
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
  end
  
  term.clear()
  local w, h = term.getSize()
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

drawScreen(false, "Ожидание ПК...", "Скачивание...", "", "")

local pc_ready = false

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
    
    dots = dots + 1
    if dots > 3 then dots = 1 end
    local dotStr = string.rep(".", dots)
    
    if not pc_ready then
      -- Ждем комментарий от ПК
      local r_comments = http.get(ISSUE_URL .. "/" .. issue_number .. "/comments", {
        ["Authorization"] = "Bearer " .. TOKEN,
        ["User-Agent"] = "ComputerCraft"
      })
      if r_comments then
        local comments = textutils.unserializeJSON(r_comments.readAll())
        r_comments.close()
        if comments then
          for _, c in ipairs(comments) do
            if string.find(c.body, "STATUS: UPLOADED") then
              pc_ready = true
              break
            elseif string.find(c.body, "STATUS: ERROR") then
              drawScreen(true, "[!] ОШИБКА НА ПК", "Проверьте лог bridge.py", "", "")
              sleep(5)
              if mon then term.redirect(oldTerm) end
              return
            end
          end
        end
      end
      drawScreen(false, "[>] ПК скачивает" .. dotStr, "[ ] Загрузка на сервер", "", "")
    else
      -- ПК закончил, ждем GitHub Actions
      if run then
        if run.status == "completed" then
          if run.conclusion ~= "success" then
            drawScreen(true, "[!] ОШИБКА КОНВЕРТАЦИИ", "Проверьте логи Actions", "", "")
            sleep(3)
            if mon then term.redirect(oldTerm) end
            return
          end
          drawScreen(false, "[✓] ПК скачал", "[✓] Загрузка", "[✓] Конвертация", "[✓] Готово!")
          break
        elseif run.status == "in_progress" then
          drawScreen(false, "[✓] ПК скачал", "[>] Конвертация" .. dotStr, "", "")
        else
          drawScreen(false, "[✓] ПК скачал", "[>] GitHub Actions" .. dotStr, "", "")
        end
      end
    end
  end
  sleep(5)
end

sleep(1)

-- 4. Воспроизведение
if mode == "image" then
  local image_file = "output.image"
  if fs.exists(image_file) then fs.delete(image_file) end
  shell.run("wget", RAW_BASE .. "output.image?t=" .. os.epoch("utc"), image_file)
  
  if mon then
    term.redirect(mon)
    term.clear()
    term.setCursorPos(1, 1)
    shell.run("paint", image_file)
    term.redirect(oldTerm)
  else
    shell.run("paint", image_file)
  end
  return
end

if mode == "music" then
  local tmp = "output.dfpwm"
  if fs.exists(tmp) then fs.delete(tmp) end
  shell.run("wget", RAW_BASE .. "output.dfpwm?t=" .. os.epoch("utc"), tmp)
  if mon then term.redirect(oldTerm) end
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
  term.redirect(mon) 
  term.setBackgroundColor(colors.black)
  term.setTextColor(colors.white)
  term.clear()
  term.setCursorPos(1, 1)
  shell.run(PLAYER_FILE, VIDEO_FILE)
else
  shell.run(PLAYER_FILE, VIDEO_FILE)
end