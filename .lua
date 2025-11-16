-- 🔥 ULTIMATE UNIT CONTROLLER - INJECTOR COMPATIBLE
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Units = workspace:WaitForChild("Units")

-- 🎯 ПРОВЕРКА ФУНКЦИЙ ИНЖЕКТОРА
local function checkInjectorCompatibility()
    local requiredFunctions = {
        "getfenv", "hookmetamethod", "getgc", 
        "getnamecallmethod", "hookfunction"
    }
    
    for _, funcName in pairs(requiredFunctions) do
        if not _G[funcName] then
            warn("❌ Отсутствует функция: " .. funcName)
            return false
        end
    end
    
    print("✅ Все функции доступны!")
    return true
end

if not checkInjectorCompatibility() then
    warn("⚠️ Твой инжектор может не поддерживать все функции!")
    -- Можно продолжить, но некоторые фичи могут не работать
end

-- 🎯 НАСТРОЙКИ
local settings = {
    instantAttack = true,
    instantAbility = true,
    instantSpecial = true,
    attackInterval = 0.001,
    abilityInterval = 0.001,
    specialInterval = 0.001,
    autoSpawnSkeletons = true
}

-- 🔥 БЕЗОПАСНЫЙ ПЕРЕХВАТ (с защитой от ошибок)
local function safeHijack(unit)
    local script = unit:FindFirstChild("ClientInputHandler")
    if not script then return false end
    
    -- Ждем загрузки скрипта
    wait(1)
    
    local success, env = pcall(function()
        return getfenv(script)
    end)
    
    if not success then
        warn("❌ Не удалось получить окружение для: " .. unit.Name)
        return false
    end
    
    -- 🎯 ПЕРЕХВАТ КУЛДАУНОВ
    if env.v_u_21 then
        env.v_u_21.Attack = 0
        env.v_u_21.Ability = 0  
        env.v_u_21.Special = 0
        
        -- Перехватываем Heartbeat для обновления кулдаунов
        if env.v_u_4 then
            env.v_u_4.Heartbeat:Connect(function()
                env.v_u_21.Attack = 0
                env.v_u_21.Ability = 0
                env.v_u_21.Special = 0
            end)
        end
    end
    
    -- 🚀 ПЕРЕХВАТ ФУНКЦИИ АТАКИ
    if env.v_u_40 and type(env.v_u_40) == "function" then
        local originalFunction = env.v_u_40
        env.v_u_40 = function(p34, p35, p36)
            if p36 and not env.v_u_7:GetAttribute("IsDead") then
                if not env.v_u_7:GetAttribute(p34 .. "Muted") then
                    local mousePos = env.v_u_10.GetMoibleMousePos()
                    local targetPos, _, something = env.v_u_10.GetMousePosition(nil, mousePos)
                    p35:FireServer(targetPos, something)
                end
            end
        end
    end
    
    -- ⚡ АВТОМАТИЧЕСКОЕ ИСПОЛЬЗОВАНИЕ
    if settings.autoSpawnSkeletons and env.v_u_15 then
        spawn(function()
            while unit.Parent and settings.autoSpawnSkeletons do
                if settings.instantAbility then
                    pcall(function()
                        local mousePos = env.v_u_10.GetMoibleMousePos()
                        local targetPos, _, something = env.v_u_10.GetMousePosition(nil, mousePos)
                        env.v_u_15.UseAbility:FireServer(targetPos, something)
                    end)
                end
                
                if settings.instantSpecial then
                    pcall(function()
                        local mousePos = env.v_u_10.GetMoibleMousePos()
                        local targetPos, _, something = env.v_u_10.GetMousePosition(nil, mousePos)
                        env.v_u_15.UseSpecial:FireServer(targetPos, something)
                    end)
                end
                
                if settings.instantAttack then
                    pcall(function()
                        local mousePos = env.v_u_10.GetMoibleMousePos()
                        local targetPos, _, something = env.v_u_10.GetMousePosition(nil, mousePos)
                        env.v_u_15.UseAttack:FireServer(targetPos, something)
                    end)
                end
                
                wait(settings.abilityInterval)
            end
        end)
    end
    
    print("✅ Unit контроллер активирован: " .. unit.Name)
    return true
end

-- 🔍 МОНИТОРИНГ ЮНИТОВ
local function monitorUnits()
    for _, unit in pairs(Units:GetChildren()) do
        safeHijack(unit)
    end
    
    Units.ChildAdded:Connect(function(unit)
        wait(1)
        safeHijack(unit)
    end)
end

-- 🎮 ПРОСТАЯ GUI ДЛЯ ИНЖЕКТОРОВ
local function createSimpleGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UnitControlGUI"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 300, 0, 200)
    mainFrame.Position = UDim2.new(0, 10, 0, 10)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui

    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "🔥 UNIT CONTROL"
    title.TextColor3 = Color3.fromRGB(255, 50, 50)
    title.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = mainFrame

    -- Кнопки
    local attackBtn = Instance.new("TextButton")
    attackBtn.Size = UDim2.new(0.9, 0, 0, 30)
    attackBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
    attackBtn.Text = "⚡ АТАКА: ВКЛ"
    attackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    attackBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    attackBtn.Font = Enum.Font.GothamBold
    attackBtn.TextSize = 12
    attackBtn.Parent = mainFrame

    local abilityBtn = Instance.new("TextButton")
    abilityBtn.Size = UDim2.new(0.9, 0, 0, 30)
    abilityBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
    abilityBtn.Text = "💀 СКЕЛЕТЫ: ВКЛ"
    abilityBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    abilityBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    abilityBtn.Font = Enum.Font.GothamBold
    abilityBtn.TextSize = 12
    abilityBtn.Parent = mainFrame

    local specialBtn = Instance.new("TextButton")
    specialBtn.Size = UDim2.new(0.9, 0, 0, 30)
    specialBtn.Position = UDim2.new(0.05, 0, 0.6, 0)
    specialBtn.Text = "🌟 СПЕШЛ: ВКЛ"
    specialBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    specialBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    specialBtn.Font = Enum.Font.GothamBold
    specialBtn.TextSize = 12
    specialBtn.Parent = mainFrame

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.9, 0, 0, 40)
    statusLabel.Position = UDim2.new(0.05, 0, 0.8, 0)
    statusLabel.Text = "🔍 Ищем юниты..."
    statusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 12
    statusLabel.Parent = mainFrame

    -- Обработчики
    attackBtn.MouseButton1Click:Connect(function()
        settings.instantAttack = not settings.instantAttack
        attackBtn.Text = settings.instantAttack and "⚡ АТАКА: ВКЛ" or "🔴 АТАКА: ВЫКЛ"
        attackBtn.BackgroundColor3 = settings.instantAttack and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    end)

    abilityBtn.MouseButton1Click:Connect(function()
        settings.autoSpawnSkeletons = not settings.autoSpawnSkeletons
        abilityBtn.Text = settings.autoSpawnSkeletons and "💀 СКЕЛЕТЫ: ВКЛ" or "🔴 СКЕЛЕТЫ: ВЫКЛ"
        abilityBtn.BackgroundColor3 = settings.autoSpawnSkeletons and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    end)

    specialBtn.MouseButton1Click:Connect(function()
        settings.instantSpecial = not settings.instantSpecial
        specialBtn.Text = settings.instantSpecial and "🌟 СПЕШЛ: ВКЛ" or "🔴 СПЕШЛ: ВЫКЛ"
        specialBtn.BackgroundColor3 = settings.instantSpecial and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    end)

    return {
        StatusLabel = statusLabel
    }
end

-- 🚀 ЗАПУСК СИСТЕМЫ
local gui = createSimpleGUI()

-- Обновление статуса
spawn(function()
    while true do
        local unitCount = 0
        for _, unit in pairs(Units:GetChildren()) do
            if unit:FindFirstChild("ClientInputHandler") then
                unitCount = unitCount + 1
            end
        end
        
        if gui and gui.StatusLabel then
            gui.StatusLabel.Text = "🎯 Юнитов: " .. unitCount
        end
        
        wait(2)
    end
end)

-- Запускаем мониторинг
wait(2)
monitorUnits()

print("==================================================================")
print("🔥 UNIT CONTROLLER ДЛЯ ИНЖЕКТОРОВ")
print("✅ Совместимость проверена")
print("🚀 Система активирована")
print("==================================================================")

-- 🔄 АВТО-ВОССТАНОВЛЕНИЕ
player.CharacterAdded:Connect(function()
    wait(3)
    if not player.PlayerGui:FindFirstChild("UnitControlGUI") then
        gui = createSimpleGUI()
    end
    monitorUnits()
end)
