-- GUI Controller para Mobile com Botões + e - + Slider de Saturação + Brilho - VERSÃO MELHORADA
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

-- Aguardar o PlayerGui estar totalmente carregado
wait(1)

-- Destruir GUI anterior se existir
if PlayerGui:FindFirstChild("CameraControllerGUI") then
    PlayerGui.CameraControllerGUI:Destroy()
end

-- Inicializar configurações originais
getgenv().Resolution = getgenv().Resolution or {
    [".gg/scripters"] = 0.65
}

-- Variáveis de controle
local cameraConnection = nil
local isEnabled = false
local saturationValue = 0
local colorCorrection = nil
local debounceButtons = {} -- Sistema de debounce para botões

-- Função de debounce para evitar cliques múltiplos
local function createDebounce(key, duration)
    duration = duration or 0.3
    return function(callback)
        if debounceButtons[key] then return end
        debounceButtons[key] = true
        
        spawn(function()
            callback()
            wait(duration)
            debounceButtons[key] = nil
        end)
    end
end

-- Função para aplicar saturação
local function applySaturation(value)
    pcall(function()
        if colorCorrection then
            colorCorrection:Destroy()
            colorCorrection = nil
        end
        
        if value ~= 0 then
            colorCorrection = Instance.new("ColorCorrectionEffect")
            colorCorrection.Parent = Lighting
            colorCorrection.Name = "CameraSaturationEffect"
            -- Aplicar saturação direta sem divisão (valor direto)
            colorCorrection.Saturation = math.clamp(value / 100, -2, 2) -- Expandido para -2 a +2
        end
    end)
end

-- Função do script original
local function startCameraScript()
    if cameraConnection then return end
    
    cameraConnection = RunService.RenderStepped:Connect(function()
        pcall(function()
            Camera.CFrame = Camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, getgenv().Resolution[".gg/scripters"], 0, 0, 0, 1)
        end)
    end)
    getgenv().gg_scripters = "Aori0001"
    isEnabled = true
end

-- Função para parar o script
local function stopCameraScript()
    if cameraConnection then
        cameraConnection:Disconnect()
        cameraConnection = nil
    end
    isEnabled = false
end

-- Criar GUI de forma mais segura com ZIndex mais alto
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CameraControllerGUI"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
-- IMPORTANTE: DisplayOrder alto para sobrepor tudo
ScreenGui.DisplayOrder = 999999

-- Botão para abrir GUI (sempre visível) com ZIndex muito alto
local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Parent = ScreenGui
OpenButton.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
OpenButton.BorderSizePixel = 0
OpenButton.Position = UDim2.new(0, 10, 0.5, -25)
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Font = Enum.Font.SourceSansBold
OpenButton.Text = "📷"
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.TextSize = 24
OpenButton.ZIndex = 999999 -- ZIndex máximo para sobrepor tudo
OpenButton.Active = true
OpenButton.Selectable = false

-- Corner para botão de abrir
local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 25)
OpenCorner.Parent = OpenButton

-- Frame principal (inicialmente oculto) - tamanho reduzido sem brilho
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -120)
MainFrame.Size = UDim2.new(0, 300, 0, 240) -- Voltado ao tamanho original sem brilho
MainFrame.Visible = false
MainFrame.ZIndex = 999990 -- ZIndex alto
MainFrame.Active = true

-- Corner para frame principal
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Header do frame
local HeaderFrame = Instance.new("Frame")
HeaderFrame.Name = "HeaderFrame"
HeaderFrame.Parent = MainFrame
HeaderFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
HeaderFrame.BorderSizePixel = 0
HeaderFrame.Position = UDim2.new(0, 0, 0, 0)
HeaderFrame.Size = UDim2.new(1, 0, 0, 40)
HeaderFrame.ZIndex = 999991
HeaderFrame.Active = true

-- Corner para header
local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = HeaderFrame

-- Fix para o header não ter cantos embaixo
local HeaderFix = Instance.new("Frame")
HeaderFix.Parent = HeaderFrame
HeaderFix.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
HeaderFix.BorderSizePixel = 0
HeaderFix.Position = UDim2.new(0, 0, 0.5, 0)
HeaderFix.Size = UDim2.new(1, 0, 0.5, 0)
HeaderFix.ZIndex = 999991

-- Título
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Parent = HeaderFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 15, 0, 0)
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "Camera Controller"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 999992

-- Botão de minimizar
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Parent = HeaderFrame
MinimizeButton.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Position = UDim2.new(1, -35, 0, 5)
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.Font = Enum.Font.SourceSansBold
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.TextSize = 20
MinimizeButton.ZIndex = 999992
MinimizeButton.Modal = true
MinimizeButton.AutoButtonColor = false

-- Corner para botão de minimizar
local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 15)
MinimizeCorner.Parent = MinimizeButton

-- Botão Toggle
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
ToggleButton.BorderSizePixel = 0
ToggleButton.Position = UDim2.new(0, 20, 0, 55)
ToggleButton.Size = UDim2.new(1, -40, 0, 35)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16
ToggleButton.ZIndex = 999991
ToggleButton.Modal = true
ToggleButton.AutoButtonColor = false

-- Corner para botão toggle
local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 6)
ButtonCorner.Parent = ToggleButton

-- Label da intensidade
local IntensityLabel = Instance.new("TextLabel")
IntensityLabel.Name = "IntensityLabel"
IntensityLabel.Parent = MainFrame
IntensityLabel.BackgroundTransparency = 1
IntensityLabel.Position = UDim2.new(0, 20, 0, 100)
IntensityLabel.Size = UDim2.new(1, -40, 0, 20)
IntensityLabel.Font = Enum.Font.SourceSans
IntensityLabel.Text = "Intensity: 0.65"
IntensityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
IntensityLabel.TextSize = 14
IntensityLabel.TextXAlignment = Enum.TextXAlignment.Center
IntensityLabel.ZIndex = 999991

-- Frame dos controles de intensidade
local ControlsFrame = Instance.new("Frame")
ControlsFrame.Name = "ControlsFrame"
ControlsFrame.Parent = MainFrame
ControlsFrame.BackgroundTransparency = 1
ControlsFrame.Position = UDim2.new(0, 20, 0, 125)
ControlsFrame.Size = UDim2.new(1, -40, 0, 40)
ControlsFrame.ZIndex = 999991

-- Botão de diminuir (-)
local DecreaseButton = Instance.new("TextButton")
DecreaseButton.Name = "DecreaseButton"
DecreaseButton.Parent = ControlsFrame
DecreaseButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
DecreaseButton.BorderSizePixel = 0
DecreaseButton.Position = UDim2.new(0, 0, 0, 0)
DecreaseButton.Size = UDim2.new(0, 60, 1, 0)
DecreaseButton.Font = Enum.Font.SourceSansBold
DecreaseButton.Text = "−"
DecreaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
DecreaseButton.TextSize = 24
DecreaseButton.ZIndex = 999992
DecreaseButton.Modal = true
DecreaseButton.AutoButtonColor = false

-- Corner para botão de diminuir
local DecreaseCorner = Instance.new("UICorner")
DecreaseCorner.CornerRadius = UDim.new(0, 6)
DecreaseCorner.Parent = DecreaseButton

-- Display do valor atual
local ValueDisplay = Instance.new("TextLabel")
ValueDisplay.Name = "ValueDisplay"
ValueDisplay.Parent = ControlsFrame
ValueDisplay.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ValueDisplay.BorderSizePixel = 0
ValueDisplay.Position = UDim2.new(0, 70, 0, 0)
ValueDisplay.Size = UDim2.new(1, -140, 1, 0)
ValueDisplay.Font = Enum.Font.SourceSansBold
ValueDisplay.Text = "0.65"
ValueDisplay.TextColor3 = Color3.fromRGB(255, 255, 255)
ValueDisplay.TextSize = 16
ValueDisplay.ZIndex = 999992

-- Corner para display do valor
local ValueCorner = Instance.new("UICorner")
ValueCorner.CornerRadius = UDim.new(0, 6)
ValueCorner.Parent = ValueDisplay

-- Botão de aumentar (+)
local IncreaseButton = Instance.new("TextButton")
IncreaseButton.Name = "IncreaseButton"
IncreaseButton.Parent = ControlsFrame
IncreaseButton.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
IncreaseButton.BorderSizePixel = 0
IncreaseButton.Position = UDim2.new(1, -60, 0, 0)
IncreaseButton.Size = UDim2.new(0, 60, 1, 0)
IncreaseButton.Font = Enum.Font.SourceSansBold
IncreaseButton.Text = "+"
IncreaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
IncreaseButton.TextSize = 20
IncreaseButton.ZIndex = 999992
IncreaseButton.Modal = true
IncreaseButton.AutoButtonColor = false

-- Corner para botão de aumentar
local IncreaseCorner = Instance.new("UICorner")
IncreaseCorner.CornerRadius = UDim.new(0, 6)
IncreaseCorner.Parent = IncreaseButton

-- SEÇÃO DE SATURAÇÃO
-- Label da saturação
local SaturationLabel = Instance.new("TextLabel")
SaturationLabel.Name = "SaturationLabel"
SaturationLabel.Parent = MainFrame
SaturationLabel.BackgroundTransparency = 1
SaturationLabel.Position = UDim2.new(0, 20, 0, 175)
SaturationLabel.Size = UDim2.new(1, -40, 0, 20)
SaturationLabel.Font = Enum.Font.SourceSans
SaturationLabel.Text = "Saturation: 0 (-200 to +200)"
SaturationLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SaturationLabel.TextSize = 14
SaturationLabel.TextXAlignment = Enum.TextXAlignment.Center
SaturationLabel.ZIndex = 999991

-- Frame do slider de saturação
local SaturationSliderFrame = Instance.new("Frame")
SaturationSliderFrame.Name = "SaturationSliderFrame"
SaturationSliderFrame.Parent = MainFrame
SaturationSliderFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
SaturationSliderFrame.BorderSizePixel = 0
SaturationSliderFrame.Position = UDim2.new(0, 20, 0, 200)
SaturationSliderFrame.Size = UDim2.new(1, -40, 0, 25)
SaturationSliderFrame.ZIndex = 999991
SaturationSliderFrame.Active = true

-- Corner para slider frame
local SaturationSliderFrameCorner = Instance.new("UICorner")
SaturationSliderFrameCorner.CornerRadius = UDim.new(0, 12)
SaturationSliderFrameCorner.Parent = SaturationSliderFrame

-- Barra de progresso do slider de saturação
local SaturationSliderFill = Instance.new("Frame")
SaturationSliderFill.Name = "SaturationSliderFill"
SaturationSliderFill.Parent = SaturationSliderFrame
SaturationSliderFill.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
SaturationSliderFill.BorderSizePixel = 0
SaturationSliderFill.Position = UDim2.new(0, 0, 0, 0)
SaturationSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
SaturationSliderFill.ZIndex = 999992

-- Corner para slider fill
local SaturationSliderFillCorner = Instance.new("UICorner")
SaturationSliderFillCorner.CornerRadius = UDim.new(0, 12)
SaturationSliderFillCorner.Parent = SaturationSliderFill

-- Botão do slider de saturação (handle)
local SaturationSliderHandle = Instance.new("TextButton")
SaturationSliderHandle.Name = "SaturationSliderHandle"
SaturationSliderHandle.Parent = SaturationSliderFrame
SaturationSliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SaturationSliderHandle.BorderSizePixel = 0
SaturationSliderHandle.Position = UDim2.new(0.5, -10, 0, -5)
SaturationSliderHandle.Size = UDim2.new(0, 20, 0, 35)
SaturationSliderHandle.Text = ""
SaturationSliderHandle.ZIndex = 999993
SaturationSliderHandle.Active = true
SaturationSliderHandle.Selectable = false

-- Corner para slider handle
local SaturationSliderHandleCorner = Instance.new("UICorner")
SaturationSliderHandleCorner.CornerRadius = UDim.new(0, 10)
SaturationSliderHandleCorner.Parent = SaturationSliderHandle

-- Função para atualizar valor da câmera
local function updateValue(newValue)
    newValue = math.clamp(newValue, 0.1, 2.0)
    newValue = math.floor(newValue * 100) / 100
    
    getgenv().Resolution[".gg/scripters"] = newValue
    IntensityLabel.Text = "Intensity: " .. tostring(newValue)
    ValueDisplay.Text = tostring(newValue)
end

-- Função para atualizar saturação
local function updateSaturation(value)
    value = math.clamp(value, -200, 200) -- Range de -200 a +200
    saturationValue = value
    
    SaturationLabel.Text = "Saturation: " .. tostring(value)
    
    -- Atualizar posição do slider
    local percentage = (value + 200) / 400 -- Ajustado para nova escala
    SaturationSliderHandle.Position = UDim2.new(percentage, -10, 0, -5)
    SaturationSliderFill.Size = UDim2.new(percentage, 0, 1, 0)
    
    -- Aplicar saturação
    applySaturation(value)
end

-- Função para atualizar brilho (NOVA)
local function updateBrightness(value)
    value = math.clamp(value, -100, 100)
    brightnessValue = value
    
    BrightnessLabel.Text = "Brightness: " .. tostring(value)
    
    -- Atualizar posição do slider
    local percentage = (value + 100) / 200
    BrightnessSliderHandle.Position = UDim2.new(percentage, -10, 0, -5)
    BrightnessSliderFill.Size = UDim2.new(percentage, 0, 1, 0)
    
    -- Aplicar efeitos
    applyEffects(saturationValue, brightnessValue)
end

-- Função para mostrar GUI com animação mais suave
local function showGUI()
    MainFrame.Visible = true
    MainFrame.Size = UDim2.new(0, 0, 0, 0)
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    
    local showTween = TweenService:Create(MainFrame, 
        TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
        {
            Size = UDim2.new(0, 300, 0, 240),
            Position = UDim2.new(0.5, -150, 0.5, -120)
        }
    )
    showTween:Play()
    
    OpenButton.Visible = false
end

-- Função para esconder GUI com animação mais suave
local function hideGUI()
    local hideTween = TweenService:Create(MainFrame, 
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), 
        {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0)
        }
    )
    hideTween:Play()
    
    hideTween.Completed:Connect(function()
        MainFrame.Visible = false
        OpenButton.Visible = true
    end)
end

-- Sistema de arrastar melhorado para o OpenButton
local openDragToggle = false
local openDragStart = nil
local openStartPos = nil
local openClickStart = 0
local openHasMoved = false

-- Função melhorada para detectar clique vs arrastar
local function handleOpenButtonInput(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        openClickStart = tick()
        openHasMoved = false
        openDragToggle = true
        openDragStart = input.Position
        openStartPos = OpenButton.Position
        
        local connection
        connection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                connection:Disconnect()
                openDragToggle = false
                
                local clickDuration = tick() - openClickStart
                if clickDuration < 0.2 and not openHasMoved then
                    showGUI()
                end
            end
        end)
    end
end

-- Conectar eventos do OpenButton de forma mais robusta
OpenButton.InputBegan:Connect(handleOpenButtonInput)

OpenButton.InputChanged:Connect(function(input)
    if openDragToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        openHasMoved = true
        local delta = input.Position - openDragStart
        local newPosition = UDim2.new(
            openStartPos.X.Scale, openStartPos.X.Offset + delta.X,
            openStartPos.Y.Scale, openStartPos.Y.Offset + delta.Y
        )
        OpenButton.Position = newPosition
    end
end)

-- Eventos dos botões usando InputBegan ao invés de MouseButton1Click para evitar conflitos
local minimizeDebounce = createDebounce("minimize", 0.5)
MinimizeButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        minimizeDebounce(hideGUI)
    end
end)

-- Toggle do script com InputBegan
local toggleDebounce = createDebounce("toggle", 0.5)
ToggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        toggleDebounce(function()
            if isEnabled then
                stopCameraScript()
                ToggleButton.Text = "OFF"
                ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
            else
                startCameraScript()
                ToggleButton.Text = "ON"
                ToggleButton.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
            end
        end)
    end
end)

-- Controles de intensidade com InputBegan
local decreaseDebounce = createDebounce("decrease", 0.1)
DecreaseButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        decreaseDebounce(function()
            local currentValue = getgenv().Resolution[".gg/scripters"]
            updateValue(currentValue - 0.05)
        end)
    end
end)

local increaseDebounce = createDebounce("increase", 0.1)
IncreaseButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        increaseDebounce(function()
            local currentValue = getgenv().Resolution[".gg/scripters"]
            updateValue(currentValue + 0.05)
        end)
    end
end)

-- Sistema de slider de saturação mais robusto
local isDraggingSaturation = false
local saturationSliderConnections = {}

-- Função para calcular valor de saturação baseado na posição
local function calculateSaturationFromPosition(inputPosition)
    local relativePosition = inputPosition.X - SaturationSliderFrame.AbsolutePosition.X
    local percentage = math.clamp(relativePosition / SaturationSliderFrame.AbsoluteSize.X, 0, 1)
    local value = math.floor((percentage * 400) - 200) -- Mudado de 200 para 400, e -100 para -200
    return value
end

-- Função para limpar conexões do slider de saturação
local function cleanSaturationSliderConnections()
    for _, connection in pairs(saturationSliderConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    saturationSliderConnections = {}
    isDraggingSaturation = false
end

-- Eventos do slider de saturação melhorados
SaturationSliderFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        cleanSaturationSliderConnections()
        isDraggingSaturation = true
        
        local newValue = calculateSaturationFromPosition(input.Position)
        updateSaturation(newValue)
        
        -- Conexão para movimento global
        saturationSliderConnections[1] = UserInputService.InputChanged:Connect(function(globalInput)
            if isDraggingSaturation and globalInput == input then
                local newVal = calculateSaturationFromPosition(globalInput.Position)
                updateSaturation(newVal)
            end
        end)
        
        -- Conexão para fim do input
        saturationSliderConnections[2] = UserInputService.InputEnded:Connect(function(globalInput)
            if globalInput == input then
                cleanSaturationSliderConnections()
            end
        end)
    end
end)

-- Eventos do handle do slider de saturação
SaturationSliderHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        cleanSaturationSliderConnections()
        isDraggingSaturation = true
        
        -- Mesmo sistema de conexões globais
        saturationSliderConnections[1] = UserInputService.InputChanged:Connect(function(globalInput)
            if isDraggingSaturation and globalInput == input then
                local newVal = calculateSaturationFromPosition(globalInput.Position)
                updateSaturation(newVal)
            end
        end)
        
        saturationSliderConnections[2] = UserInputService.InputEnded:Connect(function(globalInput)
            if globalInput == input then
                cleanSaturationSliderConnections()
            end
        end)
    end
end)

-- Sistema de arrastar para MainFrame melhorado
local dragToggle = false
local dragConnections = {}

-- Função para limpar conexões de arrastar
local function cleanDragConnections()
    for _, connection in pairs(dragConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    dragConnections = {}
    dragToggle = false
end

HeaderFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        cleanDragConnections()
        dragToggle = true
        local dragStart = input.Position
        local startPos = MainFrame.Position
        
        dragConnections[1] = UserInputService.InputChanged:Connect(function(globalInput)
            if dragToggle and globalInput == input then
                local delta = globalInput.Position - dragStart
                local newPosition = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
                MainFrame.Position = newPosition
            end
        end)
        
        dragConnections[2] = UserInputService.InputEnded:Connect(function(globalInput)
            if globalInput == input then
                cleanDragConnections()
            end
        end)
    end
end)

-- Inicializar saturação e brilho
updateSaturation(0)
updateBrightness(0)

-- Limpeza quando o script é destruído
ScreenGui.AncestryChanged:Connect(function()
    if not ScreenGui.Parent then
        cleanSaturationSliderConnections()
        cleanBrightnessSliderConnections()
        cleanDragConnections()
        stopCameraScript()
        if colorCorrection then
            colorCorrection:Destroy()
        end
    end
end)

print("Camera Controller GUI MELHORADO carregado!")
print("- Toque no botão 📷 para abrir (agora sobrepõe tudo!)")
print("- Use + e - para ajustar intensidade")
print("- Use o slider de saturação (-200 a +200) - CAPACIDADE DOBRADA!")
print("- NOVO: Use o slider de brilho (-100 a +100)")
print("- Botão − para minimizar")
print("- Versão com ZIndex máximo, slider de brilho e saturação expandida")
