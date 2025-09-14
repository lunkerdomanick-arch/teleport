-- Roblox Teleport GUI
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

if RunService:IsServer() then return end

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local existing = pg:FindFirstChild("TeleportGUI")
if existing then existing:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "TeleportGUI"
gui.Parent = pg

local function makeButton(text, posY)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0,200,0,60)
    btn.AnchorPoint = Vector2.new(0.5,0.5)
    btn.Position = UDim2.new(0.5,0,0.5,posY)
    btn.BackgroundColor3 = Color3.fromRGB(80,170,255)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextScaled = true
    btn.Text = text
    btn.Parent = gui
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,12)
    return btn
end

local setBtn = makeButton("Set Position",-40)
local tpBtn = makeButton("Teleport",40)

local hoverTween = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function applyHover(btn)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,hoverTween,{Size=UDim2.new(0,220,0,70)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,hoverTween,{Size=UDim2.new(0,200,0,60)}):Play()
    end)
end
applyHover(setBtn)
applyHover(tpBtn)

local function flash(btn,newText,t)
    local old = btn.Text
    btn.Text = newText
    task.delay(t or 1.2,function() if btn.Parent then btn.Text = old end end)
end

local savedPos,savedCFrame
setBtn.MouseButton1Click:Connect(function()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        savedPos = hrp.Position
        savedCFrame = hrp.CFrame
        flash(setBtn,"Saved ✓",1.5)
    end
end)

tpBtn.MouseButton1Click:Connect(function()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and savedPos then
        hrp.CFrame = savedCFrame or CFrame.new(savedPos)
        flash(tpBtn,"Teleported ✓",1.5)
    else
        flash(tpBtn,"No Pos Set",1.5)
    end
end)

UserInputService.InputBegan:Connect(function(input,gp)
    if not gp and input.KeyCode==Enum.KeyCode.R then
        savedPos,savedCFrame=nil,nil
        flash(setBtn,"Cleared",1.2)
        flash(tpBtn,"Cleared",1.2)
    end
end)
