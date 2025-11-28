--[[
    Nome do Arquivo: PYRON SCRIPTS AIMBOT_V712.lua (Restrição FOV 100% Funcional)
    Tipo: LocalScript (Para Execução em Ambiente Cliente)

    Descrição:
    Versão corrigida para garantir que o **FOV Circle** apareça e desapareça corretamente ao ativar/desativar a **Restrição FOV** e o **Aim Assist**.
    - Implementação do botão de Minimizar (MinimizarBtn) que vira um pequeno ícone 'P' quando minimizado.
    - O Range 3D (Distância) é sempre infinito em todos os modos.
    - Restrição FOV (círculo) é opcional e controlada pelo 'fovToggle'.
    - O Slider/Input controla o Raio do FOV.

    INTERFACE APERFEIÇOADA: O design da UI foi completamente refeito com estética moderna, dark mode, gradientes e animações para melhor experiência de usuário.
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local TweenService = game:GetService("TweenService") -- Adicionado para animações suaves

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- CONFIGURAÇÕES GERAIS
local AIM_PART = "Head" -- "Head" ou "HumanoidRootPart"
local TEAM_CHECK = true
local WALL_CHECK = false
local FOV_MIN_RADIUS = 50 -- Raio mínimo de FOV em pixels
local FOV_MAX_RADIUS = 500 -- Raio máximo de FOV em pixels

-- ESTADOS DE MIRA
local AIM_MODES = {
    {Name = "Suave", Smoothness = 0.04, Description = "Leve"},
    {Name = "Legit", Smoothness = 0.15, Description = "Normal"},
    {Name = "Intenso", Smoothness = 0.60, Description = "Rápido"},
    {Name = "100% critical", Smoothness = 0.99, Description = "Máximo"},
}
local currentModeIndex = 1
local selectedTargetPlayer = nil
local FOV_CHECK_ENABLED = false 

-- ESTADOS DA UI
local enabled = false
local dragging = false
local sliderValue = 5 -- De 1 a 10 (Multiplicador de Range ou Raio de FOV)

-- Helpers
local function create(class, props)
    local obj = Instance.new(class)
    if props then for k,v in pairs(props) do obj[k] = v end end
    return obj
end

local function isVisible(targetPart)
    if not WALL_CHECK then return true end
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {localPlayer.Character, targetPart.Parent}
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = workspace:Raycast(origin, direction.unit * direction.Magnitude, raycastParams)
    
    return result == nil
end

-- Remove UI anterior
local old = playerGui:FindFirstChild("PYRON SCRIPTS AIMBOT_UI")
if old then old:Destroy() end

local screen = create("ScreenGui", {Name="PYRON SCRIPTS AIMBOT_UI", ResetOnSpawn=false, Parent=playerGui, IgnoreGuiInset=true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})

-- ==================== [ UI ELEMENTS APRIMORADOS ] ====================

-- BOTÃO MINIMIZADO (O quadradinho com 'P')
local minimizedBtn = create("TextButton", {
    Name = "MinimizedBtn",
    Parent = screen,
    Size = UDim2.new(0, 40, 0, 40),
    Position = UDim2.new(0, 20, 0.5, -20),
    AnchorPoint = Vector2.new(0, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 120, 0), -- Destaque Laranja
    Text = "P",
    Font = Enum.Font.Roboto,
    TextSize = 24,
    TextColor3 = Color3.new(1,1,1),
    Visible = false, -- Começa invisível
    ZIndex = 10
})
create("UICorner", {Parent=minimizedBtn, CornerRadius=UDim.new(0,10)})
create("UIStroke", {Parent=minimizedBtn, Color=Color3.fromRGB(0, 0, 0), Thickness=1, Transparency=0.3})

-- MAIN FRAME (Painel Principal)
local main = create("Frame", {
    Name="Main",
    Size=UDim2.new(0,400,0,450), -- Redimensionado
    Position=UDim2.new(0.5,-200,0.5,-225),
    BackgroundColor3=Color3.fromRGB(20,20,30), -- Dark Mode
    BorderSizePixel=0,
    Parent=screen,
    Active = true,
    Draggable = true,
    ZIndex = 10
})
create("UICorner",{Parent=main, CornerRadius=UDim.new(0,12)})

-- Título com Destaque
local titleBar = create("Frame", {
    Parent=main,
    Size=UDim2.new(1,0,0,40),
    BackgroundColor3=Color3.fromRGB(30,30,45),
})
create("UICorner",{Parent=titleBar, CornerRadius=UDim.new(0,12)}) -- Canto superior

-- Gradiente para o Título
local titleGradient = create("UIGradient", {
    Parent = titleBar,
    Color = ColorSequence.new(Color3.fromRGB(255, 120, 0), Color3.fromRGB(255, 170, 0)),
    Rotation = 90
})

create("TextLabel", {
    Parent=titleBar,
    Text="PYRON SCRIPTS AIM ASSIST",
    Font=Enum.Font.Roboto,
    TextSize=20,
    TextColor3=Color3.new(1,1,1),
    BackgroundTransparency=1,
    Position=UDim2.new(0,20,0,0),
    Size=UDim2.new(0,300,1,0),
    TextXAlignment = Enum.TextXAlignment.Left
})

-- Subtítulo
create("TextLabel", {
    Parent=main,
    Text="ENTRE NO DISCORD PARA ATUALIZAÇÕES",
    Font=Enum.Font.Roboto,
    TextSize=12,
    TextColor3 = Color3.fromRGB(150,150,150),
    BackgroundTransparency=1,
    Position=UDim2.new(0,20,0,40),
    Size=UDim2.new(0,300,0,20),
    TextXAlignment = Enum.TextXAlignment.Left
})

-- Minimize (Botão que minimiza para o ícone 'P')
local minBtn = create("TextButton", {
    Parent = titleBar,
    Size = UDim2.new(0,28,0,28),
    Position = UDim2.new(1,-35,0,6),
    BackgroundColor3 = Color3.fromRGB(40, 40, 40), -- Cor de minimizar discreta
    Text = "—", -- Usando traço para indicar minimizar
    Font = Enum.Font.SourceSansBold,
    TextSize = 18,
    TextColor3 = Color3.new(1,1,1)
})
create("UICorner", {Parent=minBtn, CornerRadius=UDim.new(0,6)})

-- Lógica de Minimizar
minBtn.MouseButton1Click:Connect(function()
    -- Salva a posição atual para quando for reabrir
    local currentPos = main.Position

    -- Transição de fechar (opcional, mas mais polido)
    TweenService:Create(main, TweenInfo.new(0.2), {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(currentPos.X.Scale, currentPos.X.Offset + 200, currentPos.Y.Scale, currentPos.Y.Offset + 225) -- Move para o centro enquanto encolhe
    }):Play()

    -- Espera a transição e minimiza
    task.wait(0.2)
    main.Visible = false
    
    -- Coloca o botão minimizado na tela, na posição de onde a janela estava
    minimizedBtn.Position = currentPos -- UDim2.new(0, main.AbsolutePosition.X - 10, 0, main.AbsolutePosition.Y)
    minimizedBtn.Visible = true
end)

-- Lógica de Restaurar
minimizedBtn.MouseButton1Click:Connect(function()
    -- Pega a posição do botão minimizado
    local currentPos = minimizedBtn.Position
    
    main.Position = currentPos
    main.Size = UDim2.new(0, 0, 0, 0) -- Garante que começa pequeno
    main.Visible = true
    minimizedBtn.Visible = false

    -- Transição de abrir
    TweenService:Create(main, TweenInfo.new(0.2), {
        Size = UDim2.new(0,400,0,450),
        Position = UDim2.new(currentPos.X.Scale, currentPos.X.Offset, currentPos.Y.Scale, currentPos.Y.Offset) -- Volta para a posição original
    }):Play()
end)

-- CONTENT FRAME (Separador de Opções)
local contentFrame = create("Frame", {
    Parent = main,
    Position = UDim2.new(0, 0, 0, 65),
    Size = UDim2.new(1, 0, 1, -65),
    BackgroundTransparency = 1,
})
local aimLockContent = create("Frame", {
    Name = "AimLockContent",
    Parent = contentFrame,
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = true
})
local listLayout = create("UIListLayout", {
    Parent = aimLockContent,
    Padding = UDim.new(0, 10),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder -- Usar LayoutOrder para controle
})
local vpad = 10 -- Ponto de partida

-- Função para criar botões Toggle/Switch
local function createToggleSection(parent, name, defaultState, callback)
    local frame = create("Frame", {
        Name = name .. "Section",
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1,
        LayoutOrder = vpad
    })
    
    local label = create("TextLabel", {
        Parent = frame,
        Size = UDim2.new(0.6, 0, 1, 0),
        Text = name,
        Font = Enum.Font.Roboto,
        TextSize = 15,
        TextColor3 = Color3.fromRGB(220, 220, 220),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local btn = create("TextButton", {
        Parent = frame,
        Size = UDim2.new(0, 120, 0, 30),
        Position = UDim2.new(1, -120, 0, 5),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = defaultState and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 40, 40),
        Text = defaultState and "ATIVO" or "INATIVO",
        Font = Enum.Font.Roboto,
        TextSize = 14,
        TextColor3 = Color3.new(1,1,1),
    })
    create("UICorner",{Parent=btn, CornerRadius=UDim.new(0,6)})
    
    btn.MouseButton1Click:Connect(function()
        local newState = callback() -- A função callback deve retornar o novo estado
        
        local targetColor = newState and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 40, 40)
        local targetText = newState and "ATIVO" or "INATIVO"
        
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
        btn.Text = targetText
    end)
    
    frame.Parent = parent
    vpad = vpad + 1
    return btn
end


-- OVERLAY / INDICADOR DE ALVO / FOV CIRCLE (VISUALS)

local overlay = create("Frame", {Parent = screen, Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex=50})

-- FOV CIRCLE (Melhorado o visual)
local circle = create("Frame", {
    Parent = overlay,
    Size = UDim2.new(0, 100, 0, 100), -- Tamanho inicial
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
})
local circleStroke = create("UIStroke", {Parent=circle, Color=Color3.fromRGB(0, 200, 255), Thickness=2}) -- Ciano Neon
create("UICorner", {Parent=circle, CornerRadius=UDim.new(1,0)}) 


-- INDICADOR DE ALVO (Melhorado o visual)
local targetFrame = create("Frame", {
    Parent = overlay,
    Size = UDim2.new(0,16,0,16), -- Reduzido e centralizado no alvo
    AnchorPoint = Vector2.new(0.5,0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 51 -- Deve estar acima do círculo
})
-- Elementos do Target Frame (Cruz)
local crossH = create("Frame", {Parent=targetFrame, Size=UDim2.new(1,0,0,2), Position=UDim2.new(0,0,0.5,-1), BackgroundColor3=Color3.fromRGB(255,0,0), BorderSizePixel=0})
local crossV = create("Frame", {Parent=targetFrame, Size=UDim2.new(0,2,1,0), Position=UDim2.new(0.5,-1,0,0), BackgroundColor3=Color3.fromRGB(255,0,0), BorderSizePixel=0})


-- TOGGLE AIM
local toggle = createToggleSection(aimLockContent, "Aim Assist", enabled, function()
    enabled = not enabled
    
    -- CORREÇÃO PRINCIPAL: Controla a visibilidade do círculo baseado nos dois toggles
    if enabled and FOV_CHECK_ENABLED then
        circle.Visible = true
    else
        circle.Visible = false
        targetFrame.Visible = false
    end

    return enabled 
end)


-- TOGGLE FOV CHECK
local fovToggle = createToggleSection(aimLockContent, "Restrição FOV", FOV_CHECK_ENABLED, function()
    FOV_CHECK_ENABLED = not FOV_CHECK_ENABLED

    -- CORREÇÃO PRINCIPAL: Controla a visibilidade do círculo baseado nos dois toggles
    if FOV_CHECK_ENABLED and enabled then 
        circle.Visible = true
    else
        circle.Visible = false
    end
    
    -- Garante que o slider visual é atualizado
    updateSliderVisual(sliderValue, false)
    return FOV_CHECK_ENABLED
end)


-- SLIDER/INPUT SECTION FRAME (Ajustado para o novo layout)
local sliderFrame = create("Frame", {
    Parent = aimLockContent,
    Size = UDim2.new(1, -40, 0, 70),
    BackgroundTransparency = 1,
    LayoutOrder = vpad
})
vpad = vpad + 1

create("TextLabel",{
    Parent=sliderFrame,
    Text="FOV Multiplier (1-10):", 
    Font=Enum.Font.Roboto,
    TextSize=15,
    TextColor3=Color3.fromRGB(220,220,220),
    BackgroundTransparency=1,
    Position=UDim2.new(0,0,0,0),
    Size=UDim2.new(0,200,0,20),
    TextXAlignment = Enum.TextXAlignment.Left
})

-- INPUT BOX (Ajustado)
local valueBox = create("TextBox", {
    Parent = sliderFrame,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(1, -50, 0, 0),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    Text = "5",
    TextColor3 = Color3.fromRGB(255, 170, 0), -- Destaque Laranja
    Font = Enum.Font.Roboto,
    TextSize = 16,
    ClearTextOnFocus = true
})
create("UICorner", {Parent=valueBox, CornerRadius=UDim.new(0,6)})
create("UIStroke", {Parent=valueBox, Color=Color3.fromRGB(100,100,100), Thickness=1})


-- SLIDER TRACK (Melhorado)
local track = create("Frame", {
    Parent=sliderFrame,
    Position=UDim2.new(0,0,0,35),
    Size=UDim2.new(1,0,0,10),
    BackgroundColor3=Color3.fromRGB(50,50,60),
})
create("UICorner",{Parent=track, CornerRadius=UDim.new(0,5)})

local fill = create("Frame", {
    Parent=track,
    Size=UDim2.new(0,0,1,0),
    Position=UDim2.new(0,0,0,0),
    BackgroundColor3=Color3.fromRGB(255, 120, 0), -- Laranja
})
create("UICorner",{Parent=fill, CornerRadius=UDim.new(0,5)})


-- INFO LABELS
local rangeInfoLabel = create("TextLabel", { 
    Parent = aimLockContent, Name = "RangeInfo",
    Text = "FOV Radius: 275 Pixels | Range 3D: INFINITO", 
    Font = Enum.Font.Roboto,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(0, 200, 255), -- Ciano
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 0, 20),
    Position = UDim2.new(0, 20, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Center,
    LayoutOrder = vpad
})
vpad = vpad + 1


-- MODE BUTTON (Melhorado)
local modeBtn = create("TextButton", {
    Parent = aimLockContent,
    Size = UDim2.new(1, -40, 0, 36),
    Position = UDim2.new(0, 20, 0, 0),
    BackgroundColor3=Color3.fromRGB(40,40,50),
    Text = "Modo: " .. AIM_MODES[currentModeIndex].Name .. " (" .. AIM_MODES[currentModeIndex].Description .. ")",
    Font = Enum.Font.Roboto,
    TextSize = 16,
    TextColor3 = Color3.fromRGB(255, 200, 100), -- Laranja mais claro
    LayoutOrder = vpad
})
create("UICorner",{Parent=modeBtn, CornerRadius=UDim.new(0,8)})
create("UIStroke",{Parent=modeBtn, Color=Color3.fromRGB(80,80,90), Thickness=1})
vpad = vpad + 1
modeBtn.MouseButton1Click:Connect(function()
    currentModeIndex = (currentModeIndex % #AIM_MODES) + 1
    modeBtn.Text = "Modo: " .. AIM_MODES[currentModeIndex].Name .. " (" .. AIM_MODES[currentModeIndex].Description .. ")"
    updateSliderVisual(sliderValue, false) 
end)


-- PLAYER LIST SECTION
local listSectionFrame = create("Frame", {
    Parent = aimLockContent,
    Size = UDim2.new(1, -40, 0, 80), -- Frame para agrupar status e botão
    BackgroundTransparency = 1,
    LayoutOrder = vpad
})
vpad = vpad + 1

-- STATUS
local targetStatus = create("TextLabel", {
    Parent = listSectionFrame,
    Text = "Alvo Fixo: Nenhum (Auto)",
    Font = Enum.Font.Roboto,
    TextSize = 15,
    TextColor3 = Color3.fromRGB(180,180,180),
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Center
})

-- PLAYER LIST BUTTON (Melhorado)
local listBtn = create("TextButton", {
    Parent = listSectionFrame,
    Size = UDim2.new(1, 0, 0, 36),
    Position = UDim2.new(0, 0, 0, 30),
    BackgroundColor3=Color3.fromRGB(0, 100, 200),
    Text = "SELECIONAR PLAYER (LISTA)",
    Font = Enum.Font.Roboto,
    TextSize = 16,
    TextColor3 = Color3.new(1,1,1),
})
create("UICorner",{Parent=listBtn, CornerRadius=UDim.new(0,8)})
create("UIStroke",{Parent=listBtn, Color=Color3.fromRGB(0,120,220), Thickness=1})


-- LISTA DE PLAYERS (Ajustada)
local listFrame = create("Frame", {
    Name="PlayerList",
    Size=UDim2.new(0,250,0,300),
    Position=UDim2.new(1, 10, 0, 0),
    BackgroundTransparency=1,
    Visible=false,
    Parent=main -- Mover para fora do contentFrame
})
local listBg = create("Frame", {
    Parent=listFrame,
    Size=UDim2.new(1,0,1,0),
    BackgroundColor3=Color3.fromRGB(30,30,45),
})
create("UICorner",{Parent=listBg, CornerRadius=UDim.new(0,8)})
create("UIStroke",{Parent=listBg, Color=Color3.fromRGB(60,60,70), Thickness=2})

local offListBtn = create("TextButton", {
    Parent = listFrame,
    Size = UDim2.new(0.9, 0, 0, 30),
    Position = UDim2.new(0.05, 0, 0, 10),
    BackgroundColor3 = Color3.fromRGB(180, 50, 50),
    Text = "LIMPAR ALVO (Auto)",
    Font = Enum.Font.Roboto,
    TextColor3 = Color3.new(1,1,1),
    TextSize = 14
})
create("UICorner", {Parent=offListBtn, CornerRadius=UDim.new(0,6)})

local scroller = create("ScrollingFrame", {
    Parent=listFrame,
    Size=UDim2.new(1,-10,1,-50),
    Position=UDim2.new(0,5,0,45),
    BackgroundTransparency=1,
    ScrollBarThickness=6,
    ScrollBarImageColor3 = Color3.fromRGB(255, 120, 0),
    CanvasSize=UDim2.new(0,0,0,0)
})
local listLayoutPlayers = create("UIListLayout", {Parent=scroller, SortOrder=Enum.SortOrder.Name, Padding=UDim.new(0,5)})

local function refreshPlayerList()
    for _, child in pairs(scroller:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local totalHeight = 0
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            local btn = create("TextButton", {
                Parent = scroller,
                Size = UDim2.new(1,-6,0,30),
                BackgroundColor3 = (selectedTargetPlayer == plr)
                    and Color3.fromRGB(0,150,0)
                    or Color3.fromRGB(50,50,60),
                Text = plr.Name,
                TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.Roboto,
                TextSize = 15
            })
            create("UICorner", {Parent=btn, CornerRadius=UDim.new(0,6)})
            btn.MouseButton1Click:Connect(function()
                selectedTargetPlayer = plr
                targetStatus.Text = "Alvo Fixo: " .. plr.Name
                targetStatus.TextColor3 = Color3.fromRGB(0, 255, 0)
                refreshPlayerList()
                listFrame.Visible = false
            end)
            totalHeight = totalHeight + 35 -- Padding + tamanho do botão
        end
    end
    scroller.CanvasSize = UDim2.new(0,0,0,totalHeight)
end

offListBtn.MouseButton1Click:Connect(function()
    selectedTargetPlayer = nil
    targetStatus.Text = "Alvo Fixo: Nenhum (Auto)"
    targetStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
    refreshPlayerList()
end)

task.spawn(function()
    while true do
        if listFrame.Visible then refreshPlayerList() end
        task.wait(5) -- Diminuído para atualizar mais rápido
    end
end)

listBtn.MouseButton1Click:Connect(function()
    listFrame.Visible = not listFrame.Visible
    if listFrame.Visible then refreshPlayerList() end
end)


-- VISUAL SLIDER UPDATE (AGORA CONTROLA APENAS O FOV)
local function updateSliderVisual(v, fromInput)
    v = math.clamp(v, 1, 10)
    sliderValue = v

    local pct = v / 10
    
    -- Animação suave do preenchimento
    TweenService:Create(fill, TweenInfo.new(0.1), {Size = UDim2.new(pct, 0, 1, 0)}):Play()
    
    local fovRadius = math.floor(FOV_MIN_RADIUS + (FOV_MAX_RADIUS - FOV_MIN_RADIUS) * pct)
    
    -- Atualiza labels
    rangeInfoLabel.Text = string.format("FOV Radius: %d Pixels | Range 3D: INFINITO", fovRadius)
    
    -- Atualiza o círculo
    local size = fovRadius * 2
    circle.Size = UDim2.new(0, size, 0, size)
    
    if not fromInput then
        if v % 1 == 0 then
            valueBox.Text = string.format("%.0f", v)
        else
            valueBox.Text = string.format("%.1f", v)
        end
    end
end

task.defer(function() updateSliderVisual(sliderValue, false) end)

-- EVENTOS UI (Mantidos, mas usando o TweenService para o slider)
valueBox.FocusLost:Connect(function(enterPressed)
    local num = tonumber(valueBox.Text)
    if num then
        num = math.clamp(num, 1, 10)
        updateSliderVisual(num, false)
    else
        updateSliderVisual(sliderValue, false)
    end
end)

track.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local pos = i.Position
        local trackPos = track.AbsolutePosition
        local trackSize = track.AbsoluteSize

        local x = math.clamp(pos.X - trackPos.X, 0, trackSize.X)
        local val = (x / trackSize.X) * 10
        updateSliderVisual(val, true) -- Passa true para não reescrever a caixa de input durante o drag
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        -- Força a atualização do inputbox após o drag
        local v = math.clamp(sliderValue, 1, 10)
        if v % 1 == 0 then
            valueBox.Text = string.format("%.0f", v)
        else
            valueBox.Text = string.format("%.1f", v)
        end
    end
end)


-- ==================== [ LÓGICA DE DETECÇÃO (RANGE 3D SEMPRE INFINITO) ] ====================
-- A lógica principal não foi alterada, apenas a UI foi refeita.

local function getTarget()
    local viewportSize = Camera.ViewportSize
    local screenCenter = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    
    local maxRange = math.huge 

    local fovRadius = 0
    if FOV_CHECK_ENABLED then
        local pct = sliderValue / 10
        fovRadius = FOV_MIN_RADIUS + (FOV_MAX_RADIUS - FOV_MIN_RADIUS) * pct
    end

    local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil end

    -- Checagem de Alvo Fixo (Prioridade 1)
    if selectedTargetPlayer then
        local char = selectedTargetPlayer.Character
        if char and char:FindFirstChild(AIM_PART) and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
            local part = char:FindFirstChild(AIM_PART)
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            
            local dist3D = (part.Position - myRoot.Position).Magnitude
            if dist3D > maxRange then return nil, nil end 

            if FOV_CHECK_ENABLED then
                local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                if dist2D > fovRadius then return nil, nil end 
            end

            if isVisible(part) then
                return part, Vector2.new(screenPos.X, screenPos.Y)
            end
        else
            selectedTargetPlayer = nil
            targetStatus.Text = "Alvo Fixo: Nenhum (Auto)"
            targetStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
            return nil, nil
        end
    end

    -- Lógica de Alvo Automático (Prioridade 2)
    local closestDistCriterion = math.huge
    local closestPart = nil
    local closestPos = nil
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= localPlayer and plr.Character then
            if TEAM_CHECK and plr.Team == localPlayer.Team and plr.Team ~= nil then continue end

            local part = plr.Character:FindFirstChild(AIM_PART)
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChild("Humanoid")

            if part and root and hum and hum.Health > 0 then
                local dist3D = (root.Position - myRoot.Position).Magnitude
                
                if dist3D <= maxRange then 
                    
                    if FOV_CHECK_ENABLED then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        
                        if dist2D <= fovRadius then
                            if isVisible(part) then
                                -- Prioridade no modo FOV é a distância 2D
                                if dist2D < closestDistCriterion then
                                    closestDistCriterion = dist2D
                                    closestPart = part
                                    if onScreen then closestPos = Vector2.new(screenPos.X, screenPos.Y) end
                                end
                            end
                        end
                    else
                        -- Prioridade no modo sem FOV é a distância 3D
                        if isVisible(part) then
                            if dist3D < closestDistCriterion then
                                closestDistCriterion = dist3D
                                closestPart = part
                                
                                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                                if onScreen then closestPos = Vector2.new(screenPos.X, screenPos.Y) end
                            end
                        end
                    end
                end
            end
        end
    end
    
    return closestPart, closestPos
end

-- ==================== [ LOOP DE RENDERIZAÇÃO ] ====================

RunService:BindToRenderStep("PYRON SCRIPTS AIMBOT_Render", Enum.RenderPriority.Camera.Value + 1, function()
    local isCircleVisible = enabled and FOV_CHECK_ENABLED

    -- Controla a visibilidade do círculo fora do bloco de mira para garantir que ele apareça/suma imediatamente
    circle.Visible = isCircleVisible

    if not enabled then
        targetFrame.Visible = false
        return
    end

    local targetPart, screenPos = getTarget()

    if targetPart then
        -- Atualiza o indicador de alvo (targetFrame)
        if screenPos then
            targetFrame.Visible = true
            
            -- Animação suave da posição do alvo
            local currentPos = targetFrame.Position
            
            -- Cor do alvo (Cruz)
            local targetColor = selectedTargetPlayer
                and Color3.fromRGB(0,255,0) -- Alvo Fixo
                or Color3.fromRGB(255, 120, 0) -- Alvo Automático (Laranja de Destaque)
            
            -- Atualiza a posição do targetFrame
            local lerpedX = currentPos.X.Offset + (screenPos.X - currentPos.X.Offset) * 0.2
            local lerpedY = currentPos.Y.Offset + (screenPos.Y - currentPos.Y.Offset) * 0.2
            targetFrame.Position = UDim2.fromOffset(lerpedX, lerpedY)
            
            crossH.BackgroundColor3 = targetColor
            crossV.BackgroundColor3 = targetColor
            
        else
            targetFrame.Visible = false 
        end

        -- Executa a Mira
        local smoothness = AIM_MODES[currentModeIndex].Smoothness
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetPart.Position), smoothness)
    else
        targetFrame.Visible = false
    end
end)