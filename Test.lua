-- Создаём переменные
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local touchStartPos = nil
local touchStartTime = nil
local isTouching = false

-- Настройки (можно менять)
local FLING_FORCE = 35        -- Сила полёта
local MIN_SWIPE_DIST = 30     -- Минимальная длина свайпа
local MAX_SWIPE_TIME = 0.4    -- Максимальное время свайпа (сек)

-- Функция флинга
local function fling(direction)
    if not rootPart or not humanoid or humanoid.Health <= 0 then return end
    
    -- Отключаем гравитацию на момент
    rootPart.Velocity = Vector3.new(0, 0, 0)
    rootPart.AssemblyLinearVelocity = direction * FLING_FORCE
    
    -- Небольшой подброс для эффекта
    rootPart.AssemblyLinearVelocity = rootPart.AssemblyLinearVelocity + Vector3.new(0, 10, 0)
end

-- Обработка касания
userInputService.TouchStarted:Connect(function(input)
    touchStartPos = input.Position
    touchStartTime = tick()
    isTouching = true
end)

userInputService.TouchEnded:Connect(function(input)
    if not isTouching or not touchStartPos then return end
    
    local deltaTime = tick() - touchStartTime
    local deltaPos = input.Position - touchStartPos
    
    -- Проверяем, что свайп достаточно быстрый и длинный
    if deltaTime < MAX_SWIPE_TIME and deltaPos.Magnitude > MIN_SWIPE_DIST then
        -- Получаем направление от камеры
        local camera = workspace.CurrentCamera
        local camDirection = camera.CFrame.LookVector * deltaPos.Y + camera.CFrame.RightVector * deltaPos.X
        
        -- Нормализуем и отправляем в полёт
        local direction = Vector3.new(camDirection.X, 0, camDirection.Z).Unit
        fling(direction)
    end
    
    -- Сброс
    touchStartPos = nil
    touchStartTime = nil
    isTouching = false
end)

-- Обновляем персонажа при респавне
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end)

print("✅ Touch Fling загружен! Свайпай для полёта.")
