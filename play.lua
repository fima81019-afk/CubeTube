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

-- 1. Функция расшифровки токена
local function getDecryptedToken()
  if not fs.exists("token.txt") then
    return nil, "Файл token.txt не найден!"
  end
  
  local f = fs.open("token.txt", "r")
  local hex = f.readAll():gsub("%s+", "")
  f.close()
  
  -- Переводим из HEX в байты
  local encrypted = ""
  for i = 1, #hex, 2 do
    local charCode = tonumber(hex:sub(i, i+1), 16)
    if charCode then
      encrypted = encrypted .. string.char(charCode)
    end
  end
  
  -- Расшифровываем XOR (ключ: CubeTubeSecret)
  local key = "CubeTubeSecret"
  local token = ""
  for i = 1, #encrypted do
    local charCode = bit32.bxor(string.byte(encrypted, i), string.byte(key, (i - 1) % #key + 1))
    token = token .. string.char(charCode)
  end
  
  return token
end

local TOKEN, err = getDecryptedToken()
if not TOKEN then
  print("Ошибка: " .. err)
  print("Пожалуйста, переустановите CubeTube через install.lua")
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

-- Получаем номер Issue
local issue_number = 0
local r_issue = http.get(ISSUE_URL .. "?state=open&labels=convert", {
  ["Authorization"] = "Bearer " .. TOKEN,
  ["User-Agent"] = "ComputerCraft"
})
if r_issue then
  local issues = textutils.unserializeJSON(r_issue.readAll())
  r_issue.close()
  if issues and #issues > 0 then issue_number = issues[1].number end
end

local start_time = os.time()
local pc_ready = false
local is_error = false

-- 4. Ожидание ПК и GitHub
-- Если картинка, то Actions не нужен
if mode == "image" then
  while not pc_ready do
    local r_comments = http.get(ISSUE_URL .. "/" .. issue_number .. "/comments", {
      ["Authorization"] = "Bearer " .. TOKEN,
      ["User-Agent"] = "ComputerCraft"
    })
    if r_comments then
      local comments = textutils.unserializeJSON(r_comments.readAll())
      r_comments.close()
      if comments then
        for _, c in ipairs(comments) do
          if string.find(c.body, "STATUS: UPLOADED") then pc_ready = true break
          elseif string.find(c.body, "STATUS: ERROR") then is_error = true break end
        end
      end
    end
    sleep(3)
  end
else
  -- Видео или Музыка
  while not is_error and not pc_ready do
    local r_comments = http.get(ISSUE_URL .. "/" .. issue_number .. "/comments", {
      ["Authorization"] = "Bearer " .. TOKEN,
      ["User-Agent"] = "ComputerCraft"
    })
    if r_comments then
      local comments = textutils.unserializeJSON(r_comments.readAll())
      r_comments.close()
      if comments then
        for _, c in ipairs(comments) do
          if string.find(c.body, "STATUS: UPLOADED") then pc_ready = true break
          elseif string.find(c.body, "STATUS: ERROR") then is_error = true break end
        end
      end
    end
    sleep(5)
  end

  if not is_error then
    setStatus("WAIT_GIT")
    local valid_run = nil
    while not is_error and not valid_run do
      local r = http.get(RUNS_URL .. "?per_page=5", {
        ["Authorization"] = "Bearer " .. TOKEN,
        ["Accept"] = "application/vnd.github+json",
        ["User-Agent"] = "ComputerCraft"
      })
      if r then
        local data = textutils.unserializeJSON(r.readAll())
        r.close()
        local runs = data and data.workflow_runs
        if runs then
          for _, run in ipairs(runs) do
            if run.created_at then
              local year, month, day, hour, min, sec = run.created_at:match("(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)")
              if year then
                local run_time = os.time({year=tonumber(year), month=tonumber(month), day=tonumber(day), hour=tonumber(hour), min=tonumber(min), sec=tonumber(sec)})
                if run_time >= start_time - 5 then valid_run = run break end
              end
            end
          end
        end
      end
      sleep(5)
    end

    -- Ждем завершения run
    while not is_error and valid_run do
      local r = http.get(RUNS_URL .. "/" .. valid_run.id, {
        ["Authorization"] = "Bearer " .. TOKEN,
        ["Accept"] = "application/vnd.github+json",
        ["User-Agent"] = "ComputerCraft"
      })
      if r then
        local run = textutils.unserializeJSON(r.readAll())
        r.close()
        if run.status == "completed" then
          if run.conclusion ~= "success" then is_error = true else break end
        end
      end
      sleep(5)
    end
  end
end

-- 5. Завершение и скачивание
if is_error then
  setStatus("ERROR")
  if peripheral.find("monitor") then
    term.redirect(peripheral.find("monitor"))
    print("\nНажмите Enter для выхода...")
    read()
  end
  os.sleep(1)
  term.restore()
  return
end

-- Скачиваем файлы (пока GUI еще на экране)
if mode == "image" then
  if fs.exists("output.image") then fs.delete("output.image") end
  shell.run("wget", RAW_BASE .. "output.image?t=" .. os.epoch("utc"), "output.image")
elseif mode == "music" then
  if fs.exists("output.dfpwm") then fs.delete("output.dfpwm") end
  shell.run("wget", RAW_BASE .. "output.dfpwm?t=" .. os.epoch("utc"), "output.dfpwm")
else
  if fs.exists("output.32vid") then fs.delete("output.32vid") end
  shell.run("wget", RAW_BASE .. "output.32vid?t=" .. os.epoch("utc"), "output.32vid")
end

setStatus("DONE") -- Отправляем сигнал GUI, чтобы он закрылся
sleep(1) -- Даем GUI время закрыться

-- 6. Воспроизведение (уже без GUI)
local mon = peripheral.find("monitor")
if mode == "image" then
  if mon then
    term.redirect(mon); term.clear(); term.setCursorPos(1, 1); shell.run("paint", "output.image"); term.restore()
  else
    shell.run("paint", "output.image")
  end
elseif mode == "music" then
  shell.run("speaker", "play", "output.dfpwm")
else
  local PLAYER_FILE = "32vid-player-mini.lua"
  if not fs.exists(PLAYER_FILE) then
    shell.run("wget", "https://raw.githubusercontent.com/MCJack123/sanjuuni/master/32vid-player-mini.lua", PLAYER_FILE)
  end
  if mon then
    term.redirect(mon); term.setBackgroundColor(colors.black); term.clear(); term.setCursorPos(1, 1); shell.run(PLAYER_FILE, "output.32vid"); term.restore()
  else
    shell.run(PLAYER_FILE, "output.32vid")
  end
end
