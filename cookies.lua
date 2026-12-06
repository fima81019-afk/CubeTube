-- Очистка экрана
term.clear()
term.setCursorPos(1, 1)

-- Ваш массив с печеньем (символы + цвет фона + цвет текста)
-- Я немного адаптировал цвета (оранжевый для печенья, коричневый для крошек)
local art = {
  { "\128\159\140\134\131\131\137\140\144\128", "0e00000000", "f0ffffffff" },
  { "\151\129\159\128\129\144\130\159\130\148", "f0f0000f00", "0f0ffff0ff" },
  { "\149\128\128\136\128\128\136\128\128\149", "000000000f", "fffffffff0" },
  { "\138\144\129\159\128\129\144\130\159\133", "000f0000f0", "fff0ffff0f" },
  { "\128\130\140\155\143\143\152\140\129\128", "000fff0000", "fff000ffff" },
}

-- Определяем размер экрана
local w, h = term.getSize()

-- Размеры картинки (высота = 5 строк, ширина = 10 пикселей)
local artWidth = 10
local artHeight = #art

-- Вычисляем позицию для центрирования
local startX = math.floor((w - artWidth) / 2) + 1
local startY = math.floor((h - artHeight) / 2) + 1

-- Функция для конвертации hex-цвета (0-f) в цвет Computercraft
local function hexToColor(hexChar)
    if hexChar == "0" then return colors.black
    elseif hexChar == "1" then return colors.blue
    elseif hexChar == "2" then return colors.green
    elseif hexChar == "3" then return colors.cyan
    elseif hexChar == "4" then return colors.red
    elseif hexChar == "5" then return colors.purple
    elseif hexChar == "6" then return colors.orange -- 6 обычно оранжевый
    elseif hexChar == "7" then return colors.lightGray
    elseif hexChar == "8" then return colors.gray
    elseif hexChar == "9" then return colors.lightBlue
    elseif hexChar == "a" then return colors.lime
    elseif hexChar == "b" then return colors.cyan
    elseif hexChar == "c" then return colors.red
    elseif hexChar == "d" then return colors.pink
    elseif hexChar == "e" then return colors.yellow
    elseif hexChar == "f" then return colors.white
    else return colors.white end
end

-- Рисуем
for y = 1, artHeight do
    local row = art[y]
    local chars = row[1]
    local bgStr = row[2]
    local fgStr = row[3]
    
    term.setCursorPos(startX, startY + y - 1)
    
    for x = 1, artWidth do
        local char = chars:sub(x, x)
        local bgHex = bgStr:sub(x, x)
        local fgHex = fgStr:sub(x, x)
        
        -- Устанавливаем цвета для текущего пикселя
        term.setBackgroundColor(hexToColor(bgHex))
        term.setTextColor(hexToColor(fgHex))
        
        -- Рисуем символ
        term.write(char)
    end
end

-- Сброс цветов после отрисовки
term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.setCursorPos(1, h)