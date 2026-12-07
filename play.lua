local RELAY_URL = "https://cubetube-relay.твой-ник.workers.dev"
local RELAY_SECRET = "CubeTubeSecret123" -- Тот пароль, что придумал
local ISSUE_URL = "https://api.github.com/repos/fima81019-afk/CubeTube/issues"

-- ... твой код проверки аргументов ...

-- Отправка на Worker
local body = textutils.serializeJSON({
    mode = mode,
    url = url,
    aspect = aspect
})

local res, err = http.post(RELAY_URL .. "?secret=" .. RELAY_SECRET, body, {
    ["Content-Type"] = "application/json",
    ["User-Agent"] = "ComputerCraft"
})

-- ... дальше проверка кода ответа (должен быть 200) ...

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