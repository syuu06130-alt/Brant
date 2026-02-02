--[[
    ╔══════════════════════════════════════╗
    ║  マイマイニングのブレント Auto Farm  ║
    ║     Created for: しゅう様            ║
    ╚══════════════════════════════════════╝
]]

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- Load Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Create Window
local Window = Rayfield:CreateWindow({
    Name = "マイマイニングのブレント | しゅう様専用",
    LoadingTitle = "Loading Script...",
    LoadingSubtitle = "by しゅう様",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MiningBlentConfig",
        FileName = "Config"
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = true
    },
    KeySystem = false
})

-- Variables
local AutoFarm = false
local AutoSellJewels = false
local AutoSellEggs = false
local AutoSellBrainrots = false
local AutoSellBoxes = false
local AutoCollectBoxes = false
local AutoRebirth = false
local AutoInstantHatch = false
local AutoBuyPickaxe = false
local SelectedEggSpot = nil
local SelectedBrainrotSpot = nil

-- Get Knit
local Knit
task.spawn(function()
    repeat task.wait() until ReplicatedStorage:FindFirstChild("Packages")
    repeat task.wait() until ReplicatedStorage.Packages:FindFirstChild("Knit")
    Knit = require(ReplicatedStorage.Packages.Knit)
    repeat task.wait() until Knit.Player
end)

-- Helper Functions
local function GetService(serviceName)
    if not Knit then return nil end
    return Knit.GetService(Knit, serviceName)
end

local function SafeCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("Error:", result)
    end
    return success, result
end

-- Main Tabs
local MainTab = Window:CreateTab("🏠 Main", nil)
local FarmTab = Window:CreateTab("⛏️ Farm", nil)
local SellTab = Window:CreateTab("💰 Sell", nil)
local EggTab = Window:CreateTab("🥚 Eggs", nil)
local MiscTab = Window:CreateTab("⚙️ Misc", nil)

-- Main Tab Section
local MainSection = MainTab:CreateSection("メイン機能")

local AutoFarmToggle = MainTab:CreateToggle({
    Name = "🪨 Auto Farm (自動採掘)",
    CurrentValue = false,
    Flag = "AutoFarm",
    Callback = function(Value)
        AutoFarm = Value
        if Value then
            Rayfield:Notify({
                Title = "Auto Farm",
                Content = "自動採掘を開始しました",
                Duration = 3,
                Image = nil,
            })
        end
    end,
})

-- Farm Tab
local FarmSection = FarmTab:CreateSection("採掘設定")

FarmTab:CreateButton({
    Name = "📍 Hit Rock (岩を掘る)",
    Callback = function()
        task.spawn(function()
            local service = GetService("RockService")
            if service and service.HitRock then
                SafeCall(service.HitRock, service)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "岩を掘りました",
                    Duration = 2,
                })
            end
        end)
    end,
})

local AutoBuyPickaxeToggle = FarmTab:CreateToggle({
    Name = "🛒 Auto Buy Pickaxe (ツルハシ自動購入)",
    CurrentValue = false,
    Flag = "AutoBuyPickaxe",
    Callback = function(Value)
        AutoBuyPickaxe = Value
    end,
})

FarmTab:CreateButton({
    Name = "🔨 Buy Pickaxe (ツルハシ購入)",
    Callback = function()
        task.spawn(function()
            local service = GetService("PickaxeService")
            if service and service.BuyPickaxe then
                SafeCall(service.BuyPickaxe, service)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "ツルハシを購入しました",
                    Duration = 2,
                })
            end
        end)
    end,
})

-- Sell Tab
local SellSection = SellTab:CreateSection("売却設定")

local AutoSellJewelsToggle = SellTab:CreateToggle({
    Name = "💎 Auto Sell Jewels (宝石自動売却)",
    CurrentValue = false,
    Flag = "AutoSellJewels",
    Callback = function(Value)
        AutoSellJewels = Value
    end,
})

local AutoSellEggsToggle = SellTab:CreateToggle({
    Name = "🥚 Auto Sell Eggs (卵自動売却)",
    CurrentValue = false,
    Flag = "AutoSellEggs",
    Callback = function(Value)
        AutoSellEggs = Value
    end,
})

local AutoSellBrainrotsToggle = SellTab:CreateToggle({
    Name = "🧠 Auto Sell Brainrots (Brainrot自動売却)",
    CurrentValue = false,
    Flag = "AutoSellBrainrots",
    Callback = function(Value)
        AutoSellBrainrots = Value
    end,
})

local AutoSellBoxesToggle = SellTab:CreateToggle({
    Name = "📦 Auto Sell Boxes (ボックス自動売却)",
    CurrentValue = false,
    Flag = "AutoSellBoxes",
    Callback = function(Value)
        AutoSellBoxes = Value
    end,
})

SellTab:CreateButton({
    Name = "💰 Sell All (全て売却)",
    Callback = function()
        task.spawn(function()
            local services = {"JewelService", "EggService", "BrainrotService", "BoxService"}
            local methods = {"SellJewels", "SellEggs", "SellBrainrots", "SellBox"}
            
            for i, serviceName in ipairs(services) do
                local service = GetService(serviceName)
                if service and service[methods[i]] then
                    SafeCall(service[methods[i]], service)
                end
                task.wait(0.1)
            end
            
            Rayfield:Notify({
                Title = "Success",
                Content = "全アイテムを売却しました",
                Duration = 3,
            })
        end)
    end,
})

SellTab:CreateButton({
    Name = "📊 Get Worth (価値を確認)",
    Callback = function()
        task.spawn(function()
            local service = GetService("ValueService")
            if service and service.GetWorth then
                local success, worth = SafeCall(service.GetWorth, service)
                if success then
                    Rayfield:Notify({
                        Title = "Your Worth",
                        Content = "価値: " .. tostring(worth),
                        Duration = 5,
                    })
                end
            end
        end)
    end,
})

-- Egg Tab
local EggSection = EggTab:CreateSection("卵管理")

local AutoCollectBoxesToggle = EggTab:CreateToggle({
    Name = "📦 Auto Collect Boxes (ボックス自動回収)",
    CurrentValue = false,
    Flag = "AutoCollectBoxes",
    Callback = function(Value)
        AutoCollectBoxes = Value
    end,
})

local AutoInstantHatchToggle = EggTab:CreateToggle({
    Name = "⚡ Auto Instant Hatch (即時孵化)",
    CurrentValue = false,
    Flag = "AutoInstantHatch",
    Callback = function(Value)
        AutoInstantHatch = Value
    end,
})

EggTab:CreateButton({
    Name = "🥚 Pick Up Egg (卵を拾う)",
    Callback = function()
        task.spawn(function()
            local service = GetService("EggService")
            if service and service.PickUpEgg then
                SafeCall(service.PickUpEgg, service)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "卵を拾いました",
                    Duration = 2,
                })
            end
        end)
    end,
})

EggTab:CreateButton({
    Name = "📍 Place Egg at Spot (卵を配置)",
    Callback = function()
        task.spawn(function()
            local service = GetService("EggService")
            if service and service.PlaceEggAtSpot then
                SafeCall(service.PlaceEggAtSpot, service, SelectedEggSpot)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "卵を配置しました",
                    Duration = 2,
                })
            end
        end)
    end,
})

EggTab:CreateButton({
    Name = "🐣 Hatch Egg at Spot (卵を孵化)",
    Callback = function()
        task.spawn(function()
            local service = GetService("EggService")
            if service and service.HatchEggAtSpot then
                SafeCall(service.HatchEggAtSpot, service, SelectedEggSpot)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "卵を孵化させました",
                    Duration = 2,
                })
            end
        end)
    end,
})

EggTab:CreateButton({
    Name = "⬇️ Drop Egg (卵をドロップ)",
    Callback = function()
        task.spawn(function()
            local service = GetService("EggService")
            if service and service.DropEgg then
                SafeCall(service.DropEgg, service)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "卵をドロップしました",
                    Duration = 2,
                })
            end
        end)
    end,
})

-- Misc Tab
local MiscSection = MiscTab:CreateSection("その他機能")

local AutoRebirthToggle = MiscTab:CreateToggle({
    Name = "🔄 Auto Rebirth (自動リバース)",
    CurrentValue = false,
    Flag = "AutoRebirth",
    Callback = function(Value)
        AutoRebirth = Value
    end,
})

MiscTab:CreateButton({
    Name = "🔄 Try Rebirth (リバースを試行)",
    Callback = function()
        task.spawn(function()
            local service = GetService("RebirthService")
            if service and service.TryRebirth then
                SafeCall(service.TryRebirth, service)
                Rayfield:Notify({
                    Title = "Rebirth",
                    Content = "リバースを試行しました",
                    Duration = 3,
                })
            end
        end)
    end,
})

local BrainrotSection = MiscTab:CreateSection("🧠 Brainrot管理")

MiscTab:CreateButton({
    Name = "➕ Place Brainrot (Brainrot配置)",
    Callback = function()
        task.spawn(function()
            local service = GetService("BrainrotService")
            if service and service.PlaceBrainrotAtSpot then
                SafeCall(service.PlaceBrainrotAtSpot, service, SelectedBrainrotSpot)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "Brainrotを配置しました",
                    Duration = 2,
                })
            end
        end)
    end,
})

MiscTab:CreateButton({
    Name = "➖ Remove Brainrot (Brainrot削除)",
    Callback = function()
        task.spawn(function()
            local service = GetService("BrainrotService")
            if service and service.RemoveBrainrotFromSpot then
                SafeCall(service.RemoveBrainrotFromSpot, service, SelectedBrainrotSpot)
                Rayfield:Notify({
                    Title = "Success",
                    Content = "Brainrotを削除しました",
                    Duration = 2,
                })
            end
        end)
    end,
})

-- Auto Farm Loop
task.spawn(function()
    while task.wait(0.5) do
        if AutoFarm then
            pcall(function()
                local service = GetService("RockService")
                if service and service.HitRock then
                    service:HitRock()
                end
            end)
        end
    end
end)

-- Auto Sell Loops
task.spawn(function()
    while task.wait(5) do
        if AutoSellJewels then
            pcall(function()
                local service = GetService("JewelService")
                if service and service.SellJewels then
                    service:SellJewels()
                end
            end)
        end
        
        if AutoSellEggs then
            pcall(function()
                local service = GetService("EggService")
                if service and service.SellEggs then
                    service:SellEggs()
                end
            end)
        end
        
        if AutoSellBrainrots then
            pcall(function()
                local service = GetService("BrainrotService")
                if service and service.SellBrainrots then
                    service:SellBrainrots()
                end
            end)
        end
        
        if AutoSellBoxes then
            pcall(function()
                local service = GetService("BoxService")
                if service and service.SellBox then
                    service:SellBox()
                end
            end)
        end
    end
end)

-- Auto Collect Boxes Loop
task.spawn(function()
    while task.wait(3) do
        if AutoCollectBoxes then
            pcall(function()
                local service = GetService("BoxService")
                if service and service.CollectBoxes then
                    service:CollectBoxes()
                end
            end)
        end
    end
end)

-- Auto Rebirth Loop
task.spawn(function()
    while task.wait(10) do
        if AutoRebirth then
            pcall(function()
                local service = GetService("RebirthService")
                if service and service.TryRebirth then
                    service:TryRebirth()
                end
            end)
        end
    end
end)

-- Auto Instant Hatch Loop
task.spawn(function()
    while task.wait(2) do
        if AutoInstantHatch then
            pcall(function()
                local service = GetService("HatchService")
                if service and service.QueueInstantHatch then
                    service:QueueInstantHatch()
                end
            end)
        end
    end
end)

-- Auto Buy Pickaxe Loop
task.spawn(function()
    while task.wait(30) do
        if AutoBuyPickaxe then
            pcall(function()
                local service = GetService("PickaxeService")
                if service and service.BuyPickaxe then
                    service:BuyPickaxe()
                end
            end)
        end
    end
end)

-- Notification
Rayfield:Notify({
    Title = "スクリプト読み込み完了",
    Content = "マイマイニングのブレント | しゅう様専用スクリプト",
    Duration = 5,
    Image = nil,
})

print("マイマイニングのブレント Script loaded successfully!")
print("Made for しゅう様")
