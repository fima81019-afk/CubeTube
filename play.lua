-- play.lua
local API_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/workflows/auth.yml/dispatches"
local ISSUE_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/issues"
local RAW_BASE = "https://raw.githubusercontent.com/fima81019-afk/CubeTube/main/"

-- ВСТАВЬ СЮДА СВОЙ ЗАШИФРОВАННЫЙ ТОКЕН (из скрипта выше)
local ENC_TOKEN = "JB0SOmJFFVQqFBo/Nx4nPQFwSnB2MQ0nAg43GwEXViY/AkQCISsFBA=="

local args = { ... }
local mode = args[1]
local url = args[2]
local aspect = args[3] or "4x3"

if (mode ~= "video" and mode ~= "music" and mode ~= "image") or not url then
  print("Использование: play video/music/image <ссылка>")
  return
end

local function setStatus(s)
  local f = fs.open("status.txt", "w")
  f.write(s)
  f.close()
end

setStatus("WAIT_PC")
if peripheral.find("monitor") then shell.run("bg", "gui.lua") end

-- 3. Отправляем задачу и зашифрованный токен в GitHub Action
print("Отправка задачи (шифрование)...")
local body = textutils.serializeJSON({
  event_type = "play_task",
  client_payload = {
    enc_token = ENC_TOKEN,
    mode = mode,
    url = url,
    aspect = aspect
  }
})

local res, err = http.post(API_URL, body, {
  ["Accept"] = "application/vnd.github+json",
  ["User-Agent"] = "ComputerCraft"
})

if not res then
  print("Ошибка сети: " .. tostring(err))
  setStatus("ERROR")
  return
end
local code = 0
pcall(function() code = res.getResponseCode(); res.close() end)

if code ~= 204 then
  print("Ошибка отправки: " .. code)
  setStatus("ERROR")
  return
end

-- 4. Ждем, пока ПК загрузит файлы
local start_time = os.time()
local pc_ready = false
local is_error = false

-- Дальше идет твой старый код ожидания статуса "STATUS: UPLOADED"
-- (он не меняется, оставь как было)