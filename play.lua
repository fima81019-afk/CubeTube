-- === ПУБЛИЧНЫЕ НАСТРОЙКИ РЕПОЗИТОРИЯ ===
local USER = "fima81019-afk"
local REPO = "cc-media"
local BRANCH = "main"
-- ========================================

local API_BASE = "https://api.github.com"
local RAW_BASE = "https://raw.githubusercontent.com/" .. USER .. "/" .. REPO .. "/" .. BRANCH .. "/"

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

-- 1. Токен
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

-- 2. Запуск workflow
print("Отправка ссылки на конвертацию...")
local dispatchUrl = API_BASE .. "/repos/" .. USER .. "/" .. REPO .. "/actions/workflows/convert.yml/dispatches"
local body = textutils.serializeJSON({
  ref = BRANCH,
  inputs = { url = url, mode = mode, aspect = aspect }
})

local res, err, errRes = http.post(dispatchUrl, body, {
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
  print("GitHub вернул код " .. code .. " (ожидался 204).")
  print("Проверьте токен (scope: repo + workflow) и удалите token.txt, чтобы ввести заново.")
  return
end

-- 3. Ждём завершения
print("Конвертация на сервере GitHub...")
sleep(15)
local runsUrl = API_BASE .. "/repos/" .. USER .. "/" .. REPO .. "/actions/runs?per_page=1&branch=" .. BRANCH

while true do
  local r = http.get(runsUrl, {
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
        print("\nОшибка конвертации на сервере! Conclusion: " .. tostring(run.conclusion))
        print("Откройте " .. run.html_url)
        return
      end
      break
    end
  end
  write(".")
  sleep(5)
end

print("\nГотово! Запуск...")

-- 4. Воспроизведение
if mode == "music" then
  local tmp = "output.dfpwm"
  if fs.exists(tmp) then fs.delete(tmp) end
  shell.run("wget", RAW_BASE .. "output.dfpwm?t=" .. os.epoch("utc"), tmp)
  shell.run("speaker", "play", tmp)
  return
end

-- Видео
local PLAYER_FILE = "32vid-player.lua"
local VIDEO_FILE = "output.32vid"

if not fs.exists(PLAYER_FILE) then
  -- Замените URL ниже на актуальный плеер .32vid для CC:Tweaked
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