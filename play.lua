-- play.lua
local RELAY_URL = "https://cubetube-relay.bibab10ws.workers.dev" -- ССЫЛКА ИЗ CLOUDFLARE
local RELAY_SECRET = "CubeTubeSecret123" -- ТВОЙ ПАРОЛЬ

local ISSUE_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/issues"
local RAW_BASE = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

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

-- 1. Объявляем setStatus ДО того, как будем его использовать!
local function setStatus(s)
  local f = fs.open("status.txt", "w")
  f.write(s)
  f.close()
end

setStatus("WAIT_PC")
if peripheral.find("monitor") then shell.run("bg", "gui.lua") end

-- 2. Отправляем задачу на Cloudflare Worker
print("Отправка задачи на сервер...")
local body = textutils.serializeJSON({
  mode = mode,
  url = url,
  aspect = aspect
})

local res, err = http.post(RELAY_URL .. "?secret=" .. RELAY_SECRET, body, {
  ["Content-Type"] = "application/json",
  ["User-Agent"] = "ComputerCraft"
})

-- 3. Обрабатываем ответ
if not res then
  print("Ошибка сети: " .. tostring(err))
  setStatus("ERROR")
  return
end

local code = 0
pcall(function() code = res.getResponseCode(); res.close() end)

if code ~= 200 then
  print("Ошибка сервера! Код: " .. code)
  setStatus("ERROR")
  return
end

print("Задача успешно отправлена!")
sleep(2)

-- 4. Ожидание ПК и GitHub
local issue_number = 0
-- (ВНИМАНИЕ: Для чтения комментариев Issue нам всё еще нужен токен, но мы можем использовать тот, который выдает Cloudflare, или просто ждать появления файла. Если ты убрал токены из игры, этот блок надо переписать на проверку ссылки).
-- Если ты оставил чтение Issue через токен, вставь его сюда:
local TOKEN = "ТВОЙ_ТОКЕН_ДЛЯ_ЧТЕНИЯ_ИЛИ_ОСТАВЬ_ПУСТЫМ"