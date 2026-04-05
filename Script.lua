getgenv().SHAMPO = true
if game.GameId ~= 4652005960 then return end

local repo = "https://raw.githubusercontent.com/duckyshampao/ShampoV1/main/"
local Library = loadstring(game:HttpGet(repo.."V1"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

--------------------------------------------------
-- WINDOW & TABS
--------------------------------------------------
local Window = Library:CreateWindow({
    Title = "Shampo Hub | Trial Slayer",
    Footer = "Terrority | Oasis Slayer",
    NotifySide = "Right"
})

local Tabs = {
    Main = Window:AddTab("Main", "Main"),
    Skills = Window:AddTab("Skills", "bolt"),
    UI = Window:AddTab("UI Settings", "settings"),
}

local FarmBox = Tabs.Main:AddLeftGroupbox("Combat Tools")
local AutoBox = Tabs.Main:AddRightGroupbox("Automation")

--------------------------------------------------
-- TOOL SYSTEM
--------------------------------------------------
getgenv().SelectedWeapon = nil
getgenv().CombatWeapon = nil

local function fetchTools()
    local t = {}
    if LP:FindFirstChild("Backpack") then
        for _, v in pairs(LP.Backpack:GetChildren()) do
            if v:IsA("Tool") then table.insert(t, v.Name) end
        end
    end
    return t
end

local toolDrop = FarmBox:AddDropdown("RoundTool", {
    Values = fetchTools(),
    Text = "Round Tool (Mode/Buff)",
    Callback = function(v) getgenv().SelectedWeapon = v end
})

local combatDrop = FarmBox:AddDropdown("CombatTool", {
    Values = fetchTools(),
    Text = "Combat Tool (Style)",
    Callback = function(v) getgenv().CombatWeapon = v end
})

FarmBox:AddButton("Refresh Tools", function()
    local tools = fetchTools()
    toolDrop:SetValues(tools)
    combatDrop:SetValues(tools)
end)

--------------------------------------------------
-- AUTO HIT & ATTACH (WITH KEYBINDS)
--------------------------------------------------
local AutoHit = false
local StopAt = 50
getgenv().Height = -6.5
getgenv().Attach = false

task.spawn(function()
    while true do
        task.wait(0.01)
        if AutoHit and not Library.Open then
            local gui = LP.PlayerGui:FindFirstChild("Main")
            if gui then
                local staminaBar = gui.HUD.Stamina.Clipping
                local staminaBg = gui.HUD.Stamina
                if staminaBar and staminaBg then
                     local percent = staminaBar.AbsoluteSize.X / staminaBg.AbsoluteSize.X * 100
                     if percent > StopAt then
                        VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                        VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                     end
                end
            end
        end
    end
end)

-- Auto Hit Toggle + Keybind
local HitToggle = FarmBox:AddToggle("AutoHit", {Text = "Smart Auto Hit", Default = false, Callback = function(v) AutoHit = v end})
HitToggle:AddKeyPicker("AutoHitBind", {Default = "G", NoUI = false, Text = "Auto Hit", SyncToggleState = true})

FarmBox:AddSlider("StopPercent", {Text = "Stop at %", Min = 0, Max = 100, Default = 50, Callback = function(v) StopAt = v end})

-- Attach Toggle + Keybind
local AttachToggle = FarmBox:AddToggle("Attach", {
    Text = "Attach (Back)",
    Default = false,
    Callback = function(v)
        getgenv().Attach = v
        if getgenv().AttachConn then getgenv().AttachConn:Disconnect() end
        if not v then return end
        
        getgenv().AttachConn = RunService.Heartbeat:Connect(function()
            local char = LP.Character
            if not char or not getgenv().Attach then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local mobs = workspace:FindFirstChild("Mobs")
            if not hrp or not mobs then return end
            
            local closest, dist = nil, math.huge
            for _, m in pairs(mobs:GetChildren()) do
                local mHrp = m:FindFirstChild("HumanoidRootPart")
                local hum = m:FindFirstChildWhichIsA("Humanoid")
                if mHrp and hum and hum.Health > 0 then
                    local d = (hrp.Position - mHrp.Position).Magnitude
                    if d < dist then
                        dist = d
                        closest = mHrp
                    end
                end
            end
            
            if closest then
                local pos = closest.Position + closest.CFrame.LookVector * -2.5 + Vector3.new(0, getgenv().Height, 0)
                hrp.CFrame = CFrame.new(pos, closest.Position)
            end
        end)
    end
})
AttachToggle:AddKeyPicker("AttachBind", {Default = "H", NoUI = false, Text = "Attach", SyncToggleState = true})
FarmBox:AddSlider("HeightVal", {Text = "Height Offset", Min = -10, Max = 10, Default = -6.5, Callback = function(v) getgenv().Height = v end})

--------------------------------------------------
-- AUTOMATION (Proceed & Round Tool)
--------------------------------------------------
local UseEachRound = false
local UsedThisRound = false
local AutoProceed = false

local function click_ui(btn)
    if not btn or not btn.Visible then return end
    local x = btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2
    local y = btn.AbsolutePosition.Y + 105 
    VIM:SendMouseButtonEvent(x, y, 0, true, btn, 1)
    VIM:SendMouseButtonEvent(x, y, 0, false, btn, 1)
end

local function useRoundTool()
    if not getgenv().SelectedWeapon then return end
    local char = LP.Character
    local tool = LP.Backpack:FindFirstChild(getgenv().SelectedWeapon)
    if char and tool then char.Humanoid:EquipTool(tool) end
    task.wait(0.4)
    VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    task.wait(0.5)
    if getgenv().CombatWeapon then 
        local cTool = LP.Backpack:FindFirstChild(getgenv().CombatWeapon)
        if char and cTool then char.Humanoid:EquipTool(cTool) end
    end
end

RunService.Heartbeat:Connect(function()
    if AutoProceed then
        local gui = LP:FindFirstChild("PlayerGui")
        if gui then
            pcall(function()
                local tr = gui:FindFirstChild("TrialResult")
                if tr and tr.Frame.Visible then click_ui(tr.Frame.Container.Back.Back.Button) end
                local tu = gui:FindFirstChild("TrialUI")
                if tu and tu.Frame.Visible then click_ui(tu.Frame.Container.Container.Right.Start.Button) end
            end)
        end
    end

    if UseEachRound then
        local mobs = workspace:FindFirstChild("Mobs")
        local alive = false
        if mobs then
            for _, m in pairs(mobs:GetChildren()) do
                if m:FindFirstChildWhichIsA("Humanoid") and m.Humanoid.Health > 0 then
                    alive = true
                    break
                end
            end
        end
        
        if alive and not UsedThisRound then
            UsedThisRound = true
            task.delay(5, function()
                if UseEachRound and UsedThisRound then useRoundTool() end
            end)
        elseif not alive then
            UsedThisRound = false
        end
    end
end)

AutoBox:AddToggle("RoundToggle", {Text = "Use Tool Each Round", Default = false, Callback = function(v) UseEachRound = v; UsedThisRound = false end})

-- Auto Proceed Toggle + Keybind
local ProceedToggle = AutoBox:AddToggle("AutoProceed", {Text = "Auto Proceed Stage", Default = false, Callback = function(v) AutoProceed = v end})
ProceedToggle:AddKeyPicker("ProceedBind", {Default = "Z", NoUI = false, Text = "Auto Proceed", SyncToggleState = true})

--------------------------------------------------
-- SKILL DATABASE
--------------------------------------------------
local MasterSkillList = {
    -- Karate
    {Name = "Jinrai Kicks", CD = 33, Type = "Normal", Style = "Karate"},
    {Name = "Controlled punch", CD = 28, Type = "Normal", Style = "Karate"},
    {Name = "Roundhouse Kick", CD = 28, Type = "Normal", Style = "Karate"},
    {Name = "Side kick", CD = 23, Type = "Normal", Style = "Karate"},
    {Name = "High kick", CD = 22.9, Type = "Normal", Style = "Karate"},
    {Name = "Devil Strike", CD = 50, Type = "Ultimate", Style = "Karate"},

    -- Boxing
    {Name = "Tri-Jab", CD = 13, Type = "Normal", Style = "Boxing"},
    {Name = "Gazelle Punch", CD = 18, Type = "Normal", Style = "Boxing"},
    {Name = "Liver Blow", CD = 23, Type = "Normal", Style = "Boxing"},
    {Name = "White Fang", CD = 23, Type = "Normal", Style = "Boxing"},
    {Name = "Corkscrew", CD = 17.9, Type = "Normal", Style = "Boxing"},
    {Name = "Gatling Knockout", CD = 50, Type = "Ultimate", Style = "Boxing"},

    -- Taekwondo
    {Name = "King’s Horse", CD = 33, Type = "Normal", Style = "Taekwondo"},
    {Name = "540 Kick", CD = 33, Type = "Normal", Style = "Taekwondo"},
    {Name = "Slam Dunk", CD = 43, Type = "Normal", Style = "Taekwondo"},
    {Name = "Jumping Roundhouse", CD = 28, Type = "Normal", Style = "Taekwondo"},
    {Name = "Temple Hook Kick", CD = 27.8, Type = "Normal", Style = "Taekwondo"},
    {Name = "Axe Rampage", CD = 50, Type = "Ultimate", Style = "Taekwondo"},

    -- Capoeira
    {Name = "Roundabout", CD = 22, Type = "Normal", Style = "Capoeira"},
    {Name = "Drill Kick", CD = 28, Type = "Normal", Style = "Capoeira"},
    {Name = "Rolling Axe", CD = 16, Type = "Normal", Style = "Capoeira"},
    {Name = "Crouching Roundhouse", CD = 21, Type = "Normal", Style = "Capoeira"},
    {Name = "Sweeping Round Hook", CD = 28, Type = "Normal", Style = "Capoeira"},
    {Name = "Tinta Tempo", CD = 50, Type = "Ultimate", Style = "Capoeira"},

    -- Judo
    {Name = "Lariat Counter", CD = 26, Type = "Normal", Style = "Judo"},
    {Name = "Sweep Takedown", CD = 18, Type = "Normal", Style = "Judo"},
    {Name = "Lotus Crash", CD = 17.2, Type = "Normal", Style = "Judo"},
    {Name = "Shoulder Throw", CD = 27.2, Type = "Normal", Style = "Judo"},
    {Name = "Demon Grip", CD = 50, Type = "Ultimate", Style = "Judo"},

    -- Kung Fu
    {Name = "Dragon Kick", CD = 27.9, Type = "Normal", Style = "Kung Fu"},
    {Name = "Tiger Hunt", CD = 28, Type = "Normal", Style = "Kung Fu"},
    {Name = "Fajin", CD = 28, Type = "Normal", Style = "Kung Fu"},
    {Name = "Shadowless Kick", CD = 22.9, Type = "Normal", Style = "Kung Fu"},
    {Name = "Palm Strike", CD = 25, Type = "Normal", Style = "Kung Fu"},
    {Name = "1000 Deaths", CD = 60, Type = "Ultimate", Style = "Kung Fu"},

    -- Muay Thai
    {Name = "Cartwheel Kick", CD = 23, Type = "Normal", Style = "Muay Thai"},
    {Name = "Hammer of Burma", CD = 28, Type = "Normal", Style = "Muay Thai"},
    {Name = "Flying Knee", CD = 23, Type = "Normal", Style = "Muay Thai"},
    {Name = "Spinning Elbow", CD = 27.9, Type = "Normal", Style = "Muay Thai"},
    {Name = "Falling Elbow", CD = 23, Type = "Normal", Style = "Muay Thai"},
    {Name = "Raging Flame", CD = 60, Type = "Ultimate", Style = "Muay Thai"}
}

local StyleNames = {"Karate", "Boxing", "Taekwondo", "Capoeira", "Judo", "Kung Fu", "Muay Thai"}

--------------------------------------------------
-- SKILL TAB SETUP
--------------------------------------------------
local SkillSettings = Tabs.Skills:AddLeftGroupbox("Settings")
local StyleBoxes = {}

for i, styleName in ipairs(StyleNames) do
    if i <= 4 then
        StyleBoxes[styleName] = Tabs.Skills:AddRightGroupbox(styleName)
    else
        StyleBoxes[styleName] = Tabs.Skills:AddLeftGroupbox(styleName)
    end
    StyleBoxes[styleName]:AddLabel("Waiting detection...", true)
end

--------------------------------------------------
-- STATE MANAGEMENT
--------------------------------------------------
getgenv().SkillDelay = 6
getgenv().SkillInterval = 3

SkillSettings:AddSlider("SkillDelaySlider", {Text = "Start Delay", Min = 0, Max = 15, Default = 6, Callback = function(v) getgenv().SkillDelay = v end})
SkillSettings:AddSlider("SkillIntervalSlider", {Text = "Skill Interval", Min = 1, Max = 10, Default = 3, Callback = function(v) getgenv().SkillInterval = v end})

local DetectedSkills = {}
local SkillTimers = {}
local NormalCastCount = 0
local TotalNormalSkills = 0
local LastTarget = nil

local function ResetCooldowns()
    SkillTimers = {}
    NormalCastCount = 0
end

local function DetectOwnedSkills()
    local backpack = LP:FindFirstChild("Backpack")
    if not backpack then return end
    
    DetectedSkills = {}
    TotalNormalSkills = 0
    Library:Notify("Scanning", "Searching backpack...")

    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            for _, skillData in pairs(MasterSkillList) do
                if tool.Name == skillData.Name then
                    table.insert(DetectedSkills, skillData)
                    if skillData.Type == "Normal" then
                        TotalNormalSkills = TotalNormalSkills + 1
                    end
                end
            end
        end
    end

    Library:Notify("Success", "Found " .. #DetectedSkills .. " skills!")

    for styleName, box in pairs(StyleBoxes) do
        local texts = {}
        for _, skill in pairs(DetectedSkills) do
            if skill.Style == styleName then
                local tag = skill.Type == "Ultimate" and " [ULT]" or ""
                table.insert(texts, skill.Name .. " (" .. skill.CD .. "s)" .. tag)
            end
        end
        
        if #texts > 0 then
            box:AddLabel("--- Found ---", true)
            for _, txt in pairs(texts) do box:AddLabel(txt, false) end
        end
    end
end

SkillSettings:AddButton("1. Detect Owned Skills", DetectOwnedSkills)

--------------------------------------------------
-- TARGET & RESET LOGIC
--------------------------------------------------
local function GetClosestMob()
    local char = LP.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local mobs = workspace:FindFirstChild("Mobs")
    if not hrp or not mobs then return nil end
    
    local closest, dist = nil, math.huge
    for _, m in pairs(mobs:GetChildren()) do
        local mHrp = m:FindFirstChild("HumanoidRootPart")
        local hum = m:FindFirstChildWhichIsA("Humanoid")
        if mHrp and hum and hum.Health > 0 then
            local d = (hrp.Position - mHrp.Position).Magnitude
            if d < dist then
                dist = d
                closest = m
            end
        end
    end
    return closest
end

--------------------------------------------------
-- SMART SKILL CASTING
--------------------------------------------------
local function CanUseSkill(skillData)
    local lastUsed = SkillTimers[skillData.Name] or 0
    if tick() - lastUsed >= skillData.CD then
        return true
    end
    return false
end

local function CastSkill(skillData)
    local char = LP.Character
    if not char then return false end
    local backpack = LP.Backpack
    local tool = backpack:FindFirstChild(skillData.Name)
    
    if not tool then return false end

    char.Humanoid:EquipTool(tool)
    task.wait(0.15)
    VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    
    -- Flicker
    task.wait(0.05)
    if getgenv().CombatWeapon then
        local cTool = backpack:FindFirstChild(getgenv().CombatWeapon)
        if cTool then char.Humanoid:EquipTool(cTool) end
    end

    SkillTimers[skillData.Name] = tick()
    return true
end

--------------------------------------------------
-- MAIN LOOP (WITH KEYBIND)
--------------------------------------------------
local SkillToggle = AutoBox:AddToggle("AutoSkillMaster", {
    Text = "Start Smart Rotation",
    Default = false,
    Callback = function(v)
        local toggleRef = v
        if v then
            task.spawn(function()
                task.wait(getgenv().SkillDelay)
                
                while toggleRef do
                    local currentTarget = GetClosestMob()
                    
                    if not currentTarget then
                        task.wait(1)
                    else
                        if LastTarget ~= currentTarget then
                            ResetCooldowns()
                            LastTarget = currentTarget
                        end
                        
                        local skillToUse = nil
                        local foundReadySkill = false
                        
                        -- Normal Skilleri Dene
                        for _, skill in pairs(DetectedSkills) do
                            if skill.Type == "Normal" then
                                if CanUseSkill(skill) then
                                    skillToUse = skill
                                    foundReadySkill = true
                                    break
                                end
                            end
                        end
                        
                        -- ULTIMATE MANTIĞI DEĞİŞTİ:
                        -- Artık 2 tur yerine 1 tur (yani toplam normal skill sayısı kadar kullanım) sonunda ultimate deniyor.
                        if not foundReadySkill and TotalNormalSkills > 0 then
                            if NormalCastCount >= TotalNormalSkills then
                                for _, skill in pairs(DetectedSkills) do
                                    if skill.Type == "Ultimate" then
                                        if CanUseSkill(skill) then
                                            skillToUse = skill
                                            -- Ultimate kullanıldığında sayacı sıfırla ki tekrar biriksin
                                            NormalCastCount = 0 
                                            break
                                        end
                                    end
                                end
                            end
                        end
                        
                        if skillToUse then
                            if CastSkill(skillToUse) then
                                if skillToUse.Type == "Normal" then
                                    NormalCastCount = NormalCastCount + 1
                                end
                                task.wait(getgenv().SkillInterval)
                            else
                                task.wait(0.5)
                            end
                        else
                            task.wait(1)
                        end
                    end
                end
            end)
        end
    end
})

-- Skill Toggle için Keybind eklendi
SkillToggle:AddKeyPicker("SkillBind", {Default = "T", NoUI = false, Text = "Auto Skill", SyncToggleState = true})

--------------------------------------------------
-- UI SETTINGS
--------------------------------------------------
local MenuGroup = Tabs.UI:AddLeftGroupbox("Menu Settings")
MenuGroup:AddButton("Unload Script", function() Library:Unload() end)
Library.ToggleKeybind = Enum.KeyCode.RightShift