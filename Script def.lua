-- [[ AKIRA MODS - UNIVERSAL SUPREMACY ]] --
-- PARTE 1: NÚCLEO, CRÉDITOS Y SALTO

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "AKIRA MODS | SUPREMACY",
   LoadingTitle = "Iniciando Sistema de Akira...",
   LoadingSubtitle = "Bienvenido de nuevo, Akira",
   ConfigurationSaving = { Enabled = true, FolderName = "AkiraModsConfig" },
   KeySystem = false 
})

-- // VARIABLES GLOBALES // --
_G.JumpPower = 50
_G.InfJump = false
_G.WalkSpeed = 16

local Player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")

-- // PESTAÑA DE INFORMACIÓN (CRÉDITOS) // --
local InfoTab = Window:CreateTab("Akira Mods", 4483362458)

InfoTab:CreateSection("Información del Usuario")
InfoTab:CreateParagraph({Title = "Usuario Actual:", Content = "Akira - Desarrollador Pro"})
InfoTab:CreateParagraph({Title = "Proyecto:", Content = "Akira Mods Universal V1.0"})
InfoTab:CreateParagraph({Title = "Nivel Soportado:", Content = "cualquier telefono de gama baja"})

InfoTab:CreateSection("Créditos")
InfoTab:CreateParagraph({Title = "Creado por:", Content = "Akira Mods & Engine Team"})

-- // PESTAÑA DE MOVIMIENTO (PARTE 1) // --
local MoveTab = Window:CreateTab("Movimiento", 4483362458)

MoveTab:CreateSection("Ajustes de Salto")

MoveTab:CreateSlider({
   Name = "Poder de Salto (Jump)",
   Range = {50, 500},
   Increment = 5,
   Suffix = " Power",
   CurrentValue = 50,
   Callback = function(v) 
       _G.JumpPower = v 
       if Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
           Player.Character:FindFirstChildOfClass("Humanoid").JumpPower = v
           Player.Character:FindFirstChildOfClass("Humanoid").UseJumpPower = true
       end
   end,
})

MoveTab:CreateToggle({
   Name = "Salto Infinito",
   CurrentValue = false,
   Callback = function(v) _G.InfJump = v end,
})

-- // LÓGICA DE SALTO INFINITO // --
UIS.JumpRequest:Connect(function()
    if _G.InfJump and Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
        Player.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

-- Loop para asegurar que el salto se mantenga
task.spawn(function()
    while task.wait(0.1) do
        if Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
            if Player.Character.Humanoid.JumpPower ~= _G.JumpPower then
                Player.Character.Humanoid.UseJumpPower = true
                Player.Character.Humanoid.JumpPower = _G.JumpPower
            end
        end
    end
end)

Rayfield:Notify({
   Title = "AKIRA MODS CARGADO",
   Content = "Parte 1 lista. Esperando Parte 2...",
   Duration = 5
})-- [[ AKIRA MODS - UNIVERSAL SUPREMACY ]] --
-- PARTE 2: MOVIMIENTO AVANZADO (FLY, SPEED & NOCLIP)

-- // VARIABLES DE ESTADO // --
_G.FlyEnabled = false
_G.FlySpeed = 50
_G.Noclip = false

-- // MOTOR DE MOVIMIENTO (BODY PHYSICS) // --
local BV = Instance.new("BodyVelocity")
local BG = Instance.new("BodyGyro")
BV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
BG.P = 9e4

-- // LÓGICA DE MOVIMIENTO INTEGRADA // --
game:GetService("RunService").RenderStepped:Connect(function()
    local char = Player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- Lógica de Vuelo (Modo Sentado)
    if _G.FlyEnabled and hrp and hum then
        BV.Parent = hrp
        BG.Parent = hrp
        BG.CFrame = workspace.CurrentCamera.CFrame
        
        hum.Sit = true -- Estilo Akira Mods (Sentado)
        
        local dir = Vector3.new(0,0,0)
        local cam = workspace.CurrentCamera.CFrame
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.RightVector end
        
        BV.Velocity = dir * _G.FlySpeed
    else
        BV.Parent = nil
        BG.Parent = nil
        -- Solo quitamos el sentado si el Fly se apaga
        if hum and hum.Sit and not _G.FlyEnabled and not _G.Noclip then
            -- hum.Sit = false (Opcional, mejor dejar que el jugador se pare solo)
        end
    end

    -- Lógica de WalkSpeed (Velocidad de Caminado)
    if hum and not _G.FlyEnabled then
        hum.WalkSpeed = _G.WalkSpeed
    end

    -- Lógica de Noclip (Anti-Bypass)
    if _G.Noclip or _G.FlyEnabled then
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- // ELEMENTOS DE LA INTERFAZ (MOVIMIENTO) // --
MoveTab:CreateSection("Velocidad y Vuelo")

MoveTab:CreateSlider({
   Name = "Velocidad de Caminado",
   Range = {16, 300},
   Increment = 5,
   Suffix = " Speed",
   CurrentValue = 16,
   Callback = function(v) _G.WalkSpeed = v end,
})

MoveTab:CreateToggle({
   Name = "Volar (Modo Sentado)",
   CurrentValue = false,
   Callback = function(v) 
       _G.FlyEnabled = v 
       if not v and Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
           Player.Character:FindFirstChildOfClass("Humanoid").Sit = false
       end
   end,
})

MoveTab:CreateSlider({
   Name = "Velocidad de Vuelo",
   Range = {10, 500},
   Increment = 10,
   Suffix = " Fly Speed",
   CurrentValue = 50,
   Callback = function(v) _G.FlySpeed = v end,
})

MoveTab:CreateToggle({
   Name = "Noclip (Atravesar Paredes)",
   CurrentValue = false,
   Callback = function(v) _G.Noclip = v end,
})

Rayfield:Notify({
   Title = "AKIRA MODS",
   Content = "Motores de Física listos. Falta la Parte 3.",
   Duration = 5
})-- [[ AKIRA MODS - UNIVERSAL SUPREMACY ]] --
-- PARTE 3: VISUALES, SERVIDOR Y OPTIMIZACIÓN

-- // VARIABLES DE ESTADO // --
_G.ESP_Clothing = false
_G.FullBright = false
_G.AntiAFK = true

-- // PESTAÑA DE VISUALES // --
local VisualsTab = Window:CreateTab("Visuales", 4483345998)

VisualsTab:CreateSection("Visión de Administrador")

VisualsTab:CreateToggle({
   Name = "ESP: Ver Ropa Real (Sin Brillo)",
   CurrentValue = false,
   Callback = function(v) _G.ESP_Clothing = v end,
})

VisualsTab:CreateToggle({
   Name = "FullBright (Iluminación Total)",
   CurrentValue = false,
   Callback = function(v) _G.FullBright = v end,
})

-- // PESTAÑA DE SERVIDOR // --
local ServerTab = Window:CreateTab("Servidor", 4483362458)

ServerTab:CreateSection("Utilidades")

ServerTab:CreateToggle({
   Name = "Anti-AFK (Evitar Desconexión)",
   CurrentValue = true,
   Callback = function(v) _G.AntiAFK = v end,
})

ServerTab:CreateButton({
   Name = "FPS Boost (Quitar Lag)",
   Callback = function()
       for _, v in pairs(game:GetDescendants()) do
           if v:IsA("BasePart") then
               v.Material = Enum.Material.SmoothPlastic
               v.CastShadow = false
           elseif v:IsA("Texture") or v:IsA("Decal") then
               v:Destroy()
           end
       end
       game:GetService("Lighting").GlobalShadows = false
       Rayfield:Notify({Title = "AKIRA MODS", Content = "Optimización aplicada exitosamente.", Duration = 3})
   end,
})

ServerTab:CreateButton({
   Name = "Re-Join (Mismo Servidor)",
   Callback = function()
       game:GetService("TeleportService"):Teleport(game.PlaceId, Player)
   end,
})

-- // BUCLES LÓGICOS (VISUALES Y SERVIDOR) // --

-- Bucle de ESP Premium (Ropa Real)
task.spawn(function()
    while task.wait(1) do
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= Player and p.Character then
                local h = p.Character:FindFirstChild("AkiraHigh")
                if _G.ESP_Clothing then
                    if not h then
                        h = Instance.new("Highlight", p.Character)
                        h.Name = "AkiraHigh"
                    end
                    h.FillTransparency = 1 -- El secreto para ver solo la ropa
                    h.OutlineColor = Color3.fromRGB(0, 255, 255) -- Contorno Cyan
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                elseif h then
                    h:Destroy()
                end
            end
        end
    end
end)

-- Bucle de Iluminación y Anti-AFK
game:GetService("RunService").RenderStepped:Connect(function()
    if _G.FullBright then
        game:GetService("Lighting").Ambient = Color3.new(1, 1, 1)
        game:GetService("Lighting").OutdoorAmbient = Color3.new(1, 1, 1)
    end
end)

local VirtualUser = game:GetService("VirtualUser")
Player.Idled:Connect(function()
    if _G.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- // NOTIFICACIÓN FINAL // --
Rayfield:Notify({
   Title = "INSTALACIÓN EXITOSA",
   Content = "Akira Mods Universal Supremacy V1 cargado al 100%.",
   Duration = 8
})

print("AKIRA MODS: SCRIPT FINALIZADO Y OPERATIVO")