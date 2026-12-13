-- StarterPlayer > StarterPlayerScripts > LocalScript
-- Tek oyunculu tanıtım. İlerleme yalnızca bu oturumda tutulur.
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local gold=Color3.fromRGB(255,210,118)
local ink=Color3.fromRGB(16,41,49)
local function panel(class,parent,name,x,y,width,height)
 local v=Instance.new(class)
 v.Name=name
 v.Position=UDim2.fromScale(x,y)
 v.Size=UDim2.fromScale(width,height)
 v.BackgroundColor3=ink
 v.BorderSizePixel=0
 v.TextColor3=gold
 v.Font=Enum.Font.GothamBold
 v.TextScaled=true
 v.TextWrapped=true
 v.Text=""
 Instance.new("UICorner",v).CornerRadius=UDim.new(0,7)
 Instance.new("UITextSizeConstraint",v).MaxTextSize=18
 v.Parent=parent
 return v
end
gui.Name="Age of Mythology"
gui.DisplayOrder=3
local title=panel("TextLabel",gui,"Başlık",.025,.025,.27,.052)
title.Text="AGE OF MYTHOLOGY  ·  DEMO"
local label=panel("TextLabel",gui,"Görev",.025,.78,.39,.115)
label.TextColor3=Color3.fromRGB(255,242,215)
local compass=panel("TextLabel",gui,"Yön",.025,.083,.27,.05)
local toast=panel("TextButton",gui,"Ödül",.26,.22,.48,.18)
toast.Visible=false
toast.Activated:Connect(function() toast.Visible=false end)
local function celebrate(message)
 toast.Text=message
 toast.Visible=true
 toast.Size=UDim2.fromScale(.48,.04)
 game:GetService("TweenService"):Create(toast,TweenInfo.new(.32,Enum.EasingStyle.Back),{Size=UDim2.fromScale(.48,.18)}):Play()
 task.delay(6,function() if toast.Text==message then toast.Visible=false end end)
end


local scene = Instance.new("Model")
scene.Name = "Nil Vadisi Demo"
scene.Parent = workspace

local function stone(name, position, size, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Material = Enum.Material.Sandstone
    part.Color = Color3.fromHex(color)
    part.Parent = scene
    return part
end

local function station(name, x, action)
    local pillar = stone(name, Vector3.new(x, 2, -15), Vector3.new(3, 4, 3), "224B59")
    stone("Taç", pillar.Position + Vector3.yAxis * 2.2, Vector3.new(3.6, .5, 3.6), "EAB653")
    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText = name
    prompt.ActionText = action
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 10
    prompt.Parent = pillar
    return prompt
end

stone("Kum", Vector3.new(0, -.45, -19), Vector3.new(76, 1, 58), "E2BD80")
local quarry = station("Taş Ocağı", -13, "Blok al")
local site = station("Şantiye", 13, "Bloğu yerleştir")
local layers = {18, 14, 10, 6, 2}
local placed = 0
local carrying = false
local target
local cargo

local function refresh()
    local finished = placed == #layers
    quarry.Enabled = not carrying and not finished
    site.Enabled = carrying and not finished
    compass.Visible = not finished
    target = carrying and site.Parent or quarry.Parent
    if finished then
        label.Text = "Özgür Gezgin  ·  50 altın\nPiramit tamamlandı!"
        celebrate("Yeni rütbe\nÖzgür Gezgin")
    else
        local hint = carrying and "Bloğu şantiyeye götür." or "Taş Ocağı'ndan bir blok al."
        label.Text = ("Çırak İşçi  ·  %d/%d\n%s"):format(placed, #layers, hint)
    end
end

quarry.Triggered:Connect(function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root or not quarry.Enabled then return end
    cargo = stone("Blok", root.Position, Vector3.new(2.4, 1.6, 1.3), "B78B55")
    cargo.CanCollide = false
    cargo.Massless = true
    cargo.CFrame = root.CFrame * CFrame.new(0, 0, -1.8)
    cargo.Anchored = false
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = cargo
    weld.Parent = cargo
    carrying = true
    refresh()
end)

site.Triggered:Connect(function()
    if not carrying or not site.Enabled then return end
    cargo:Destroy()
    cargo = nil
    carrying = false
    placed += 1
    local width = layers[placed]
    local color = placed == #layers and "F7B83A" or "D3A467"
    stone("Kat " .. placed, Vector3.new(13, placed * 2 - 1, -29), Vector3.new(width, 2, width), color)
    refresh()
end)

player.CharacterRemoving:Connect(function()
    if cargo then cargo:Destroy() end
    cargo = nil
    carrying = false
    refresh()
end)

local arrows = {"↑", "↗", "→", "↘", "↓", "↙", "←", "↖"}
refresh()
while compass.Visible and task.wait(.15) do
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera then continue end
    local delta = target.Position - root.Position
    local look = camera.CFrame.LookVector
    local angle = math.atan2(delta.X, -delta.Z) - math.atan2(look.X, -look.Z)
    local arrow = arrows[math.round(angle * 4 / math.pi) % 8 + 1]
    compass.Text = ("%s  %s  ·  %d stud"):format(arrow, target.Name, math.round(delta.Magnitude))
end
