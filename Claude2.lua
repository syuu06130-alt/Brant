-- マイマイニング ブレント専用Script by しゅう様
-- Rayfield UI使用

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "マイマイニング ブレント | しゅう様専用",
    LoadingTitle = "しゅう様専用Script",
    LoadingSubtitle = "by Claude",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = nil,
        FileName = "MaiMining_Config"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvite",
        RememberJoins = true
    },
    KeySystem = false
})

-- サービス
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

-- プレイヤー
local LocalPlayer = Players.LocalPlayer

-- Remotes
local MiningService = ReplicatedStorage.Packages._Index["sleitnick_knit@1.4.7"].knit.Services.MiningService.RF
local SellingService = ReplicatedStorage.Packages._Index["sleitnick_knit@1.4.7"].knit.Services.SellingService.RF
local PickaxeService = ReplicatedStorage.Packages._Index["sleitnick_knit@1.4.7"].knit.Services.PickaxeService.RF

-- 設定変数
local Settings = {
    AutoFarm = false,
    AutoSellBrainrots = false,
    AutoSellJewels = false,
    AutoBuyPickaxe = false,
    SelectedPickaxe = "Ice Pickaxe",
    FarmDelay = 0.1
}

-- タブ作成
local MainTab = Window:CreateTab("🎮 メイン", 4483362458)
local SellingTab = Window:CreateTab("💰 販売", 4483362458)
local PickaxeTab = Window:CreateTab("⛏️ ピッケル", 4483362458)
local SettingsTab = Window:CreateTab("⚙️ 設定", 4483362458)

-- 岩を取得する関数
local function GetRocks()
    local rocks = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:match("Rock") or obj:FindFirstChild("Health") then
            table.insert(rocks, obj)
        end
    end
    return rocks
end

-- 岩のIDを取得する関数
local function GetRockId(rock)
    -- 岩のIDを取得する処理（ゲームによって異なる可能性があります）
    if rock:FindFirstChild("RockId") then
        return rock.RockId.Value
    elseif rock:GetAttribute("RockId") then
        return rock:GetAttribute("RockId")
    else
        -- デフォルトのIDフォーマット
        return tostring(rock)
    end
end

-- Auto Farm機能
local function AutoFarm()
    spawn(function()
        while Settings.AutoFarm do
            local success, err = pcall(function()
                local rocks = GetRocks()
                for _, rock in pairs(rocks) do
                    if not Settings.AutoFarm then break end
                    
                    local rockId = GetRockId(rock)
                    MiningService.HitRock:InvokeServer(rockId)
                    wait(Settings.FarmDelay)
                end
            end)
            
            if not success then
                warn("AutoFarm エラー:", err)
            end
            wait(1)
        end
    end)
end

-- Auto Sell Brainrots機能
local function AutoSellBrainrots()
    spawn(function()
        while Settings.AutoSellBrainrots do
            local success, err = pcall(function()
                SellingService.SellBrainrots:InvokeServer()
            end)
            
            if not success then
                warn("AutoSellBrainrots エラー:", err)
            end
            wait(5)
        end
    end)
end

-- Auto Sell Jewels機能
local function AutoSellJewels()
    spawn(function()
        while Settings.AutoSellJewels do
            local success, err = pcall(function()
                SellingService.SellJewels:InvokeServer()
            end)
            
            if not success then
                warn("AutoSellJewels エラー:", err)
            end
            wait(5)
        end
    end)
end

-- Auto Buy Pickaxe機能
local function AutoBuyPickaxe()
    spawn(function()
        while Settings.AutoBuyPickaxe do
            local success, err = pcall(function()
                PickaxeService.BuyPickaxe:InvokeServer(Settings.SelectedPickaxe)
            end)
            
            if not success then
                warn("AutoBuyPickaxe エラー:", err)
            end
            wait(10)
        end
    end)
end

-- メインタブ
local FarmSection = MainTab:CreateSection("自動採掘")

local AutoFarmToggle = MainTab:CreateToggle({
    Name = "🔨 自動採掘",
    CurrentValue = false,
    Flag = "AutoFarmToggle",
    Callback = function(Value)
        Settings.AutoFarm = Value
        if Value then
            AutoFarm()
        end
    end,
})

local FarmDelaySlider = MainTab:CreateSlider({
    Name = "採掘遅延 (秒)",
    Range = {0, 1},
    Increment = 0.05,
    Suffix = "秒",
    CurrentValue = 0.1,
    Flag = "FarmDelaySlider",
    Callback = function(Value)
        Settings.FarmDelay = Value
    end,
})

-- 販売タブ
local SellSection = SellingTab:CreateSection("自動販売")

local AutoSellBrainrotsToggle = SellingTab:CreateToggle({
    Name = "🧠 自動Brainrots販売",
    CurrentValue = false,
    Flag = "AutoSellBrainrotsToggle",
    Callback = function(Value)
        Settings.AutoSellBrainrots = Value
        if Value then
            AutoSellBrainrots()
        end
    end,
})

local AutoSellJewelsToggle = SellingTab:CreateToggle({
    Name = "💎 自動宝石販売",
    CurrentValue = false,
    Flag = "AutoSellJewelsToggle",
    Callback = function(Value)
        Settings.AutoSellJewels = Value
        if Value then
            AutoSellJewels()
        end
    end,
})

local ManualSellButton = SellingTab:CreateButton({
    Name = "全て即座に販売",
    Callback = function()
        pcall(function()
            SellingService.SellBrainrots:InvokeServer()
            SellingService.SellJewels:InvokeServer()
        end)
        Rayfield:Notify({
            Title = "販売完了",
            Content = "全てのアイテムを販売しました",
            Duration = 3,
            Image = 4483362458,
        })
    end,
})

-- ピッケルタブ
local PickaxeSection = PickaxeTab:CreateSection("ピッケル管理")

local PickaxeDropdown = PickaxeTab:CreateDropdown({
    Name = "ピッケル選択",
    Options = {"Wooden Pickaxe", "Stone Pickaxe", "Iron Pickaxe", "Gold Pickaxe", "Diamond Pickaxe", "Ice Pickaxe"},
    CurrentOption = "Ice Pickaxe",
    Flag = "PickaxeDropdown",
    Callback = function(Option)
        Settings.SelectedPickaxe = Option
    end,
})

local AutoBuyPickaxeToggle = PickaxeTab:CreateToggle({
    Name = "⛏️ 自動ピッケル購入",
    CurrentValue = false,
    Flag = "AutoBuyPickaxeToggle",
    Callback = function(Value)
        Settings.AutoBuyPickaxe = Value
        if Value then
            AutoBuyPickaxe()
        end
    end,
})

local BuyPickaxeButton = PickaxeTab:CreateButton({
    Name = "今すぐ購入",
    Callback = function()
        local success, err = pcall(function()
            PickaxeService.BuyPickaxe:InvokeServer(Settings.SelectedPickaxe)
        end)
        
        if success then
            Rayfield:Notify({
                Title = "購入成功",
                Content = Settings.SelectedPickaxe .. " を購入しました",
                Duration = 3,
                Image = 4483362458,
            })
        else
            Rayfield:Notify({
                Title = "購入失敗",
                Content = "エラー: " .. tostring(err),
                Duration = 5,
                Image = 4483362458,
            })
        end
    end,
})

-- 設定タブ
local InfoSection = SettingsTab:CreateSection("情報")

local InfoLabel = SettingsTab:CreateLabel("マイマイニング ブレント専用Script")
local VersionLabel = SettingsTab:CreateLabel("Version: 1.0 | しゅう様専用")

local DestroyButton = SettingsTab:CreateButton({
    Name = "🗑️ UIを閉じる",
    Callback = function()
        Rayfield:Destroy()
    end,
})

-- 起動通知
Rayfield:Notify({
    Title = "しゅう様専用Script",
    Content = "マイマイニング ブレント用Scriptが読み込まれました",
    Duration = 5,
    Image = 4483362458,
})

print("マイマイニング ブレント専用Script by しゅう様 - 読み込み完了")
