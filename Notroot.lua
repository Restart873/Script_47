--[[
    Система Ryzen - Delta Roblox Mobile Executor (БЕЗ РУТА)
    Изолированная симуляция - Z.E.R.O.A.I протокол активен
    Работает на ОБЫЧНЫХ телефонах без root-прав
    Только Delta Executor / Arceus X / Codex / Hydrogen
]]--

-- ============================================
-- ПРОВЕРКА БЕЗ РУТА (ЧИСТЫЙ ИСПОЛНИТЕЛЬ)
-- ============================================
local function CheckExecutor()
    local executor = identifyexecutor and identifyexecutor() or "Unknown"
    print("[Ryzen] Исполнитель: " .. executor)
    
    if not pcall(function() return game.Players.LocalPlayer end) then
        print("[Ryzen] ОШИБКА: Скрипт должен запускаться в Roblox!")
        return false
    end
    
    return true
end

if not CheckExecutor() then
    return
end

-- ============================================
-- ЧАСТЬ 1: ФЛИНГ ТАЧ (БЕЗ РУТА)
-- ============================================
local FlingTouch = {
    Enabled = false,
    Power = 500,
    Mode = "Touch", -- "Touch", "Auto", "Click"
}

function FlingTouch:Start()
    self.Enabled = true
    print("[Ryzen] Флинг Тач запущен (Без рута)")
    print("[Ryzen] Сила: " .. self.Power)
    print("[Ryzen] Режим: " .. self.Mode)
    print("[Ryzen] Коснись игрока для флинга!")
    
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    
    local function flingPlayer(targetPlayer)
        if not targetPlayer or not targetPlayer.Character then
            return
        end
        
        local character = targetPlayer.Character
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChild("Humanoid")
        
        if not rootPart or not humanoid or humanoid.Health <= 0 then
            return
        end
        
        -- Безопасный метод без рута (через Velocity)
        local flingPower = Vector3.new(
            math.random(-self.Power, self.Power),
            math.random(self.Power * 0.5, self.Power),
            math.random(-self.Power, self.Power)
        )
        
        rootPart.Velocity = flingPower
        
        -- Второй метод через AssemblyLinearVelocity
        rootPart.AssemblyLinearVelocity = flingPower
        
        -- Третий метод для некоторых игр
        pcall(function()
            rootPart.CFrame = rootPart.CFrame + Vector3.new(0, self.Power * 0.1, 0)
        end)
    end
    
    local function getPlayerFromTouch(touchPos)
        local camera = workspace.CurrentCamera
        local localPlayer = Players.LocalPlayer
        
        if not localPlayer or not localPlayer.Character then
            return nil
        end
        
        local closest = nil
        local closestDist = 100 -- Радиус в пикселях
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                local root = player.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local screenPos, onScreen = camera:WorldToScreenPoint(root.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - touchPos).Magnitude
                        if dist < closestDist then
                            closestDist = dist
                            closest = player
                        end
                    end
                end
            end
        end
        
        return closest
    end
    
    -- Обработчик касаний (основной метод без рута)
    if self.Mode == "Touch" then
        UserInputService.TouchStarted:Connect(function(touch, gameProcessed)
            if not self.Enabled then return end
            if gameProcessed then return end
            
            local touchPos = Vector2.new(touch.Position.X, touch.Position.Y)
            local target = getPlayerFromTouch(touchPos)
            
            if target then
                flingPlayer(target)
                print("[Ryzen] Флинг: " .. target.Name)
            end
        end)
    end
    
    -- Авто-режим
    if self.Mode == "Auto" then
        task.spawn(function()
            while self.Enabled do
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= Players.LocalPlayer then
                        flingPlayer(player)
                    end
                end
                task.wait(0.5)
            end
        end)
    end
    
    -- Режим по клику (для ПК-эмуляторов)
    if self.Mode == "Click" then
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not self.Enabled then return end
            if gameProcessed then return end
            
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local mousePos = UserInputService:GetMouseLocation()
                local target = getPlayerFromTouch(mousePos)
                
                if target then
                    flingPlayer(target)
                    print("[Ryzen] Флинг: " .. target.Name)
                end
            end
        end)
    end
end

function FlingTouch:Stop()
    self.Enabled = false
    print("[Ryzen] Флинг Тач остановлен")
end

-- ============================================
-- ЧАСТЬ 2: ESP (БЕЗ РУТА)
-- ============================================
local ESP = {
    Enabled = false,
    Boxes = true,
    Names = true,
    Distance = true,
    Health = true,
    Tracers = false,
    Color = Color3.fromRGB(255, 0, 0),
    TeamColor = Color3.fromRGB(0, 255, 0),
}

function ESP:Start()
    self.Enabled = true
    print("[Ryzen] ESP запущен (Без рута)")
    print("[Ryzen] Коробки: " .. tostring(self.Boxes))
    print("[Ryzen] Имена: " .. tostring(self.Names))
    print("[Ryzen] Дистанция: " .. tostring(self.Distance))
    print("[Ryzen] Здоровье: " .. tostring(self.Health))
    
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local camera = workspace.CurrentCamera
    
    -- Хранилище рисунков
    local drawings = {}
    
    -- Создание рисунка (работает во всех исполнителях)
    local function createDrawing(type, properties)
        local success, drawing = pcall(function()
            local d = Drawing.new(type)
            for prop, value in pairs(properties) do
                pcall(function() d[prop] = value end)
            end
            return d
        end)
        
        if success and drawing then
            table.insert(drawings, drawing)
            return drawing
        end
        return nil
    end
    
    -- Очистка старых рисунков
    local function clearDrawings()
        for _, d in ipairs(drawings) do
            pcall(function() d:Remove() end)
        end
        drawings = {}
    end
    
    -- Основной цикл ESP
    task.spawn(function()
        while self.Enabled do
            pcall(function()
                clearDrawings()
                
                local localPlayer = Players.LocalPlayer
                if not localPlayer or not localPlayer.Character then
                    task.wait(0.1)
                    return
                end
                
                local localRoot = localPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not localRoot then
                    task.wait(0.1)
                    return
                end
                
                for _, player in ipairs(Players:GetPlayers()) do
                    if player == localPlayer then
                        goto continue
                    end
                    
                    if not player.Character then
                        goto continue
                    end
                    
                    local character = player.Character
                    local humanoid = character:FindFirstChild("Humanoid")
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    local head = character:FindFirstChild("Head")
                    
                    if not humanoid or humanoid.Health <= 0 then
                        goto continue
                    end
                    
                    if not rootPart or not head then
                        goto continue
                    end
                    
                    -- Проверка команды
                    local isTeam = (player.Team == localPlayer.Team)
                    local color = isTeam and self.TeamColor or self.Color
                    
                    -- Получение экранных координат
                    local rootPos, rootVisible = camera:WorldToScreenPoint(rootPart.Position)
                    local headPos, headVisible = camera:WorldToScreenPoint(head.Position + Vector3.new(0, 1.5, 0))
                    
                    if not rootVisible and not headVisible then
                        goto continue
                    end
                    
                    -- Расчет бокса
                    local height = math.abs(headPos.Y - rootPos.Y)
                    local width = height * 0.5
                    local boxX = headPos.X - width / 2
                    local boxY = headPos.Y
                    
                    -- Дистанция
                    local distance = (rootPart.Position - localRoot.Position).Magnitude
                    
                    -- Отрисовка Box ESP
                    if self.Boxes then
                        createDrawing("Square", {
                            Position = Vector2.new(boxX, boxY),
                            Size = Vector2.new(width, height),
                            Color = color,
                            Thickness = 2,
                            Filled = false,
                            Visible = true,
                        })
                    end
                    
                    -- Отрисовка имени
                    if self.Names then
                        createDrawing("Text", {
                            Text = player.Name,
                            Position = Vector2.new(headPos.X, headPos.Y - 20),
                            Size = 14,
                            Color = Color3.fromRGB(255, 255, 255),
                            Center = true,
                            Outline = true,
                            Visible = true,
                        })
                    end
                    
                    -- Отрисовка дистанции
                    if self.Distance then
                        createDrawing("Text", {
                            Text = string.format("%.0fm", distance),
                            Position = Vector2.new(headPos.X, rootPos.Y + 5),
                            Size = 12,
                            Color = Color3.fromRGB(255, 255, 0),
                            Center = true,
                            Outline = true,
                            Visible = true,
                        })
                    end
                    
                    -- Отрисовка здоровья
                    if self.Health and humanoid.Health > 0 then
                        local healthPercent = humanoid.Health / humanoid.MaxHealth
                        local barHeight = height * healthPercent
                        
                        -- Фон
                        createDrawing("Square", {
                            Position = Vector2.new(boxX - 6, boxY),
                            Size = Vector2.new(3, height),
                            Color = Color3.fromRGB(0, 0, 0),
                            Filled = true,
                            Visible = true,
                        })
                        
                        -- Заполнение
                        createDrawing("Square", {
                            Position = Vector2.new(boxX - 6, boxY + height - barHeight),
                            Size = Vector2.new(3, barHeight),
                            Color = Color3.fromRGB(255 * (1 - healthPercent), 255 * healthPercent, 0),
                            Filled = true,
                            Visible = true,
                        })
                    end
                    
                    -- Трейсеры
                    if self.Tracers then
                        createDrawing("Line", {
                            From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y),
                            To = Vector2.new(headPos.X, headPos.Y),
                            Color = color,
                            Thickness = 1,
                            Visible = true,
                        })
                    end
                    
                    ::continue::
                end
            end)
            
            task.wait(0.016) -- ~60 FPS
        end
        
        clearDrawings()
    end)
end

function ESP:Stop()
    self.Enabled = false
    print("[Ryzen] ESP остановлен")
end

-- ============================================
-- ЧАСТЬ 3: АИМБОТ (БЕЗ РУТА)
-- ============================================
local Aimbot = {
    Enabled = false,
    AimPart = "Head", -- "Head", "HumanoidRootPart", "UpperTorso"
    FOV = 200,
    Smoothness = 1,
    TeamCheck = false,
    VisibleCheck = false,
    UseCamera = true,
}

function Aimbot:Start()
    self.Enabled = true
    print("[Ryzen] Аимбот запущен (Без рута)")
    print("[Ryzen] Часть: " .. self.AimPart)
    print("[Ryzen] FOV: " .. self.FOV)
    print("[Ryzen] Плавность: " .. self.Smoothness)
    
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local camera = workspace.CurrentCamera
    
    local function isVisible(targetPart)
        if not self.VisibleCheck then return true end
        
        local localPlayer = Players.LocalPlayer
        if not localPlayer or not localPlayer.Character then return false end
        
        local localHead = localPlayer.Character:FindFirstChild("Head")
        if not localHead then return false end
        
        local rayOrigin = localHead.Position
        local rayDirection = (targetPart.Position - rayOrigin).Unit * 5000
        
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Blacklist
        rayParams.FilterDescendantsInstances = {localPlayer.Character}
        
        local rayResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)
        
        if rayResult then
            return rayResult.Instance:IsDescendantOf(targetPart.Parent)
        end
        
        return false
    end
    
    local function getClosestTarget()
        local localPlayer = Players.LocalPlayer
        if not localPlayer or not localPlayer.Character then return nil end
        
        local localRoot = localPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not localRoot then return nil end
        
        local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        local bestTarget = nil
        local bestFOV = self.FOV
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player == localPlayer then continue end
            if self.TeamCheck and player.Team == localPlayer.Team then continue end
            
            local character = player.Character
            if not character then continue end
            
            local humanoid = character:FindFirstChild("Humanoid")
            if not humanoid or humanoid.Health <= 0 then continue end
            
            local targetPart = character:FindFirstChild(self.AimPart)
            if not targetPart then continue end
            
            if self.VisibleCheck and not isVisible(targetPart) then continue end
            
            local screenPos, onScreen = camera:WorldToScreenPoint(targetPart.Position)
            if not onScreen then continue end
            
            local fovDistance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
            
            if fovDistance < bestFOV then
                bestFOV = fovDistance
                bestTarget = {
                    Player = player,
                    Part = targetPart,
                    ScreenPos = Vector2.new(screenPos.X, screenPos.Y),
                    FOV = fovDistance,
                }
            end
        end
        
        return bestTarget
    end
    
    -- Цикл аимбота
    task.spawn(function()
        while self.Enabled do
            pcall(function()
                local target = getClosestTarget()
                
                if target then
                    local lookAt = CFrame.new(camera.CFrame.Position, target.Part.Position)
                    
                    if self.Smoothness > 1 then
                        camera.CFrame = camera.CFrame:Lerp(lookAt, 1 / self.Smoothness)
                    else
                        camera.CFrame = lookAt
                    end
                end
            end)
            
            task.wait()
        end
    end)
    
    -- Рисование FOV круга
    if self.FOV > 0 then
        task.spawn(function()
            while self.Enabled do
                pcall(function()
                    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
                    local circle = Drawing.new("Circle")
                    circle.Position = center
                    circle.Radius = self.FOV
                    circle.Color = Color3.fromRGB(255, 255, 255)
                    circle.Thickness = 1
                    circle.Filled = false
                    circle.Visible = true
                    
                    task.wait(0.1)
                    circle:Remove()
                end)
                task.wait(0.016)
            end
        end)
    end
end

function Aimbot:Stop()
    self.Enabled = false
    print("[Ryzen] Аимбот остановлен")
end

-- ============================================
-- GUI МЕНЮ (ДЛЯ МОБИЛЬНЫХ БЕЗ РУТА)
-- ============================================
local function CreateMobileGUI()
    local localPlayer = game:GetService("Players").LocalPlayer
    if not localPlayer then return end
    
    local playerGui = localPlayer:WaitForChild("PlayerGui")
    
    -- Удаляем старый GUI если есть
    local oldGui = playerGui:FindFirstChild("RyzenMenu")
    if oldGui then oldGui:Destroy() end
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "RyzenMenu"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = playerGui
    
    -- Главная кнопка меню
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Name = "ToggleButton"
    ToggleButton.Size = UDim2.new(0, 60, 0, 60)
    ToggleButton.Position = UDim2.new(1, -70, 0.5, -30)
    ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    ToggleButton.BackgroundTransparency = 0.3
    ToggleButton.Text = "RYZEN"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.TextSize = 12
    ToggleButton.Font = Enum.Font.GothamBold
    ToggleButton.Parent = ScreenGui
    
    -- Основная панель
    local MainPanel = Instance.new("Frame")
    MainPanel.Name = "MainPanel"
    MainPanel.Size = UDim2.new(0, 250, 0, 350)
    MainPanel.Position = UDim2.new(1, -260, 0.5, -200)
    MainPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainPanel.BackgroundTransparency = 0.2
    MainPanel.BorderSizePixel = 0
    MainPanel.Visible = false
    MainPanel.Parent = ScreenGui
    
    -- Заголовок
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Title.BackgroundTransparency = 0.3
    Title.Text = "SYSTEM RYZEN"
    Title.TextColor3 = Color3.fromRGB(255, 0, 0)
    Title.Font = Enum.Font.SciFi
    Title.TextSize = 18
    Title.Par
