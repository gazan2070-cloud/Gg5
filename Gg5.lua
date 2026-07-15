-- ============================================
-- RYZEN TELEPORT CUBE v5.0 (MOBILE FRIENDLY)
-- СУПЕР ЭКСПЕРТ - ПОЛНЫЙ КОНТРОЛЬ
-- КУБ НА ВЫСОТЕ 300 - 10 СЕК СТРОЙКА
-- ВСЕ ТЭПАЮТСЯ ВНУТРЬ - НЕ МОГУТ ВЫЙТИ
-- ============================================

-- ОТКЛЮЧАЕМ СТАНДАРТНЫЕ ОГРАНИЧЕНИЯ
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

-- ЗАЩИТА ОТ ОШИБОК
local function safeCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("Ошибка: " .. tostring(result))
    end
    return result
end

-- СОЗДАЁМ GUI ДЛЯ ТЕЛЕФОНА (КОМПАКТНЫЙ)
local gui = Instance.new("ScreenGui")
gui.Name = "RyzenCubeMobile"
gui.Parent = player:WaitForChild("PlayerGui")
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ОСНОВНЫЕ ПЕРЕМЕННЫЕ
local cube = nil
local walls = {}
local isBuilding = false
local isReady = false
local buildTime = 10
local teleportingAll = false
local playersTrapped = false

-- ===== КОМПАКТНОЕ МЕНЮ ДЛЯ ТЕЛЕФОНА =====
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 300)
mainFrame.Position = UDim2.new(0.5, -100, 0.5, -150)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 35)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(0, 255, 200)
mainFrame.ClipsDescendants = true
mainFrame.Parent = gui

-- ЗАГОЛОВОК
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
title.BackgroundTransparency = 0.7
title.Text = "🌀 TELEPORT CUBE"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- СТАТУС
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -10, 0, 20)
status.Position = UDim2.new(0, 5, 0, 30)
status.BackgroundTransparency = 1
status.Text = "⚡ Готов"
status.TextColor3 = Color3.fromRGB(0, 255, 100)
status.TextScaled = true
status.Font = Enum.Font.Gotham
status.Parent = mainFrame

-- ПРОГРЕСС
local progressBar = Instance.new("Frame")
progressBar.Size = UDim2.new(0.9, 0, 0, 15)
progressBar.Position = UDim2.new(0.05, 0, 0, 55)
progressBar.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
progressBar.BorderSizePixel = 1
progressBar.Parent = mainFrame

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
progressFill.Parent = progressBar

local progressText = Instance.new("TextLabel")
progressText.Size = UDim2.new(1, 0, 1, 0)
progressText.BackgroundTransparency = 1
progressText.Text = ""
progressText.TextColor3 = Color3.fromRGB(255, 255, 255)
progressText.TextScaled = true
progressText.Font = Enum.Font.Gotham
progressText.Parent = progressBar

-- КНОПКА ПОСТРОИТЬ
local buildBtn = Instance.new("TextButton")
buildBtn.Size = UDim2.new(0.9, 0, 0, 30)
buildBtn.Position = UDim2.new(0.05, 0, 0, 80)
buildBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
buildBtn.BackgroundTransparency = 0.2
buildBtn.BorderSizePixel = 1
buildBtn.Text = "🔨 СТРОИТЬ (10с)"
buildBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
buildBtn.TextScaled = true
buildBtn.Font = Enum.Font.GothamBold
buildBtn.Parent = mainFrame

-- КНОПКА ТЭПНУТЬ
local teleportBtn = Instance.new("TextButton")
teleportBtn.Size = UDim2.new(0.9, 0, 0, 30)
teleportBtn.Position = UDim2.new(0.05, 0, 0, 115)
teleportBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 150)
teleportBtn.BackgroundTransparency = 0.2
teleportBtn.BorderSizePixel = 1
teleportBtn.Text = "🌀 ТЭПНУТЬ ВСЕХ"
teleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
teleportBtn.TextScaled = true
teleportBtn.Font = Enum.Font.GothamBold
teleportBtn.Visible = false
teleportBtn.Parent = mainFrame

-- КНОПКА ЗАПЕРЕТЬ (ЧТОБЫ НЕ ВЫХОДИЛИ)
local lockBtn = Instance.new("TextButton")
lockBtn.Size = UDim2.new(0.9, 0, 0, 30)
lockBtn.Position = UDim2.new(0.05, 0, 0, 150)
lockBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
lockBtn.BackgroundTransparency = 0.2
lockBtn.BorderSizePixel = 1
lockBtn.Text = "🔒 ЗАПЕРЕТЬ ВСЕХ"
lockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
lockBtn.TextScaled = true
lockBtn.Font = Enum.Font.GothamBold
lockBtn.Visible = false
lockBtn.Parent = mainFrame

-- КНОПКА ВЕРНУТЬ
local returnBtn = Instance.new("TextButton")
returnBtn.Size = UDim2.new(0.9, 0, 0, 30)
returnBtn.Position = UDim2.new(0.05, 0, 0, 185)
returnBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
returnBtn.BackgroundTransparency = 0.2
returnBtn.BorderSizePixel = 1
returnBtn.Text = "↩️ ВЕРНУТЬ ВСЕХ"
returnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
returnBtn.TextScaled = true
returnBtn.Font = Enum.Font.GothamBold
returnBtn.Visible = false
returnBtn.Parent = mainFrame

-- КНОПКА ПОВТОРНОГО ТЭПА
local retryTeleportBtn = Instance.new("TextButton")
retryTeleportBtn.Size = UDim2.new(0.9, 0, 0, 30)
retryTeleportBtn.Position = UDim2.new(0.05, 0, 0, 220)
retryTeleportBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
retryTeleportBtn.BackgroundTransparency = 0.2
retryTeleportBtn.BorderSizePixel = 1
retryTeleportBtn.Text = "🔄 ТЭПНУТЬ ЕЩЁ РАЗ"
retryTeleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
retryTeleportBtn.TextScaled = true
retryTeleportBtn.Font = Enum.Font.GothamBold
retryTeleportBtn.Visible = false
retryTeleportBtn.Parent = mainFrame

-- КНОПКА ЗАКРЫТЬ
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.Position = UDim2.new(1, -22, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
closeBtn.BackgroundTransparency = 0.3
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = mainFrame

-- КНОПКА ПОКАЗАТЬ МЕНЮ (КОГДА ЗАКРЫТО)
local showBtn = Instance.new("TextButton")
showBtn.Size = UDim2.new(0, 50, 0, 50)
showBtn.Position = UDim2.new(1, -60, 0, 10)
showBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
showBtn.BackgroundTransparency = 0.3
showBtn.BorderSizePixel = 2
showBtn.Text = "🌀"
showBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
showBtn.TextScaled = true
showBtn.Font = Enum.Font.GothamBold
showBtn.Visible = false
showBtn.Parent = gui

-- ЗАКРЫТИЕ/ОТКРЫТИЕ МЕНЮ
closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    showBtn.Visible = true
end)

showBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = true
    showBtn.Visible = false
end)

-- ===== ФУНКЦИЯ СОЗДАНИЯ КУБА =====
local function createCubeWalls()
    -- Удаляем старые стены
    for _, wall in pairs(walls) do
        safeCall(wall.Destroy, wall)
    end
    walls = {}
    
    local cubePos = Vector3.new(0, 300, 0)
    local size = 400
    
    -- Создаём 6 стен куба (полностью непрозрачные)
    local wallConfigs = {
        {pos = Vector3.new(0, 0, size/2), size = Vector3.new(size, size, 10), color = Color3.fromRGB(0, 255, 200)},
        {pos = Vector3.new(0, 0, -size/2), size = Vector3.new(size, size, 10), color = Color3.fromRGB(0, 255, 200)},
        {pos = Vector3.new(size/2, 0, 0), size = Vector3.new(10, size, size), color = Color3.fromRGB(0, 255, 200)},
        {pos = Vector3.new(-size/2, 0, 0), size = Vector3.new(10, size, size), color = Color3.fromRGB(0, 255, 200)},
        {pos = Vector3.new(0, size/2, 0), size = Vector3.new(size, 10, size), color = Color3.fromRGB(0, 255, 200)},
        {pos = Vector3.new(0, -size/2, 0), size = Vector3.new(size, 10, size), color = Color3.fromRGB(0, 255, 200)}
    }
    
    for _, config in pairs(wallConfigs) do
        local wall = Instance.new("Part")
        wall.Size = config.size
        wall.Position = cubePos + config.pos
        wall.Anchored = true
        wall.CanCollide = true
        wall.Transparency = 0.1 -- ПОЧТИ НЕПРОЗРАЧНЫЙ
        wall.Color = config.color
        wall.Material = Enum.Material.Neon
        wall.Name = "CubeWall"
        wall.Parent = workspace
        table.insert(walls, wall)
    end
    
    -- Основная часть куба (пол)
    cube = Instance.new("Part")
    cube.Size = Vector3.new(size-20, 5, size-20)
    cube.Position = cubePos - Vector3.new(0, size/2-5, 0)
    cube.Anchored = true
    cube.CanCollide = true
    cube.Transparency = 0.2
    cube.Color = Color3.fromRGB(0, 255, 200)
    cube.Material = Enum.Material.Neon
    cube.Name = "TeleportCubeFloor"
    cube.Parent = workspace
end

-- ===== ФУНКЦИЯ ПОСТРОЙКИ =====
local function buildCube()
    if isBuilding then return end
    if isReady then
        status.Text = "✅ Уже построен"
        return
    end
    
    isBuilding = true
    buildBtn.Visible = false
    status.Text = "🔨 Строим..."
    status.TextColor3 = Color3.fromRGB(255, 255, 0)
    
    -- Создаём стены сразу но маленькие
    createCubeWalls()
    
    -- Анимация строительства
    local startTime = tick()
    while tick() - startTime < buildTime do
        local elapsed = tick() - startTime
        local progress = math.min(elapsed / buildTime, 1)
        
        progressFill.Size = UDim2.new(progress, 0, 1, 0)
        progressText.Text = math.floor(progress * 100) .. "%"
        
        -- Увеличиваем прозрачность от 1 до 0.1
        for _, wall in pairs(walls) do
            wall.Transparency = 1 - progress * 0.9
        end
        
        task.wait(0.1)
    end
    
    -- Финальное состояние
    for _, wall in pairs(walls) do
        wall.Transparency = 0.1
    end
    
    isBuilding = false
    isReady = true
    
    status.Text = "✅ ГОТОВО!"
    status.TextColor3 = Color3.fromRGB(0, 255, 0)
    progressFill.Size = UDim2.new(1, 0, 1, 0)
    progressText.Text = "100%"
    
    teleportBtn.Visible = true
    lockBtn.Visible = true
    returnBtn.Visible = true
    retryTeleportBtn.Visible = true
end

-- ===== ФУНКЦИЯ ТЕЛЕПОРТАЦИИ ВСЕХ =====
local function teleportAllToCube()
    if not isReady then
        status.Text = "❌ Нет куба!"
        return
    end
    
    if teleportingAll then return end
    
    teleportingAll = true
    status.Text = "🌀 Тэпаем всех..."
    status.TextColor3 = Color3.fromRGB(255, 200, 0)
    
    local cubePos = Vector3.new(0, 300, 0)
    local players = game.Players:GetPlayers()
    local count = 0
    
    -- Телепортируем каждого игрока
    for _, target in pairs(players) do
        safeCall(function()
            if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                local root = target.Character.HumanoidRootPart
                
                -- Случайная позиция внутри куба
                local randX = math.random(-150, 150)
                local randY = math.random(-150, 150)
                local randZ = math.random(-150, 150)
                
                -- Телепортация
                root.CFrame = CFrame.new(
                    cubePos.X + randX,
                    cubePos.Y + randY,
                    cubePos.Z + randZ
                )
                
                -- Обнуляем скорость
                local bodyVelocity = root:FindFirstChild("BodyVelocity")
                if bodyVelocity then
                    bodyVelocity:Destroy()
                end
                
                count = count + 1
            end
        end)
        task.wait(0.02)
    end
    
    teleportingAll = false
    status.Text = "✅ " .. count .. " в кубе!"
    status.TextColor3 = Color3.fromRGB(0, 255, 0)
    playersTrapped = true
    
    -- Эффекты
    for i = 1, 15 do
        local fx = Instance.new("Part")
        fx.Size = Vector3.new(5, 5, 5)
        fx.Position = cubePos + Vector3.new(math.random(-200, 200), math.random(-200, 200), math.random(-200, 200))
        fx.Anchored = true
        fx.CanCollide = false
        fx.Transparency = 0.5
        fx.Color = Color3.fromRGB(0, 255, 255)
        fx.Material = Enum.Material.Neon
        fx.Parent = workspace
        game:GetService("Debris"):AddItem(fx, 2)
    end
end

-- ===== ФУНКЦИЯ ЗАПИРАНИЯ (АНТИ-ВЫХОД) =====
local function lockPlayersInside()
    if not isReady then return end
    
    status.Text = "🔒 Запираем..."
    playersTrapped = true
    
    -- Создаём невидимые стены вокруг каждого игрока
    while playersTrapped do
        for _, target in pairs(game.Players:GetPlayers()) do
            safeCall(function()
                if target ~= player and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                    local root = target.Character.HumanoidRootPart
                    local cubePos = Vector3.new(0, 300, 0)
                    
                    -- Если игрок пытается выйти за пределы куба
                    if (root.Position - cubePos).Magnitude > 180 then
                        -- Возвращаем обратно в центр
                        root.CFrame = CFrame.new(
                            cubePos.X + math.random(-100, 100),
                            cubePos.Y + math.random(-100, 100),
                            cubePos.Z + math.random(-100, 100)
                        )
                    end
                end
            end)
        end
        task.wait(0.5)
    end
end

-- ===== ФУНКЦИЯ ВОЗВРАТА ВСЕХ =====
local function returnAllPlayers()
    if not isReady then return end
    
    status.Text = "↩️ Возвращаем..."
    status.TextColor3 = Color3.fromRGB(0, 255, 200)
    
    -- Точка возврата (спавн)
    local spawnPoint = Vector3.new(0, 20, 0) -- Измени на свой спавн
    
    local players = game.Players:GetPlayers()
    local count = 0
    
    for _, target in pairs(players) do
        safeCall(function()
            if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                local root = target.Character.HumanoidRootPart
                root.CFrame = CFrame.new(
                    spawnPoint.X + math.random(-10, 10),
                    spawnPoint.Y,
                    spawnPoint.Z + math.random(-10, 10)
                )
                count = count + 1
            end
        end)
        task.wait(0.02)
    end
    
    playersTrapped = false
    status.Text = "✅ " .. count .. " возвращены"
    status.TextColor3 = Color3.fromRGB(0, 255, 0)
end

-- ===== НАЗНАЧЕНИЕ КНОПОК =====
buildBtn.MouseButton1Click:Connect(buildCube)
teleportBtn.MouseButton1Click:Connect(teleportAllToCube)
lockBtn.MouseButton1Click:Connect(function()
    lockPlayersInside()
    status.Text = "🔒 ЗАПЕРТЫ!"
end)
returnBtn.MouseButton1Click:Connect(returnAllPlayers)
retryTeleportBtn.MouseButton1Click:Connect(function()
    teleportingAll = false
    teleportAllToCube()
end)

-- ===== ПЕРЕТАСКИВАНИЕ ДЛЯ ТЕЛЕФОНА =====
local dragToggle = false
local dragStart = nil
local startPos = nil

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragToggle = true
        dragStart = input.Position
        startPos = mainFrame.Position
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragToggle = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

mainFrame.InputEnded:Connect(function(input)
    dragToggle = false
end)

mainFrame.InputChanged:Connect(function(input)
    if dragToggle and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ===== АНИМАЦИЯ НЕОНА =====
game:GetService("RunService").Heartbeat:Connect(function()
    if isReady and walls[1] then
        local time = tick()
        for i, wall in pairs(walls) do
            local hue = (time + i * 0.5) % 3
            wall.Color = Color3.fromRGB(
                0,
                200 + math.sin(hue * math.pi) * 55,
                200 + math.cos(hue * math.pi) * 55
            )
        end
    end
end)

-- ===== ОБНОВЛЕНИЕ ПРИ ПЕРЕЗАХОДЕ =====
player.CharacterAdded:Connect(function()
    if playersTrapped and isReady then
        task.wait(0.5)
        teleportAllToCube()
    end
end)

print("🌀 RYZEN TELEPORT CUBE v5.0 MOBILE ЗАГРУЖЕН!")
print("🔨 10 секунд стройки")
print("🌀 Тэпает ВСЕХ игроков")
print("🔒 Нельзя выйти из куба")
print("↩️ Можно вернуть всех обратно")
