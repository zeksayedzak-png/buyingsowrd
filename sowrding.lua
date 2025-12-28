-- Weapon "Fake Purchase" Simulator
-- يجعل اللعبة تعتقد أننا اشترينا السلاح

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- === محاكاة عملية الشراء ===
function SimulateWeaponPurchase(weaponAssetId)
    print("\n🎯 محاكاة شراء سلاح: " .. weaponAssetId)
    print("=" .. string.rep("=", 40))
    
    local player = Players.LocalPlayer
    
    -- === المرحلة 1: إرسال إشعار شراء وهمي ===
    print("\n[1] 📧 إرسال إشعار شراء...")
    
    -- البحث عن RemoteEvents الخاصة بالشراء
    local purchaseRemotes = {
        "PurchaseItem", "BuyWeapon", "MarketplacePurchase",
        "ConfirmPurchase", "ItemBought", "ProcessPayment"
    }
    
    for _, remoteName in pairs(purchaseRemotes) do
        local remote = ReplicatedStorage:FindFirstChild(remoteName)
        if remote and remote:IsA("RemoteEvent") then
            print("   🔍 وجدت: " .. remoteName)
            
            -- محاولة نماذج مختلفة للبيانات
            local purchaseData = {
                Player = player,
                AssetId = weaponAssetId,
                Price = 0,  -- مجاناً
                Currency = "Robux",
                TransactionId = "FAKE_" .. math.random(100000, 999999),
                Timestamp = os.time()
            }
            
            -- إرسال بيانات الشراء الوهمية
            local success, result = pcall(function()
                remote:FireServer(purchaseData)
                return true
            end)
            
            if success then
                print("   ✅ تم إرسال بيانات شراء وهمية")
            end
        end
    end
    
    -- === المرحلة 2: تزوير إيصال الشراء ===
    print("\n[2] 🧾 إنشاء إيصال وهمي...")
    
    local fakeReceipt = {
        ["PurchaseId"] = "RBX-" .. math.random(1000000, 9999999),
        ["PlayerId"] = player.UserId,
        ["AssetId"] = weaponAssetId,
        ["Currency"] = 0,  -- روبكس وهمي
        ["Price"] = 0,
        ["PurchaseDate"] = DateTime.now():ToIsoDate(),
        ["Status"] = "Completed"
    }
    
    -- محاولة إرسال الإيصال للعبة
    local receiptSuccess, receiptResult = pcall(function()
        -- البحث عن RemoteEvent للإيصالات
        local receiptRemote = ReplicatedStorage:FindFirstChild("ProcessReceipt")
        if receiptRemote then
            receiptRemote:FireServer(fakeReceipt)
            return "تم إرسال الإيصال"
        end
        return "لم يتم العثور على ProcessReceipt"
    end)
    
    print("   " .. (receiptSuccess and "✅ " or "❌ ") .. receiptResult)
    
    -- === المرحلة 3: طلب إعطاء السلاح ===
    print("\n[3] 🎁 طلب منح السلاح...")
    
    -- البحث عن RemoteEvents لمنح العناصر
    local giveRemotes = {
        "GivePurchasedItem", "GrantItem", "AddToInventory",
        "UnlockItem", "RewardPlayer", "AddOwnedItem"
    }
    
    for _, remoteName in pairs(giveRemotes) do
        local remote = ReplicatedStorage:FindFirstChild(remoteName)
        if remote and remote:IsA("RemoteEvent") then
            print("   🔍 وجدت: " .. remoteName)
            
            -- إرسال طلب منح السلاح
            pcall(function()
                remote:FireServer(player, weaponAssetId)
                remote:FireServer(weaponAssetId, player.UserId)
                remote:FireServer({
                    PlayerId = player.UserId,
                    AssetId = weaponAssetId,
                    Reason = "Purchase"
                })
            })
            
            print("   ✅ تم طلب منح السلاح")
        end
    end
    
    -- === المرحلة 4: التحقق من النجاح ===
    print("\n[4] 🔍 التحقق من النتيجة...")
    
    -- الانتظار قليلاً
    task.wait(2)
    
    -- البحث في مخزون اللاعب
    local backpack = player:FindFirstChild("Backpack")
    local foundWeapon = false
    
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local assetId = tool:GetAttribute("AssetId")
                if assetId and tostring(assetId) == tostring(weaponAssetId) then
                    foundWeapon = true
                    print("   🎉 وجدت السلاح في المخزون: " .. tool.Name)
                end
            end
        end
    end
    
    -- التحقق من الـPlayerGui (قد يكون هناك إشعار)
    local playerGui = player:WaitForChild("PlayerGui")
    for _, gui in pairs(playerGui:GetChildren()) do
        if gui.Name:find("Purchase") or gui.Name:find("Success") then
            print("   📱 وجدت إشعار شراء: " .. gui.Name)
            foundWeapon = true
        end
    end
    
    if foundWeapon then
        print("\n" .. string.rep("✅", 40))
        print("🎊 نجحت العملية! تم الحصول على السلاح")
        print(string.rep("✅", 40))
    else
        print("\n" .. string.rep("⚠️", 40))
        print("❌ العملية لم تنجح. يحتاج طرق أخرى")
        print(string.rep("⚠️", 40))
    end
    
    return foundWeapon
end

-- === واجهة المستخدم ===
function CreatePurchaseUI()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    
    -- حذف الواجهة القديمة
    local oldUI = playerGui:FindFirstChild("PurchaseSimulatorUI")
    if oldUI then oldUI:Destroy() end
    
    -- إنشاء الواجهة
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PurchaseSimulatorUI"
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.4, 0, 0.45, 0)
    mainFrame.Position = UDim2.new(0.02, 0, 0.25, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(0, 180, 255)
    
    local title = Instance.new("TextLabel")
    title.Text = "🛒 محاكاة الشراء الوهمي"
    title.Size = UDim2.new(1, 0, 0.12, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- حقل إدخال AssetId
    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(0.9, 0, 0.15, 0)
    inputFrame.Position = UDim2.new(0.05, 0, 0.15, 0)
    inputFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    inputFrame.Parent = mainFrame
    
    local inputLabel = Instance.new("TextLabel")
    inputLabel.Text = "🔢 أدخل AssetId السلاح:"
    inputLabel.Size = UDim2.new(0.4, 0, 1, 0)
    inputLabel.BackgroundTransparency = 1
    inputLabel.TextColor3 = Color3.new(1, 1, 1)
    inputLabel.TextScaled = true
    inputLabel.Font = Enum.Font.Gotham
    inputLabel.Parent = inputFrame
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(0.55, 0, 0.7, 0)
    textBox.Position = UDim2.new(0.4, 0, 0.15, 0)
    textBox.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    textBox.TextColor3 = Color3.new(1, 1, 1)
    textBox.PlaceholderText = "مثال: 1234567890"
    textBox.Text = ""
    textBox.Parent = inputFrame
    
    -- أزرار الأسلحة الشهيرة
    local popularWeapons = {
        {"🗡️ سيف أساسي", 1001},
        {"⚔️ سيف حديدي", 1002},
        {"🔪 سيف ذهبي", 1003},
        {"🏹 قوس", 2001},
        {"🛡️ درع", 3001}
    }
    
    for i, weapon in pairs(popularWeapons) do
        local weaponBtn = Instance.new("TextButton")
        weaponBtn.Text = weapon[1]
        weaponBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
        weaponBtn.Position = UDim2.new(0.05, 0, 0.35 + (i * 0.12), 0)
        weaponBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 150)
        weaponBtn.TextColor3 = Color3.new(1, 1, 1)
        weaponBtn.TextScaled = true
        weaponBtn.Font = Enum.Font.GothamBold
        
        weaponBtn.MouseButton1Click:Connect(function()
            textBox.Text = tostring(weapon[2])
            SimulateWeaponPurchase(weapon[2])
        end)
        
        weaponBtn.Parent = mainFrame
    end
    
    -- زر التشغيل المخصص
    local customBtn = Instance.new("TextButton")
    customBtn.Text = "🚀 تشغيل على AssetId المخصص"
    customBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
    customBtn.Position = UDim2.new(0.05, 0, 0.85, 0)
    customBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    customBtn.TextColor3 = Color3.new(1, 1, 1)
    customBtn.TextScaled = true
    
    customBtn.MouseButton1Click:Connect(function()
        local assetId = tonumber(textBox.Text)
        if assetId then
            SimulateWeaponPurchase(assetId)
        else
            print("❒ أدخل AssetId صحيح")
        end
    end)
    customBtn.Parent = mainFrame
    
    mainFrame.Parent = screenGui
    screenGui.Parent = playerGui
    
    return screenGui
end

-- === بدء التشغيل ===
print("\n" .. string.rep("🛒", 50))
print("🎮 Fake Purchase Simulator v1.0")
print("🎯 يجعل اللعبة تعتقد أنك اشتريت السلاح!")
print(string.rep("🛒", 50))

-- إنشاء الواجهة
CreatePurchaseUI()

-- وظائف سريعة
_G.FakePurchase = SimulateWeaponPurchase
_G.TestWeapon = function(id) return SimulateWeaponPurchase(id or 1001) end

return {
    SimulatePurchase = SimulateWeaponPurchase
}
