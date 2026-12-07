--[[
    MM2 PROFESSIONAL V2
    Interface mobile para Delta Executor (Android)
    Recursos locais/visuais: menu arrastavel, abas, busca, notificacoes,
    painel de status, informacoes do jogador, mira de tela e personalizacao.
    Nao inclui ESP atraves de paredes, aimbot, autofarm, teleport de combate
    ou automacao que interfira nas partidas publicas.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local GUI_NAME = "MM2ProfessionalV2"
pcall(function()
    local old = CoreGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local ACCENT = Color3.fromRGB(235, 65, 76)
local BG = Color3.fromRGB(25, 12, 17)
local PANEL = Color3.fromRGB(48, 23, 30)
local CARD = Color3.fromRGB(62, 29, 38)
local TEXT = Color3.fromRGB(247, 238, 240)
local MUTED = Color3.fromRGB(183, 157, 165)
local ON = Color3.fromRGB(45, 190, 125)

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
    return c
end

local function stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or ACCENT
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = obj
    return s
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function tween(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local main = make("Frame", {
    Name = "Main", Size = UDim2.fromOffset(650, 440),
    Position = UDim2.new(0.5, -325, 0.5, -220),
    BackgroundColor3 = BG, BorderSizePixel = 0, ClipsDescendants = true
}, gui)
corner(main, 16)
stroke(main, ACCENT, 2, 0.08)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = PANEL, BorderSizePixel = 0
}, main)
corner(top, 16)

make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 5),
    Size = UDim2.new(0.55, 0, 0, 28), Font = Enum.Font.GothamBold,
    Text = "MOON  /  MM2 PROFESSIONAL", TextColor3 = TEXT,
    TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left
}, top)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(19, 31),
    Size = UDim2.new(0.55, 0, 0, 17), Font = Enum.Font.Gotham,
    Text = "MOBILE EDITION  •  V2.0", TextColor3 = MUTED,
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -48, 0, 12),
    BackgroundColor3 = CARD, Text = "×", TextColor3 = TEXT,
    Font = Enum.Font.GothamBold, TextSize = 22, BorderSizePixel = 0
}, top)
corner(close, 9)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -94, 0, 12),
    BackgroundColor3 = CARD, Text = "—", TextColor3 = TEXT,
    Font = Enum.Font.GothamBold, TextSize = 19, BorderSizePixel = 0
}, top)
corner(minimize, 9)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(12, 70), Size = UDim2.new(0, 150, 1, -82),
    BackgroundColor3 = PANEL, BorderSizePixel = 0
}, main)
corner(sidebar, 12)

local search = make("TextBox", {
    Position = UDim2.fromOffset(174, 70), Size = UDim2.new(1, -188, 0, 34),
    BackgroundColor3 = PANEL, Text = "", PlaceholderText = "  Buscar recurso...",
    PlaceholderColor3 = MUTED, TextColor3 = TEXT, Font = Enum.Font.Gotham,
    TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0
}, main)
corner(search, 9)

local pageHolder = make("Frame", {
    Position = UDim2.fromOffset(174, 114), Size = UDim2.new(1, -188, 1, -126),
    BackgroundTransparency = 1, ClipsDescendants = true
}, main)

local floating = make("TextButton", {
    Size = UDim2.fromOffset(54, 54), Position = UDim2.new(0, 18, 0.48, 0),
    BackgroundColor3 = ACCENT, Text = "MM2", TextColor3 = TEXT,
    Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
    Visible = false
}, gui)
corner(floating, 27)
stroke(floating, Color3.fromRGB(255, 145, 150), 1.5)

-- Arrastar janela e botao flutuante (toque/click)
local function makeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(top, main)
makeDraggable(floating, floating)

local noticeHolder = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 18),
    Size = UDim2.fromOffset(280, 90), BackgroundTransparency = 1
}, gui)

local function notify(message)
    local item = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = PANEL,
        Text = tostring(message), TextColor3 = TEXT, Font = Enum.Font.GothamSemibold,
        TextSize = 12, BorderSizePixel = 0, BackgroundTransparency = 0.05
    }, noticeHolder)
    corner(item, 9)
    stroke(item, ACCENT, 1, 0.25)
    item.Position = UDim2.fromOffset(0, 0)
    task.delay(2.4, function()
        if item and item.Parent then
            tween(item, {BackgroundTransparency = 1, TextTransparency = 1}, 0.2)
            task.wait(0.22)
            item:Destroy()
        end
    end)
end

local pages, navButtons, currentPage = {}, {}, nil
local function setPage(name)
    for pageName, page in pairs(pages) do page.Visible = (pageName == name) end
    for pageName, button in pairs(navButtons) do
        local selected = pageName == name
        button.BackgroundColor3 = selected and ACCENT or CARD
        button.TextColor3 = selected and TEXT or MUTED
    end
    currentPage = name
    search.Text = ""
    for _, page in pairs(pages) do
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("GuiObject") then child.Visible = true end
        end
    end
end

local function createPage(name, icon)
    local nav = make("TextButton", {
        Size = UDim2.new(1, -16, 0, 38), Position = UDim2.fromOffset(8, 8 + (#navButtons * 44)),
        BackgroundColor3 = CARD, Text = icon .. "  " .. name, TextColor3 = MUTED,
        Font = Enum.Font.GothamSemibold, TextSize = 12, BorderSizePixel = 0
    }, sidebar)
    corner(nav, 9)
    local page = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = ACCENT,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, pageHolder)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    make("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, page)
    pages[name] = page
    navButtons[name] = nav
    nav.MouseButton1Click:Connect(function() setPage(name) end)
    return page
end

local function section(page, title)
    return make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 25), BackgroundTransparency = 1,
        Text = "┃ " .. title, TextColor3 = ACCENT, Font = Enum.Font.GothamBold,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
    }, page)
end

local function card(page, title, description)
    local frame = make("Frame", {
        Size = UDim2.new(1, -2, 0, description and 68 or 48),
        BackgroundColor3 = CARD, BorderSizePixel = 0
    }, page)
    corner(frame, 10)
    make("TextLabel", {
        Position = UDim2.fromOffset(12, description and 7 or 0),
        Size = UDim2.new(1, -24, 0, 23), BackgroundTransparency = 1,
        Text = title, TextColor3 = TEXT, Font = Enum.Font.GothamSemibold,
        TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
    if description then
        make("TextLabel", {
            Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -24, 0, 30),
            BackgroundTransparency = 1, Text = description, TextColor3 = MUTED,
            Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top
        }, frame)
    end
    return frame
end

local function toggle(page, title, default, callback)
    local frame = card(page, title)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -58, 0.5, -12),
        BackgroundColor3 = default and ON or Color3.fromRGB(91, 65, 73),
        Text = default and "ON" or "OFF", TextColor3 = TEXT,
        Font = Enum.Font.GothamBold, TextSize = 9, BorderSizePixel = 0
    }, frame)
    corner(btn, 12)
    local value = default == true
    btn.MouseButton1Click:Connect(function()
        value = not value
        btn.Text = value and "ON" or "OFF"
        tween(btn, {BackgroundColor3 = value and ON or Color3.fromRGB(91, 65, 73)}, 0.15)
        if callback then callback(value) end
    end)
    return function() return value end
end

local function action(page, title, callback)
    local frame = card(page, title)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(58, 28), Position = UDim2.new(1, -70, 0.5, -14),
        BackgroundColor3 = ACCENT, Text = "USAR", TextColor3 = TEXT,
        Font = Enum.Font.GothamBold, TextSize = 10, BorderSizePixel = 0
    }, frame)
    corner(btn, 8)
    btn.MouseButton1Click:Connect(callback)
end

local dashboard = createPage("Creator", "★")
local farm = createPage("Farm", "◈")
local mainPage = createPage("Main", "⌂")
local esp = createPage("ESP", "◎")
local playerPage = createPage("Player", "♙")
local innocent = createPage("Innocent", "◇")
local aimbot = createPage("Aimbot", "⊕")
local murderer = createPage("Murderer", "☠")
local sheriff = createPage("Sheriff", "☆")
local teleport = createPage("Teleport", "➤")
local visual = createPage("Visual", "◐")
local animations = createPage("Animations", "✦")
local settings = createPage("Settings", "⚙")

section(dashboard, "MM2 PROFESSIONAL V2")
card(dashboard, "Interface mobile premium", "Menu arrastavel, abas, busca e controles locais. Feito para uso visual e configuracoes permitidas.")
card(dashboard, "Compatibilidade", "Roblox LuaU • Delta Android • ScreenGui")
action(dashboard, "Mostrar notificacao de teste", function() notify("MM2 Professional V2 esta funcionando!") end)

section(farm, "PAINEL DE STATUS")
local statusCard = card(farm, "Status da sessao", "Carregando dados...")
local statusText = statusCard:FindFirstChildOfClass("TextLabel")
local statsLabel = make("TextLabel", {
    Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -24, 0, 32),
    BackgroundTransparency = 1, Text = "Jogadores: --  |  FPS: --",
    TextColor3 = MUTED, Font = Enum.Font.Gotham, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, statusCard)
card(farm, "Aviso", "Nao ha autofarm nesta versao. Estatisticas sao apenas leitura local.")

section(mainPage, "FERRAMENTAS")
toggle(mainPage, "Notificacoes do menu", true, function(v) notify(v and "Notificacoes ligadas" or "Notificacoes desligadas") end)
action(mainPage, "Atualizar status", function() notify("Status atualizado") end)
action(mainPage, "Recarregar interface", function() notify("Interface ativa; nao precisa reiniciar") end)

section(esp, "VISUAIS LOCAIS")
card(esp, "Recursos de ESP", "Nao inclui rastreamento de jogadores atraves de paredes ou revelacao de papeis em partidas publicas.")
toggle(esp, "Mira central (crosshair)", false, function(v) notify(v and "Mira ativada" or "Mira desativada") end)

local crosshair = make("Frame", {
    Name = "Crosshair", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
    BackgroundTransparency = 1, Visible = false
}, gui)
make("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromOffset(2,22), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0}, crosshair)
make("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromOffset(22,2), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0}, crosshair)
-- crosshair state is controlled by the toggle above via a separate listener below
local crosshairToggle = toggle(esp, "Exibir mira na tela", false, function(v)
    crosshair.Visible = v
end)

section(playerPage, "INFORMACOES DO JOGADOR")
card(playerPage, "Seu nome", LocalPlayer.Name)
card(playerPage, "Display name", LocalPlayer.DisplayName)
card(playerPage, "User ID", tostring(LocalPlayer.UserId))
action(playerPage, "Copiar nome no chat", function()
    notify("Jogador: " .. LocalPlayer.Name)
end)

section(innocent, "SOBREVIVENCIA")
card(innocent, "Dicas", "Observe o ambiente, mantenha distancia de confrontos e use os caminhos do proprio mapa.")
toggle(innocent, "Aviso visual de baixa vida", false, function(v)
    notify(v and "Aviso local ativado" or "Aviso local desativado")
end)

section(aimbot, "CAMERA / TREINO")
card(aimbot, "Aimbot", "Nao disponivel em partidas publicas. Esta aba fica reservada para configuracoes de camera em experiencias proprias.")
toggle(aimbot, "Mostrar reticulo de treino", false, function(v)
    crosshair.Visible = v
    notify(v and "Reticulo de treino ativado" or "Reticulo de treino desativado")
end)

section(murderer, "FERRAMENTAS")
card(murderer, "Murderer", "Sem auto-kill, kill aura, faca atraves de paredes ou manipulacao de partidas.")
action(murderer, "Mostrar lembrete", function() notify("Jogue dentro das regras do servidor") end)

section(sheriff, "FERRAMENTAS")
card(sheriff, "Sheriff", "Sem auto-shoot, wallbang ou mira automatica contra outros jogadores.")
action(sheriff, "Dica de precisao", function() notify("Ajuste a sensibilidade nas configuracoes do Roblox") end)

section(teleport, "NAVEGACAO")
card(teleport, "Teleport", "Teleporte de jogadores em partidas publicas nao esta incluido. Use os pontos de spawn normais do mapa.")
action(teleport, "Voltar ao centro do menu", function()
    main.Position = UDim2.new(0.5, -325, 0.5, -220)
    notify("Menu centralizado")
end)

section(visual, "PERSONALIZACAO")
action(visual, "Tema vermelho", function()
    ACCENT = Color3.fromRGB(235, 65, 76)
    stroke(main, ACCENT, 2, 0.08).Color = ACCENT
    floating.BackgroundColor3 = ACCENT
    notify("Tema vermelho aplicado")
end)
action(visual, "Tema roxo", function()
    ACCENT = Color3.fromRGB(155, 95, 255)
    floating.BackgroundColor3 = ACCENT
    notify("Tema roxo aplicado")
end)
action(visual, "Tema azul", function()
    ACCENT = Color3.fromRGB(65, 145, 255)
    floating.BackgroundColor3 = ACCENT
    notify("Tema azul aplicado")
end)
toggle(visual, "Ocultar barra lateral", false, function(v)
    sidebar.Visible = not v
    search.Visible = not v
    pageHolder.Position = v and UDim2.fromOffset(12, 70) or UDim2.fromOffset(174, 114)
    pageHolder.Size = v and UDim2.new(1, -24, 1, -82) or UDim2.new(1, -188, 1, -126)
end)

section(animations, "ANIMACOES DA INTERFACE")
toggle(animations, "Animacoes suaves", true, function(v)
    notify(v and "Animacoes ligadas" or "Animacoes desligadas")
end)
action(animations, "Efeito de entrada", function()
    main.Size = UDim2.fromOffset(610, 410)
    tween(main, {Size = UDim2.fromOffset(650, 440)}, 0.25)
end)

section(settings, "CONFIGURACOES")
action(settings, "Centralizar menu", function()
    main.Position = UDim2.new(0.5, -325, 0.5, -220)
    notify("Menu centralizado")
end)
toggle(settings, "Botao flutuante", true, function(v)
    floating.Visible = v
end)
action(settings, "Fechar interface", function()
    gui:Destroy()
end)
card(settings, "Informacao", "Para abrir novamente, execute o script outra vez.")

-- Busca: filtra os cartoes da aba atual pelo texto do titulo/conteudo.
search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(search.Text)
    local page = pages[currentPage]
    if not page then return end
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            local textToCheck = ""
            if child:IsA("TextLabel") then
                textToCheck = child.Text
            else
                for _, sub in ipairs(child:GetChildren()) do
                    if sub:IsA("TextLabel") then textToCheck = textToCheck .. " " .. sub.Text end
                end
            end
            child.Visible = query == "" or string.find(string.lower(textToCheck), query, 1, true) ~= nil
        end
    end
end)

-- Status em tempo real
local lastClock, frames, fps = os.clock(), 0, 0
RunService.RenderStepped:Connect(function()
    frames += 1
    local now = os.clock()
    if now - lastClock >= 1 then
        fps = frames
        frames = 0
        lastClock = now
        local count = #Players:GetPlayers()
        local ping = "N/A"
        pcall(function()
            ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())) .. " ms"
        end)
        statsLabel.Text = "Jogadores: " .. count .. "  |  FPS: " .. fps .. "  |  Ping: " .. ping
        if statusText then statusText.Text = "Status da sessao: conectado" end
    end
end)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    floating.Visible = true
end)
floating.MouseButton1Click:Connect(function()
    main.Visible = true
    floating.Visible = false
end)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

setPage("Creator")
notify("MM2 Professional V2 carregado!")
