local Translations = {
    ["Auto Farms"] = "自动",
    ["Auto join world"] = "自动刷世界等级",
    ["Endless Mode battle [World]"] = "无尽模式（需要打开第1个才能使用）",
    ["Auto max choose [World]"] = "自动选择最高难度",
    ["Join world"] = "等级选择（需要达到对应等级）",
    ["Auto join dungeon"] = "自动加入地下城",
    ["Show Ore Dungeon Key 2/2"] = "显示矿石地下城钥匙2/2",
    ["Join dungeon"] = "加入对应地下城",
    ["Join dungeon difficulty"] = "地下城难度",
    ["Ore Dungeon"] = "矿石地下城",
    ["Gold Dungeon"] = "黄金地下城",
    ["Gem Dungeon"] = "宝石地下城",
    ["Rune Dungeon"] = "符文地下城",
    ["Relic Dungeon"] = "遗迹地下城",
    ["Hover Dungeon"] = "悬浮地下场",
    ["Auto dodge"] = "自动闪避",
    ["Speed auto dodge"] = "自动闪避速度",
    ["Radius auto dodge"] = "自动闪避半径",
    ["Height auto dodge"] = "自动闪避高度",
    ["More Autos"] = "额外自动",
    ["Auto quest / Mailbox [Beta]"] = "自动任务或邮箱",
    ["Set Delay AutoQuest/Mailbox"] = "调整自动任务或邮箱延迟",
    ["Auto Farmland"] = "自动农田",
    ["Set Delay Auto Farmland"] = "自动农田延迟",
    ["OPEN GUI"] = "外部打开",
    ["OpenGUI Crafting Altar"] = "打开炼器台",
    ["OpenGUI Elixir Furnace"] = "打开炼丹炉",
    ["OpenGUI Roulette"] = "打开抽奖轮盘",
    ["OpenGUI Battle"] = "打开世界",
    ["OpenGUI Daily Quest"] = "打开每日任务",
    ["OpenGUI Mailbox"] = "打开来信",
    ["OpenGUI Chat world"] = "打开世界聊天群",
    ["Misc"] = "杂项",
    ["Safe Mode [Beta]"] = "安全模式（没什么用）",
    ["Auto join/dungeon next stage [Beta]"] = "自动下一个阶段",
    ["- Auto next stage [WORLD]"] = "自动下一个世界",
    ["Auto next stage [Dungeon]"] = "自动下一个地下城",
    ["Select bypass world"] = "选择绕过世界（没有用）",
    ["Lock AFKMODE ON"] = "开启挂机模式",
    ["Unlock gamepass [Auto Crafting]"] = "解锁游戏通行证",
    ["Visit Player"] = "前往查看玩家",
    ["Select the player to visit"] = "选择查看的玩家",
    ["Teleport to Crafting altar"] = "传送炼器台",
    ["Return Home"] = "回家",
    ["Bypass AFKMODE 0sec [Beta]"] = "绕过挂机反作弊模式",
}

local function translateText(text)
    if not text or type(text) ~= "string" then return text end
    
    if Translations[text] then
        return Translations[text]
    end
    
    for en, cn in pairs(Translations) do
        if text:find(en) then
            return text:gsub(en, cn)
        end
    end
    
    return text
end

local function setupTranslationEngine()
    local success, err = pcall(function()
        local oldIndex = getrawmetatable(game).__newindex
        setreadonly(getrawmetatable(game), false)
        
        getrawmetatable(game).__newindex = newcclosure(function(t, k, v)
            if (t:IsA("TextLabel") or t:IsA("TextButton") or t:IsA("TextBox")) and k == "Text" then
                v = translateText(tostring(v))
            end
            return oldIndex(t, k, v)
        end)
        
        setreadonly(getrawmetatable(game), true)
    end)
    
    if not success then
        warn("元表劫持失败:", err)
       
        local translated = {}
        local function scanAndTranslate()
            for _, gui in ipairs(game:GetService("CoreGui"):GetDescendants()) do
                if (gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox")) and not translated[gui] then
                    pcall(function()
                        local text = gui.Text
                        if text and text ~= "" then
                            local translatedText = translateText(text)
                            if translatedText ~= text then
                                gui.Text = translatedText
                                translated[gui] = true
                            end
                        end
                    end)
                end
            end
            
            local player = game:GetService("Players").LocalPlayer
            if player and player:FindFirstChild("PlayerGui") then
                for _, gui in ipairs(player.PlayerGui:GetDescendants()) do
                    if (gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox")) and not translated[gui] then
                        pcall(function()
                            local text = gui.Text
                            if text and text ~= "" then
                                local translatedText = translateText(text)
                                if translatedText ~= text then
                                    gui.Text = translatedText
                                    translated[gui] = true
                                end
                            end
                        end)
                    end
                end
            end
        end
        
        local function setupDescendantListener(parent)
            parent.DescendantAdded:Connect(function(descendant)
                if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
                    task.wait(0.1)
                    pcall(function()
                        local text = descendant.Text
                        if text and text ~= "" then
                            local translatedText = translateText(text)
                            if translatedText ~= text then
                                descendant.Text = translatedText
                            end
                        end
                    end)
                end
            end)
        end
        
        pcall(setupDescendantListener, game:GetService("CoreGui"))
        local player = game:GetService("Players").LocalPlayer
        if player and player:FindFirstChild("PlayerGui") then
            pcall(setupDescendantListener, player.PlayerGui)
        end
        
        while true do
            scanAndTranslate()
            task.wait(3)
        end
    end
end

task.wait(2)

setupTranslationEngine()

local success, err = pcall(function()
--这下面填加载外部脚本
loadstring(game:HttpGet("https://textbin.online/view/raw/4d075cce", true))()


end)

if not success then
    warn("加载失败:", err)
end
