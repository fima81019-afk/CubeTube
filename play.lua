-- === ПУБЛИЧНЫЕ НАСТРОЙКИ РЕПОЗИТОРИЯ ===
-- Прямые ссылки, чтобы ничего не склеивалось неправильно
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
print("Отправка ссылки на конвертацию...")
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

-- 3. Ждём готовности файла
print("Конвертация на сервере GitHub...")
sleep(15)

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
    if run and run.status == "completed" then
      if run.conclusion ~= "success" then
        print("\nОшибка при конвертации на сервере! Статус: " .. tostring(run.conclusion))
        print("Ссылка на лог: " .. tostring(run.html_url))
        return
      end
      break
    end
  end
  write(".")
  sleep(5)
end

print("\nГотово! Запуск...")

if mode == "music" then
  local tmp = "output.dfpwm"
  if fs.exists(tmp) then fs.delete(tmp) end
  shell.run("wget", RAW_BASE .. "output.dfpwm?t=" .. os.epoch("utc"), tmp)
  shell.run("speaker", "play", tmp)
  return
end

-- 4. Видео
local PLAYER_FILE = "32vid-player.lua"
local VIDEO_FILE = "output.32vid"

if not fs.exists(PLAYER_FILE) then
  -- Ссылка на скачивание плеера (если он у тебя лежит в CubeTube, замени ссылку на RAW_BASE .. "32vid-player.lua")
  shell.run("wget", "https://raw.githubusercontent.com/MC-32vid/32vid-player/main/32vid-player.lua", PLAYER_FILE)
end

if fs.exists(VIDEO_FILE) then fs.delete(VIDEO_FILE) end
shell.run("wget", RAW_BASE .. "output.32vid?t=" .. os.epoch("utc"), VIDEO_FILE)

local mon = peripheral.find("monitor")
if mon then
  mon.setTextScale(0.5)
  mon.setBackgroundColor(colors.black)
  mon.clear()
  local mw, mh = mon.getSize()
  local targetTerm = mon

  if aspect == "3x3" then
    local winW = math.floor(mw * 0.75)
    local startX = math.floor((mw - winW) / 2) + 1
    targetTerm = window.create(mon, startX, 1, winW, mh)
  end

  local oldTerm = term.redirect(targetTerm)
  shell.run(PLAYER_FILE, VIDEO_FILE)
  term.redirect(oldTerm)
else
  shell.run(PLAYER_FILE, VIDEO_FILE)
end