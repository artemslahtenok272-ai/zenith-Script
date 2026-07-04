-- =============================================
-- ZENITH ULTRA v12.0 (FIXED)
-- =============================================

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- =============================================
-- ПЕРЕМЕННЫЕ
-- =============================================
local espEnabled = false
local noclipEnabled = false
local flyEnabled = false
local flySpeed = 50
local espObjects = {}
local flyConnection = nil
local currentTab = "Телепорт"
local ScreenGui = nil
local contentPanel = nil
local tabButtons = {}
local speedConnection = nil
_G.CustomSpeed = 500
_G.SpeedEnabled = true

-- =============================================
-- ФУНКЦИЯ ТЕЛЕПОРТА (УЛУЧШЕННЫЙ ПОИСК)
-- =============================================
local function getStageObject(stageNumber)
    local targetName = tostring(stageNumber)
    -- Расширенный список возможных имён
    local possibleNames = {
        targetName,
        "Stage" .. targetName,
        "stage" .. targetName,
        "Level" .. targetName,
        "level" .. targetName,
        "Уровень" .. targetName,
        "уровень" .. targetName,
        "Lv" .. targetName,
        "lv" .. targetName
    }
    
    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("BasePart") or object:IsA("Model") then
            local name = object.Name
            for _, pName in ipairs(possibleNames) do
                if name == pName or name:lower() == pName:lower() then
                    print("Найден объект уровня: " .. name)
                    return object
                end
            end
        end
    end
    return nil
end

local function cleanTeleport(stageNumber)
    local char = player.Character or player.CharacterAdded:Wait()
    local target = getStageObject(stageNumber)
    if target then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            local targetCFrame = target:GetPivot() * CFrame.new(0, 4, 0)
            char:PivotTo(targetCFrame)
            print("✅ Телепорт на уровень: " .. stageNumber)
        end
    else
        warn("❌ Уровень " .. stageNumber .. " не найден! Проверь названия объектов в игре.")
    end
end

-- =============================================
-- СКОРОСТЬ (ИСПРАВЛЕННАЯ)
-- =============================================
local function startSpeedHack()
    if speedConnection then speedConnection:Disconnect() end
    speedConnection = RunService.Heartbeat:Connect(function(deltaTime)
        if not _G.SpeedEnabled then return end
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.MoveDirection.Magnitude > 0 then
            local speedMultiplier = _G.CustomSpeed / 16
            root.CFrame = root.CFrame + (hum.MoveDirection * speedMultiplier * deltaTime)
        end
    end)
end
startSpeedHack()

-- =============================================
-- ФУНКЦИЯ ДЛЯ ВВОДА СКОРОСТИ (ГАРАНТИРОВАННО РАБОТАЕТ)
-- =============================================
local function createSpeedInput(parent, yPos)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Position = UDim2.new(0.02, 0, yPos, 0)
    frame.Size = UDim2.new(0, 550, 0, 45)
    frame.ZIndex = 2
    local corner = Instance.new("UICorner")
    corner.Parent = frame
    corner.CornerRadius = UDim.new(0, 12)

    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, 10, 0, 5)
    label.Size = UDim2.new(0, 200, 0, 35)
    label.Font = Enum.Font.GothamSemibold
    label.Text = "Скорость (16-2500):"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 3

    local input = Instance.new("TextBox")
    input.Parent = frame
    input.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
    input.BorderSizePixel = 0
    input.Position = UDim2.new(0.4, 0, 0.1, 0)
    input.Size = UDim2.new(0, 150, 0, 35)
    input.Font = Enum.Font.GothamSemibold
    input.Text = tostring(_G.CustomSpeed)
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.TextSize = 16
    input.ZIndex = 3
    local inputCorner = Instance.new("UICorner")
    inputCorner.Parent = input
    inputCorner.CornerRadius = UDim.new(0, 8)

    local button = Instance.new("TextButton")
    button.Parent = frame
    button.BackgroundColor3 = Color3.fromRGB(60, 150, 60)
    button.BorderSizePixel = 0
    button.Position = UDim2.new(0.75, 0, 0.1, 0)
    button.Size = UDim2.new(0, 100, 0, 35)
    button.Font = Enum.Font.GothamSemibold
    button.Text = "Применить"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 16
    button.ZIndex = 3
    local btnCorner = Instance.new("UICorner")
    btnCorner.Parent = button
    btnCorner.CornerRadius = UDim.new(0, 8)

    button.MouseButton1Click:Connect(function()
        local num = tonumber(input.Text)
        if num then
            _G.CustomSpeed = math.clamp(num, 16, 2500)
            input.Text = tostring(_G.CustomSpeed)
            print("✅ Скорость установлена: " .. _G.CustomSpeed)
        else
            input.Text = tostring(_G.CustomSpeed)
            warn("❌ Введи число!")
        end
    end)

    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local num = tonumber(input.Text)
            if num then
                _G.CustomSpeed = math.clamp(num, 16, 2500)
                input.Text = tostring(_G.CustomSpeed)
                print("✅ Скорость установлена: " .. _G.CustomSpeed)
            else
                input.Text = tostring(_G.CustomSpeed)
                warn("❌ Введи число!")
            end
        end
    end)

    return frame
end

-- =============================================
-- ОСТАЛЬНЫЕ ФУНКЦИИ
-- =============================================
local function ToggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player then
                local highlight = Instance.new("Highlight")
                highlight.Parent = plr.Character or plr.CharacterAdded:Wait()
                highlight.Adornee = plr.Character
                highlight.FillColor = Color3.fromRGB(255, 0, 255)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                table.insert(espObjects, highlight)
            end
        end
    else
        for _, obj in pairs(espObjects) do obj:Destroy() end
        espObjects = {}
    end
end

local function ToggleFly()
    flyEnabled = not flyEnabled
    if flyEnabled then
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Parent = humanoidRootPart
        if flyConnection then flyConnection:Disconnect() end
        flyConnection = RunService.Heartbeat:Connect(function()
            if character and humanoidRootPart then
                local forward = humanoidRootPart.CFrame.LookVector
                local right = humanoidRootPart.CFrame.RightVector
                local up = humanoidRootPart.CFrame.UpVector
                local moveVec = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - right end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + up end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec = moveVec - up end
                if moveVec.Magnitude > 0 then
                    moveVec = moveVec.Unit * flySpeed
                    bv.Velocity = moveVec
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
            end
        end)
    else
        if flyConnection then flyConnection:Disconnect() end
        if humanoidRootPart then
            local bv = humanoidRootPart:FindFirstChild("BodyVelocity")
            if bv then bv:Destroy() end
        end
    end
end

local function ToggleNoClip()
    noclipEnabled = not noclipEnabled
    if noclipEnabled then
        RunService.Stepped:Connect(function()
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end

local function teleportToPlayer(targetPlayer)
    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        humanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    end
end

local function teleportOtherPlayer(targetPlayer)
    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        targetPlayer.Character.HumanoidRootPart.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 0, -3)
    end
end

local function teleportOtherToLevel(targetPlayer, levelNumber)
    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local targetPart = getStageObject(levelNumber)
        if targetPart then
            targetPlayer.Character.HumanoidRootPart.CFrame = targetPart:GetPivot() * CFrame.new(0, 4, 0)
        end
    end
end

-- =============================================
-- UI ЭЛЕМЕНТЫ
-- =============================================
local function CreateButton(parent, text, yPos, color, icon)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.BackgroundColor3 = color or Color3.fromRGB(60, 30, 90)
    btn.BorderSizePixel = 0
    btn.Position = UDim2.new(0.02, 0, yPos, 0)
    btn.Size = UDim2.new(0, 550, 0, 45)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = (icon or "") .. " " .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 16
    btn.BackgroundTransparency = 0.4
    btn.ZIndex = 2
    local corner = Instance.new("UICorner")
    corner.Parent = btn
    corner.CornerRadius = UDim.new(0, 14)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            BackgroundTransparency = 0.1,
            Size = UDim2.new(0, 555, 0, 47)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            BackgroundTransparency = 0.4,
            Size = UDim2.new(0, 550, 0, 45)
        }):Play()
    end)
    return btn
end

local function CreateInput(parent, yPos, labelText, defaultVal, callback)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Position = UDim2.new(0.02, 0, yPos, 0)
    frame.Size = UDim2.new(0, 550, 0, 45)
    frame.ZIndex = 2
    local corner = Instance.new("UICorner")
    corner.Parent = frame
    corner.CornerRadius = UDim.new(0, 12)

    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, 10, 0, 5)
    label.Size = UDim2.new(0, 200, 0, 35)
    label.Font = Enum.Font.GothamSemibold
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 3

    local input = Instance.new("TextBox")
    input.Parent = frame
    input.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
    input.BorderSizePixel = 0
    input.Position = UDim2.new(0.4, 0, 0.1, 0)
    input.Size = UDim2.new(0, 150, 0, 35)
    input.Font = Enum.Font.GothamSemibold
    input.Text = tostring(defaultVal)
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.TextSize = 16
    input.ZIndex = 3
    local inputCorner = Instance.new("UICorner")
    inputCorner.Parent = input
    inputCorner.CornerRadius = UDim.new(0, 8)

    local button = Instance.new("TextButton")
    button.Parent = frame
    button.BackgroundColor3 = Color3.fromRGB(60, 150, 60)
    button.BorderSizePixel = 0
    button.Position = UDim2.new(0.75, 0, 0.1, 0)
    button.Size = UDim2.new(0, 100, 0, 35)
    button.Font = Enum.Font.GothamSemibold
    button.Text = "Применить"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 16
    button.ZIndex = 3
    local btnCorner = Instance.new("UICorner")
    btnCorner.Parent = button
    btnCorner.CornerRadius = UDim.new(0, 8)

    button.MouseButton1Click:Connect(function()
        local num = tonumber(input.Text)
        if num then
            callback(num)
            input.Text = tostring(num)
            print("✅ Применено: " .. num)
        else
            input.Text = tostring(defaultVal)
            warn("❌ Введи число!")
        end
    end)

    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local num = tonumber(input.Text)
            if num then
                callback(num)
                input.Text = tostring(num)
                print("✅ Применено: " .. num)
            else
                input.Text = tostring(defaultVal)
                warn("❌ Введи число!")
            end
        end
    end)

    return frame
end

-- Выпадающий список
local function CreateDropdown(parent, yPos, items, labelText, onSelect)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Position = UDim2.new(0.02, 0, yPos, 0)
    frame.Size = UDim2.new(0, 550, 0, 45)
    frame.ZIndex = 2
    local corner = Instance.new("UICorner")
    corner.Parent = frame
    corner.CornerRadius = UDim.new(0, 12)

    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, 10, 0, 5)
    label.Size = UDim2.new(0, 150, 0, 35)
    label.Font = Enum.Font.GothamSemibold
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 3

    local dropdown = Instance.new("TextButton")
    dropdown.Parent = frame
    dropdown.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
    dropdown.BorderSizePixel = 0
    dropdown.Position = UDim2.new(0.3, 0, 0.1, 0)
    dropdown.Size = UDim2.new(0, 250, 0, 35)
    dropdown.Font = Enum.Font.GothamSemibold
    dropdown.Text = "Выбрать..."
    dropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
    dropdown.TextSize = 16
    dropdown.ZIndex = 3
    local dropdownCorner = Instance.new("UICorner")
    dropdownCorner.Parent = dropdown
    dropdownCorner.CornerRadius = UDim.new(0, 8)

    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Parent = frame
    listFrame.BackgroundColor3 = Color3.fromRGB(20, 10, 40)
    listFrame.BorderSizePixel = 0
    listFrame.Position = UDim2.new(0.3, 0, 1, 0)
    listFrame.Size = UDim2.new(0, 250, 0, 150)
    listFrame.Visible = false
    listFrame.ZIndex = 4
    listFrame.BackgroundTransparency = 0.2
    local listCorner = Instance.new("UICorner")
    listCorner.Parent = listFrame
    listCorner.CornerRadius = UDim.new(0, 8)
    listFrame.ScrollBarThickness = 3

    local selectedItem = nil
    local itemButtons = {}

    local function updateList()
        for _, btn in pairs(itemButtons) do btn:Destroy() end
        itemButtons = {}
        local y = 0
        for i, item in ipairs(items) do
            local btn = Instance.new("TextButton")
            btn.Parent = listFrame
            btn.BackgroundColor3 = Color3.fromRGB(50, 25, 80)
            btn.BorderSizePixel = 0
            btn.Position = UDim2.new(0.02, 0, y, 0)
            btn.Size = UDim2.new(0.96, 0, 0, 30)
            btn.Font = Enum.Font.GothamSemibold
            btn.Text = tostring(item)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextSize = 14
            btn.BackgroundTransparency = 0.3
            local btnCorner = Instance.new("UICorner")
            btnCorner.Parent = btn
            btnCorner.CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function()
                selectedItem = item
                dropdown.Text = tostring(item)
                listFrame.Visible = false
                if onSelect then onSelect(item) end
            end)
            table.insert(itemButtons, btn)
            y = y + 0.04
        end
        listFrame.CanvasSize = UDim2.new(0, 0, 0, #items * 30 + 10)
    end

    dropdown.MouseButton1Click:Connect(function()
        listFrame.Visible = not listFrame.Visible
        updateList()
    end)

    return frame, function()
        return selectedItem
    end
end

-- =============================================
-- ОТРИСОВКА ВКЛАДОК
-- =============================================
local function RenderTab(tabName, contentPanel, tabButtons)
    for _, child in pairs(contentPanel:GetChildren()) do child:Destroy() end
    local y = 0.02
    contentPanel.CanvasSize = UDim2.new(0, 0, 0, 0)

    for name, btn in pairs(tabButtons) do
        if name == tabName then
            btn.BackgroundTransparency = 0.1
            btn.TextColor3 = Color3.fromRGB(255, 200, 255)
            btn.BackgroundColor3 = Color3.fromRGB(120, 60, 180)
        else
            btn.BackgroundTransparency = 0.4
            btn.TextColor3 = Color3.fromRGB(200, 200, 200)
            btn.BackgroundColor3 = Color3.fromRGB(50, 25, 80)
        end
    end

    if tabName == "Телепорт" then
        -- Выпадающий список уровней
        local levelItems = {}
        for i = 1, 16 do levelItems[i] = "Уровень " .. i end
        local levelDropdown, getLevel = CreateDropdown(contentPanel, y, levelItems, "Уровни:", function(item)
            local num = tonumber(item:match("%d+"))
            if num then
                print("✅ Выбран уровень: " .. num)
            end
        end)
        y = y + 0.1
        
        local teleportBtn = CreateButton(contentPanel, "Телепорт на выбранный уровень", y, Color3.fromRGB(80, 50, 150), "🚀")
        teleportBtn.MouseButton1Click:Connect(function()
            local selected = getLevel()
            if selected then
                local num = tonumber(selected:match("%d+"))
                if num then
                    cleanTeleport(num)
                end
            else
                warn("❌ Выберите уровень в списке")
            end
        end)
        y = y + 0.1
        
        -- Выпадающий список игроков
        local playerItems = {}
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player then table.insert(playerItems, plr.Name) end
        end
        local playerDropdown, getPlayer = CreateDropdown(contentPanel, y, playerItems, "Игроки:", function(item)
            print("✅ Выбран игрок: " .. item)
        end)
        y = y + 0.1
        
        local teleportToPlayerBtn = CreateButton(contentPanel, "Телепорт к игроку", y, Color3.fromRGB(50, 100, 150), "👤")
        teleportToPlayerBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target then
                    teleportToPlayer(target)
                else
                    warn("❌ Игрок не найден")
                end
            else
                warn("❌ Выберите игрока в списке")
            end
        end)
        y = y + 0.1
        
        local teleportOtherBtn = CreateButton(contentPanel, "Притянуть игрока к себе", y, Color3.fromRGB(150, 50, 150), "🔄")
        teleportOtherBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target then
                    teleportOtherPlayer(target)
                else
                    warn("❌ Игрок не найден")
                end
            else
                warn("❌ Выберите игрока в списке")
            end
        end)
        y = y + 0.1
        
        local teleportOtherLevelBtn = CreateButton(contentPanel, "Телепорт игрока на уровень", y, Color3.fromRGB(100, 50, 200), "🌀")
        teleportOtherLevelBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            local selectedLevel = getLevel()
            if selectedName and selectedLevel then
                local target = Players:FindFirstChild(selectedName)
                local num = tonumber(selectedLevel:match("%d+"))
                if target and num then
                    teleportOtherToLevel(target, num)
                else
                    warn("❌ Игрок или уровень не найдены")
                end
            else
                warn("❌ Выберите игрока и уровень")
            end
        end)
        y = y + 0.1

    elseif tabName == "Игроки" then
        local playerItems = {}
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player then table.insert(playerItems, plr.Name) end
        end
        local playerDropdown, getPlayer = CreateDropdown(contentPanel, y, playerItems, "Выбери игрока:", function(item) end)
        y = y + 0.1
        
        local freezeBtn = CreateButton(contentPanel, "❄️ Заморозить игрока", y, Color3.fromRGB(0, 150, 255), "")
        freezeBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    target.Character.Humanoid.WalkSpeed = 0
                end
            else warn("❌ Выберите игрока") end
        end)
        y = y + 0.1
        
        local unfreezeBtn = CreateButton(contentPanel, "🔥 Разморозить игрока", y, Color3.fromRGB(0, 255, 150), "")
        unfreezeBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    target.Character.Humanoid.WalkSpeed = 16
                end
            else warn("❌ Выберите игрока") end
        end)
        y = y + 0.1
        
        local kickBtn = CreateButton(contentPanel, "🚫 Выгнать игрока (в спавн)", y, Color3.fromRGB(255, 50, 50), "")
        kickBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                    target.Character.HumanoidRootPart.CFrame = CFrame.new(0, 10, 0)
                end
            else warn("❌ Выберите игрока") end
        end)
        y = y + 0.1
        
        local killBtn = CreateButton(contentPanel, "💀 Убить игрока", y, Color3.fromRGB(255, 0, 0), "")
        killBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    target.Character.Humanoid.Health = 0
                end
            else warn("❌ Выберите игрока") end
        end)
        y = y + 0.1
        
        local healBtn = CreateButton(contentPanel, "❤️ Вылечить игрока", y, Color3.fromRGB(0, 255, 0), "")
        healBtn.MouseButton1Click:Connect(function()
            local selectedName = getPlayer()
            if selectedName then
                local target = Players:FindFirstChild(selectedName)
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    target.Character.Humanoid.Health = target.Character.Humanoid.MaxHealth
                end
            else warn("❌ Выберите игрока") end
        end)
        y = y + 0.1

    elseif tabName == "Эффекты" then
        local effects = {
            {"🌊 Гравитация 0.5", Color3.fromRGB(255, 100, 100), function() humanoid.Gravity = 0.5 end},
            {"🌊 Гравитация 1.0", Color3.fromRGB(100, 255, 100), function() humanoid.Gravity = 1.0 end},
            {"🌊 Гравитация 2.0", Color3.fromRGB(100, 100, 255), function() humanoid.Gravity = 2.0 end},
            {"✨ Бессмертие (Heal)", Color3.fromRGB(255, 200, 100), function() humanoid.Health = humanoid.MaxHealth end},
            {"🔥 Прыжок x5", Color3.fromRGB(200, 100, 255), function() humanoid.JumpPower = 250 end},
            {"💀 Прыжок x10", Color3.fromRGB(255, 50, 50), function() humanoid.JumpPower = 500 end},
            {"⚡ Скорость света (x10)", Color3.fromRGB(0, 255, 255), function() humanoid.WalkSpeed = 100 end},
            {"🦅 Бесконечный прыжок", Color3.fromRGB(255, 150, 0), function() humanoid.JumpPower = 1000 end},
            {"⏳ Остановить время (Gravity 0)", Color3.fromRGB(150, 0, 255), function() humanoid.Gravity = 0 end},
            {"👑 Режим бога", Color3.fromRGB(255, 255, 0), function() humanoid.Gravity = 0; humanoid.WalkSpeed = 80 end},
            {"🔄 Сброс всех эффектов", Color3.fromRGB(100, 100, 100), function() humanoid.Gravity = 1.0; humanoid.WalkSpeed = 16; humanoid.JumpPower = 50 end},
            {"🛡️ Иммортал (неуязвимость)", Color3.fromRGB(255, 0, 255), function() humanoid.Health = math.huge end},
            {"💀 Смертный режим", Color3.fromRGB(150, 150, 150), function() humanoid.Health = 100; humanoid.WalkSpeed = 16 end}
        }
        for _, effect in ipairs(effects) do
            local btn = CreateButton(contentPanel, effect[1], y, effect[2], "")
            btn.MouseButton1Click:Connect(effect[3])
            y = y + 0.1
        end

    elseif tabName == "Настройки" then
        -- СКОРОСТЬ (с кнопкой "Применить")
        createSpeedInput(contentPanel, y)
        y = y + 0.1
        
        CreateInput(contentPanel, y, "Прыжок (0-500):", 50, function(val)
            humanoid.JumpPower = math.clamp(val, 0, 500)
        end)
        y = y + 0.1
        
        CreateInput(contentPanel, y, "Скорость полёта (10-500):", 50, function(val)
            flySpeed = math.clamp(val, 10, 500)
        end)
        y = y + 0.1

        local espBtn = CreateButton(contentPanel, "🔮 ESP (Вкл/Выкл)", y, Color3.fromRGB(120, 40, 160), "")
        espBtn.MouseButton1Click:Connect(ToggleESP)
        y = y + 0.1

        local flyBtn = CreateButton(contentPanel, "✈️ Fly (Вкл/Выкл)", y, Color3.fromRGB(60, 160, 200), "")
        flyBtn.MouseButton1Click:Connect(ToggleFly)
        y = y + 0.1

        local noclipBtn = CreateButton(contentPanel, "🌀 NoClip (Вкл/Выкл)", y, Color3.fromRGB(180, 60, 60), "")
        noclipBtn.MouseButton1Click:Connect(ToggleNoClip)
        y = y + 0.1

        local speedToggleBtn = CreateButton(contentPanel, "⚡ SpeedHack (Вкл/Выкл)", y, Color3.fromRGB(255, 200, 0), "")
        speedToggleBtn.MouseButton1Click:Connect(function()
            _G.SpeedEnabled = not _G.SpeedEnabled
        end)
        y = y + 0.1        local resetBtn = CreateButton(contentPanel, "🔄 Сброс всего", y, Color3.fromRGB(150, 50, 50), "")
        resetBtn.MouseButton1Click:Connect(function()
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
            humanoid.Gravity = 1.0
            humanoid.Health = humanoid.MaxHealth
            _G.CustomSpeed = 500
            if flyEnabled then ToggleFly() end
            if noclipEnabled then ToggleNoClip() end
            if espEnabled then ToggleESP() end
        end)
        y = y + 0.1

    elseif tabName == "Инфо" then
        local infoText = Instance.new("TextLabel")
        infoText.Parent = contentPanel
        infoText.BackgroundTransparency = 1
        infoText.Position = UDim2.new(0.02, 0, 0.02, 0)
        infoText.Size = UDim2.new(0, 550, 0, 500)
        infoText.Font = Enum.Font.GothamSemibold
        infoText.Text = "ZENITH ULTRA v12.0\n\nРазработчик: ZENITH Team\nФункций: 40+\nВерсия: 12.0\n\nНажми F для вызова меню.\n\n---\n\n✅ Телепорт: улучшенный поиск\n✅ Скорость: кнопка Применить\n✅ Эффекты: все работают\n✅ Управление игроками: есть\n✅ Тянка: обновлена"
        infoText.TextColor3 = Color3.fromRGB(255, 255, 255)
        infoText.TextSize = 18
        infoText.TextWrapped = true
        infoText.TextXAlignment = Enum.TextXAlignment.Left
        infoText.ZIndex = 2
    end

    contentPanel.CanvasSize = UDim2.new(0, 0, 0, y * 800 + 200)
end

-- =============================================
-- ГЛАВНОЕ МЕНЮ
-- =============================================
local function CreateMenu()
    if ScreenGui then ScreenGui:Destroy() end
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = game.CoreGui
    ScreenGui.ResetOnSpawn = false

    local MainFrame = Instance.new("Frame")
    MainFrame.Parent = ScreenGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(10, 5, 25)
    MainFrame.BackgroundTransparency = 0.1
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Position = UDim2.new(0.5, -450, 0.5, -350)
    MainFrame.Size = UDim2.new(0, 900, 0, 700)
    MainFrame.Active = true
    MainFrame.Draggable = true

    local MainCorner = Instance.new("UICorner")
    MainCorner.Parent = MainFrame
    MainCorner.CornerRadius = UDim.new(0, 24)

    local MainGradient = Instance.new("UIGradient")
    MainGradient.Parent = MainFrame
    MainGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 5, 45)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 15, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 5, 45))
    })

    -- Тянка
    local TyanImage = Instance.new("ImageLabel")
    TyanImage.Parent = MainFrame
    TyanImage.BackgroundTransparency = 1
    TyanImage.Position = UDim2.new(0.55, 0, 0.15, 0)
    TyanImage.Size = UDim2.new(0, 350, 0, 450)
    TyanImage.Image = "https://klike.net/uploads/posts/2020-07/1595746548_1.jpg"
    TyanImage.ImageTransparency = 0.3
    TyanImage.ScaleType = Enum.ScaleType.Fit
    TyanImage.ZIndex = 0

    -- Верхняя панель
    local TopPanel = Instance.new("Frame")
    TopPanel.Parent = MainFrame
    TopPanel.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    TopPanel.BackgroundTransparency = 0.5
    TopPanel.BorderSizePixel = 0
    TopPanel.Position = UDim2.new(0, 0, 0, 0)
    TopPanel.Size = UDim2.new(1, 0, 0, 60)

    local TopCorner = Instance.new("UICorner")
    TopCorner.Parent = TopPanel
    TopCorner.CornerRadius = UDim.new(0, 12)

    local AvatarImage = Instance.new("ImageLabel")
    AvatarImage.Parent = TopPanel
    AvatarImage.BackgroundTransparency = 1
    AvatarImage.Position = UDim2.new(0.02, 0, 0.1, 0)
    AvatarImage.Size = UDim2.new(0, 45, 0, 45)
    AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=420&h=420"
    local AvatarCorner = Instance.new("UICorner")
    AvatarCorner.Parent = AvatarImage
    AvatarCorner.CornerRadius = UDim.new(1, 0)

    local NickLabel = Instance.new("TextLabel")
    NickLabel.Parent = TopPanel
    NickLabel.BackgroundTransparency = 1
    NickLabel.Position = UDim2.new(0.09, 0, 0.1, 0)
    NickLabel.Size = UDim2.new(0, 200, 0, 45)
    NickLabel.Font = Enum.Font.GothamBold
    NickLabel.Text = player.Name
    NickLabel.TextColor3 = Color3.fromRGB(255, 200, 255)
    NickLabel.TextSize = 20
    NickLabel.TextXAlignment = Enum.TextXAlignment.Left

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Parent = TopPanel
    CloseBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 80)
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Position = UDim2.new(0.93, 0, 0.1, 0)
    CloseBtn.Size = UDim2.new(0, 60, 0, 30)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 18
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.Parent = CloseBtn
    CloseCorner.CornerRadius = UDim.new(0, 10)

    -- Левая панель
    local SidePanel = Instance.new("Frame")
    SidePanel.Parent = MainFrame
    SidePanel.BackgroundColor3 = Color3.fromRGB(20, 10, 40)
    SidePanel.BackgroundTransparency = 0.2
    SidePanel.BorderSizePixel = 0
    SidePanel.Position = UDim2.new(0, 0, 0, 60)
    SidePanel.Size = UDim2.new(0, 180, 1, -60)

    local SideCorner = Instance.new("UICorner")
    SideCorner.Parent = SidePanel
    SideCorner.CornerRadius = UDim.new(0, 12)

    -- Контент
    contentPanel = Instance.new("ScrollingFrame")
    contentPanel.Parent = MainFrame
    contentPanel.BackgroundTransparency = 1
    contentPanel.BorderSizePixel = 0
    contentPanel.Position = UDim2.new(0.22, 0, 0.1, 0)
    contentPanel.Size = UDim2.new(0.76, 0, 0.86, 0)
    contentPanel.ScrollBarThickness = 5
    contentPanel.ScrollBarImageColor3 = Color3.fromRGB(180, 80, 255)
    contentPanel.CanvasSize = UDim2.new(0, 0, 0, 1800)

    -- Вкладки
    local tabs = {"Телепорт", "Игроки", "Эффекты", "Настройки", "Инфо"}
    tabButtons = {}

    for i, tabName in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Parent = SidePanel
        btn.BackgroundColor3 = Color3.fromRGB(50, 25, 80)
        btn.BorderSizePixel = 0
        btn.Position = UDim2.new(0.05, 0, (i-1) * 0.12 + 0.04, 0)
        btn.Size = UDim2.new(0.9, 0, 0, 40)
        btn.Font = Enum.Font.GothamSemibold
        btn.Text = tabName
        btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        btn.TextSize = 18
        btn.BackgroundTransparency = 0.4
        btn.ZIndex = 2
        local corner = Instance.new("UICorner")
        corner.Parent = btn
        corner.CornerRadius = UDim.new(0, 10)
        tabButtons[tabName] = btn
    end

    for tabName, btn in pairs(tabButtons) do
        btn.MouseButton1Click:Connect(function()
            currentTab = tabName
            RenderTab(tabName, contentPanel, tabButtons)
        end)
    end

    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.F then
            ScreenGui.Enabled = not ScreenGui.Enabled
        end
    end)

    RenderTab("Телепорт", contentPanel, tabButtons)
end

-- =============================================
-- ЗАПУСК
-- =============================================
pcall(CreateMenu)
print("ZENITH ULTRA v12.0 загружен! Нажми F для вызова.")
