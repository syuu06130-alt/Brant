-- Rayfield Interface Setup
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "マイマイニング | Brent's Game",
    LoadingTitle = "マイマイニングスクリプト",
    LoadingSubtitle = "by しゅう様",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MyMiningScript",
        FileName = "Configuration"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false,
    KeySettings = {
        Title = "キーシステム",
        Subtitle = "キーを入力してください",
        Note = "キーはDiscordで連絡してください",
        FileName = "Key",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = "MYMINING123"
    }
})

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Wait for Knit to be ready
Knit.Start():await()

-- Get Controllers
local MiningController
local EggController
local BrainrotController
local RebirthController
local ShopController

-- Initialize Controllers
task.spawn(function()
    repeat task.wait() until Knit.Controllers.MiningController
    MiningController = Knit.Controllers.MiningController
end)

task.spawn(function()
    repeat task.wait() until Knit.Controllers.EggController
    EggController = Knit.Controllers.EggController
end)

task.spawn(function()
    repeat task.wait() until Knit.Controllers.BrainrotController
    BrainrotController = Knit.Controllers.BrainrotController
end)

task.spawn(function()
    repeat task.wait() until Knit.Controllers.RebirthController
    RebirthController = Knit.Controllers.RebirthController
end)

task.spawn(function()
    repeat task.wait() until Knit.Controllers.ShopController
    ShopController = Knit.Controllers.ShopController
end)

-- Main Tab
local MainTab = Window:CreateTab("メイン", 4483362458)

-- Auto Mining Section
local MiningSection = MainTab:CreateSection("自動採掘")

local AutoMineToggle = MainTab:CreateToggle({
    Name = "自動採掘",
    CurrentValue = false,
    Flag = "AutoMine",
    Callback = function(Value)
        getgenv().AutoMine = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoMine and task.wait(0.1) do
                    pcall(function()
                        MiningController:HitRock()
                    end)
                end
            end)
        end
    end,
})

local AutoSellToggle = MainTab:CreateToggle({
    Name = "自動売却",
    CurrentValue = false,
    Flag = "AutoSell",
    Callback = function(Value)
        getgenv().AutoSell = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoSell and task.wait(1) do
                    pcall(function()
                        -- Sell various items
                        MiningController:SellBrainrots()
                        MiningController:SellJewels()
                        MiningController:SellEggs()
                        MiningController:SellThis() -- 特定アイテム売却
                    end)
                end
            end)
        end
    end,
})

-- Auto Collect Boxes
MainTab:CreateToggle({
    Name = "自動箱回収",
    CurrentValue = false,
    Flag = "AutoCollectBoxes",
    Callback = function(Value)
        getgenv().AutoCollectBoxes = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoCollectBoxes and task.wait(0.5) do
                    pcall(function()
                        MiningController:CollectBoxes()
                    end)
                end
            end)
        end
    end,
})

-- Eggs Tab
local EggsTab = Window:CreateTab("卵システム", 4483345930)

-- Auto Egg Management
EggsTab:CreateToggle({
    Name = "自動卵収集",
    CurrentValue = false,
    Flag = "AutoPickEggs",
    Callback = function(Value)
        getgenv().AutoPickEggs = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoPickEggs and task.wait(0.3) do
                    pcall(function()
                        EggController:PickUpEgg()
                    end)
                end
            end)
        end
    end,
})

EggsTab:CreateToggle({
    Name = "自動卵設置",
    CurrentValue = false,
    Flag = "AutoPlaceEggs",
    Callback = function(Value)
        getgenv().AutoPlaceEggs = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoPlaceEggs and task.wait(0.5) do
                    pcall(function()
                        EggController:PlaceEggAtSpot()
                    end)
                end
            end)
        end
    end,
})

EggsTab:CreateToggle({
    Name = "自動孵化",
    CurrentValue = false,
    Flag = "AutoHatch",
    Callback = function(Value)
        getgenv().AutoHatch = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoHatch and task.wait(0.7) do
                    pcall(function()
                        EggController:HatchEggAtSpot()
                    end)
                end
            end)
        end
    end,
})

-- Instant Hatch Button
EggsTab:CreateButton({
    Name = "即時孵化キュー",
    Callback = function()
        pcall(function()
            EggController:QueueInstantHatch()
        end)
    end,
})

-- Brainrot Tab
local BrainrotTab = Window:CreateTab("Brainrot管理", 4483348021)

BrainrotTab:CreateToggle({
    Name = "自動Brainrot配置",
    CurrentValue = false,
    Flag = "AutoPlaceBrainrot",
    Callback = function(Value)
        getgenv().AutoPlaceBrainrot = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoPlaceBrainrot and task.wait(0.4) do
                    pcall(function()
                        BrainrotController:PlaceBrainrotAtSpot()
                    end)
                end
            end)
        end
    end,
})

BrainrotTab:CreateToggle({
    Name = "自動Brainrot回収",
    CurrentValue = false,
    Flag = "AutoRemoveBrainrot",
    Callback = function(Value)
        getgenv().AutoRemoveBrainrot = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoRemoveBrainrot and task.wait(0.4) do
                    pcall(function()
                        BrainrotController:RemoveBrainrotFromSpot()
                    end)
                end
            end)
        end
    end,
})

-- Rebirth Tab
local RebirthTab = Window:CreateTab("リバース", 4483350714)

-- Auto Rebirth
RebirthTab:CreateToggle({
    Name = "自動リバース",
    CurrentValue = false,
    Flag = "AutoRebirth",
    Callback = function(Value)
        getgenv().AutoRebirth = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoRebirth and task.wait(1) do
                    pcall(function()
                        RebirthController:TryRebirth()
                    end)
                end
            end)
        end
    end,
})

-- Shop Tab
local ShopTab = Window:CreateTab("ショップ", 4483352461)

-- Auto Buy Best Pickaxe
ShopTab:CreateToggle({
    Name = "自動最強ピッケル購入",
    CurrentValue = false,
    Flag = "AutoBuyPickaxe",
    Callback = function(Value)
        getgenv().AutoBuyPickaxe = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoBuyPickaxe and task.wait(5) do
                    pcall(function()
                        ShopController:BuyPickaxe()
                    end)
                end
            end)
        end
    end,
})

-- Utility Tab
local UtilityTab = Window:CreateTab("ユーティリティ", 4483354228)

-- Get Worth Button
UtilityTab:CreateButton({
    Name = "資産確認",
    Callback = function()
        pcall(function()
            local worth = MiningController:GetWorth()
            Rayfield:Notify({
                Title = "資産情報",
                Content = "総資産: " .. tostring(worth),
                Duration = 5,
                Image = 4483362458
            })
        end)
    end,
})

-- Drop All Eggs
UtilityTab:CreateButton({
    Name = "全卵ドロップ",
    Callback = function()
        pcall(function()
            EggController:DropEgg()
        end)
    end,
})

-- Sell Box
UtilityTab:CreateButton({
    Name = "箱を売却",
    Callback = function()
        pcall(function()
            MiningController:SellBox()
        end)
    end,
})

-- Performance Settings
UtilityTab:CreateSection("パフォーマンス設定")

UtilityTab:CreateSlider({
    Name = "採掘間隔",
    Range = {0, 1},
    Increment = 0.1,
    Suffix = "秒",
    CurrentValue = 0.1,
    Flag = "MineDelay",
    Callback = function(Value)
        getgenv().MineDelay = Value
    end,
})

-- Initialize global variables
getgenv().AutoMine = false
getgenv().AutoSell = false
getgenv().AutoCollectBoxes = false
getgenv().AutoPickEggs = false
getgenv().AutoPlaceEggs = false
getgenv().AutoHatch = false
getgenv().AutoPlaceBrainrot = false
getgenv().AutoRemoveBrainrot = false
getgenv().AutoRebirth = false
getgenv().AutoBuyPickaxe = false
getgenv().MineDelay = 0.1

Rayfield:Notify({
    Title = "マイマイニングスクリプト",
    Content = "読み込み完了！各機能を有効化してください。",
    Duration = 5,
    Image = 4483362458
})
