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
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Remote Functions
local KnitServices = ReplicatedStorage.Packages._Index["sleitnick_knit@1.4.7"].knit.Services
local MiningService = KnitServices.MiningService
local SellingService = KnitServices.SellingService
local PickaxeService = KnitServices.PickaxeService
local EggService = KnitServices.EggService
local BrainrotService = KnitServices.BrainrotService
local RebirthService = KnitServices.RebirthService

-- Get RemoteFunctions
local HitRockRF = MiningService.RF.HitRock
local SellBrainrotsRF = SellingService.RF.SellBrainrots
local SellJewelsRF = SellingService.RF.SellJewels
local SellEggsRF = SellingService.RF.SellEggs
local BuyPickaxeRF = PickaxeService.RF.BuyPickaxe
local GetWorthRF = SellingService.RF.GetWorth or MiningService.RF.GetWorth

-- Variable for rock detection
local RockDetectionEnabled = false
local DetectedRocks = {}

-- Function to detect nearby rocks
local function detectNearbyRocks()
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return {} end
    
    local rocks = {}
    local hrp = character.HumanoidRootPart.Position
    
    -- Look for rocks in workspace (adjust as needed)
    for _, rock in pairs(workspace:GetChildren()) do
        if rock.Name:find("Rock") or rock.Name:find("Ore") then
            if rock:FindFirstChild("HumanoidRootPart") or rock:FindFirstChild("Main") then
                local rockPos = rock:FindFirstChild("HumanoidRootPart") and rock.HumanoidRootPart.Position or rock:GetPivot().Position
                local distance = (hrp - rockPos).Magnitude
                if distance < 50 then -- Detection range
                    table.insert(rocks, {
                        Object = rock,
                        Position = rockPos,
                        Distance = distance
                    })
                end
            end
        end
    end
    
    return rocks
end

-- Start rock detection thread
task.spawn(function()
    while true do
        if RockDetectionEnabled then
            DetectedRocks = detectNearbyRocks()
        end
        task.wait(1)
    end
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
                        -- Try to hit a detected rock or use default
                        if #DetectedRocks > 0 then
                            table.sort(DetectedRocks, function(a, b)
                                return a.Distance < b.Distance
                            end)
                            
                            local closestRock = DetectedRocks[1]
                            local rockId = closestRock.Object.Name
                            HitRockRF:InvokeServer(rockId)
                        else
                            -- Fallback to default rock ID
                            HitRockRF:InvokeServer("4_1_10_448ccd59")
                        end
                    end)
                end
            end)
        end
    end,
})

MainTab:CreateToggle({
    Name = "岩石検出",
    CurrentValue = false,
    Flag = "RockDetection",
    Callback = function(Value)
        RockDetectionEnabled = Value
        if Value then
            Rayfield:Notify({
                Title = "岩石検出",
                Content = "周囲の岩石を検出中...",
                Duration = 3,
                Image = 4483362458
            })
        end
    end,
})

-- Auto Selling Section
local SellingSection = MainTab:CreateSection("自動売却")

local AutoSellToggle = MainTab:CreateToggle({
    Name = "自動売却",
    CurrentValue = false,
    Flag = "AutoSell",
    Callback = function(Value)
        getgenv().AutoSell = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoSell and task.wait(2) do
                    pcall(function()
                        SellBrainrotsRF:InvokeServer()
                        task.wait(0.2)
                        SellJewelsRF:InvokeServer()
                        task.wait(0.2)
                        SellEggsRF:InvokeServer()
                    end)
                end
            end)
        end
    end,
})

-- Manual Selling Buttons
MainTab:CreateSection("手動売却")

MainTab:CreateButton({
    Name = "Brainrotを売却",
    Callback = function()
        pcall(function()
            SellBrainrotsRF:InvokeServer()
            Rayfield:Notify({
                Title = "売却完了",
                Content = "Brainrotを売却しました",
                Duration = 3,
                Image = 4483362458
            })
        end)
    end,
})

MainTab:CreateButton({
    Name = "宝石を売却",
    Callback = function()
        pcall(function()
            SellJewelsRF:InvokeServer()
            Rayfield:Notify({
                Title = "売却完了",
                Content = "宝石を売却しました",
                Duration = 3,
                Image = 4483362458
            })
        end)
    end,
})

MainTab:CreateButton({
    Name = "卵を売却",
    Callback = function()
        pcall(function()
            SellEggsRF:InvokeServer()
            Rayfield:Notify({
                Title = "売却完了",
                Content = "卵を売却しました",
                Duration = 3,
                Image = 4483362458
            })
        end)
    end,
})

-- Pickaxe Tab
local PickaxeTab = Window:CreateTab("ピッケル", 4483342458)

-- Pickaxe list (update based on actual game pickaxes)
local pickaxes = {
    "Ice Pickaxe",
    "Golden Pickaxe",
    "Diamond Pickaxe",
    "Ruby Pickaxe",
    "Emerald Pickaxe",
    "Obsidian Pickaxe"
}

for _, pickaxeName in pairs(pickaxes) do
    PickaxeTab:CreateButton({
        Name = pickaxeName .. " を購入",
        Callback = function()
            pcall(function()
                BuyPickaxeRF:InvokeServer(pickaxeName)
                Rayfield:Notify({
                    Title = "購入完了",
                    Content = pickaxeName .. " を購入しました",
                    Duration = 3,
                    Image = 4483362458
                })
            end)
        end,
    })
end

-- Auto Buy Pickaxe
PickaxeTab:CreateToggle({
    Name = "自動最強ピッケル購入",
    CurrentValue = false,
    Flag = "AutoBuyPickaxe",
    Callback = function(Value)
        getgenv().AutoBuyPickaxe = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoBuyPickaxe and task.wait(10) do
                    pcall(function()
                        -- Try to buy the best pickaxe available
                        for i = #pickaxes, 1, -1 do
                            local success = pcall(function()
                                BuyPickaxeRF:InvokeServer(pickaxes[i])
                            end)
                            if success then
                                break
                            end
                        end
                    end)
                end
            end)
        end
    end,
})

-- Stats Tab
local StatsTab = Window:CreateTab("統計", 4483354228)

StatsTab:CreateButton({
    Name = "資産を確認",
    Callback = function()
        pcall(function()
            local worth = GetWorthRF:InvokeServer()
            Rayfield:Notify({
                Title = "資産情報",
                Content = "総資産: $" .. tostring(worth),
                Duration = 5,
                Image = 4483362458
            })
        end)
    end,
})

-- Farming Stats Display
local worthDisplay = StatsTab:CreateLabel("資産: 計算中...")
local rocksMined = 0
local rocksLabel = StatsTab:CreateLabel("採掘した岩石: 0")

-- Update stats periodically
task.spawn(function()
    while true do
        task.wait(5)
        if AutoMineToggle.CurrentValue then
            rocksMined = rocksMined + 1
            rocksLabel:Set("採掘した岩石: " .. tostring(rocksMined))
        end
        
        -- Update worth
        pcall(function()
            local worth = GetWorthRF:InvokeServer()
            worthDisplay:Set("資産: $" .. tostring(worth))
        end)
    end
end)

-- Settings Tab
local SettingsTab = Window:CreateTab("設定", 4483356000)

SettingsTab:CreateSection("採掘設定")

SettingsTab:CreateSlider({
    Name = "採掘速度",
    Range = {0.05, 1},
    Increment = 0.05,
    Suffix = "秒",
    CurrentValue = 0.1,
    Flag = "MineSpeed",
    Callback = function(Value)
        getgenv().MineSpeed = Value
    end,
})

SettingsTab:CreateSlider({
    Name = "売却間隔",
    Range = {1, 10},
    Increment = 0.5,
    Suffix = "秒",
    CurrentValue = 2,
    Flag = "SellInterval",
    Callback = function(Value)
        getgenv().SellInterval = Value
    end,
})

-- Rock ID Override
local rockIdInput = SettingsTab:CreateInput({
    Name = "岩石ID (デフォルト)",
    PlaceholderText = "4_1_10_448ccd59",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        getgenv().DefaultRockId = Text
    end,
})

-- Initialize global variables
getgenv().AutoMine = false
getgenv().AutoSell = false
getgenv().AutoBuyPickaxe = false
getgenv().MineSpeed = 0.1
getgenv().SellInterval = 2
getgenv().DefaultRockId = "4_1_10_448ccd59"

-- Load configuration
Window:SelectTab(1)

Rayfield:Notify({
    Title = "マイマイニングスクリプト",
    Content = "読み込み完了！採掘を開始してください。",
    Duration = 5,
    Image = 4483362458
})

-- Instructions
print([[

=== マイマイニングスクリプト使用方法 ===

1. メインタブ:
   - 「自動採掘」: 岩石を自動的に採掘します
   - 「岩石検出」: 周囲の岩石を検出します（オプション）
   - 「自動売却」: アイテムを自動的に売却します

2. ピッケルタブ:
   - 各ピッケルを個別に購入できます
   - 「自動最強ピッケル購入」: 利用可能な最強のピッケルを自動購入

3. 統計タブ:
   - 現在の資産と採掘状況を確認できます

4. 設定タブ:
   - 採掘速度や売却間隔を調整できます
   - デフォルトの岩石IDを変更できます

注意: ゲームの更新により機能しなくなる可能性があります。
]])
