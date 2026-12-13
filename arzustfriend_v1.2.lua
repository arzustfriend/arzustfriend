-- arzustfriend v1.2.0 / Cyberpunk Edition
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Studio prototype: controls affect local UI preferences only, not game rewards or mechanics.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("arzustfriend")
if previous then previous:Destroy() end

local C = {bg=Color3.fromRGB(12,9,19), panel=Color3.fromRGB(25,16,37),
    neon=Color3.fromRGB(192,132,252), text=Color3.fromRGB(233,213,255),
    muted=Color3.fromRGB(161,143,188), active=Color3.fromRGB(64,29,104),
    line=Color3.fromRGB(66,42,99)}
local function make(class, props, host)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=host
    return o
end
local function round(o,r)
    make("UICorner",{CornerRadius=UDim.new(0,r or 8)},o)
end
local function label(host,text,x,y,w,h,size,color)
    return make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),Text=text,TextSize=size,Font=Enum.Font.GothamMedium,
        TextColor3=color or C.text,TextXAlignment=Enum.TextXAlignment.Left},host)
end
local function button(host,text,x,y,w,h)
    local b=make("TextButton",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=C.panel,Text=text,TextColor3=C.text,TextSize=14,
        Font=Enum.Font.GothamMedium,AutoButtonColor=true},host)
    round(b); return b
end
local function scroll(host,x,y,w,h)
    local f=make("ScrollingFrame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,
        ScrollBarImageColor3=C.neon,CanvasSize=UDim2.new(),
        AutomaticCanvasSize=Enum.AutomaticSize.None,ScrollingDirection=Enum.ScrollingDirection.Y},host)
    return f
end
local gui=make("ScreenGui",{Name="arzustfriend",ResetOnSpawn=false,DisplayOrder=20,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling},parent)
local root=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},gui)
local win=make("Frame",{Size=UDim2.fromOffset(800,460),Position=UDim2.fromScale(.5,.5),
    AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.bg,ClipsDescendants=true},root)
round(win,12); make("UIStroke",{Color=C.neon,Thickness=1.5},win)
local scale=make("UIScale",{Scale=1},win)
local collapsed=false
local function dimensions()
    return 800,collapsed and 66 or 460
end
local function clampPosition(x,y)
    local s=root.AbsoluteSize
    if s.X<=0 or s.Y<=0 then return end
    local w,h=dimensions(); local hw,hh=w*scale.Scale/2,h*scale.Scale/2
    win.Position=UDim2.fromOffset(math.clamp(x,hw,math.max(hw,s.X-hw)),
        math.clamp(y,hh,math.max(hh,s.Y-hh)))
end
local function resize()
    local s=root.AbsoluteSize
    if s.X<=0 or s.Y<=0 then return end
    local w,h=800,460
    scale.Scale=math.max(.05,math.min(1,(s.X-16)/w,(s.Y-16)/h))
    win.Position=UDim2.fromScale(.5,.5)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local header=make("Frame",{Size=UDim2.fromOffset(800,66),BackgroundTransparency=1},win)
local grip=make("Frame",{Size=UDim2.fromOffset(660,66),BackgroundTransparency=1,Active=true},header)
label(grip,"arzustfriend.",20,7,600,30,25,C.neon)
label(grip,"CYBERPUNK // V1.2.0 // STUDIO DEMO",22,37,600,20,12,C.muted)
local mini=button(header,"—",704,16,32,32)
local close=button(header,"×",746,16,32,32)
local reopen=button(root,"AF // OPEN",12,12,116,44); reopen.Visible=false
local body=make("Frame",{Position=UDim2.fromOffset(0,66),Size=UDim2.fromOffset(800,394),BackgroundTransparency=1},win)
local search=make("TextBox",{Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(156,36),
    BackgroundColor3=C.panel,Text="",PlaceholderText="Find menu...",PlaceholderColor3=C.muted,
    TextColor3=C.text,TextSize=14,Font=Enum.Font.GothamMedium,ClearTextOnFocus=false},body)
round(search); make("UIStroke",{Color=C.line,Thickness=1},search)
local side=scroll(body,12,52,168,304)
local panel=make("Frame",{Position=UDim2.fromOffset(188,8),Size=UDim2.fromOffset(600,348),BackgroundColor3=C.panel},body)
round(panel,10); make("UIStroke",{Color=C.line,Thickness=1},panel)
local title=label(panel,"SYSTEM / DASHBOARD",16,10,568,29,17,C.neon)
local content=scroll(panel,16,48,568,286)
local footer=label(body,"READY // LOCAL UI ONLY",20,360,760,27,12,C.muted)
local names={"Dashboard","Farming","Chests","Equipment","Pickup","Drill","Upgrades","Combat","World","Settings"}
-- These are display/preferences in a prototype; no target-game API is assumed.
local modules={
    Farming={{"Farming status display",true},{"Show farming timer preference",true}},
    Chests={{"Chest log display",true},{"Show chest preferences",false}},
    Equipment={{"Equipment panel",true},{"Show gear preferences",false}},
    Pickup={{"Item log display",true},{"Shard log display",true}},
    Drill={{"Drill status display",true},{"Fuel indicator display",true}},
    Upgrades={{"Upgrade planner",true},{"Show budget preferences",true}},
    Combat={{"Combat status display",true}},
    World={{"World information display",true}},
    Settings={{"Show session footer",true},{"Menu animations",true}},
}
local prefs={}
local function resetPreferences()
    for _,name in ipairs(names) do
        prefs[name]={}
        for _,item in ipairs(modules[name] or {}) do prefs[name][item[1]]=item[2] end
    end
end
resetPreferences()
local sessionStart=os.clock()
local sessionLabel=nil
local function sessionText()
    local seconds=math.max(0,math.floor(os.clock()-sessionStart))
    return string.format("Session: %02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
end
local tabs={}
local selected="Dashboard"
local function setFooter(message)
    footer.Text=message
    footer.Visible=prefs.Settings["Show session footer"]
end
local function clearContent()
    sessionLabel=nil
    for _,o in ipairs(content:GetChildren()) do o:Destroy() end
    content.CanvasPosition=Vector2.zero
end
local function card(y,h)
    local f=make("Frame",{Position=UDim2.fromOffset(0,y),Size=UDim2.fromOffset(552,h),
        BackgroundColor3=C.bg},content)
    round(f); make("UIStroke",{Color=C.line,Thickness=1},f); return f
end
local function render(name)
    selected=name; title.Text="SYSTEM / "..string.upper(name); clearContent()
    for n,b in pairs(tabs) do
        local target=n==name and C.active or C.panel
        if prefs.Settings["Menu animations"] then
            TweenService:Create(b,TweenInfo.new(.15),{BackgroundColor3=target}):Play()
        else b.BackgroundColor3=target end
    end
    if name=="Dashboard" then
        local f=card(2,100)
        label(f,"Welcome, "..player.DisplayName,14,10,524,30,22,C.neon)
        label(f,"Drill to Earth's Core / reference project",14,43,524,22,14)
        label(f,"Mode: local interface test (not game integration)",14,68,524,20,12,C.muted)
        local stats=card(114,102)
        label(stats,"SYSTEM ONLINE   /   10 MENUS",14,10,524,30,18)
        label(stats,"Place ID: "..tostring(game.PlaceId),14,43,524,22,14,C.muted)
        sessionLabel=label(stats,sessionText(),14,69,524,20,13,C.muted)
        local info=card(228,52)
        label(info,"Use the sidebar to test each local preference.",14,10,524,32,14)
        content.CanvasSize=UDim2.fromOffset(0,284)
    else
        local intro=card(2,54)
        label(intro,name.." // local preferences",14,5,524,24,17,C.neon)
        label(intro,"No game automation is connected.",14,29,524,20,12,C.muted)
        for i,item in ipairs(modules[name]) do
            local key=item[1]
            local f=card(68+(i-1)*66,54)
            label(f,key,14,8,390,38,15)
            local b=button(f,"",425,9,110,36)
            local function update()
                local enabled=prefs[name][key]
                b.Text=enabled and "ON" or "OFF"
                b.BackgroundColor3=enabled and C.active or C.panel
            end
            update()
            b.Activated:Connect(function()
                prefs[name][key]=not prefs[name][key]; update()
                setFooter(name:upper().." // PREFERENCE UPDATED")
            end)
        end
        local bottom=68+#modules[name]*66
        if name=="Settings" then
            local f=card(bottom,58)
            label(f,"Restore local preferences",14,8,360,40,15)
            local reset=button(f,"RESET",425,11,110,36)
            reset.Activated:Connect(function()
                resetPreferences()
                render("Settings")
                setFooter("SETTINGS // DEFAULTS RESTORED")
            end)
            bottom=bottom+70
        end
        content.CanvasSize=UDim2.fromOffset(0,bottom)
    end
    setFooter(name:upper().." // LOCAL UI ONLY")
end
for i,name in ipairs(names) do
    local b=button(side,string.format("%02d  %s",i,name),0,(i-1)*43,156,37)
    b.TextXAlignment=Enum.TextXAlignment.Left
    make("UIPadding",{PaddingLeft=UDim.new(0,10)},b)
    tabs[name]=b
    b.Activated:Connect(function() render(name) end)
end
local function filterMenus()
    local query=string.lower(search.Text)
    local count=0
    for _,name in ipairs(names) do
        local b=tabs[name]
        local match=string.find(string.lower(name),query,1,true)~=nil
        b.Visible=match
        if match then
            b.Position=UDim2.fromOffset(0,count*43)
            count=count+1
        end
    end
    side.CanvasSize=UDim2.fromOffset(0,count*43)
    side.CanvasPosition=Vector2.zero
end
search:GetPropertyChangedSignal("Text"):Connect(filterMenus)
filterMenus()
render(selected)
task.spawn(function()
    while gui.Parent do
        if sessionLabel and sessionLabel.Parent then sessionLabel.Text=sessionText() end
        task.wait(1)
    end
end)
mini.Activated:Connect(function()
    collapsed=not collapsed; body.Visible=not collapsed
    local w,h=dimensions(); win.Size=UDim2.fromOffset(w,h)
    mini.Text=collapsed and "+" or "—"; resize()
end)
close.Activated:Connect(function() win.Visible=false; reopen.Visible=true end)
reopen.Activated:Connect(function() win.Visible=true; reopen.Visible=false; resize() end)
local dragging,active,start,origin=false,nil,nil,nil
local connections={}
grip.InputBegan:Connect(function(i)
    if dragging then return end
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        dragging=true; active=i; start=i.Position
        local s=root.AbsoluteSize
        origin=Vector2.new(win.Position.X.Scale*s.X+win.Position.X.Offset,
            win.Position.Y.Scale*s.Y+win.Position.Y.Offset)
    end
end)
connections[1]=UIS.InputChanged:Connect(function(i)
    if not dragging then return end
    local isMouse=active.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement
    if i==active or isMouse then
        local d=i.Position-start; clampPosition(origin.X+d.X,origin.Y+d.Y)
    end
end)
connections[2]=UIS.InputEnded:Connect(function(i)
    if i==active or (active and active.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1) then
        dragging=false; active=nil
    end
end)
gui.Destroying:Connect(function()
    for _,connection in ipairs(connections) do connection:Disconnect() end
end)
print("[arzustfriend] v1.2.0 local UI ready")
