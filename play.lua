-- play.lua
local API_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/workflows/convert.yml/dispatches"
local ISSUE_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/issues"
local RUNS_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/actions/runs"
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

-- 1. Читаем токен из файла
local TOKEN = ""
if fs.exists("token.txt") then
  local f = fs.open("token.txt", "r")
  TOKEN = f.readAll():gsub("%s+", "")
  f.close()
else
  print("Ошибка: token.txt не найден! Переустановите CubeTube.")
  return
end

-- 2. Функция записи статуса для GUI
local function setStatus(s)
  local f = fs.open("status.txt", "w")
  f.write(s)
  f.close()
end

setStatus("WAIT_PC")

-- Запускаем GUI в отдельном процессе
if peripheral.find("monitor") then
  shell.run("bg", "gui.lua")
end

-- 3. Создаем Issue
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
  setStatus("ERROR")
  return
end
local code = 0
pcall(function() code = res.getResponseCode(); res.close() end)

if code ~= 201 then
  print("Ошибка создания задачи! Код: " .. code)
  setStatus("ERROR")
  return
end

-- Дальше идет твой старый код ожидания ПК и GitHub (без изменений)
-- ...