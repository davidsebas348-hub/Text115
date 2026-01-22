-- ==========================================
-- AUTO KEYS + AUTO LOCKS TOGGLE (SIN COOLDOWN)
-- ==========================================
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")

-- Toggle global
if _G.AUTO_KEYS_TOGGLE == nil then
    _G.AUTO_KEYS_TOGGLE = true
else
    _G.AUTO_KEYS_TOGGLE = not _G.AUTO_KEYS_TOGGLE
end

print("AUTO KEYS:", _G.AUTO_KEYS_TOGGLE and "ACTIVADO ✅" or "DESACTIVADO ❌")

-- Colores (EN INGLÉS)
local Colors = {
    "Yellow",
    "Green",
    "Purple",
    "Pink",
    "Red",
    "Orange",
    "Blue"
}

-- Backup de prompts originales
if _G.AUTO_KEYS_PROMPT_BACKUP == nil then
    _G.AUTO_KEYS_PROMPT_BACKUP = {}
end
local backup = _G.AUTO_KEYS_PROMPT_BACKUP

-- =========================
-- Funciones auxiliares
-- =========================
local function NoCooldown(prompt)
    if not prompt then return end
    if not backup[prompt] then
        backup[prompt] = {
            HoldDuration = prompt.HoldDuration,
            RequiresLineOfSight = prompt.RequiresLineOfSight,
            MaxActivationDistance = prompt.MaxActivationDistance
        }
    end
    prompt.HoldDuration = 0
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 1000
    prompt.Enabled = true
end

local function RestorePrompt(prompt)
    local data = backup[prompt]
    if data then
        prompt.HoldDuration = data.HoldDuration
        prompt.RequiresLineOfSight = data.RequiresLineOfSight
        prompt.MaxActivationDistance = data.MaxActivationDistance
        backup[prompt] = nil
    end
end

local function GetPrompt(obj)
    for _, v in ipairs(obj:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            return v
        end
    end
end

local function WaitForTool(toolName)
    while not LocalPlayer.Backpack:FindFirstChild(toolName)
      and not Character:FindFirstChild(toolName) do
        RunService.Heartbeat:Wait()
        if not _G.AUTO_KEYS_TOGGLE then return false end
    end
    return true
end

-- =========================
-- Proceso principal
-- =========================
task.spawn(function()
    while _G.AUTO_KEYS_TOGGLE do
        for _, color in ipairs(Colors) do
            local KeyName = color .. " Key"
            local LockName = color .. "Lock"

            -- ===== BUSCAR LLAVE =====
            local Key =
                Workspace:FindFirstChild(KeyName, true) or
                (Workspace:FindFirstChild("SpawnedItems") and
                 Workspace.SpawnedItems:FindFirstChild(KeyName))

            if Key then
                local KeyPrompt = GetPrompt(Key)
                NoCooldown(KeyPrompt)

                -- TP a la llave
                HRP.CFrame = Key:GetPivot() + Vector3.new(0, 3, 0)
                task.wait(0.3)

                -- Activar prompt
                if KeyPrompt then
                    KeyPrompt:InputHoldBegin()
                end

                -- Esperar a que la tool aparezca
                if not WaitForTool(KeyName) then break end
                task.wait(0.2)

                -- ===== BUSCAR LOCK =====
                local Lock = Workspace:FindFirstChild(LockName, true)
                if Lock then
                    local LockPrompt = GetPrompt(Lock)
                    NoCooldown(LockPrompt)

                    -- TP al lock
                    HRP.CFrame = Lock:GetPivot() + Vector3.new(0, 3, 0)
                    task.wait(0.3)

                    -- Activar prompt y esperar a que desaparezca
                    if LockPrompt then
                        LockPrompt:InputHoldBegin()
                        while LockPrompt.Parent and _G.AUTO_KEYS_TOGGLE do
                            RunService.Heartbeat:Wait()
                        end
                    end
                end
            end
        end
        task.wait(0.5) -- pequeña pausa entre ciclos
    end

    -- Restaurar prompts originales al desactivar
    for prompt,_ in pairs(backup) do
        RestorePrompt(prompt)
    end
    print("AUTO KEYS DESACTIVADO ✅")
end)
