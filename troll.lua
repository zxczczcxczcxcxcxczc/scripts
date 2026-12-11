-- KAYS TROLL | tricks, ragdoll, poses, wall walk and rain in one clean glass menu
-- Executor LocalScript. Run it again to reload it (the old copy closes itself).
-- Default keys: N menu, Z backflip, X front flip, C cartwheel, T spin jump, G ragdoll, V wall walk, Left Ctrl slide, R roll. FUN stuff has no keys until you set them.
-- All remappable in SETTINGS (Backspace = remove). Everything saves automatically.
-- Don't turn on Kays Hub's wall walk at the same time as this one.

local Players      = game:GetService('Players')
local UIS          = game:GetService('UserInputService')
local RunService   = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local HttpService  = game:GetService('HttpService')
local Lighting     = game:GetService('Lighting')
local LP = Players.LocalPlayer
local PG = LP:WaitForChild('PlayerGui')

local SHARED = (type(getgenv)=='function' and getgenv()) or _G
for _,n in ipairs({'KaysTrollCleanup','KaysWallWalkCleanup'}) do
 if type(SHARED[n])=='function' then pcall(SHARED[n]) end
end
local GUI_PARENT = PG
pcall(function() if type(gethui)=='function' then GUI_PARENT = gethui() end end)
for _,par in ipairs({PG, GUI_PARENT}) do
 for _,n in ipairs({'KaysTroll','KaysTrollDrops','KaysTrollKey'}) do local e = par:FindFirstChild(n); if e then e:Destroy() end end
end

------------------------------------------------------------------ KEY SYSTEM
-- Only a fingerprint (SHA-256 hash) of each key is stored here, never the key itself.
-- To add another key, use your private "Key maker" script and paste its line into KEY_HASHES.
local KEY_SALT = 'kt$276bddab220336af:'
local KEY_HASHES = {
 ['24f7717413e09b408724723a45ce5a455b43834e3c2d423e87f399af9c2d6707'] = true,
}
local KEY_FILE = 'KaysTroll_key.txt'

local sha256
do
 local band, bxor, bnot, rrotate, rshift = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
 local K = {0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}
 local M = 4294967296
 function sha256(msg)
  local len = #msg
  local parts = {msg, '\128', string.rep('\0', (55 - len) % 64)}
  local ml = len*8
  for i = 7, 0, -1 do table.insert(parts, string.char(math.floor(ml / 2^(8*i)) % 256)) end
  msg = table.concat(parts)
  local H = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
  local w = {}
  for c = 1, #msg, 64 do
   for i = 0, 15 do
    local a, b, cc, d = msg:byte(c + i*4, c + i*4 + 3)
    w[i] = a*16777216 + b*65536 + cc*256 + d
   end
   for i = 16, 63 do
    local x, y = w[i-15], w[i-2]
    local s0 = bxor(rrotate(x,7), rrotate(x,18), rshift(x,3))
    local s1 = bxor(rrotate(y,17), rrotate(y,19), rshift(y,10))
    w[i] = (w[i-16] + s0 + w[i-7] + s1) % M
   end
   local a, b, cc, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
   for i = 0, 63 do
    local S1 = bxor(rrotate(e,6), rrotate(e,11), rrotate(e,25))
    local ch = bxor(band(e,f), band(bnot(e),g))
    local t1 = (h + S1 + ch + K[i+1] + w[i]) % M
    local S0 = bxor(rrotate(a,2), rrotate(a,13), rrotate(a,22))
    local mj = bxor(band(a,b), band(a,cc), band(b,cc))
    local t2 = (S0 + mj) % M
    h, g, f, e, d, cc, b, a = g, f, e, (d + t1) % M, cc, b, a, (t1 + t2) % M
   end
   H[1] = (H[1]+a)%M; H[2] = (H[2]+b)%M; H[3] = (H[3]+cc)%M; H[4] = (H[4]+d)%M
   H[5] = (H[5]+e)%M; H[6] = (H[6]+f)%M; H[7] = (H[7]+g)%M; H[8] = (H[8]+h)%M
  end
  return string.format('%08x%08x%08x%08x%08x%08x%08x%08x', H[1],H[2],H[3],H[4],H[5],H[6],H[7],H[8])
 end
end

local function keyOk(k)
 k = tostring(k or ''):gsub('^%s+',''):gsub('%s+$','')
 k = k:lower() -- keys aren't case sensitive
 if k == '' then return false end
 return KEY_HASHES[sha256(KEY_SALT .. k)] == true
end

-- key screen look (you can change all of this from SETTINGS > KEY SCREEN once unlocked)
local KEY_ACCENTS = {Ice=Color3.fromRGB(120,200,255), Mint=Color3.fromRGB(110,240,190), Rose=Color3.fromRGB(255,130,180),
 Violet=Color3.fromRGB(170,130,255), Gold=Color3.fromRGB(255,205,110), White=Color3.fromRGB(235,238,245)}
local KEY_BGS = {
 None     = {Color3.fromRGB(14,15,24), Color3.fromRGB(14,15,24)},
 Aurora   = {Color3.fromRGB(20,40,90),  Color3.fromRGB(110,60,170)},
 Sunset   = {Color3.fromRGB(70,25,80),  Color3.fromRGB(230,90,100)},
 Ocean    = {Color3.fromRGB(5,20,55),   Color3.fromRGB(20,90,165)},
 Midnight = {Color3.fromRGB(25,25,65),  Color3.fromRGB(65,30,95)},
 Candy    = {Color3.fromRGB(255,120,180), Color3.fromRGB(120,200,255)},
}
local KEY_DEFAULTS = {keyTitle='KAYS TROLL', keySub='Enter your key to unlock', keyBtn='UNLOCK', keyAccent='Violet',
 keyBg='Midnight', keyUseMenuBg=false, keyRemember=true}
local function loadKeyLook()
 local o = {}
 for k,v in pairs(KEY_DEFAULTS) do o[k] = v end
 pcall(function()
  if isfile and isfile('KaysTroll_config.json') then
   local d = game:GetService('HttpService'):JSONDecode(readfile('KaysTroll_config.json'))
   for k,v in pairs(KEY_DEFAULTS) do if type(d[k]) == type(v) then o[k] = d[k] end end
   o.bgFile, o.bgUrl = d.bgFile, d.bgUrl
  end
 end)
 return o
end

-- shows the key screen. preview = true just shows it (close or unlock both simply close it)
local function showKeyScreen(look, preview)
 local TweenService_ = game:GetService('TweenService')
 local result = nil
 local accentC = KEY_ACCENTS[look.keyAccent] or KEY_ACCENTS.Violet
 local bg = KEY_BGS[look.keyBg] or KEY_BGS.Midnight
 for _,par in ipairs({PG, GUI_PARENT}) do local e = par:FindFirstChild('KaysTrollKey'); if e then e:Destroy() end end
 local kg = Instance.new('ScreenGui'); kg.Name = 'KaysTrollKey'; kg.ResetOnSpawn = false; kg.IgnoreGuiInset = true
 kg.DisplayOrder = 2147483646; kg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; kg.Parent = GUI_PARENT
 local function mk(class, props, parent) local o = Instance.new(class); for k,v in pairs(props) do o[k] = v end; o.Parent = parent; return o end
 local function rnd(o, r) mk('UICorner', {CornerRadius = UDim.new(0, r)}, o) end
 local dim = mk('Frame', {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0), BackgroundTransparency=1, BorderSizePixel=0}, kg)
 local box = mk('Frame', {AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(420,260),
  BackgroundColor3=Color3.new(1,1,1), BackgroundTransparency=0.1, BorderSizePixel=0, ClipsDescendants=true}, kg)
 rnd(box, 22)
 local grad = mk('UIGradient', {Rotation=35, Color=ColorSequence.new(bg[1], bg[2])}, box)
 -- optional picture behind the key box (your menu background)
 if look.keyUseMenuBg then
  local img = ''
  pcall(function()
   local toAsset = getcustomasset or getsynasset
   if look.bgFile and look.bgFile ~= '' and toAsset and isfile(look.bgFile) then img = toAsset(look.bgFile) end
  end)
  if img == '' and type(look.bgUrl) == 'string' then
   local id = look.bgUrl:match('^(%d+)$') or look.bgUrl:match('rbxassetid://(%d+)')
   if id then img = 'rbxassetid://'..id end
  end
  if img ~= '' then
   mk('ImageLabel', {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Image=img, ScaleType=Enum.ScaleType.Crop, ImageTransparency=0.35}, box)
   mk('Frame', {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.fromRGB(10,10,16), BackgroundTransparency=0.45, BorderSizePixel=0}, box)
  end
 end
 local edge = mk('UIStroke', {Color=accentC, Thickness=1.5, Transparency=0.35}, box)
 local edgeGrad = mk('UIGradient', {Rotation=45, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
  NumberSequenceKeypoint.new(0.5,0.8), NumberSequenceKeypoint.new(1,0.1)})}, edge)
 local scale = mk('UIScale', {Scale=0.85}, box)
 -- title: last word in the accent colour
 local t = tostring(look.keyTitle)
 local first, last = t:match('^(.-)%s*(%S+)$')
 local titleText = (first and first ~= '') and (first..' <font color="#'..accentC:ToHex()..'">'..last..'</font>')
  or ('<font color="#'..accentC:ToHex()..'">'..t..'</font>')
 mk('TextLabel', {Position=UDim2.fromOffset(32,30), Size=UDim2.new(1,-110,0,32), BackgroundTransparency=1, RichText=true,
  Text=titleText, Font=Enum.Font.GothamBlack, TextSize=26, TextColor3=Color3.fromRGB(245,247,252),
  TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=2}, box)
 mk('TextLabel', {Position=UDim2.fromOffset(32,64), Size=UDim2.new(1,-64,0,18), BackgroundTransparency=1,
  Text=tostring(look.keySub), Font=Enum.Font.GothamMedium, TextSize=13, TextColor3=Color3.fromRGB(185,190,205),
  TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2}, box)
 local lockIcon = mk('TextLabel', {AnchorPoint=Vector2.new(1,0), Position=UDim2.new(1,-28,0,28), Size=UDim2.fromOffset(38,38),
  BackgroundColor3=accentC, BackgroundTransparency=0.72, Text='🔒', TextSize=18, Font=Enum.Font.GothamBold, TextColor3=Color3.new(1,1,1), ZIndex=2}, box)
 rnd(lockIcon, 19)
 local input = mk('TextBox', {Position=UDim2.fromOffset(32,104), Size=UDim2.new(1,-64,0,48), BackgroundColor3=Color3.new(1,1,1),
  BackgroundTransparency=0.9, Text='', PlaceholderText='Key', PlaceholderColor3=Color3.fromRGB(150,156,170),
  TextColor3=Color3.fromRGB(245,247,252), Font=Enum.Font.GothamBold, TextSize=16, ClearTextOnFocus=false, BorderSizePixel=0, ZIndex=2}, box)
 rnd(input, 14)
 local inStroke = mk('UIStroke', {Color=Color3.new(1,1,1), Transparency=0.82, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, input)
 local unlockBtn = mk('TextButton', {Position=UDim2.fromOffset(32,164), Size=UDim2.new(1,-64,0,46), BackgroundColor3=accentC,
  BackgroundTransparency=0.3, Text=tostring(look.keyBtn), Font=Enum.Font.GothamBlack, TextSize=15, TextColor3=Color3.new(1,1,1),
  AutoButtonColor=false, BorderSizePixel=0, ZIndex=2}, box)
 rnd(unlockBtn, 14)
 local status = mk('TextLabel', {Position=UDim2.fromOffset(32,222), Size=UDim2.new(1,-64,0,18), BackgroundTransparency=1,
  Text=preview and 'Preview  ·  click close to go back' or (look.keyRemember and 'Your key is remembered on this PC' or ''),
  Font=Enum.Font.GothamMedium, TextSize=11, TextColor3=Color3.fromRGB(160,166,180), ZIndex=2}, box)
 local closeBtn = mk('TextButton', {AnchorPoint=Vector2.new(0.5,0), Position=UDim2.new(0.5,0,0.5,142), Size=UDim2.fromOffset(90,26),
  BackgroundTransparency=1, Text='close', Font=Enum.Font.GothamMedium, TextSize=13, TextColor3=Color3.fromRGB(200,205,215)}, kg)

 local function tw(o, t2, p, s, d) TweenService_:Create(o, TweenInfo.new(t2, s or Enum.EasingStyle.Quint, d or Enum.EasingDirection.Out), p):Play() end
 tw(dim, 0.4, {BackgroundTransparency=0.4})
 tw(scale, 0.45, {Scale=1}, Enum.EasingStyle.Back)
 local spin = game:GetService('RunService').RenderStepped:Connect(function(dt)
  edgeGrad.Rotation = (edgeGrad.Rotation + dt*40) % 360
  grad.Rotation = 35 + math.sin(os.clock()*0.6)*20
 end)
 unlockBtn.MouseEnter:Connect(function() tw(unlockBtn, 0.15, {BackgroundTransparency=0.1}) end)
 unlockBtn.MouseLeave:Connect(function() tw(unlockBtn, 0.2, {BackgroundTransparency=0.3}) end)
 input.Focused:Connect(function() tw(inStroke, 0.2, {Color=accentC, Transparency=0.2}) end)
 input.FocusLost:Connect(function() tw(inStroke, 0.2, {Color=Color3.new(1,1,1), Transparency=0.82}) end)

 local busy = false
 local function try()
  if busy then return end
  busy = true
  if keyOk(input.Text) then
   if look.keyRemember and not preview then pcall(function() if writefile then writefile(KEY_FILE, input.Text) end end) end
   lockIcon.Text = '🔓'
   status.Text = 'Unlocked'; status.TextColor3 = Color3.fromRGB(110,240,170)
   tw(unlockBtn, 0.25, {BackgroundColor3=Color3.fromRGB(80,200,140), BackgroundTransparency=0.15})
   edge.Color = Color3.fromRGB(110,240,170)
   task.wait(0.6)
   result = true
  else
   status.Text = 'Wrong key'; status.TextColor3 = Color3.fromRGB(255,110,120)
   tw(inStroke, 0.15, {Color=Color3.fromRGB(255,110,120), Transparency=0})
   local base = box.Position
   for _, x in ipairs({-12, 10, -7, 5, -2, 0}) do box.Position = base + UDim2.fromOffset(x, 0); task.wait(0.04) end
   box.Position = base
   busy = false
  end
 end
 unlockBtn.MouseButton1Click:Connect(try)
 input.FocusLost:Connect(function(enter) if enter then try() end end)
 closeBtn.MouseButton1Click:Connect(function() result = false end)

 while result == nil and kg.Parent do task.wait() end
 tw(scale, 0.2, {Scale=0.9}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
 tw(dim, 0.25, {BackgroundTransparency=1})
 tw(box, 0.2, {BackgroundTransparency=1})
 task.wait(0.22)
 spin:Disconnect()
 kg:Destroy()
 return result == true
end

local unlocked = false
do
 local look = loadKeyLook()
 -- already entered a working key on this PC? skip the screen
 local saved
 if look.keyRemember then pcall(function() if isfile and isfile(KEY_FILE) then saved = readfile(KEY_FILE) end end) end
 if saved and keyOk(saved) then unlocked = true else unlocked = showKeyScreen(look, false) end
end
if not unlocked then return end


------------------------------------------------------------------ SETTINGS
local S = {
 menuKey='N', backflipKey='Z', frontflipKey='X', cartwheelKey='C', spinjumpKey='T', sideflipKey='None', dblflipKey='None',
 ragdollKey='G', wallWalkKey='V', rainKey='None',
 moonwalkKey='None', wormKey='None', glitchKey='None', lagKey='None', bouncyKey='None', heliKey='None', jellyKey='None',
 -- parkour
 slideKey='LeftControl', rollKey='R', pkWallRun=true, pkLedge=true, pkSlide=true, pkAutoRoll=true,
 wrTime=1.4, wrSpeed=24, wrJumpOut=28, wrJumpUp=45, hangDrop=2.2, shimmySpeed=6, slideSpeed=30, slideFriction=22, slideJump=48, rollFall=55,
 -- fun
 wormSpeed=8, glitchAmount=0.7, lagAmount=1, bounce=0.9, heliSpeed=4, heliFloat=true, jellyAmount=1,
 -- tricks
 trickHeight=50, trickTime=0.55, trickAnims=true,
 -- ragdoll
 ragFling=0, ragFloppy=0.8, breakPower=40,
 -- poses
 poseSpeed=1,
 -- wall walk
 wallTilt=true, climb=true, wrap=true, fallReset=1.2, turnSmooth=12, wallStyle='Normal', swingPose='One arm',
 -- rain
 rain=false, rainAmount=300, fallSpeed=110, wind=15, splashes=true, puddles=true, screenDrops=true,
 stormSky=true, thunder=true, bolts=true, shake=true, rainSound=0, thunderSound=0, volume=0.5,
 -- look
 accent='Violet', tint='Dark', glass=0.45, sheen=false, blurBehind=true, blurSize=10,
 bgPreset='Midnight', bgShow=0.55, bgUrl='', bgFile='',
 -- key screen
 keyTitle='KAYS TROLL', keySub='Enter your key to unlock', keyBtn='UNLOCK', keyAccent='Violet', keyBg='Midnight',
 keyUseMenuBg=false, keyRemember=true,
}
local DEFAULTS = {}; for k,v in pairs(S) do DEFAULTS[k] = v end
local KEYS = {'menuKey','backflipKey','frontflipKey','cartwheelKey','spinjumpKey','sideflipKey','dblflipKey','ragdollKey','wallWalkKey','rainKey','moonwalkKey','wormKey','glitchKey','lagKey','bouncyKey','heliKey','jellyKey','slideKey','rollKey'}
local FILE = 'KaysTroll_config.json'
local canFiles = typeof(writefile)=='function' and typeof(readfile)=='function' and typeof(isfile)=='function'
if canFiles then
 pcall(function()
  if isfile(FILE) then
   for k,v in pairs(HttpService:JSONDecode(readfile(FILE))) do
    if DEFAULTS[k]~=nil and type(v)==type(DEFAULTS[k]) then S[k] = v end
   end
  end
 end)
end
local function save() if canFiles then pcall(function() writefile(FILE, HttpService:JSONEncode(S)) end) end end
local function keyCode(name) if name=='None' then return nil end; local ok,kc = pcall(function() return Enum.KeyCode[name] end); return ok and kc or nil end

local connections = {}
local running = true
local function connect(sig, fn) local c = sig:Connect(fn); table.insert(connections, c); return c end
local function parts()
 local ch = LP.Character
 return ch and ch:FindFirstChild('HumanoidRootPart'), ch and ch:FindFirstChildOfClass('Humanoid'), ch
end
local function rand(a,b) return a + math.random()*(b-a) end

local WWM = {onWall=function() return false end, isOn=function() return false end}
local SW = {active=false} -- (no web swinging in this script)
local TR, RD, PO, FN = {busy=false}, {active=false}, {active=nil}, {}
local PK -- parkour, set up further down
-- wall walk won't grab walls while you're flipping, ragdolled or posing
WWM.paused = function() return TR.busy or RD.active or PO.active ~= nil or (FN.on and FN.on.worm) or (PK and PK.mode ~= nil) end

------------------------------------------------------------------ RAIN (from Kays Visuals)
local R = {}
do
 local cam = workspace.CurrentCamera
 local world = Instance.new('Folder'); world.Name = 'KaysTrollWorld'; world.Parent = cam
 local FAR = CFrame.new(0,-1e5,0)
 local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
 local function mk(size, tr, col, shape, mat)
  local p = Instance.new('Part')
  p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
  p.Shape = shape or Enum.PartType.Block; p.Material = mat or Enum.Material.SmoothPlastic
  p.Color = col; p.Size = size; p.Transparency = tr; p.CFrame = FAR; p.Parent = world
  return p
 end
 local DROP_COL = Color3.fromRGB(190,205,225)
 local stormCC = Instance.new('ColorCorrectionEffect'); stormCC.Name = 'KaysTrollStormCC'; stormCC.Parent = Lighting
 local flashCC = Instance.new('ColorCorrectionEffect'); flashCC.Name = 'KaysTrollFlashCC'; flashCC.Parent = Lighting
 function R.updateStorm()
  local on = S.stormSky and S.rain
  TweenService:Create(stormCC, TweenInfo.new(1.2), {Brightness = on and -0.06 or 0, Contrast = on and 0.06 or 0,
   Saturation = on and -0.35 or 0, TintColor = on and Color3.fromRGB(200,210,232) or Color3.new(1,1,1)}):Play()
 end

 -- splashes
 local splashPool, splashIndex = {}, 0
 for i = 1, 40 do splashPool[i] = mk(Vector3.new(0.3,0.05,0.3), 1, DROP_COL) end
 local function splash(pos)
  if not S.splashes or (pos - cam.CFrame.Position).Magnitude > 45 or math.random() > 0.5 then return end
  splashIndex = splashIndex % #splashPool + 1
  local s = splashPool[splashIndex]
  s.Size = Vector3.new(0.3,0.05,0.3); s.Transparency = 0.3; s.CFrame = CFrame.new(pos + Vector3.new(0,0.03,0))
  TweenService:Create(s, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {Size=Vector3.new(1.3,0.05,1.3), Transparency=1}):Play()
 end

 -- drops
 local drops = {}
 local ROT = CFrame.Angles(math.pi/2,0,0)
 local function vel() return Vector3.new(S.wind, -S.fallSpeed, S.wind*0.35) end
 local function respawn(d, spread)
  local c = cam.CFrame.Position
  local v = vel()
  local height = math.random(25,50)
  local drift = Vector3.new(v.X,0,v.Z)*(height/math.max(-v.Y,1))
  local ang, dist = math.random()*math.pi*2, math.sqrt(math.random())*60
  local pos = c + Vector3.new(math.cos(ang)*dist, height, math.sin(ang)*dist) - drift
  local hit = workspace:Raycast(pos, v.Unit*400, params)
  d.ground = hit and hit.Position.Y or (c.Y-150)
  d.water = hit and hit.Material == Enum.Material.Water
  if spread then pos = pos + v.Unit*(math.random()*height) end
  d.pos = pos
 end
 function R.setAmount()
  local want = S.rain and S.rainAmount or 0
  while #drops < want do local d = {part = mk(Vector3.new(0.06,1.8,0.06), 0.45, DROP_COL)}; respawn(d, true); table.insert(drops, d) end
  while #drops > want do table.remove(drops).part:Destroy() end
 end

 -- puddles
 local puddles = {}
 local function clearPuddles(instant)
  for _,p in ipairs(puddles) do
   if instant then p:Destroy()
   else TweenService:Create(p, TweenInfo.new(3), {Transparency=1}):Play(); task.delay(3.1, function() p:Destroy() end) end
  end
  puddles = {}
 end
 task.spawn(function()
  while running do
   task.wait(1.5)
   if running and S.rain and S.puddles then
    local c = cam.CFrame.Position
    for i = #puddles, 1, -1 do if (puddles[i].Position - c).Magnitude > 70 then puddles[i]:Destroy(); table.remove(puddles, i) end end
    if #puddles < 20 then
     local ang, dist = math.random()*math.pi*2, rand(4,35)
     local hit = workspace:Raycast(c + Vector3.new(math.cos(ang)*dist, 40, math.sin(ang)*dist), Vector3.new(0,-120,0), params)
     if hit and hit.Normal.Y > 0.9 and hit.Material ~= Enum.Material.Water then
      local d = rand(3,7)
      local p = mk(Vector3.new(0.05,d,d*rand(0.7,1)), 1, Color3.fromRGB(55,65,78), Enum.PartType.Cylinder, Enum.Material.Glass)
      p.Reflectance = 0.35
      p.CFrame = CFrame.new(hit.Position + Vector3.new(0,0.04,0))*CFrame.Angles(0, rand(0,6.28), math.pi/2)
      TweenService:Create(p, TweenInfo.new(5), {Transparency=0.45}):Play()
      table.insert(puddles, p)
     end
    end
   elseif #puddles > 0 then clearPuddles(false) end
  end
 end)

 -- drops on the screen when you look up
 local dropGui = Instance.new('ScreenGui'); dropGui.Name = 'KaysTrollDrops'; dropGui.IgnoreGuiInset = true
 dropGui.ResetOnSpawn = false; dropGui.DisplayOrder = 2147483000; dropGui.Parent = GUI_PARENT
 local dropCount = 0
 task.spawn(function()
  while running do
   task.wait(0.12)
   if running and S.rain and S.screenDrops and cam.CFrame.LookVector.Y > 0.15 and dropCount < 40 then
    dropCount = dropCount + 1
    local sz = math.random(6,18)
    local f = Instance.new('Frame')
    f.Size = UDim2.fromOffset(sz, sz*1.15); f.Position = UDim2.fromScale(math.random(), math.random()*0.8)
    f.BackgroundColor3 = Color3.fromRGB(220,230,245); f.BackgroundTransparency = 0.75; f.BorderSizePixel = 0
    Instance.new('UICorner', f).CornerRadius = UDim.new(1,0)
    local st = Instance.new('UIStroke', f); st.Color = Color3.new(1,1,1); st.Transparency = 0.55
    f.Parent = dropGui
    local life = rand(1.5,3)
    TweenService:Create(f, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
     {Position = f.Position + UDim2.fromOffset(math.random(-6,6), math.random(40,140)), BackgroundTransparency = 1}):Play()
    TweenService:Create(st, TweenInfo.new(life), {Transparency = 1}):Play()
    task.delay(life, function() f:Destroy(); dropCount = dropCount - 1 end)
   end
  end
 end)

 -- sounds (you paste the IDs)
 local function mkSound(name, looped) local s = Instance.new('Sound'); s.Name = name; s.Looped = looped; s.Volume = 0; s.Parent = world; return s end
 local rainSnd, thunderSnd = mkSound('KaysTrollRain', true), mkSound('KaysTrollThunder', false)
 local function setId(snd, id)
  local sid = (tonumber(id) or 0) > 0 and ('rbxassetid://'..tostring(id)) or ''
  if snd.SoundId ~= sid then snd.SoundId = sid end
  return sid ~= ''
 end
 task.spawn(function()
  while running do
   task.wait(0.2)
   local has = setId(rainSnd, S.rainSound)
   local tgt = (S.rain and has) and S.volume or 0
   rainSnd.Volume = rainSnd.Volume + (tgt - rainSnd.Volume)*0.25
   if tgt > 0 and not rainSnd.IsPlaying then rainSnd:Play() end
   if tgt == 0 and rainSnd.Volume < 0.01 and rainSnd.IsPlaying then rainSnd:Stop() end
  end
 end)
 function R.thunderSound() if setId(thunderSnd, S.thunderSound) then thunderSnd.Volume = S.volume; thunderSnd:Play(); return true end end

 -- thunder + lightning + camera shake
 local shakeUntil, shakePower = 0, 0
 local function lightningBolt()
  local c = cam.CFrame.Position
  local ang, dist = math.random()*math.pi*2, rand(150,350)
  local base = c + Vector3.new(math.cos(ang)*dist, 0, math.sin(ang)*dist)
  local top = base + Vector3.new(0,260,0)
  local hit = workspace:Raycast(top, Vector3.new(0,-600,0), params)
  local bottom = hit and hit.Position or (base - Vector3.new(0,30,0))
  local segs, prev = {}, top
  for i = 1, 12 do
   local p = top:Lerp(bottom, i/12)
   if i < 12 then p = p + Vector3.new(rand(-14,14), 0, rand(-14,14)) end
   local seg = mk(Vector3.new(0.7,0.7,(p-prev).Magnitude), 0, Color3.fromRGB(235,240,255), nil, Enum.Material.Neon)
   seg.CFrame = CFrame.lookAt((prev+p)/2, p, Vector3.xAxis)
   table.insert(segs, seg); prev = p
  end
  task.delay(0.12, function()
   for _,sg in ipairs(segs) do TweenService:Create(sg, TweenInfo.new(0.3), {Transparency=1}):Play() end
   task.delay(0.35, function() for _,sg in ipairs(segs) do sg:Destroy() end end)
  end)
 end
 function R.strike()
  if S.bolts then lightningBolt() end
  if S.shake then shakePower = 0.012; shakeUntil = os.clock() + 0.45 end
  if S.thunderSound > 0 then R.thunderSound() end
  if S.thunder then
   task.spawn(function()
    for _ = 1, math.random(1,2) do
     flashCC.Brightness = 0.45
     TweenService:Create(flashCC, TweenInfo.new(0.35), {Brightness=0}):Play()
     task.wait(0.15 + math.random()*0.2)
    end
   end)
  end
 end
 task.spawn(function()
  while running do
   task.wait(math.random(8,20))
   if running and S.rain and (S.thunder or S.bolts) then R.strike() end
  end
 end)
 pcall(function() RunService:UnbindFromRenderStep('KaysTrollShake') end)
 RunService:BindToRenderStep('KaysTrollShake', Enum.RenderPriority.Camera.Value + 2, function()
  if os.clock() < shakeUntil then
   local p = shakePower
   cam.CFrame = cam.CFrame*CFrame.Angles(rand(-p,p), rand(-p,p), rand(-p,p)*0.5)
  end
 end)

 -- move the drops every frame
 local pb, cb, last = {}, {}, 0
 connect(RunService.RenderStepped, function(dt)
  cam = workspace.CurrentCamera
  if world.Parent ~= cam then world.Parent = cam end
  params.FilterDescendantsInstances = {world, LP.Character}
  local count = 0
  if #drops > 0 then
   local v = vel()
   local look = CFrame.lookAt(Vector3.zero, v, Vector3.zAxis)*ROT
   for _,d in ipairs(drops) do
    d.pos = d.pos + v*dt
    if d.pos.Y <= d.ground then
     if not d.water then splash(Vector3.new(d.pos.X, d.ground, d.pos.Z)) end
     respawn(d, false)
    end
    count = count + 1; pb[count] = d.part; cb[count] = look + d.pos
   end
  end
  for i = count+1, last do pb[i] = nil; cb[i] = nil end
  last = count
  if count > 0 then workspace:BulkMoveTo(pb, cb, Enum.BulkMoveMode.FireCFrameChanged) end
 end)

 function R.setRain(on)
  S.rain = on
  R.setAmount(); R.updateStorm()
  if not on then clearPuddles(false) end
 end
 function R.cleanup()
  pcall(function() RunService:UnbindFromRenderStep('KaysTrollShake') end)
  clearPuddles(true)
  for _,o in ipairs({stormCC, flashCC, world, dropGui}) do pcall(function() o:Destroy() end) end
 end
end

------------------------------------------------------------------ SPIDER POSES (made in code by moving your joints; only you see them)
-- Works on R15 and R6 characters. SPA.state picks the pose; it fades in and out smoothly.
local SPA = {state=nil, owner=nil, w=0, phase=0, speed=0, anchor=nil, last=nil}
do
 local motors, motorChar = {}, nil
 local R6MAP = {['Neck']='Neck', ['Right Shoulder']='RS', ['Left Shoulder']='LS', ['Right Hip']='RH', ['Left Hip']='LH'}
 local R15MAP = {Waist='Waist', Neck='Neck', RightShoulder='RS', LeftShoulder='LS', RightElbow='RE', LeftElbow='LE',
  RightHip='RH', LeftHip='LH', RightKnee='RK', LeftKnee='LK'}
 local function getMotors()
  local ch = LP.Character
  if ch == motorChar and next(motors) then return motors end
  motorChar, motors = ch, {}
  if not ch then return motors end
  local hum = ch:FindFirstChildOfClass('Humanoid')
  local map = (hum and hum.RigType == Enum.HumanoidRigType.R6) and R6MAP or R15MAP
  for _,d in ipairs(ch:GetDescendants()) do
   if d:IsA('Motor6D') and map[d.Name] then motors[map[d.Name]] = d end
  end
  return motors
 end
 local rad = math.rad
 -- x = raise forward / bend, y = twist, z = raise out to the side (right side positive)
 local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
 -- turn a body-space rotation into the joint's own space (so the same poses work on R15 and R6)
 local function toJoint(m, rot)
  local c0 = m.C0 - m.C0.Position
  return c0:Inverse()*rot*c0
 end
 -- point an arm (which hangs straight down) at a spot in the world, like holding onto the web
 local function aimArm(m, worldTarget)
  local p0 = m.Part0
  if not p0 then return CFrame.identity end
  local shoulder = (p0.CFrame*m.C0).Position
  local dir = p0.CFrame:VectorToObjectSpace((worldTarget - shoulder).Unit)
  local down = Vector3.new(0,-1,0)
  local axis = down:Cross(dir)
  if axis.Magnitude < 1e-4 then return CFrame.identity end
  return CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(down:Dot(dir), -1, 1)))
 end
 local function pose(state, t)
  local P = {}
  local s = math.sin(SPA.phase)
  if state == 'crawl' or state == 'crawlIdle' then
   -- Spider-Man crawl: diagonal gait (right arm with left leg), hands lift and plant,
   -- elbows out wide, legs splayed like a frog, head up looking ahead
   local idle = state == 'crawlIdle'
   local p = idle and t*1.4 or SPA.phase
   local a = math.sin(p)                       -- -1..1 reach
   local liftR = idle and 0 or math.max(0, math.cos(p))*20   -- hand lifts while swinging forward
   local liftL = idle and 0 or math.max(0, -math.cos(p))*20
   local k = idle and 0.15 or 1
   P.Waist = A(0, 10*a*k, 4*a*k); P.Neck = A(70, -8*a*k, 0)
   P.RS = A(150 + 22*a*k + liftR, 0, 38); P.LS = A(150 - 22*a*k + liftL, 0, -38)
   P.RE = A(55 - 20*a*k, 0, 0);   P.LE = A(55 + 20*a*k, 0, 0)
   P.RH = A(45 - 25*a*k + liftL*0.8, 0, 55); P.LH = A(45 + 25*a*k + liftR*0.8, 0, -55)
   P.RK = A(-110 + 25*a*k, 0, 0); P.LK = A(-110 - 25*a*k, 0, 0)
  elseif state == 'sprint' then
   -- leaning wall run, arms pumping
   P.Waist = A(-18, 8*s, 0); P.Neck = A(12, 0, 0)
   P.RS = A(-55*s, 0, 8); P.LS = A(55*s, 0, -8); P.RE = A(75, 0, 0); P.LE = A(75, 0, 0)
   P.RH = A(10 + 55*s, 0, 0); P.LH = A(10 - 55*s, 0, 0)
   P.RK = A(-(20 + 70*math.max(0, -s)), 0, 0); P.LK = A(-(20 + 70*math.max(0, s)), 0, 0)
  elseif state == 'ninja' then
   -- bent right over, arms swept back
   P.Waist = A(-30, 5*s, 0); P.Neck = A(25, 0, 0)
   P.RS = A(-75, 0, 12); P.LS = A(-75, 0, -12); P.RE = A(10, 0, 0); P.LE = A(10, 0, 0)
   P.RH = A(15 + 60*s, 0, 0); P.LH = A(15 - 60*s, 0, 0)
   P.RK = A(-(25 + 75*math.max(0, -s)), 0, 0); P.LK = A(-(25 + 75*math.max(0, s)), 0, 0)
  elseif state == 'perch' then
   -- classic crouch: low, one hand down, ready to spring
   local b = math.sin(t*1.6)*2
   P.Waist = A(-25 + b, 0, 0); P.Neck = A(20, 0, 0)
   P.RS = A(70, 0, 15); P.LS = A(20, 0, -35); P.RE = A(20, 0, 0); P.LE = A(60, 0, 0)
   P.RH = A(95, 0, 25); P.LH = A(80, 0, -30); P.RK = A(-130, 0, 0); P.LK = A(-120, 0, 0)
  elseif state == 'hang' then
   -- arms straight up holding the ledge, legs dangling
   local sw = math.sin(t*2)*4
   P.Neck = A(20, 0, 0); P.RS = A(165, 0, 12); P.LS = A(165, 0, -12); P.RE = A(10, 0, 0); P.LE = A(10, 0, 0)
   P.RH = A(8 + sw, 0, 5); P.LH = A(-4 - sw, 0, -5); P.RK = A(-20, 0, 0); P.LK = A(-12, 0, 0)
  elseif state == 'climbup' then
   -- pushing up over the edge, one knee coming up
   P.Waist = A(-25, 0, 0); P.Neck = A(10, 0, 0); P.RS = A(110, 0, 15); P.LS = A(110, 0, -15); P.RE = A(60, 0, 0); P.LE = A(60, 0, 0)
   P.RH = A(85, 0, 5); P.LH = A(10, 0, -5); P.RK = A(-100, 0, 0); P.LK = A(-25, 0, 0)
  elseif state == 'slide' then
   -- front leg straight out, back leg tucked, arms back for balance
   P.Waist = A(-15, 0, 0); P.Neck = A(25, 0, 0); P.RS = A(-35, 0, 35); P.LS = A(-25, 0, -40); P.RE = A(20, 0, 0); P.LE = A(15, 0, 0)
   P.RH = A(80, 0, 6); P.LH = A(60, 0, -8); P.RK = A(-8, 0, 0); P.LK = A(-95, 0, 0)
  elseif state == 'tuck' then
   -- knees pulled to the chest, arms hugging them (flips)
   P.Waist = A(25, 0, 0); P.Neck = A(-15, 0, 0)
   P.RS = A(65, 0, 12); P.LS = A(65, 0, -12); P.RE = A(95, 0, 0); P.LE = A(95, 0, 0)
   P.RH = A(120, 0, 10); P.LH = A(120, 0, -10); P.RK = A(-135, 0, 0); P.LK = A(-135, 0, 0)
  elseif state == 'star' then
   -- arms and legs spread out wide (cartwheel)
   P.RS = A(0, 0, 155); P.LS = A(0, 0, -155)
   P.RH = A(0, 0, 40); P.LH = A(0, 0, -40)
  elseif state == 'spinpose' then
   -- arms stretched out, legs together (spin jump)
   P.Neck = A(10, 0, 0); P.RS = A(0, 0, 95); P.LS = A(0, 0, -95)
   P.RH = A(5, 0, 4); P.LH = A(5, 0, -4); P.RK = A(-10, 0, 0); P.LK = A(-10, 0, 0)
  elseif state == 'air' then
   -- spread out, legs tucked
   P.Waist = A(8, 0, 0); P.Neck = A(10, 0, 0)
   P.RS = A(30, 0, 70); P.LS = A(30, 0, -70); P.RE = A(20, 0, 0); P.LE = A(20, 0, 0)
   P.RH = A(35, 0, 12); P.LH = A(10, 0, -12); P.RK = A(-70, 0, 0); P.LK = A(-35, 0, 0)
  elseif state == 'swing' then
   local style = S.swingPose
   P.Neck = A(15, 0, 0)
   if style == 'Both arms' then
    P.Waist = A(10, 0, 0); P.RE = A(10, 0, 0); P.LE = A(10, 0, 0)
    P.RH = A(70, 0, 10); P.LH = A(60, 0, -10); P.RK = A(-100, 0, 0); P.LK = A(-90, 0, 0)
   elseif style == 'Superhero' then
    P.Waist = A(-8, 0, 0); P.LS = A(90, 0, -10); P.LE = A(5, 0, 0); P.RE = A(5, 0, 0)
    P.RH = A(-10, 0, 6); P.LH = A(-25, 0, -6); P.RK = A(-15, 0, 0); P.LK = A(-35, 0, 0)
   else -- One arm
    P.Waist = A(12, 0, 0); P.LS = A(30, 0, -55); P.LE = A(35, 0, 0); P.RE = A(5, 0, 0)
    P.RH = A(55, 0, 8); P.LH = A(15, 0, -8); P.RK = A(-85, 0, 0); P.LK = A(-30, 0, 0)
   end
  end
  return P
 end
 -- runs right after Roblox's animations each frame, so the pose wins
 connect(RunService.Stepped, function(_, dt)
  local want = SPA.state ~= nil
  SPA.w = math.clamp(SPA.w + (want and dt*8 or -dt*6), 0, 1)
  if SPA.w <= 0 then SPA.last = nil; return end
  local m = getMotors()
  SPA.phase = SPA.phase + dt*(SPA.speed or 0)
  local st = SPA.state or SPA.last
  SPA.last = st
  local P = pose(st, os.clock())
  if st == 'swing' and SPA.anchor then
   if m.RS then P.RS = aimArm(m.RS, SPA.anchor) end
   if S.swingPose == 'Both arms' and m.LS then P.LS = aimArm(m.LS, SPA.anchor) end
  end
  for key, motor in pairs(m) do
   if motor.Parent then
    local rot = P[key]
    motor.Transform = motor.Transform:Lerp(rot and toJoint(motor, rot) or CFrame.identity, SPA.w)
   end
  end
 end)
 connect(LP.CharacterAdded, function() SPA.state, SPA.owner, SPA.w, motorChar = nil, nil, 0, nil end)
end

------------------------------------------------------------------ WALL WALK (from Kays Wall Walk)
do
local UPY = Vector3.yAxis
------------------------------------------------------------------ INPUT (uses Roblox's own controls, so keyboard, controller and mobile all work)
local controls = nil
pcall(function()
 controls = require(LP:WaitForChild('PlayerScripts', 5):WaitForChild('PlayerModule', 5)):GetControls()
end)
local function moveInput()
 if controls then
  local ok, v = pcall(function() return controls:GetMoveVector() end)
  if ok and v then return v end
 end
 if UIS:GetFocusedTextBox() then return Vector3.zero end
 local v = Vector3.zero
 if UIS:IsKeyDown(Enum.KeyCode.W) then v = v + Vector3.new(0,0,-1) end
 if UIS:IsKeyDown(Enum.KeyCode.S) then v = v + Vector3.new(0,0,1) end
 if UIS:IsKeyDown(Enum.KeyCode.A) then v = v + Vector3.new(-1,0,0) end
 if UIS:IsKeyDown(Enum.KeyCode.D) then v = v + Vector3.new(1,0,0) end
 return v
end

------------------------------------------------------------------ RAYCAST (ignores players and walk-through parts)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function ray(origin, dir)
 local skip = {workspace.CurrentCamera}
 for _,pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(skip, pl.Character) end end
 for _ = 1, 8 do
  params.FilterDescendantsInstances = skip
  local hit = workspace:Raycast(origin, dir, params)
  if not hit then return nil end
  local p = hit.Instance
  if p:IsA('BasePart') and not p:IsA('Terrain') and not p.CanCollide then table.insert(skip, p) else return hit end
 end
 return nil
end

------------------------------------------------------------------ WALL WALK
-- WW.on     = wall walk is switched on
-- WW.custom = you're on a wall / ceiling right now (on normal floors Roblox moves you like always)
local WW = {on=false, custom=false, P=nil, U=UPY, visU=UPY, F=Vector3.new(0,0,-1), vel=Vector3.zero,
 air=false, airTime=0, jumpT=0, posOff=Vector3.zero, savedAutoRotate=nil, tracks={}, playing=nil,
 foreign={}, stand=nil, animConn=nil}
local HST = Enum.HumanoidStateType
local WALL_STATES = {HST.Freefall, HST.FallingDown, HST.Ragdoll, HST.GettingUp, HST.Jumping}

local function legHeight(root, hum)
 if hum.RigType == Enum.HumanoidRigType.R6 then return root.Size.Y/2 + 2 end
 return hum.HipHeight + root.Size.Y/2
end
local function jumpVelocity(hum)
 if hum.UseJumpPower then return hum.JumpPower end
 return math.sqrt(2*workspace.Gravity*hum.JumpHeight)
end
-- turn direction a towards b (both on the surface), like Roblox's own smooth turning
local function turnToward(a, b, t, up)
 if a:Dot(b) < -0.9 then a = (a + up:Cross(a)*0.6).Unit end
 local r = a:Lerp(b, t)
 return r.Magnitude > 1e-3 and r.Unit or b
end

-- animations: borrow run / idle / jump / fall from your character's own Animate script
local function loadAnims(hum, ch)
 WW.tracks, WW.playing = {}, nil
 local animator = hum:FindFirstChildOfClass('Animator')
 local animate = ch:FindFirstChild('Animate')
 if not animator or not animate then return end
 local function get(folder, name)
  local f = animate:FindFirstChild(folder)
  return f and (f:FindFirstChild(name) or f:FindFirstChildOfClass('Animation'))
 end
 local srcs = {run=get('run','RunAnim') or get('walk','WalkAnim'), idle=get('idle','Animation1'),
  jump=get('jump','JumpAnim'), fall=get('fall','FallAnim'), climb=get('climb','ClimbAnim')}
 for key,src in pairs(srcs) do
  local ok, tr = pcall(function() return animator:LoadAnimation(src) end)
  if ok and tr then tr.Looped = (key ~= 'jump'); tr.Priority = Enum.AnimationPriority.Movement; WW.tracks[key] = tr end
 end
 for _,t in ipairs(animator:GetPlayingAnimationTracks()) do
  local mine = false
  for _,m in pairs(WW.tracks) do if m == t then mine = true end end
  if not mine and t.Priority ~= Enum.AnimationPriority.Action then pcall(function() t:Stop(0.15) end) end
 end
end
local function playAnim(name, speed)
 local tr = WW.tracks[name]
 if WW.playing ~= name then
  for k,t in pairs(WW.tracks) do if k ~= name and t.IsPlaying then t:Stop(0.15) end end
  if tr then tr:Play(0.15) end
  WW.playing = name
 end
 if tr and speed then tr:AdjustSpeed(speed) end
end
local function stopAnims()
 for _,t in pairs(WW.tracks) do pcall(function() t:Stop(0.2) end) end
 WW.tracks, WW.playing = {}, nil
end

------------------------------------------------------------------ CAMERA (only while on walls)
-- Our own orbit camera tilts so the wall becomes "down", and turns with the same numbers Roblox uses
-- (your sensitivity, inverted Y). Roblox's camera keeps running underneath, so the zoom is Roblox's own
-- (scroll, I/O keys, same speed and glide) and right-click / shift lock / first person lock the mouse like normal.
local CAMS = {state='off', rot=CFrame.identity, yaw=0, pitch=0, dist=12, shift=0, isShift=false,
 focusLocal=Vector3.new(0,1.5,0), off=Vector3.zero, lastTarget=nil, lastBlocked=0}
local cameraModule = nil
pcall(function() cameraModule = require(LP:WaitForChild('PlayerScripts', 5):WaitForChild('PlayerModule', 5)):GetCameras() end)
local function shiftLocked()
 if cameraModule then
  local ok, v = pcall(function() local m = cameraModule.activeMouseLockController; return m and m:GetIsMouseLocked() end)
  if ok and v ~= nil then return v end
 end
 return false
end
-- the zoom you scrolled to, straight from Roblox's camera
local lastZoom = 12
local function robloxZoom()
 if cameraModule then
  local ok, z = pcall(function()
   local c = cameraModule.activeCameraController
   return c and c:GetCameraToSubjectDistance()
  end)
  if ok and type(z) == 'number' and z > 0 then lastZoom = z end
 end
 return lastZoom
end

-- fade your character out when the camera gets close, like Roblox does
local fadeParts, fadeChar = {}, nil
local function setFade(tr)
 local ch = LP.Character
 if ch ~= fadeChar then
  fadeChar, fadeParts = ch, {}
  if ch then for _,d in ipairs(ch:GetDescendants()) do if d:IsA('BasePart') or d:IsA('Decal') then table.insert(fadeParts, d) end end end
 end
 for _,d in ipairs(fadeParts) do if d.Parent then d.LocalTransparencyModifier = tr end end
end

local function startCam(root)
 if CAMS.state == 'settle' then CAMS.state = 'wall'; return end -- already ours, carry on smoothly
 local cam = workspace.CurrentCamera
 local cf = cam.CFrame
 local look = cf.LookVector
 local flat = Vector3.new(look.X, 0, look.Z)
 if flat.Magnitude < 0.01 then local u = cf.UpVector; flat = Vector3.new(u.X, 0, u.Z) end
 CAMS.rot = CFrame.lookAt(Vector3.zero, flat.Unit)
 CAMS.yaw = 0
 CAMS.pitch = math.asin(math.clamp(look.Y, -1, 1))
 CAMS.dist = robloxZoom()
 CAMS.shift = shiftLocked() and 1 or 0
 local fl = root.CFrame:VectorToObjectSpace(cam.Focus.Position - root.Position)
 CAMS.focusLocal = fl.Magnitude < 5 and fl or Vector3.new(0,1.5,0)
 CAMS.off, CAMS.lastTarget = Vector3.zero, nil
 fadeChar = nil
 CAMS.state = 'wall'
end
local function stopCamNow()
 if CAMS.state == 'off' then return end
 CAMS.state = 'off'
 fadeChar = nil -- Roblox's camera simply carries on from where ours left off
end

pcall(function() RunService:UnbindFromRenderStep('KaysTrollWallCam') end)
RunService:BindToRenderStep('KaysTrollWallCam', Enum.RenderPriority.Camera.Value + 1, function(dt)
 if CAMS.state == 'off' then return end
 local cam = workspace.CurrentCamera
 local root = parts()
 if not root or cam.CameraType == Enum.CameraType.Scriptable then stopCamNow(); return end

 -- 1. ease the camera's "up" onto the surface you're on (or back to normal when settling)
 local targetUp = (CAMS.state == 'wall' and S.wallTilt) and WW.visU or UPY
 local cu = CAMS.rot.UpVector
 local ang = math.acos(math.clamp(cu:Dot(targetUp), -1, 1))
 if ang > 1e-4 then
  local axis = cu:Cross(targetUp)
  axis = axis.Magnitude < 1e-4 and CAMS.rot.RightVector or axis.Unit
  CAMS.rot = CFrame.fromAxisAngle(axis, ang*math.min(1, dt*10))*CAMS.rot
 end

 -- 2. turning: Roblox itself locks the mouse (right-click, shift lock, first person), we just turn with it
 local delta = Vector2.zero
 if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then delta = UIS:GetMouseDelta() end
 local invY = 1
 pcall(function() invY = UserSettings():GetService('UserGameSettings'):GetCameraYInvertValue() end)
 -- same numbers as Roblox's camera; the mouse delta already includes your sensitivity setting
 CAMS.yaw = CAMS.yaw - delta.X*(0.002*math.pi)
 CAMS.pitch = CAMS.pitch - delta.Y*(0.0015*math.pi)*invY
 pcall(function()
  for _,st in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
   if st.KeyCode == Enum.KeyCode.Thumbstick2 and st.Position.Magnitude > 0.15 then
    CAMS.yaw = CAMS.yaw - st.Position.X*math.rad(4)*60*dt
    CAMS.pitch = CAMS.pitch + st.Position.Y*math.rad(4)*0.77*60*dt*invY
   end
  end
 end)
 CAMS.pitch = math.clamp(CAMS.pitch, -1.4, 1.4)

 -- 3. follow you, smoothing out any sudden jumps in your position
 local rcf = (WW.custom and WW.baseCF) or root.CFrame
 local target = rcf.Position + rcf:VectorToWorldSpace(CAMS.focusLocal)
 if CAMS.lastTarget then
  local d = target - CAMS.lastTarget
  if d.Magnitude > 60*dt + 0.35 then CAMS.off = CAMS.off - d end
 end
 CAMS.lastTarget = target
 CAMS.off = CAMS.off*math.exp(-dt*10)
 local focus = target + CAMS.off

 -- 4. Roblox's zoom, pulled in if a wall is in the way
 local lookCF = CAMS.rot*CFrame.Angles(0, CAMS.yaw, 0)*CFrame.Angles(CAMS.pitch, 0, 0)
 local zoom = robloxZoom()
 local backDir = -lookCF.LookVector
 local want, occluded = zoom, false
 if zoom > 0.6 then
  local hit = ray(focus, backDir*zoom)
  if hit then want = math.max((hit.Position - focus).Magnitude - 0.4, 0.5); occluded = true end
 end
 if occluded then
  CAMS.lastBlocked = os.clock()
  CAMS.dist = CAMS.dist + (want - CAMS.dist)*(1 - math.exp(-dt*30))
 elseif CAMS.dist < want - 0.05 and os.clock() - CAMS.lastBlocked < 0.6 then
  CAMS.dist = CAMS.dist + (want - CAMS.dist)*(1 - math.exp(-dt*12))
 else
  CAMS.dist = want
 end
 CAMS.isShift = shiftLocked() and zoom > 0.6
 CAMS.shift = CAMS.shift + ((CAMS.isShift and 1 or 0) - CAMS.shift)*(1 - math.exp(-dt*12))
 local shoulder = lookCF.RightVector*1.75*CAMS.shift
 local camPos = focus + backDir*CAMS.dist
 cam.CFrame = CFrame.new(camPos + shoulder)*lookCF
 cam.Focus = CFrame.new(focus + shoulder)
 setFade(math.clamp(1 - (CAMS.dist - 0.5)/1.5, 0, 1))

 -- 5. done settling back upright? hand the camera back to Roblox
 if CAMS.state == 'settle' and CAMS.rot.UpVector:Dot(UPY) > 0.9995 and CAMS.off.Magnitude < 0.05 then
  cam.CFrame = CFrame.lookAt(camPos, focus)
  stopCamNow()
 end
end)

------------------------------------------------------------------ ENTER / LEAVE A WALL
local function land(hit, h)
 local newP = hit.Position + hit.Normal*h
 -- big change of surface? keep where you are on screen and glide into place instead of teleporting
 if WW.P and hit.Normal:Dot(WW.U) < 0.95 then WW.posOff = WW.posOff + (WW.P - newP) end
 WW.U = hit.Normal
 WW.P = newP
 WW.air, WW.vel, WW.airTime = false, Vector3.zero, 0
end

local function enterWall(hit, md)
 local root, hum, ch = parts()
 if not root or not hum then return end
 if WWM.onEnter then WWM.onEnter() end
 local h = legHeight(root, hum)
 -- step onto the wall from your feet, so you tip onto it instead of popping up it
 local footHit = ray(root.Position - UPY*(h - 0.6), md.Unit*3)
 if footHit and footHit.Normal:Dot(UPY) < 0.7 then hit = footHit end
 WW.custom = true
 WW.P, WW.U = root.Position, UPY
 WW.posOff = Vector3.zero
 land(hit, h)
 WW.visU = root.CFrame.UpVector
 WW.F = root.CFrame.LookVector
 WW.savedAutoRotate = hum.AutoRotate
 hum.AutoRotate = false
 -- while on a wall Roblox mustn't think you're falling, so you can still emote when standing still
 for _,st in ipairs(WALL_STATES) do pcall(function() hum:SetStateEnabled(st, false) end) end
 hum.PlatformStand = true -- Roblox's own walking/gravity would fight ours while moving
 WW.stand = nil
 loadAnims(hum, ch)
 WW.foreign = {}
 if WW.animConn then WW.animConn:Disconnect() end
 local animator = hum:FindFirstChildOfClass('Animator')
 if animator then
  WW.animConn = animator.AnimationPlayed:Connect(function(track)
   for _,m in pairs(WW.tracks) do if m == track then return end end
   table.insert(WW.foreign, track) -- emotes / Roblox idle, stopped again when you start moving
  end)
 end
 -- normal Roblox camera unless you switched tilting on
 if S.wallTilt then startCam(root) end
end

local function exitWall(keepVel)
 if not WW.custom then return end
 WW.custom = false
 stopAnims()
 if WW.animConn then WW.animConn:Disconnect(); WW.animConn = nil end
 WW.foreign, WW.stand = {}, nil
 local root, hum = parts()
 if hum then for _,st in ipairs(WALL_STATES) do pcall(function() hum:SetStateEnabled(st, true) end) end end
 if root and hum and hum.Parent then
  local P = WW.P + WW.posOff
  local flat = Vector3.new(WW.F.X, 0, WW.F.Z)
  if flat.Magnitude < 0.05 then flat = Vector3.new(0,0,-1) end
  local out = (WW.U:Dot(UPY) > 0.9) and P or (P + WW.U*1.5)
  root.CFrame = CFrame.lookAt(out, out + flat.Unit)
  root.AssemblyLinearVelocity = keepVel or Vector3.zero
  root.AssemblyAngularVelocity = Vector3.zero
  hum.PlatformStand = false
  if WW.savedAutoRotate ~= nil then hum.AutoRotate = WW.savedAutoRotate end
  pcall(function() hum:ChangeState(WW.U:Dot(UPY) > 0.9 and Enum.HumanoidStateType.Running or Enum.HumanoidStateType.Freefall) end)
 end
 WW.savedAutoRotate = nil
 WW.U, WW.visU, WW.posOff = UPY, UPY, Vector3.zero
 WW.crawl, WW.baseCF, WW.crawlPhase = 0, nil, 0
 if WW.trick then WW.trick = nil; if WWM.onTrickDone then WWM.onTrickDone() end end
 if SPA.owner == 'wall' then SPA.state, SPA.owner = nil, nil end
 if CAMS.state == 'wall' then CAMS.state = 'settle' end
end

local function setWallWalk(on)
 local root, hum = parts()
 if on then
  if not root or not hum or hum.Health <= 0 then return end
  WW.on = true
 else
  WW.on = false
  exitWall()
 end
 if WWM.paint then WWM.paint() end
end

------------------------------------------------------------------ MOVEMENT
local lastMoveDir = Vector3.zero
connect(RunService.Heartbeat, function(dt)
 if not WW.on then return end
 local root, hum = parts()
 if not root or not hum then return end
 if hum.Health <= 0 then exitWall(); return end
 local h = legHeight(root, hum)
 local speed = hum.WalkSpeed

 -- NORMAL: Roblox moves you as usual; just watch for a wall you're walking into
 if not WW.custom then
  if not S.climb or hum.Sit or (WWM.paused and WWM.paused()) then return end
  local md = hum.MoveDirection
  if SW.active then
   if os.clock() - (SW.startT or 0) < 0.4 then return end -- just jumped off a wall with a web: don't grab it straight back
   local v = root.AssemblyLinearVelocity; if v.Magnitude > 5 then md = v.Unit end
  end
  if md.Magnitude < 0.1 then return end
  local hit = ray(root.Position, md.Unit*(SW.active and 3 or 2))
  if hit and hit.Normal:Dot(UPY) < 0.7 then enterWall(hit, md) end
  return
 end

 -- ON A WALL
 dt = math.min(dt, 1/20)
 local U = WW.U
 local mv = moveInput()
 local camCF = workspace.CurrentCamera.CFrame
 local look = camCF.LookVector
 local camF = look - U*look:Dot(U)
 if camF.Magnitude < 0.2 then local up = camCF.UpVector; camF = up - U*up:Dot(U) end
 camF = camF.Unit
 local camR = camF:Cross(U)
 local D = camF*(-mv.Z) + camR*mv.X
 if D.Magnitude > 1 then D = D.Unit end
 local moving = D.Magnitude > 0.05
 lastMoveDir = D

 if not WW.air then
  -- another wall (or the floor) in front? step onto it
  if moving then
   local hit = ray(WW.P, D.Unit*(1.6 + speed*dt))
   if hit and hit.Normal:Dot(U) < 0.7 then
    land(hit, h); U = WW.U
    D = D - U*D:Dot(U); if D.Magnitude > 0.05 then D = D.Unit*math.min(D.Magnitude, 1) end
   end
  end
  WW.P = WW.P + D*speed*dt
  local hit = ray(WW.P + U*1, -U*(h + 2.5))
  if hit then
   land(hit, h)
  else
   local wrapped = false
   if S.wrap and moving then
    local hit2 = ray(WW.P - U*(h + 0.6), -D.Unit*3)
    if hit2 and hit2.Normal:Dot(U) < 0.7 then land(hit2, h); wrapped = true end
   end
   if not wrapped then WW.air, WW.vel, WW.airTime = true, D*speed, 0 end
  end
 else
  WW.airTime = WW.airTime + dt
  if WW.airTime > S.fallReset then
   local v = WW.vel
   exitWall(Vector3.new(v.X*0.3, math.min(v.Y, 0), v.Z*0.3)); return
  end
  WW.vel = WW.vel - WW.U*workspace.Gravity*dt
  local step = (WW.vel + D*speed)*dt
  local hit = step.Magnitude > 1e-4 and ray(WW.P, step.Unit*(step.Magnitude + h*0.9)) or nil
  if not hit and WW.vel:Dot(WW.U) <= 0 then hit = ray(WW.P, -WW.U*h) end
  if hit then land(hit, h) else WW.P = WW.P + step end
  if WW.P.Y < workspace.FallenPartsDestroyHeight + 20 then setWallWalk(false); return end
 end
 U = WW.U

 -- smooth the visuals: glide into place after a surface change, tilt and turn like Roblox does
 WW.posOff = WW.posOff*math.exp(-dt*12)
 if WW.posOff.Magnitude < 0.01 then WW.posOff = Vector3.zero end
 local vu = WW.visU
 if vu:Dot(U) < -0.9 then vu = (vu + camF*0.2).Unit end
 vu = vu:Lerp(U, 1 - math.exp(-dt*S.turnSmooth)).Unit
 WW.visU = vu
 local F = WW.F - vu*WW.F:Dot(vu)
 if F.Magnitude < 0.05 then F = camF - vu*camF:Dot(vu) end
 F = F.Unit
 local shiftOn = CAMS.isShift or (CAMS.state == 'off' and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter)
 local heliOn = WWM.heli and WWM.heli()
 local moonOn = WWM.moonwalk and WWM.moonwalk()
 if heliOn then
  -- helicopter on a wall: spin round flat against it
  F = (CFrame.fromAxisAngle(vu, S.heliSpeed*math.pi*2*dt)*F).Unit
 elseif moonOn and moving then
  -- moonwalk on a wall: face away from where you're walking
  local want = -(D - vu*D:Dot(vu))
  if want.Magnitude > 0.05 then F = turnToward(F, want.Unit, 1 - math.exp(-dt*18), vu) end
 elseif shiftOn then
  -- shift lock: always face where the camera looks, and strafe
  local want = camF - vu*camF:Dot(vu)
  if want.Magnitude > 0.05 then F = turnToward(F, want.Unit, 1 - math.exp(-dt*30), vu) end
 elseif moving then
  local want = D - vu*D:Dot(vu)
  if want.Magnitude > 0.05 then F = turnToward(F, want.Unit, 1 - math.exp(-dt*18), vu) end
 end
 WW.F = F

 -- back on a normal floor and finished gliding? hand you back to Roblox
 if not WW.air and U:Dot(UPY) > 0.9 and WW.posOff.Magnitude < 0.3 and vu:Dot(UPY) > 0.97 then
  exitWall(D*speed); return
 end

 local base = CFrame.fromMatrix(WW.P + WW.posOff, F:Cross(vu), vu, -F)
 WW.baseCF = base
 -- spider crawl: body drops flat against the wall
 local crawlTarget = (S.wallStyle == 'Crawl' and not WW.air) and 1 or 0
 WW.crawl = (WW.crawl or 0) + (crawlTarget - (WW.crawl or 0))*(1 - math.exp(-dt*10))
 if WW.crawl > 0.001 then
  local c = WW.crawl
  -- step rhythm follows your speed; a slow breathing bob when you stop
  local mvSpeed = moving and speed*D.Magnitude or 0
  WW.crawlPhase = (WW.crawlPhase or 0) + dt*(mvSpeed > 0.5 and (2 + mvSpeed*0.55) or 1.2)
  local ph = WW.crawlPhase
  local moveAmt = math.clamp(mvSpeed/16, 0, 1)
  local bob = (math.abs(math.sin(ph))*0.22*moveAmt + math.sin(ph*0.5)*0.04*(1 - moveAmt))*c
  local sway = math.sin(ph)*math.rad(7)*moveAmt*c
  local twist = math.sin(ph)*math.rad(6)*moveAmt*c
  base = base*CFrame.new(0, -(h - 0.95)*c + bob, 0)
   *CFrame.Angles(math.rad(-86)*c, 0, 0)  -- belly to the wall, head pointing where you crawl
   *CFrame.Angles(0, twist, sway)
 end
 -- tricks on a wall: flip relative to the wall you're on
 if WW.trick then
  local tk = WW.trick
  local a = math.min((os.clock() - tk.start)/tk.dur, 1)
  local e = a < 0.5 and 2*a*a or 1 - (-2*a + 2)^2/2
  local ang = 2*math.pi*tk.turns*e
  local r = (tk.axis == 'X' and CFrame.Angles(ang, 0, 0)) or (tk.axis == 'Z' and CFrame.Angles(0, 0, ang)) or CFrame.Angles(0, ang, 0)
  if a < 1 then base = base*CFrame.Angles(0, tk.yaw, 0)*r end
  if a >= 1 then WW.trick = nil; if WWM.onTrickDone then WWM.onTrickDone() end end
 end
 root.CFrame = base
 root.AssemblyLinearVelocity = Vector3.zero
 root.AssemblyAngularVelocity = Vector3.zero
 if WW.trick then return end -- the trick's pose is in charge until it finishes

 -- SPIDER-MAN styles: poses made in code
 if S.wallStyle ~= 'Normal' then
  for k,t in pairs(WW.tracks) do if t.IsPlaying and not (k == 'climb' and S.wallStyle == 'Crawl' and not WW.air) then t:Stop(0.15) end end
  WW.playing = nil
  hum.PlatformStand = true; WW.stand = nil
  local spd = moving and speed*D.Magnitude or 0
  SPA.owner = 'wall'
  if WW.air then SPA.state = 'air'
  elseif S.wallStyle == 'Crawl' then
   local climb = WW.tracks.climb
   if climb then
    -- the climb animation on its side looks like a crawl, and other players see it
    if SPA.owner == 'wall' then SPA.state = nil end
    if not climb.IsPlaying then climb.Priority = Enum.AnimationPriority.Action; climb:Play(0.2) end
    climb:AdjustSpeed(moving and math.max(spd/9, 0.5) or 0) -- freezes mid-reach when you stop
    return
   end
   -- no climb animation on this character: use the hand-made crawl pose (only you see it)
   SPA.state = moving and 'crawl' or 'crawlIdle'; SPA.speed = spd*0.9
  elseif moving then SPA.state = (S.wallStyle == 'Ninja') and 'ninja' or 'sprint'; SPA.speed = spd*0.75
  else SPA.state = 'perch' end
  return
 end
 if SPA.owner == 'wall' then SPA.state, SPA.owner = nil, nil end
 -- standing still on a wall: let Roblox animate you normally (idle + emotes)
 -- moving or in the air: we take over the animations
 local standing = (not WW.air) and (not moving)
 if standing ~= WW.stand then
  WW.stand = standing
  if standing then
   for _,t in pairs(WW.tracks) do if t.IsPlaying then t:Stop(0.2) end end
   WW.playing = nil
   hum.PlatformStand = false
   pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
  else
   hum.PlatformStand = true
   for _,t in ipairs(WW.foreign) do pcall(function() t:Stop(0.2) end) end
   WW.foreign = {}
  end
 end
 if standing then
  if hum:GetState() ~= Enum.HumanoidStateType.Running then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end) end
 elseif WW.air then
  if os.clock() - WW.jumpT > 0.3 or not WW.tracks.jump then playAnim('fall') end
 else
  playAnim('run', math.max(speed/16, 0.1)*D.Magnitude)
 end
end)

connect(UIS.JumpRequest, function()
 if not WW.on or not WW.custom or WW.air then return end -- on normal floors Roblox does the jump itself
 local _, hum = parts()
 if not hum then return end
 WW.air, WW.airTime, WW.jumpT = true, 0, os.clock()
 WW.vel = WW.U*jumpVelocity(hum)
 playAnim('jump')
end)

connect(LP.CharacterAdded, function()
 WW.custom = false; WW.savedAutoRotate = nil; WW.U, WW.visU, WW.posOff = UPY, UPY, Vector3.zero
 WW.tracks, WW.playing, WW.foreign, WW.stand = {}, nil, {}, nil
 if WW.animConn then WW.animConn:Disconnect(); WW.animConn = nil end
 stopCamNow()
end)


WWM.set = setWallWalk
WWM.leaveWall = function() exitWall() end
-- start a trick while stuck to a wall: jump off it and flip, gravity pulls you back onto the wall
WWM.trick = function(t, dur)
 if not WW.custom or WW.trick then return false end
 local right = (CFrame.fromMatrix(Vector3.zero, WW.F:Cross(WW.U), WW.U, -WW.F)*CFrame.Angles(0, math.rad(t.yaw or 0), 0)).RightVector
 WW.air, WW.airTime, WW.jumpT = true, 0, os.clock()
 local upSpeed = math.max(S.trickHeight*t.up*0.9, 0.5*workspace.Gravity*dur*1.05) -- long enough in the air to finish the flip
 WW.vel = WW.U*upSpeed + right*(t.side or 0)*18 + WW.F*(t.fwd or 0)*20
 WW.trick = {axis=t.axis, turns=t.turns, yaw=math.rad(t.yaw or 0), start=os.clock(), dur=dur}
 return true
end
-- switching tilt on/off while you're already on a wall
WWM.setTilt = function(on)
 S.wallTilt = on
 if not WW.custom then return end
 local root = parts()
 if on and CAMS.state ~= 'wall' and root then startCam(root)
 elseif not on and CAMS.state == 'wall' then CAMS.state = 'settle' end -- eases upright, then hands back to Roblox
end
WWM.isOn = function() return WW.on end
WWM.onWall = function() return WW.custom end
WWM.cleanup = function()
 pcall(function() RunService:UnbindFromRenderStep('KaysTrollWallCam') end)
 pcall(stopCamNow)
end
end

------------------------------------------------------------------ TRICKS (flips etc. Your body really turns, so everyone sees them)
do
 local UP = Vector3.yAxis
 local TRICKS = {
  ['Backflip']        = {axis='X', turns=1,  up=1,    pose='tuck'},
  ['Front flip']      = {axis='X', turns=-1, up=1,    pose='tuck', fwd=0.5},
  ['Side flip']       = {axis='Z', turns=1,  up=1,    pose='tuck'},
  ['Cartwheel right'] = {axis='Z', turns=-1, up=0.55, pose='star', side=1},
  ['Cartwheel left']  = {axis='Z', turns=1,  up=0.55, pose='star', side=-1},
  ['Cartwheel forward'] = {axis='Z', turns=-1, up=0.55, pose='star', side=1, yaw=90}, -- turns side-on and cartwheels straight ahead
  ['Spin jump']       = {axis='Y', turns=2,  up=1,    pose='spinpose'},
  ['Double backflip'] = {axis='X', turns=2,  up=1.45, pose='tuck'},
 }
 -- your character's own jump animation plays during tricks, so other players see your limbs move too
 local function jumpTrack(hum, ch)
  local animate = ch:FindFirstChild('Animate')
  local animator = hum:FindFirstChildOfClass('Animator')
  local f = animate and animate:FindFirstChild('jump')
  local a = f and f:FindFirstChildOfClass('Animation')
  if not (animator and a) then return nil end
  local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
  if not ok or not tr then return nil end
  tr.Priority = Enum.AnimationPriority.Action
  tr:Play(0.1)
  return tr
 end
 TR.list = {'Backflip','Front flip','Cartwheel left','Cartwheel right','Cartwheel forward','Side flip','Spin jump','Double backflip'}
 local savedAutoRotate = nil
 function TR.go(name)
  -- plain 'Cartwheel' (the key) goes whichever way you're holding: A = left, D = right
  if name == 'Cartwheel' then
   local _, hum0 = parts()
   local root0 = parts()
   local side = 0
   if hum0 and root0 then side = hum0.MoveDirection:Dot(root0.CFrame.RightVector) end
   if side == 0 or math.abs(side) < 0.3 then
    if UIS:IsKeyDown(Enum.KeyCode.A) then side = -1 elseif UIS:IsKeyDown(Enum.KeyCode.D) then side = 1 end
   end
   -- A = left, D = right, otherwise straight ahead
   name = (side < -0.3 and 'Cartwheel left') or (side > 0.3 and 'Cartwheel right') or 'Cartwheel forward'
  end
  local t = TRICKS[name]
  if not t or TR.busy or RD.active or PO.active or (PK and PK.mode) then return end
  local root, hum, ch = parts()
  if not root or not hum or hum.Health <= 0 or hum.Sit then return end
  TR.busy = true
  local anim = S.trickAnims and jumpTrack(hum, ch) or nil
  if S.trickAnims then SPA.state, SPA.owner, SPA.phase = t.pose, 'trick', 0 end
  -- on a wall: wall walk does the flip relative to the wall
  if WWM.onWall() then
   WWM.onTrickDone = function()
    WWM.onTrickDone = nil
    TR.busy = false
    if anim then pcall(function() anim:Stop(0.2) end) end
    if SPA.owner == 'trick' then SPA.state, SPA.owner = nil, nil end
   end
   if WWM.trick(t, S.trickTime*math.abs(t.turns)^0.7) then return end
   WWM.onTrickDone()
   return
  end
  local lv = root.CFrame.LookVector
  local flat = Vector3.new(lv.X, 0, lv.Z)
  flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0,0,-1)
  local base = CFrame.lookAt(Vector3.zero, flat) -- facing only, no tilt
  local spin = base*CFrame.Angles(0, math.rad(t.yaw or 0), 0) -- forward cartwheel turns side-on first
  local v = root.AssemblyLinearVelocity
  root.AssemblyLinearVelocity = Vector3.new(v.X, S.trickHeight*t.up, v.Z) + flat*(t.fwd or 0)*20 + spin.RightVector*(t.side or 0)*18
  savedAutoRotate = hum.AutoRotate
  hum.AutoRotate = false
  hum.PlatformStand = true
  local dur = S.trickTime*math.abs(t.turns)^0.7
  local start = os.clock()
  local conn
  conn = RunService.Heartbeat:Connect(function()
   local a = math.min((os.clock() - start)/dur, 1)
   local e = a < 0.5 and 2*a*a or 1 - (-2*a + 2)^2/2
   local ang = 2*math.pi*t.turns*e
   local r = (t.axis == 'X' and CFrame.Angles(ang, 0, 0)) or (t.axis == 'Z' and CFrame.Angles(0, 0, ang)) or CFrame.Angles(0, ang, 0)
   if root.Parent then
    root.CFrame = CFrame.new(root.Position)*spin*r
    root.AssemblyAngularVelocity = Vector3.zero
   end
   if a >= 1 or not root.Parent or hum.Health <= 0 then
    conn:Disconnect()
    if root.Parent then root.CFrame = CFrame.new(root.Position)*base end
    if hum.Parent then
     hum.PlatformStand = false
     if savedAutoRotate ~= nil then hum.AutoRotate = savedAutoRotate end
     pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
    end
    savedAutoRotate = nil
    TR.busy = false
    if anim then pcall(function() anim:Stop(0.2) end) end
    if SPA.owner == 'trick' then SPA.state, SPA.owner = nil, nil end
   end
  end)
 end
 connect(LP.CharacterAdded, function() TR.busy = false end)
end

------------------------------------------------------------------ RAGDOLL + BREAK APART
-- Ragdoll: every joint goes floppy, real physics. Break apart: your body parts come off and scatter.
-- Press the ragdoll key / switch again and everything snaps back together.
do
 local UP = Vector3.yAxis
 local joints, collides, savedAutoRotate, savedNeck = {}, {}, nil, nil
 local LIMITS = {Waist=35, RightShoulder=95, LeftShoulder=95, ['Right Shoulder']=95, ['Left Shoulder']=95,
  RightElbow=80, LeftElbow=80, RightHip=70, LeftHip=70, ['Right Hip']=70, ['Left Hip']=70, RightKnee=80, LeftKnee=80,
  RightWrist=40, LeftWrist=40, RightAnkle=40, LeftAnkle=40}
 RD.mode = nil
 local function limbsCollide(ch, root)
  for _,p in ipairs(ch:GetChildren()) do
   if p:IsA('BasePart') then
    if collides[p] == nil then collides[p] = p.CanCollide end
    p.CanCollide = (p ~= root)
   end
  end
 end
 local function kickParts(ch, root, power, outward)
  local center = root.Position
  for _,p in ipairs(ch:GetChildren()) do
   if p:IsA('BasePart') and p ~= root then
    local dir = (p.Position - center)
    dir = (outward and dir.Magnitude > 0.1) and dir.Unit or Vector3.new(rand(-1,1), rand(-0.2,1), rand(-1,1)).Unit
    p.AssemblyLinearVelocity = p.AssemblyLinearVelocity + (dir + UP*0.4).Unit*power*rand(0.6,1.2)
    p.AssemblyAngularVelocity = Vector3.new(rand(-1,1), rand(-1,1), rand(-1,1))*power*0.3
   end
  end
 end
 function RD.set(on, mode)
  mode = mode or 'ragdoll'
  local root, hum, ch = parts()
  if on and RD.active then
   if RD.mode == mode then return end
   RD.set(false) -- switching between ragdoll and break apart: rebuild
  end
  if not on and not RD.active then return end
  if on then
   if not root or not hum or hum.Health <= 0 then return end
   if PO.active then PO.stop() end
   if PK and PK.mode then PK.stop() end
   if WWM.onWall() then WWM.leaveWall() end
   RD.active, RD.mode = true, mode
   savedAutoRotate = hum.AutoRotate
   hum.AutoRotate = false
   hum.PlatformStand = true
   pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
   local animator = hum:FindFirstChildOfClass('Animator')
   if animator then for _,t in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0.1) end) end end
   if mode == 'break' then
    -- your head comes off too, so make sure that alone doesn't count as dying
    savedNeck = hum.RequiresNeck
    pcall(function() hum.RequiresNeck = false end)
   end
   joints, collides = {}, {}
   local floppy = S.ragFloppy
   for _,m in ipairs(ch:GetDescendants()) do
    if m:IsA('Motor6D') and m.Part0 and m.Part1 and m.Name ~= 'Root' and m.Name ~= 'RootJoint'
       and (mode == 'break' or m.Name ~= 'Neck') then
     local j = {m=m}
     if mode == 'ragdoll' then
      local a0 = Instance.new('Attachment'); a0.Name = 'KaysRagA'; a0.CFrame = m.C0; a0.Parent = m.Part0
      local a1 = Instance.new('Attachment'); a1.Name = 'KaysRagB'; a1.CFrame = m.C1; a1.Parent = m.Part1
      local bs = Instance.new('BallSocketConstraint'); bs.Name = 'KaysRagJoint'
      bs.Attachment0, bs.Attachment1 = a0, a1
      if floppy >= 0.95 then
       bs.LimitsEnabled = false -- fully floppy: no limits at all
      else
       bs.LimitsEnabled = true
       bs.UpperAngle = math.min((LIMITS[m.Name] or 50)*(0.6 + floppy*1.4), 175)
       bs.TwistLimitsEnabled = true
       bs.TwistLowerAngle = -45*(0.5 + floppy*1.5); bs.TwistUpperAngle = 45*(0.5 + floppy*1.5)
      end
      bs.Parent = m.Part0
      j.a0, j.a1, j.bs = a0, a1, bs
     end
     m.Enabled = false
     table.insert(joints, j)
    end
   end
   limbsCollide(ch, root)
   if mode == 'break' then
    kickParts(ch, root, S.breakPower, true)
   else
    kickParts(ch, root, 6 + floppy*14, false) -- little kicks so you crumple instead of falling like a plank
   end
   if S.ragFling > 0 then
    local dir = Vector3.new(rand(-1,1), rand(0.6,1.2), rand(-1,1)).Unit
    root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + dir*S.ragFling
    root.AssemblyAngularVelocity = Vector3.new(rand(-1,1), rand(-1,1), rand(-1,1))*S.ragFling*0.15
   end
  else
   RD.active = false
   local wasBreak = RD.mode == 'break'
   RD.mode = nil
   for _,j in ipairs(joints) do
    pcall(function() j.m.Enabled = true end) -- re-enabling snaps every part back into place
    for _,o in ipairs({j.bs, j.a0, j.a1}) do if o then pcall(function() o:Destroy() end) end end
   end
   joints = {}
   for p, c in pairs(collides) do if p.Parent then p.CanCollide = c end end
   collides = {}
   if root and hum and hum.Parent then
    if wasBreak and savedNeck ~= nil then pcall(function() hum.RequiresNeck = savedNeck end) end
    local lv = root.CFrame.LookVector
    local flat = Vector3.new(lv.X, 0, lv.Z)
    flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0,0,-1)
    local out = root.Position + UP*2.5
    root.CFrame = CFrame.lookAt(out, out + flat)
    root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
    hum.PlatformStand = false
    if savedAutoRotate ~= nil then hum.AutoRotate = savedAutoRotate end
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
   end
   savedAutoRotate, savedNeck = nil, nil
  end
 end
 function RD.fling()
  local was = S.ragFling
  S.ragFling = math.max(was, 90)
  if RD.active then RD.set(false) end
  RD.set(true, 'ragdoll')
  S.ragFling = was
 end
 function RD.explode()
  local was = S.breakPower
  S.breakPower = math.max(was, 90)
  if RD.active then RD.set(false) end
  RD.set(true, 'break')
  S.breakPower = was
 end
 -- keep it floppy (some games try to stand you back up)
 connect(RunService.Stepped, function()
  if not RD.active then return end
  local root, hum, ch = parts()
  if not root or not hum then return end
  hum.PlatformStand = true
  limbsCollide(ch, root)
 end)
 connect(LP.CharacterAdded, function() RD.active, RD.mode = false, nil; joints, collides, savedAutoRotate, savedNeck = {}, {}, nil, nil end)
end

------------------------------------------------------------------ POSES (everyone sees these)
do
 local UP = Vector3.yAxis
 local att, align, track, sitConn, savedAutoRotate = nil, nil, nil, nil, nil
 -- sit / lie down anywhere (like ;sit and ;lay, but more poses)
 local LAY = {
  ['Lay back']  = CFrame.Angles(math.pi/2, 0, 0),
  ['Lay front'] = CFrame.Angles(-math.pi/2, 0, 0),
  ['Lay side']  = CFrame.Angles(0, 0, math.pi/2),
  ['Headstand'] = CFrame.Angles(math.pi, 0, 0),
 }
 PO.sitList = {'Sit','Lay back','Lay front','Lay side','Headstand'}
 -- walk around stuck in an animation (sit-walking, spider-climbing on the floor...)
 local WALK = {['Sit walk']={'sit','SitAnim'}, ['Spider']={'climb','ClimbAnim'}, ['Arms up']={'fall','FallAnim'},
  ['Jump pose']={'jump','JumpAnim'}, ['Swim']={'swim','Swim'}}
 PO.walkList = {'Sit walk','Spider','Arms up','Jump pose','Swim'}
 local function clear()
  if sitConn then sitConn:Disconnect(); sitConn = nil end
  if align then align:Destroy(); align = nil end
  if att then att:Destroy(); att = nil end
  if track then pcall(function() track:Stop(0.25) end); track = nil end
 end
 function PO.stop()
  if not PO.active then return end
  local _, hum = parts()
  local was = PO.active
  PO.active = nil
  clear()
  if hum and hum.Parent then
   if LAY[was] or was == 'Sit' then hum.Sit = false end
   if savedAutoRotate ~= nil then hum.AutoRotate = savedAutoRotate end
  end
  savedAutoRotate = nil
  if PO.onChange then PO.onChange() end
 end
 function PO.set(name)
  if PO.active == name then PO.stop(); return end
  PO.stop()
  local root, hum, ch = parts()
  if not root or not hum or hum.Health <= 0 or RD.active or TR.busy then return end
  if WWM.onWall() then WWM.leaveWall() end
  if name == 'Sit' or LAY[name] then
   PO.active = name
   hum.Sit = true
   if LAY[name] then
    task.delay(0.1, function()
     if PO.active ~= name or not root.Parent then return end
     local lv = root.CFrame.LookVector
     local flat = Vector3.new(lv.X, 0, lv.Z)
     flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0,0,-1)
     local cf = CFrame.lookAt(Vector3.zero, flat)*LAY[name]
     root.CFrame = CFrame.new(root.Position + UP*(name == 'Headstand' and 1.5 or 0))*cf
     att = Instance.new('Attachment'); att.Name = 'KaysPoseAtt'; att.Parent = root
     align = Instance.new('AlignOrientation'); align.Mode = Enum.OrientationAlignmentMode.OneAttachment
     align.Attachment0 = att; align.CFrame = cf; align.Responsiveness = 30; align.MaxTorque = 1e6; align.Parent = root
    end)
   end
   -- jumping gets you up, like normal
   sitConn = hum:GetPropertyChangedSignal('Sit'):Connect(function()
    if not hum.Sit and PO.active == name then PO.stop() end
   end)
  elseif WALK[name] then
   local animate = ch:FindFirstChild('Animate')
   local animator = hum:FindFirstChildOfClass('Animator')
   local folder = animate and animate:FindFirstChild(WALK[name][1])
   local anim = folder and (folder:FindFirstChild(WALK[name][2]) or folder:FindFirstChildOfClass('Animation'))
   if not (animator and anim) then if PO.onMsg then PO.onMsg('Your character has no '..name..' animation') end; return end
   local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
   if not ok or not tr then return end
   track = tr
   pcall(function() track.Priority = Enum.AnimationPriority.Action4 end)
   if track.Priority ~= Enum.AnimationPriority.Action4 then track.Priority = Enum.AnimationPriority.Action end
   track.Looped = true
   track:Play(0.2)
   track:AdjustSpeed(S.poseSpeed)
   PO.active = name
  end
  if PO.onChange then PO.onChange() end
 end
 function PO.setSpeed(v) S.poseSpeed = v; if track then track:AdjustSpeed(v) end end
 connect(LP.CharacterAdded, function() PO.active = nil; att, align, track, sitConn, savedAutoRotate = nil, nil, nil, nil, nil end)
end

------------------------------------------------------------------ FUN (moonwalk, worm, glitch, fake lag, bouncy, helicopter, jelly)
do
 local UP = Vector3.yAxis
 FN.list = {'moonwalk','worm','glitch','lag','bouncy','heli','jelly'}
 FN.names = {moonwalk='Moonwalk', worm='Worm', glitch='Glitch mode', lag='Fake lag', bouncy='Bouncy ball',
  heli='Helicopter', jelly='Jelly walk'}
 local on = {}
 FN.on = on
 local function busy() return TR.busy or RD.active or PO.active ~= nil or (PK and PK.mode ~= nil) end
 -- on walls, wall walk does moonwalk + helicopter itself
 WWM.moonwalk = function() return on.moonwalk end
 WWM.heli = function() return on.heli end

 -- AutoRotate is switched off while moonwalk / helicopter / worm steer you, and put back after
 local holders, savedAR = {}, nil
 local function hold(r, hum) if not hum then return end; if savedAR == nil then savedAR = hum.AutoRotate end; holders[r] = true; hum.AutoRotate = false end
 local function release(r, hum)
  holders[r] = nil
  if next(holders) == nil and savedAR ~= nil then if hum and hum.Parent then hum.AutoRotate = savedAR end; savedAR = nil end
 end

 local wormStart = false
 local function stopWorm(root, hum)
  if root and root.Parent then
   local lv = root.CFrame.LookVector
   local flat = Vector3.new(lv.X, 0, lv.Z)
   flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0,0,-1)
   local out = root.Position + UP*2
   root.CFrame = CFrame.lookAt(out, out + flat)
  end
  if hum and hum.Parent then hum.PlatformStand = false; pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
 end

 function FN.set(name, v)
  if on[name] == v then return end
  local root, hum = parts()
  on[name] = v
  if not v then
   if name == 'moonwalk' or name == 'heli' then release(name, hum) end
   if name == 'worm' then release('worm', hum); stopWorm(root, hum); wormStart = false end
   if name == 'lag' and root then root.Anchored = false end
  end
  if FN.onChange then FN.onChange() end
 end

 -- character the worm walks on
 local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
 local function ground(pos)
  params.FilterDescendantsInstances = {LP.Character, workspace.CurrentCamera}
  return workspace:Raycast(pos + UP*3, -UP*12, params)
 end
 local controls = nil
 pcall(function() controls = require(LP:WaitForChild('PlayerScripts', 5):WaitForChild('PlayerModule', 5)):GetControls() end)
 local function moveDir()
  local mv = Vector3.zero
  if controls then local ok, v = pcall(function() return controls:GetMoveVector() end); if ok and v then mv = v end end
  if mv.Magnitude < 0.01 and not UIS:GetFocusedTextBox() then
   if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + Vector3.new(0,0,-1) end
   if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv + Vector3.new(0,0,1) end
   if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv + Vector3.new(-1,0,0) end
   if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + Vector3.new(1,0,0) end
  end
  local look = workspace.CurrentCamera.CFrame.LookVector
  local f = Vector3.new(look.X, 0, look.Z); f = f.Magnitude > 0.01 and f.Unit or Vector3.new(0,0,-1)
  local d = f*(-mv.Z) + f:Cross(UP)*mv.X
  return d.Magnitude > 1 and d.Unit or d
 end

 local glitchOff, jellyOff = nil, nil
 local nextGlitch, nextLag, lagUntil, lagFrom = 0, 0, 0, nil
 local airMaxFall, wasAir, lastBounce = 0, false, 0
 local wormPos, wormYaw, wormT = nil, Vector3.new(0,0,-1), 0

 connect(RunService.Heartbeat, function(dt)
  local root, hum = parts()
  if not root or not hum or hum.Health <= 0 then return end
  local t = os.clock()
  local b = busy()

  local onWall = WWM.onWall()
  if onWall then jellyOff, glitchOff = nil, nil end -- wall walk re-places you every frame anyway
  -- undo last frame's wobble / glitch before anything else moves you
  if jellyOff then root.CFrame = root.CFrame*jellyOff:Inverse(); jellyOff = nil end
  if glitchOff then root.CFrame = root.CFrame*glitchOff:Inverse(); glitchOff = nil end

  -- MOONWALK: face the opposite way to where you're walking
  if on.moonwalk and not b and not on.worm and not onWall then
   hold('moonwalk', hum)
   local md = hum.MoveDirection
   if md.Magnitude > 0.1 then
    local flat = Vector3.new(md.X, 0, md.Z).Unit
    root.CFrame = CFrame.lookAt(root.Position, root.Position - flat)
   end
  end

  -- WORM: belly on the floor, inching along in waves
  if on.worm and not (TR.busy or RD.active or PO.active or WWM.onWall()) then
   hold('worm', hum)
   if not wormStart then wormStart = true; wormPos = root.Position end
   hum.PlatformStand = true
   local d = moveDir()
   local moving = d.Magnitude > 0.05
   if moving then
    wormYaw = wormYaw:Lerp(d.Unit, 1 - math.exp(-dt*6)).Unit
    wormT = wormT + dt*10
    -- inch forward in pulses, like the dance
    wormPos = wormPos + d*S.wormSpeed*(0.4 + 0.6*math.max(0, math.sin(wormT)))*dt
   end
   local g = ground(wormPos)
   if g then wormPos = Vector3.new(wormPos.X, g.Position.Y, wormPos.Z) end
   local wave = math.sin(wormT)
   local cf = CFrame.lookAt(wormPos, wormPos + wormYaw)
    *CFrame.new(0, 1.0 + math.max(0, wave)*0.6, 0)
    *CFrame.Angles(math.rad(-90 + wave*18), 0, 0)
   root.CFrame = cf
   root.AssemblyLinearVelocity = moving and d*S.wormSpeed or Vector3.zero
   root.AssemblyAngularVelocity = Vector3.zero
  elseif wormStart and not on.worm then
   wormStart = false
  end

  -- HELICOPTER: spin really fast; hold jump in the air to float down slowly
  if on.heli and not b and not on.worm and not onWall then
   hold('heli', hum)
   root.CFrame = root.CFrame*CFrame.Angles(0, S.heliSpeed*math.pi*2*dt, 0)
   if S.heliFloat and hum.FloorMaterial == Enum.Material.Air and UIS:IsKeyDown(Enum.KeyCode.Space) then
    local v = root.AssemblyLinearVelocity
    if v.Y < -8 then root.AssemblyLinearVelocity = Vector3.new(v.X, -8, v.Z) end
   end
  end

  -- BOUNCY BALL: every landing throws you back up
  if on.bouncy and not b and not on.worm and not onWall then
   local inAir = hum.FloorMaterial == Enum.Material.Air
   if inAir then
    airMaxFall = math.max(airMaxFall, -root.AssemblyLinearVelocity.Y)
   elseif wasAir and t - lastBounce > 0.15 then
    local up = math.min(math.max(airMaxFall*S.bounce, 25), 160)
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(v.X, up, v.Z)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
    lastBounce = t
    airMaxFall = 0
   end
   wasAir = inAir
  end

  -- FAKE LAG: freeze for a moment, then skip ahead to where you'd be
  if on.lag and not b and not on.worm then
   if lagUntil > 0 then
    if t >= lagUntil then
     root.Anchored = false
     local md = hum.MoveDirection
     if md.Magnitude > 0.1 then root.CFrame = root.CFrame + md*hum.WalkSpeed*(t - lagFrom) end
     lagUntil = 0
     nextLag = t + rand(0.25, 0.9)/math.max(S.lagAmount, 0.1)
    end
   elseif t >= nextLag then
    root.Anchored = true
    lagFrom = t
    lagUntil = t + rand(0.12, 0.35)*math.max(S.lagAmount, 0.3)
   end
  elseif lagUntil > 0 then
   root.Anchored = false; lagUntil = 0
  end

  -- JELLY WALK: wobble and sway as you move
  if on.jelly and not b and not on.worm then
   local spd = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
   local k = math.clamp(spd/16, 0.25, 1.4)*S.jellyAmount
   jellyOff = CFrame.Angles(math.sin(t*9)*0.12*k, math.sin(t*5)*0.08*k, math.sin(t*7)*0.22*k)
   root.CFrame = root.CFrame*jellyOff
  end

  -- GLITCH: random twitches
  if on.glitch and not b and not on.worm and t >= nextGlitch then
   local s = S.glitchAmount
   glitchOff = CFrame.new(rand(-0.6,0.6)*s, rand(-0.3,0.5)*s, rand(-0.6,0.6)*s)
    *CFrame.Angles(math.rad(rand(-35,35)*s), math.rad(rand(-60,60)*s), math.rad(rand(-35,35)*s))
   root.CFrame = root.CFrame*glitchOff
   nextGlitch = t + rand(0.03, 0.25)/math.max(s, 0.2)
  end

  -- let go of things the moment the feature (or another one) stops them
  if (not on.moonwalk or b) and holders.moonwalk then release('moonwalk', hum) end
  if (not on.heli or b) and holders.heli then release('heli', hum) end
 end)

 function FN.allOff()
  for _,n in ipairs(FN.list) do FN.set(n, false) end
 end
 connect(LP.CharacterAdded, function()
  for _,n in ipairs(FN.list) do on[n] = false end
  holders, savedAR, wormStart, glitchOff, jellyOff, lagUntil = {}, nil, false, nil, nil, 0
  if FN.onChange then FN.onChange() end
 end)
end

------------------------------------------------------------------ PARKOUR: wall run, ledge grab + climb, slide, dive roll
-- Your body's movement and tilt are real (everyone sees them), and real Roblox animations play
-- (run, climb, sit) so other players see your limbs move too. Extra limb poses on top only show for you.
PK = {mode=nil}
do
 local UP = Vector3.yAxis
 local savedAutoRotate = nil
 local pos, st = Vector3.zero, {}
 local tracks, trackChar = {}, nil
 local lastWallN, lastWallT, lastDrop, airMax, wasAir = nil, 0, 0, 0, false
 PK.queueRoll = false

 local controls = nil
 pcall(function() controls = require(LP:WaitForChild('PlayerScripts', 5):WaitForChild('PlayerModule', 5)):GetControls() end)
 local function moveInput()
  local mv = Vector3.zero
  if controls then local ok, v = pcall(function() return controls:GetMoveVector() end); if ok and v then mv = v end end
  if mv.Magnitude < 0.01 and not UIS:GetFocusedTextBox() then
   if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + Vector3.new(0,0,-1) end
   if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv + Vector3.new(0,0,1) end
   if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv + Vector3.new(-1,0,0) end
   if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + Vector3.new(1,0,0) end
  end
  return mv
 end
 local function camMove()
  local look = workspace.CurrentCamera.CFrame.LookVector
  local f = Vector3.new(look.X, 0, look.Z); f = f.Magnitude > 0.01 and f.Unit or Vector3.new(0,0,-1)
  local mv = moveInput()
  local d = f*(-mv.Z) + f:Cross(UP)*mv.X
  return d.Magnitude > 1 and d.Unit or d
 end
 local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
 local function ray(origin, dir)
  local skip = {workspace.CurrentCamera}
  for _,pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(skip, pl.Character) end end
  for _ = 1, 8 do
   params.FilterDescendantsInstances = skip
   local hit = workspace:Raycast(origin, dir, params)
   if not hit then return nil end
   local p = hit.Instance
   if p:IsA('BasePart') and not p:IsA('Terrain') and (not p.CanCollide or p.Transparency >= 0.95) then table.insert(skip, p) else return hit end
  end
  return nil
 end
 local function legH(root, hum)
  if hum.RigType == Enum.HumanoidRigType.R6 then return root.Size.Y/2 + 2 end
  return hum.HipHeight + root.Size.Y/2
 end
 -- real Roblox animations from your character's Animate script
 local function track(name)
  local ch = LP.Character
  if ch ~= trackChar then trackChar, tracks = ch, {} end
  if tracks[name] then return tracks[name] end
  local _, hum = parts()
  local animate = ch and ch:FindFirstChild('Animate')
  local animator = hum and hum:FindFirstChildOfClass('Animator')
  local f = animate and animate:FindFirstChild(name)
  local a = f and f:FindFirstChildOfClass('Animation')
  if not (animator and a) then return nil end
  local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
  if not ok or not tr then return nil end
  tr.Priority = Enum.AnimationPriority.Action; tr.Looped = true
  tracks[name] = tr
  return tr
 end
 local function play(name, speed)
  for n, t in pairs(tracks) do if n ~= name and t.IsPlaying then t:Stop(0.15) end end
  local t = track(name)
  if t then
   if not t.IsPlaying then t:Play(0.12) end
   t:AdjustSpeed(speed or 1)
  end
  return t
 end
 local function stopTracks() for _,t in pairs(tracks) do if t.IsPlaying then t:Stop(0.2) end end end
 local function pose(name) if name then SPA.state, SPA.owner = name, 'pk' elseif SPA.owner == 'pk' then SPA.state, SPA.owner = nil, nil end end

 local function take(root, hum, mode)
  if not PK.mode then
   savedAutoRotate = hum.AutoRotate
   pos = root.Position
  end
  hum.AutoRotate = false
  hum.PlatformStand = true
  PK.mode = mode
  st = {t=0}
 end
 -- hand you back to Roblox
 local function give(vel, standAt, facing, state)
  local root, hum = parts()
  local was = PK.mode
  PK.mode = nil
  stopTracks(); pose(nil)
  if root and hum and hum.Parent then
   local p = standAt or root.Position
   local f = facing or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
   if f.Magnitude < 0.05 then f = Vector3.new(0,0,-1) end
   f = Vector3.new(f.X, 0, f.Z).Unit
   root.CFrame = CFrame.lookAt(p, p + f)
   root.AssemblyLinearVelocity = vel or Vector3.zero
   root.AssemblyAngularVelocity = Vector3.zero
   hum.PlatformStand = false
   if savedAutoRotate ~= nil then hum.AutoRotate = savedAutoRotate end
   pcall(function() hum:ChangeState(state or Enum.HumanoidStateType.Freefall) end)
  end
  savedAutoRotate = nil
  if was == 'hang' then lastDrop = os.clock() end
 end
 function PK.stop() if PK.mode then give(nil) end end
 local function blocked() return TR.busy or RD.active or PO.active ~= nil or WWM.onWall() or WWM.isOn() or (FN.on and FN.on.worm) end

 ------------------------------------------------ WALL RUN
 local function startWallRun(root, hum, hit, flatVel)
  take(root, hum, 'wallrun')
  local n = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
  local tan = UP:Cross(n)
  if tan:Dot(flatVel) < 0 then tan = -tan end
  st.n, st.tan = n, tan
  st.speed = math.max(flatVel.Magnitude, S.wrSpeed)
  st.vy = 9
  pos = hit.Position + n*1.5 + UP*(root.Position.Y - hit.Position.Y)
  play('run', st.speed/16)
 end
 local function wallJump()
  local n, tan, speed = st.n, st.tan, st.speed
  lastWallN, lastWallT = n, os.clock()
  give(n*S.wrJumpOut + UP*S.wrJumpUp + tan*speed*0.7, nil, tan + n*0.6)
 end
 local function stepWallRun(root, hum, dt)
  st.t = st.t + dt
  -- keep following the wall (works round gentle curves)
  local wallHit = ray(pos, -st.n*3)
  if not wallHit or math.abs(wallHit.Normal.Y) > 0.3 or st.t > S.wrTime then
   give(st.tan*st.speed*0.8 + UP*math.min(st.vy, 0) + st.n*6, nil, st.tan); return
  end
  local n = Vector3.new(wallHit.Normal.X, 0, wallHit.Normal.Z).Unit
  local tan = UP:Cross(n); if tan:Dot(st.tan) < 0 then tan = -tan end
  st.n, st.tan = n, tan
  st.vy = st.vy - workspace.Gravity*0.3*dt -- floaty: you slowly sink as the run goes on
  local ahead = ray(pos, tan*2)
  if ahead then give(UP*math.min(st.vy, 0), nil, tan); return end
  local newPos = pos + tan*st.speed*dt + UP*st.vy*dt
  newPos = Vector3.new(wallHit.Position.X, newPos.Y, wallHit.Position.Z) + n*1.5 + tan*st.speed*dt
  local floor = ray(newPos, -UP*(legH(root, hum) + 0.2))
  if floor and st.vy < 0 then give(tan*st.speed*0.8, floor.Position + UP*legH(root, hum), tan, Enum.HumanoidStateType.Running); return end
  pos = newPos
  -- lean away from the wall so your feet are on it
  local up = (UP + n*0.5).Unit
  root.CFrame = CFrame.lookAt(pos, pos + tan, up)
  root.AssemblyLinearVelocity = tan*st.speed + UP*st.vy
  root.AssemblyAngularVelocity = Vector3.zero
  local t = tracks.run; if t then t:AdjustSpeed(st.speed/16) end
 end

 ------------------------------------------------ LEDGE GRAB + CLIMB
 local function findLedge(root, fwd)
  local chest = ray(root.Position + UP*0.6, fwd*2.4)
  if not chest or math.abs(chest.Normal.Y) > 0.3 then return nil end
  local n = Vector3.new(chest.Normal.X, 0, chest.Normal.Z).Unit
  local top = ray(chest.Position - n*0.6 + UP*4, -UP*4.5)
  if not top or top.Normal.Y < 0.8 then return nil end
  local topY = top.Position.Y
  if topY < root.Position.Y - 0.5 or topY > root.Position.Y + 3.8 then return nil end
  if ray(top.Position + UP*0.1, UP*4.5) then return nil end -- no room to climb up there
  return {n=n, topY=topY, wall=chest.Position}
 end
 local function startHang(root, hum, ledge)
  take(root, hum, 'hang')
  st.n, st.topY = ledge.n, ledge.topY
  pos = Vector3.new(ledge.wall.X, ledge.topY - S.hangDrop, ledge.wall.Z) + ledge.n*0.9
  local t = play('climb', 0); if t then t.TimePosition = 0.1 end
  pose('hang')
 end
 local function startClimb(root, hum)
  local n = st.n
  local from = pos
  local to = Vector3.new(pos.X, st.topY, pos.Z) - n*2.2 + UP*legH(root, hum)
  PK.mode = 'climb'
  st.from, st.to, st.t = from, to, 0
  play('climb', 2.2)
  pose('climbup')
 end
 local function stepHang(root, hum, dt)
  local mv = moveInput()
  local n = st.n
  local right = (-n):Cross(UP)
  -- shimmy left / right along the ledge
  if math.abs(mv.X) > 0.2 then
   local try = pos + right*mv.X*S.shimmySpeed*dt
   local wall = ray(try + UP*1.4, -n*2.5)
   local ok = false
   if wall and math.abs(wall.Normal.Y) < 0.3 then
    local nn = Vector3.new(wall.Normal.X, 0, wall.Normal.Z).Unit
    local top = ray(wall.Position - nn*0.6 + UP*3, -UP*4)
    if top and top.Normal.Y > 0.8 and math.abs(top.Position.Y - st.topY) < 0.8 then
     st.n, st.topY = nn, top.Position.Y
     pos = Vector3.new(wall.Position.X, st.topY - S.hangDrop, wall.Position.Z) + nn*0.9
     ok = true
    end
   end
   local t = tracks.climb; if t then t:AdjustSpeed(ok and 1.2 or 0) end
  else
   local t = tracks.climb; if t then t:AdjustSpeed(0) end
  end
  if mv.Z < -0.5 then startClimb(root, hum); return end -- W climbs up
  if mv.Z > 0.5 then give(st.n*4); return end           -- S lets go
  root.CFrame = CFrame.lookAt(pos, pos - st.n)
  root.AssemblyLinearVelocity = Vector3.zero
  root.AssemblyAngularVelocity = Vector3.zero
 end
 local function stepClimb(root, hum, dt)
  st.t = st.t + dt
  local a = math.min(st.t/0.5, 1)
  -- up first, then over the edge
  local up = math.min(a/0.6, 1)
  local over = math.clamp((a - 0.45)/0.55, 0, 1)
  up = 1 - (1 - up)^2; over = over*over*(3 - 2*over)
  local p = Vector3.new(st.from.X, st.from.Y + (st.to.Y - st.from.Y)*up, st.from.Z)
  p = p + (Vector3.new(st.to.X, 0, st.to.Z) - Vector3.new(st.from.X, 0, st.from.Z))*over
  root.CFrame = CFrame.lookAt(p, p - st.n)*CFrame.Angles(math.rad(-25)*math.sin(a*math.pi), 0, 0)
  root.AssemblyLinearVelocity = Vector3.zero
  if a >= 1 then give(-st.n*6, st.to, -st.n, Enum.HumanoidStateType.Running) end
 end

 ------------------------------------------------ SLIDE
 local function startSlide(root, hum, dir, speed)
  take(root, hum, 'slide')
  st.dir, st.speed = dir, speed
  play('sit', 1)
  pose('slide')
 end
 local function stepSlide(root, hum, dt)
  st.t = st.t + dt
  local d = camMove()
  if d.Magnitude > 0.1 then st.dir = st.dir:Lerp(d.Unit, math.min(1, dt*2.5)).Unit end
  st.speed = st.speed - S.slideFriction*dt
  if st.speed < 9 or st.t > 1.4 then give(st.dir*hum.WalkSpeed*0.8, nil, st.dir, Enum.HumanoidStateType.Running); return end
  if ray(pos + UP*0.5, st.dir*2) then give(Vector3.zero, nil, st.dir, Enum.HumanoidStateType.Running); return end
  local newPos = pos + st.dir*st.speed*dt
  local g = ray(newPos + UP*2, -UP*6)
  if not g then give(st.dir*st.speed, nil, st.dir); return end -- slid off an edge
  pos = Vector3.new(newPos.X, g.Position.Y + 1.3, newPos.Z)
  -- leaning right back, feet first, like a baseball slide
  root.CFrame = CFrame.lookAt(pos, pos + st.dir)*CFrame.Angles(math.rad(55), 0, 0)
  root.AssemblyLinearVelocity = st.dir*st.speed
  root.AssemblyAngularVelocity = Vector3.zero
 end

 ------------------------------------------------ DIVE ROLL
 local function startRoll(root, hum, dir, speed)
  take(root, hum, 'roll')
  st.dir, st.speed = dir, speed
  stopTracks()
  pose('tuck')
 end
 local function stepRoll(root, hum, dt)
  st.t = st.t + dt
  local a = math.min(st.t/0.55, 1)
  st.speed = math.max(st.speed - 12*dt, 8)
  local newPos = pos + st.dir*st.speed*dt
  if ray(pos + UP*0.5, st.dir*1.8) then newPos = pos end
  local g = ray(newPos + UP*2, -UP*6)
  local gy = g and g.Position.Y or (pos.Y - 3)
  local h = legH(root, hum)
  local height = h - (h - 1.2)*math.sin(a*math.pi) -- tuck down low mid-roll
  pos = Vector3.new(newPos.X, gy + height, newPos.Z)
  local e = a*a*(3 - 2*a)
  root.CFrame = CFrame.lookAt(pos, pos + st.dir)*CFrame.Angles(-math.pi*2*e, 0, 0)
  root.AssemblyLinearVelocity = st.dir*st.speed
  root.AssemblyAngularVelocity = Vector3.zero
  if a >= 1 then give(st.dir*st.speed*0.7, Vector3.new(pos.X, gy + h, pos.Z), st.dir, Enum.HumanoidStateType.Running) end
 end

 ------------------------------------------------ KEYS
 function PK.slide()
  if not S.pkSlide or PK.mode or blocked() then return end
  local root, hum = parts()
  if not root or not hum or hum.Health <= 0 or hum.FloorMaterial == Enum.Material.Air then return end
  local v = root.AssemblyLinearVelocity
  local flat = Vector3.new(v.X, 0, v.Z)
  local dir = flat.Magnitude > 2 and flat.Unit or camMove()
  if dir.Magnitude < 0.1 then dir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit end
  startSlide(root, hum, dir, math.max(flat.Magnitude*1.3, S.slideSpeed))
 end
 function PK.roll()
  if PK.mode or blocked() then return end
  local root, hum = parts()
  if not root or not hum or hum.Health <= 0 then return end
  if hum.FloorMaterial == Enum.Material.Air then PK.queueRoll = true; return end -- roll the moment you land
  local v = root.AssemblyLinearVelocity
  local flat = Vector3.new(v.X, 0, v.Z)
  local dir = flat.Magnitude > 2 and flat.Unit or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
  startRoll(root, hum, dir, math.max(flat.Magnitude, 18))
 end
 -- jump during a wall run = wall jump, during a slide = slide jump, while hanging = climb up
 connect(UIS.InputBegan, function(input, processed)
  if processed or UIS:GetFocusedTextBox() or input.KeyCode ~= Enum.KeyCode.Space then return end
  local root, hum = parts()
  if not root or not hum then return end
  if PK.mode == 'wallrun' then wallJump()
  elseif PK.mode == 'slide' then give(st.dir*st.speed + UP*S.slideJump, nil, st.dir)
  elseif PK.mode == 'hang' then startClimb(root, hum) end
 end)

 ------------------------------------------------ EVERY FRAME
 connect(RunService.Heartbeat, function(dt)
  local root, hum = parts()
  if not root or not hum then return end
  if hum.Health <= 0 then if PK.mode then PK.stop() end; return end
  dt = math.min(dt, 1/30)
  if PK.mode then
   if blocked() and not WWM.isOn() then PK.stop(); return end
   hum.PlatformStand = true
   if PK.mode == 'wallrun' then stepWallRun(root, hum, dt)
   elseif PK.mode == 'hang' then stepHang(root, hum, dt)
   elseif PK.mode == 'climb' then stepClimb(root, hum, dt)
   elseif PK.mode == 'slide' then stepSlide(root, hum, dt)
   elseif PK.mode == 'roll' then stepRoll(root, hum, dt) end
   return
  end
  if blocked() then airMax, wasAir = 0, false; return end
  local inAir = hum.FloorMaterial == Enum.Material.Air
  local v = root.AssemblyLinearVelocity
  local flat = Vector3.new(v.X, 0, v.Z)
  if inAir then
   airMax = math.max(airMax, -v.Y)
   local md = hum.MoveDirection
   -- ledge grab: in the air, pushing toward a ledge you can reach
   if S.pkLedge and md.Magnitude > 0.1 and v.Y < 25 and os.clock() - lastDrop > 0.5 then
    local ledge = findLedge(root, Vector3.new(md.X, 0, md.Z).Unit)
    if ledge then startHang(root, hum, ledge); return end
   end
   -- wall run: running fast past a wall that's right beside you, off the ground
   if S.pkWallRun and flat.Magnitude > 10 and md.Magnitude > 0.1 and not ray(root.Position, -UP*(legH(root, hum) + 1.5)) then
    local fu = flat.Unit
    local right = fu:Cross(UP)
    for _,side in ipairs({1, -1}) do
     local hit = ray(root.Position, right*side*2.6)
     if hit and math.abs(hit.Normal.Y) < 0.3 and math.abs(fu:Dot(hit.Normal)) < 0.55 then
      local n = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
      if not (lastWallN and n:Dot(lastWallN) > 0.9 and os.clock() - lastWallT < 0.6) then
       startWallRun(root, hum, hit, flat); return
      end
     end
    end
   end
  else
   -- landing: dive roll after a big fall (or if you pressed roll in the air)
   if wasAir and ((S.pkAutoRoll and airMax > S.rollFall) or PK.queueRoll) then
    PK.queueRoll = false
    local dir = flat.Magnitude > 2 and flat.Unit or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
    startRoll(root, hum, dir, math.max(flat.Magnitude, 16))
   end
   airMax = 0
   lastWallN = nil
  end
  wasAir = inAir
 end)
 connect(LP.CharacterAdded, function() PK.mode = nil; savedAutoRotate = nil; tracks, trackChar = {}, nil; PK.queueRoll = false end)
end

------------------------------------------------------------------ LIQUID GLASS UI
local ACCENTS = {Ice=Color3.fromRGB(120,200,255), Mint=Color3.fromRGB(110,240,190), Rose=Color3.fromRGB(255,130,180),
 Violet=Color3.fromRGB(170,130,255), Gold=Color3.fromRGB(255,205,110), White=Color3.fromRGB(235,238,245)}
local ACCENT_ORDER = {'Ice','Mint','Rose','Violet','Gold','White'}
local BG_PRESETS = {
 Aurora   = {Color3.fromRGB(20,40,90),  Color3.fromRGB(30,150,140), Color3.fromRGB(110,60,170)},
 Sunset   = {Color3.fromRGB(70,25,80),  Color3.fromRGB(230,90,100), Color3.fromRGB(255,175,95)},
 Ocean    = {Color3.fromRGB(5,20,55),   Color3.fromRGB(20,90,165),  Color3.fromRGB(60,185,225)},
 Midnight = {Color3.fromRGB(5,5,15),    Color3.fromRGB(25,25,65),   Color3.fromRGB(65,30,95)},
 Candy    = {Color3.fromRGB(255,120,180), Color3.fromRGB(170,130,255), Color3.fromRGB(120,200,255)},
}
local BG_ORDER = {'None','Aurora','Sunset','Ocean','Midnight','Candy'}
local TINT_ORDER = {'Dark','Smoke','Accent','Clear'}
local C = {text=Color3.fromRGB(245,247,252), sub=Color3.fromRGB(175,183,200), white=Color3.new(1,1,1)}
local MB1, TOUCH, MOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement
local function accent() return ACCENTS[S.accent] or ACCENTS.Ice end
local painters, accentPainters = {}, {}
local function onAccent(fn) table.insert(accentPainters, fn); fn() end
local function repaintAll()
 for _,p in ipairs(painters) do pcall(p) end
 for _,p in ipairs(accentPainters) do pcall(p) end
end
local function new(class, props, parent) local o = Instance.new(class); for k,v in pairs(props or {}) do o[k] = v end; if parent then o.Parent = parent end; return o end
local function corner(o,r) return new('UICorner',{CornerRadius=UDim.new(0,r or 10)},o) end
local function stroke(o,tr,th) return new('UIStroke',{Color=C.white,Transparency=tr or 0.8,Thickness=th or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o) end
local function tween(o,t,p,style,dir) local tw = TweenService:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quint,dir or Enum.EasingDirection.Out),p); tw:Play(); return tw end
local function label(parent, txt, props)
 local l = new('TextLabel',{BackgroundTransparency=1,Text=txt,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},parent)
 for k,v in pairs(props or {}) do l[k] = v end; return l
end
local function glassCard(parent, props)
 local f = new('Frame',{BackgroundColor3=C.white,BackgroundTransparency=0.95,BorderSizePixel=0},parent)
 for k,v in pairs(props or {}) do f[k] = v end
 corner(f,14); stroke(f,0.92)
 return f
end
local function pill(parent, txt, props, primary)
 local b = new('TextButton',{AutoButtonColor=false,Text=txt,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.text,
  BackgroundColor3=C.white,BackgroundTransparency=0.9,BorderSizePixel=0},parent)
 for k,v in pairs(props or {}) do b[k] = v end
 corner(b,10)
 local st = stroke(b,0.8)
 if primary then onAccent(function() b.BackgroundColor3 = accent(); st.Color = accent() end); b.BackgroundTransparency = 0.55 end
 b:SetAttribute('BaseT', b.BackgroundTransparency)
 b.MouseEnter:Connect(function() tween(b,0.15,{BackgroundTransparency=math.max(b:GetAttribute('BaseT')-0.15,0)}); tween(st,0.15,{Transparency=0.45}) end)
 b.MouseLeave:Connect(function() tween(b,0.2,{BackgroundTransparency=b:GetAttribute('BaseT')}); tween(st,0.2,{Transparency=0.8}) end)
 b.MouseButton1Down:Connect(function() tween(b,0.08,{TextTransparency=0.35}) end)
 b.MouseButton1Up:Connect(function() tween(b,0.15,{TextTransparency=0}) end)
 return b
end

-- WINDOW
local W, H = 760, 540
local gui = new('ScreenGui',{Name='KaysTroll',ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=2147483645,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},GUI_PARENT)
local win = new('Frame',{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2,0.5,-H/2),BackgroundTransparency=1,Active=true},gui)
local scale = new('UIScale',{Scale=0.9},win)
-- glass layers, bottom to top
local bgGrad = new('Frame',{Size=UDim2.fromScale(1,1),BackgroundColor3=C.white,BorderSizePixel=0},win); corner(bgGrad,20)
local bgGradient = new('UIGradient',{Rotation=35},bgGrad)
local bgImage = new('ImageLabel',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Crop,Image='',ImageTransparency=1},win); corner(bgImage,20)
local tint = new('Frame',{Size=UDim2.fromScale(1,1),BorderSizePixel=0},win); corner(tint,20)
local edge = stroke(tint,0.35,1.5)
local edgeGrad = new('UIGradient',{Rotation=45,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
 NumberSequenceKeypoint.new(0.5,0.75),NumberSequenceKeypoint.new(1,0.1)})},edge)
local gloss = new('Frame',{Size=UDim2.fromScale(1,1),BackgroundColor3=C.white,BorderSizePixel=0},win); corner(gloss,20)
new('UIGradient',{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.84),
 NumberSequenceKeypoint.new(0.35,0.96),NumberSequenceKeypoint.new(1,1)})},gloss)
local sheen = new('Frame',{Size=UDim2.fromScale(1,1),BackgroundColor3=C.white,BorderSizePixel=0},win); corner(sheen,20)
local sheenGrad = new('UIGradient',{Rotation=20,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
 NumberSequenceKeypoint.new(0.42,1),NumberSequenceKeypoint.new(0.5,0.86),NumberSequenceKeypoint.new(0.58,1),NumberSequenceKeypoint.new(1,1)})},sheen)

local function applyGlass()
 local preset = BG_PRESETS[S.bgPreset]
 local hasImage = bgImage.Image ~= ''
 if preset and not hasImage then
  bgGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,preset[1]),ColorSequenceKeypoint.new(0.5,preset[2]),ColorSequenceKeypoint.new(1,preset[3])})
  bgGrad.BackgroundTransparency = 1 - S.bgShow
 else
  bgGrad.BackgroundTransparency = 1
 end
 bgImage.ImageTransparency = hasImage and (1 - S.bgShow) or 1
 local tc = ({Dark=Color3.fromRGB(12,14,22), Smoke=Color3.fromRGB(45,50,64), Accent=accent():Lerp(Color3.new(0,0,0),0.72),
  Clear=Color3.fromRGB(20,22,30)})[S.tint] or Color3.fromRGB(12,14,22)
 tint.BackgroundColor3 = tc
 tint.BackgroundTransparency = S.tint=='Clear' and math.min(S.glass + 0.35, 1) or S.glass
 sheen.Visible = S.sheen
end

-- blur the game behind the menu (frosted glass)
local blur = Instance.new('BlurEffect'); blur.Name = 'KaysTrollBlur'; blur.Size = 0; blur.Parent = Lighting
local minimized = false
local function updateBlur()
 local want = (S.blurBehind and win.Visible and not minimized) and S.blurSize or 0
 tween(blur, 0.35, {Size=want})
end

-- top bar
local topBar = new('Frame',{Size=UDim2.new(1,0,0,70),BackgroundTransparency=1},win)
label(topBar,'KAYS',{Position=UDim2.fromOffset(30,0),Size=UDim2.fromOffset(70,70),Font=Enum.Font.GothamBlack,TextSize=26})
local hubLabel = label(topBar,'TROLL',{Position=UDim2.fromOffset(100,0),Size=UDim2.fromOffset(120,70),Font=Enum.Font.GothamBlack,TextSize=26})
onAccent(function() hubLabel.TextColor3 = accent() end)
local function roundBtn(txt, x)
 local b = pill(topBar, txt, {Size=UDim2.fromOffset(34,34),Position=UDim2.new(1,x,0,18),TextSize=16})
 b.UICorner.CornerRadius = UDim.new(1,0)
 return b
end
local minBtn = roundBtn('–', -100)
local closeBtn = roundBtn('×', -58)
do -- drag
 local dragging, start, startPos
 connect(topBar.InputBegan,function(i) if i.UserInputType==MB1 or i.UserInputType==TOUCH then dragging,start,startPos = true,i.Position,win.Position end end)
 connect(UIS.InputChanged,function(i) if dragging and (i.UserInputType==MOVE or i.UserInputType==TOUCH) then
  local d = i.Position-start; win.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
 connect(UIS.InputEnded,function(i) if i.UserInputType==MB1 or i.UserInputType==TOUCH then dragging = false end end)
end

-- sidebar + pages
local body = new('Frame',{Size=UDim2.new(1,-48,1,-94),Position=UDim2.fromOffset(24,70),BackgroundTransparency=1},win)
local sidebar = glassCard(body,{Size=UDim2.new(0,180,1,0)})
local indicator = new('Frame',{Size=UDim2.new(1,-20,0,44),Position=UDim2.fromOffset(10,12),BorderSizePixel=0,BackgroundTransparency=0.7},sidebar)
corner(indicator,12)
local indStroke = stroke(indicator,0.4)
onAccent(function() indicator.BackgroundColor3 = accent(); indStroke.Color = accent() end)
local statusL = label(sidebar,'',{Size=UDim2.new(1,-28,0,44),Position=UDim2.new(0,14,1,-54),TextSize=11,TextColor3=C.sub,TextWrapped=true,
 TextYAlignment=Enum.TextYAlignment.Bottom})
local function setStatus(t) statusL.Text = t end
local pagesHolder = new('Frame',{Size=UDim2.new(1,-204,1,0),Position=UDim2.fromOffset(204,0),BackgroundTransparency=1,ClipsDescendants=true},body)

local TABS = {'TROLL','PARKOUR','FUN','POSES','WALL','RAIN','SETTINGS'}
local pages, tabBtns = {}, {}
for i,name in ipairs(TABS) do
 local y = 12+(i-1)*52
 local b = new('TextButton',{AutoButtonColor=false,BackgroundTransparency=1,Text='',Size=UDim2.new(1,-20,0,44),Position=UDim2.fromOffset(10,y),ZIndex=2},sidebar)
 local l = label(b,name:sub(1,1)..name:sub(2):lower(),{Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(18,0),Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.sub,ZIndex=2})
 tabBtns[name] = {btn=b, label=l, y=y}
 local pg = new('ScrollingFrame',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
  ScrollBarImageColor3=C.white,ScrollBarImageTransparency=0.5,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false},pagesHolder)
 new('UIListLayout',{Padding=UDim.new(0,14),SortOrder=Enum.SortOrder.LayoutOrder},pg)
 new('UIPadding',{PaddingRight=UDim.new(0,12),PaddingBottom=UDim.new(0,16),PaddingTop=UDim.new(0,2)},pg)
 pages[name] = pg
end
local currentTab = nil
local function showTab(which)
 currentTab = which
 for _,name in ipairs(TABS) do
  local on = name==which
  pages[name].Visible = on
  tween(tabBtns[name].label,0.2,{TextColor3 = on and C.text or C.sub})
  if on then tween(indicator,0.3,{Position=UDim2.fromOffset(10,tabBtns[name].y)},Enum.EasingStyle.Back) end
 end
 pages[which].Position = UDim2.fromOffset(18,0)
 tween(pages[which],0.35,{Position=UDim2.fromOffset(0,0)})
end
for _,name in ipairs(TABS) do connect(tabBtns[name].btn.MouseButton1Click,function() showTab(name) end) end

-- WIDGETS
local orders = {}
local function nextOrder(pg) orders[pg] = (orders[pg] or 0) + 1; return orders[pg] end
local function section(pg, text)
 local f = new('Frame',{Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,LayoutOrder=nextOrder(pg)},pg)
 local dot = new('Frame',{Size=UDim2.fromOffset(6,6),Position=UDim2.new(0,4,0.5,-1),BorderSizePixel=0},f); corner(dot,3)
 onAccent(function() dot.BackgroundColor3 = accent() end)
 label(f,text,{Position=UDim2.fromOffset(16,2),Size=UDim2.new(1,-16,1,0),TextSize=10,Font=Enum.Font.GothamBold,TextColor3=C.sub})
end
-- foldable group: a header you click to open / close, with its widgets inside
local function group(pg, title, open)
 local holder = new('Frame',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=nextOrder(pg)},pg)
 new('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},holder)
 local head = new('TextButton',{AutoButtonColor=false,Text='',Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,LayoutOrder=0},holder)
 local dot = new('Frame',{Size=UDim2.fromOffset(6,6),Position=UDim2.new(0,4,0.5,-3),BorderSizePixel=0},head); corner(dot,3)
 onAccent(function() dot.BackgroundColor3 = accent() end)
 label(head,title:sub(1,1)..title:sub(2):lower(),{Position=UDim2.fromOffset(18,0),Size=UDim2.new(1,-44,1,0),TextSize=15,Font=Enum.Font.GothamBold,TextColor3=C.text})
 local arrow = label(head,'',{Position=UDim2.new(1,-26,0,0),Size=UDim2.fromOffset(22,30),TextSize=16,Font=Enum.Font.GothamBold,
  TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Center})
 local body = new('Frame',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=1,Visible=open},holder)
 new('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},body)
 local function paint() arrow.Text = body.Visible and '–' or '+' end
 head.MouseButton1Click:Connect(function() body.Visible = not body.Visible; paint() end)
 paint()
 return body
end
local function note(pg, text)
 local l = label(pg,text,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextSize=12,TextColor3=C.sub,TextWrapped=true,LayoutOrder=nextOrder(pg)})
 new('UIPadding',{PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)},l)
 return l
end
local function toggle(pg, text, get, set)
 local row = glassCard(pg,{Size=UDim2.new(1,0,0,52),LayoutOrder=nextOrder(pg)})
 label(row,text,{Position=UDim2.fromOffset(18,0),Size=UDim2.new(1,-90,1,0),TextSize=14})
 local track = new('TextButton',{AutoButtonColor=false,Text='',Size=UDim2.fromOffset(46,24),Position=UDim2.new(1,-64,0.5,-12),
  BackgroundColor3=C.white,BackgroundTransparency=0.85,BorderSizePixel=0},row)
 corner(track,12); local tst = stroke(track,0.75)
 local knob = new('Frame',{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3),BackgroundColor3=C.white,BorderSizePixel=0},track)
 corner(knob,9)
 local function paint()
  local on = get()
  tween(track,0.25,{BackgroundColor3 = on and accent() or C.white, BackgroundTransparency = on and 0.15 or 0.85})
  tween(knob,0.25,{Position = on and UDim2.fromOffset(25,3) or UDim2.fromOffset(3,3)},Enum.EasingStyle.Back)
  tst.Transparency = on and 0.4 or 0.75
 end
 connect(track.MouseButton1Click,function() set(not get()); paint(); save() end)
 paint(); table.insert(painters, paint)
 return paint
end
local function slider(pg, title, minV, maxV, step, get, setv, fmt)
 local f = glassCard(pg,{Size=UDim2.new(1,0,0,70),LayoutOrder=nextOrder(pg)})
 label(f,title:sub(1,1)..title:sub(2):lower(),{Position=UDim2.fromOffset(18,10),Size=UDim2.new(0.65,0,0,22),TextSize=14})
 local val = label(f,'',{Position=UDim2.new(0.35,0,0,10),Size=UDim2.new(0.65,-18,0,22),TextXAlignment=Enum.TextXAlignment.Right,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.sub})
 local hit = new('TextButton',{AutoButtonColor=false,Text='',BackgroundTransparency=1,Size=UDim2.new(1,-36,0,24),Position=UDim2.new(0,18,0,38)},f)
 local bar = new('Frame',{Size=UDim2.new(1,0,0,6),Position=UDim2.new(0,0,0.5,-3),BackgroundColor3=C.white,BackgroundTransparency=0.82,BorderSizePixel=0},hit); corner(bar,3)
 local fill = new('Frame',{Size=UDim2.fromScale(0,1),BorderSizePixel=0},bar); corner(fill,3)
 local knob = new('Frame',{Size=UDim2.fromOffset(16,16),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),BackgroundColor3=C.white,BorderSizePixel=0,ZIndex=2},bar)
 corner(knob,8); local kst = stroke(knob,0,2)
 onAccent(function() fill.BackgroundColor3 = accent(); kst.Color = accent() end)
 local function refresh()
  local rel = math.clamp((get()-minV)/(maxV-minV),0,1)
  fill.Size = UDim2.fromScale(rel,1); knob.Position = UDim2.fromScale(rel,0.5); val.Text = fmt(get())
 end
 local dragging = false
 local function fromX(x)
  local v = minV + (maxV-minV)*math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
  v = math.floor((v-minV)/step+0.5)*step+minV
  setv(math.clamp(tonumber(string.format('%.3f',v)),minV,maxV)); refresh()
 end
 connect(hit.InputBegan,function(i) if i.UserInputType==MB1 or i.UserInputType==TOUCH then dragging = true; tween(knob,0.15,{Size=UDim2.fromOffset(20,20)}); fromX(i.Position.X) end end)
 connect(UIS.InputChanged,function(i) if dragging and (i.UserInputType==MOVE or i.UserInputType==TOUCH) then fromX(i.Position.X) end end)
 connect(UIS.InputEnded,function(i) if (i.UserInputType==MB1 or i.UserInputType==TOUCH) and dragging then
  dragging = false; tween(knob,0.15,{Size=UDim2.fromOffset(16,16)}); save() end end)
 refresh(); table.insert(painters, refresh)
end
local function choice(pg, names, cols, get, set)
 local f = new('Frame',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=nextOrder(pg)},pg)
 new('UIGridLayout',{CellSize=UDim2.new(1/cols,-8,0,40),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder},f)
 local btns = {}
 local function paint()
  for name,b in pairs(btns) do
   local on = get()==name
   b:SetAttribute('BaseT', on and 0.5 or 0.9)
   tween(b,0.2,{BackgroundColor3 = on and accent() or C.white, BackgroundTransparency = on and 0.5 or 0.9})
  end
 end
 for i,name in ipairs(names) do
  local b = pill(f,name,{LayoutOrder=i,TextSize=13,TextWrapped=true}); btns[name] = b
  connect(b.MouseButton1Click,function() set(name); paint(); save() end)
 end
 paint(); table.insert(painters, paint)
end
local function button(pg, text, fn, primary)
 local b = pill(pg, text, {Size=UDim2.new(1,0,0,44),LayoutOrder=nextOrder(pg),TextSize=13}, primary)
 connect(b.MouseButton1Click, fn)
 return b
end
local function buttonPair(pg, t1, f1, t2, f2)
 local row = new('Frame',{Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,LayoutOrder=nextOrder(pg)},pg)
 local a = pill(row, t1, {Size=UDim2.new(0.5,-5,1,0),TextSize=13}, true)
 local b = pill(row, t2, {Size=UDim2.new(0.5,-5,1,0),Position=UDim2.new(0.5,5,0,0),TextSize=13})
 connect(a.MouseButton1Click, f1); connect(b.MouseButton1Click, f2)
end
local function input(pg, placeholder, btnText, onGo)
 local row = new('Frame',{Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,LayoutOrder=nextOrder(pg)},pg)
 local box = new('TextBox',{Size=UDim2.new(1,-96,1,0),BackgroundColor3=C.white,BackgroundTransparency=0.92,Text='',PlaceholderText=placeholder,
  PlaceholderColor3=C.sub,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=13,ClearTextOnFocus=false,BorderSizePixel=0,
  TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},row)
 corner(box,12); new('UIPadding',{PaddingLeft=UDim.new(0,16),PaddingRight=UDim.new(0,10)},box)
 local bst = stroke(box,0.82)
 box.Focused:Connect(function() bst.Color = accent(); tween(bst,0.2,{Transparency=0.3}) end)
 box.FocusLost:Connect(function() bst.Color = C.white; tween(bst,0.2,{Transparency=0.82}) end)
 local b = pill(row, btnText, {Size=UDim2.fromOffset(86,44),Position=UDim2.new(1,-86,0,0),TextSize=13}, true)
 connect(b.MouseButton1Click,function() onGo(box.Text, box) end)
 connect(box.FocusLost,function(enter) if enter then onGo(box.Text, box) end end)
 return box
end
local listening = nil
local function keyRow(pg, text, keyName)
 local row = glassCard(pg,{Size=UDim2.new(1,0,0,50),LayoutOrder=nextOrder(pg)})
 label(row,text,{Position=UDim2.fromOffset(18,0),Size=UDim2.new(1,-150,1,0),TextSize=14})
 local b = pill(row,'',{Size=UDim2.fromOffset(116,32),Position=UDim2.new(1,-130,0.5,-16),TextSize=13})
 local function paint() b.Text = (listening==keyName) and 'press a key...' or S[keyName] end
 connect(b.MouseButton1Click,function() listening = keyName; repaintAll(); setStatus('Press a key  •  Esc cancel  •  Backspace remove') end)
 paint(); table.insert(painters, paint)
end
local function fmtS(v) return string.format('%.2fs', v) end
local function fmtPct(v) return math.floor(v*100+0.5)..'%' end

-- CUSTOM BACKGROUND: Roblox image ID, or a direct .png / .jpg link (link needs an executor with getcustomasset)
local function setBgImage(img) bgImage.Image = img or ''; applyGlass() end
local function loadBackground(txt)
 txt = (txt or ''):gsub('^%s+',''):gsub('%s+$','')
 if txt == '' then return false, 'Paste an image link or ID first' end
 local id = txt:match('^(%d+)$') or txt:match('rbxassetid://(%d+)') or txt:match('roblox%.com/.-(%d%d%d%d%d+)')
 if id then setBgImage('rbxassetid://'..id); S.bgUrl = txt; S.bgFile = ''; return true, 'Background set (Roblox image '..id..')' end
 if not txt:match('^https?://') then return false, 'That is not a link or an image ID' end
 local toAsset = getcustomasset or getsynasset
 if not (canFiles and toAsset) then return false, 'Your executor cannot load images from links. Use a Roblox image ID.' end
 local get = (syn and syn.request) or (http and http.request) or http_request or request
 local ok, data = pcall(function()
  if get then local r = get({Url=txt, Method='GET'}); return r and r.Body end
  return game:HttpGet(txt)
 end)
 if not ok or type(data)~='string' or #data < 100 then return false, 'Could not download that image' end
 local ext = txt:lower():match('%.(jpe?g)') or 'png'
 if S.bgFile ~= '' then pcall(function() if isfile(S.bgFile) and typeof(delfile)=='function' then delfile(S.bgFile) end end) end
 local fname = 'KaysTroll_bg_'..tostring(os.time())..'.'..ext -- new name each time so Roblox doesn't show the old cached one
 local wrote = pcall(function() writefile(fname, data) end)
 if not wrote then return false, 'Could not save the image' end
 local ok2, asset = pcall(toAsset, fname)
 if not ok2 or not asset then return false, 'Executor could not turn it into an image' end
 setBgImage(asset); S.bgUrl = txt; S.bgFile = fname
 return true, 'Background loaded from link'
end
local function restoreBackground()
 local toAsset = getcustomasset or getsynasset
 if S.bgFile ~= '' and canFiles and toAsset then
  local ok, asset = pcall(function() if isfile(S.bgFile) then return toAsset(S.bgFile) end end)
  if ok and asset then setBgImage(asset); return end
 end
 local id = S.bgUrl:match('^(%d+)$') or S.bgUrl:match('rbxassetid://(%d+)') or S.bgUrl:match('roblox%.com/.-(%d%d%d%d%d+)')
 if id then setBgImage('rbxassetid://'..id) else setBgImage('') end
end

------------------------------------------------------------------ TAB CONTENT
-- Cleaner layout: the main switches and buttons up top, the fine-tuning folded away in "settings" groups.
do
 -- TROLL
 local p = pages.TROLL
 local g = group(p,'TRICKS', true)
 local grid = new('Frame',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=nextOrder(g)},g)
 new('UIGridLayout',{CellSize=UDim2.new(0.5,-5,0,46),CellPadding=UDim2.fromOffset(10,10),SortOrder=Enum.SortOrder.LayoutOrder},grid)
 for i,name in ipairs(TR.list) do
  local b = pill(grid, name, {LayoutOrder=i,TextSize=14}, i <= 2)
  connect(b.MouseButton1Click, function() TR.go(name) end)
 end
 g = group(p,'TRICK SETTINGS', false)
 slider(g,'HEIGHT',20,120,1, function() return S.trickHeight end, function(v) S.trickHeight = v end, function(v) return tostring(v) end)
 slider(g,'FLIP SPEED',0.25,1.2,0.05, function() return S.trickTime end, function(v) S.trickTime = v end, function(v) return string.format('%.2fs', v) end)
 toggle(g,'Trick animations', function() return S.trickAnims end, function(v) S.trickAnims = v end)

 g = group(p,'RAGDOLL', true)
 toggle(g,'Ragdoll', function() return RD.active and RD.mode == 'ragdoll' end, function(v) RD.set(v, 'ragdoll') end)
 toggle(g,'Break apart', function() return RD.active and RD.mode == 'break' end, function(v) RD.set(v, 'break') end)
 buttonPair(g,'FLING MYSELF', function() RD.fling(); repaintAll() end, 'EXPLODE', function() RD.explode(); repaintAll() end)
 g = group(p,'RAGDOLL SETTINGS', false)
 slider(g,'FLOPPINESS',0,1,0.05, function() return S.ragFloppy end, function(v) S.ragFloppy = v end, function(v) return v >= 0.95 and 'no limits' or fmtPct(v) end)
 slider(g,'LAUNCH',0,150,5, function() return S.ragFling end, function(v) S.ragFling = v end, function(v) return v==0 and 'off' or tostring(v) end)
 slider(g,'BREAK APART FORCE',0,150,5, function() return S.breakPower end, function(v) S.breakPower = v end, function(v) return v==0 and 'just drop' or tostring(v) end)

 -- PARKOUR
 p = pages.PARKOUR
 g = group(p,'PARKOUR', true)
 toggle(g,'Wall run', function() return S.pkWallRun end, function(v) S.pkWallRun = v end)
 toggle(g,'Ledge grab + climb', function() return S.pkLedge end, function(v) S.pkLedge = v end)
 toggle(g,'Slide', function() return S.pkSlide end, function(v) S.pkSlide = v end)
 toggle(g,'Dive roll on big landings', function() return S.pkAutoRoll end, function(v) S.pkAutoRoll = v end)
 local pkHelp = note(g,'')
 table.insert(painters, function()
  local function k(n) return S[n] ~= 'None' and S[n] or '(no key)' end
  pkHelp.Text = 'Wall run: jump next to a wall while running past it. Space = wall jump.\n'
   ..'Ledge: jump at a ledge. A / D shimmy, W or Space climbs up, S lets go.\n'
   ..'Slide: '..k('slideKey')..' while running. Space = slide jump.\n'
   ..'Roll: '..k('rollKey')..' (in the air = roll when you land).'
 end)
 note(g,'Turn wall walk off to use wall run and ledge grab (wall walk sticks to walls instead).')
 g = group(p,'PARKOUR SETTINGS', false)
 slider(g,'WALL RUN TIME',0.5,3,0.1, function() return S.wrTime end, function(v) S.wrTime = v end, function(v) return string.format('%.1fs', v) end)
 slider(g,'WALL RUN SPEED',12,50,1, function() return S.wrSpeed end, function(v) S.wrSpeed = v end, function(v) return v..' studs/s' end)
 slider(g,'WALL JUMP POWER',10,60,1, function() return S.wrJumpOut end, function(v) S.wrJumpOut = v end, function(v) return tostring(v) end)
 slider(g,'SHIMMY SPEED',2,14,0.5, function() return S.shimmySpeed end, function(v) S.shimmySpeed = v end, function(v) return v..' studs/s' end)
 slider(g,'SLIDE SPEED',16,60,1, function() return S.slideSpeed end, function(v) S.slideSpeed = v end, function(v) return v..' studs/s' end)
 slider(g,'SLIDE LENGTH  (lower = slides further)',8,50,1, function() return S.slideFriction end, function(v) S.slideFriction = v end, function(v) return tostring(v) end)
 slider(g,'SLIDE JUMP',20,80,1, function() return S.slideJump end, function(v) S.slideJump = v end, function(v) return tostring(v) end)
 slider(g,'ROLL AFTER FALLING FASTER THAN',30,120,5, function() return S.rollFall end, function(v) S.rollFall = v end, function(v) return v..' studs/s' end)

 -- FUN
 p = pages.FUN
 g = group(p,'FUN', true)
 toggle(g,'Moonwalk', function() return FN.on.moonwalk end, function(v) FN.set('moonwalk', v) end)
 toggle(g,'Worm', function() return FN.on.worm end, function(v) FN.set('worm', v) end)
 toggle(g,'Glitch mode', function() return FN.on.glitch end, function(v) FN.set('glitch', v) end)
 toggle(g,'Fake lag', function() return FN.on.lag end, function(v) FN.set('lag', v) end)
 toggle(g,'Bouncy ball', function() return FN.on.bouncy end, function(v) FN.set('bouncy', v) end)
 toggle(g,'Helicopter', function() return FN.on.heli end, function(v) FN.set('heli', v) end)
 toggle(g,'Jelly walk', function() return FN.on.jelly end, function(v) FN.set('jelly', v) end)
 button(g,'ALL OFF', function() FN.allOff(); repaintAll() end)
 g = group(p,'FUN SETTINGS', false)
 slider(g,'WORM SPEED',2,20,1, function() return S.wormSpeed end, function(v) S.wormSpeed = v end, function(v) return v..' studs/s' end)
 slider(g,'GLITCH STRENGTH',0.1,1.5,0.05, function() return S.glitchAmount end, function(v) S.glitchAmount = v end, fmtPct)
 slider(g,'HOW LAGGY',0.2,2,0.05, function() return S.lagAmount end, function(v) S.lagAmount = v end, function(v) return string.format('%.2fx', v) end)
 slider(g,'BOUNCINESS',0.5,1.2,0.05, function() return S.bounce end, function(v) S.bounce = v end,
  function(v) return v >= 1 and (fmtPct(v)..'  higher each time') or fmtPct(v) end)
 slider(g,'HELICOPTER SPIN',1,20,0.5, function() return S.heliSpeed end, function(v) S.heliSpeed = v end, function(v) return v..' spins/s' end)
 toggle(g,'Helicopter: hold jump to float down', function() return S.heliFloat end, function(v) S.heliFloat = v end)
 slider(g,'JELLY WOBBLE',0.2,2,0.05, function() return S.jellyAmount end, function(v) S.jellyAmount = v end, function(v) return string.format('%.2fx', v) end)

 -- POSES
 p = pages.POSES
 g = group(p,'SIT & LIE DOWN', true)
 choice(g, PO.sitList, 3, function() return PO.active end, function(v) PO.set(v) end)
 g = group(p,'WALK IN A POSE', true)
 choice(g, PO.walkList, 3, function() return PO.active end, function(v) PO.set(v) end)
 slider(g,'ANIMATION SPEED',0,3,0.05, function() return S.poseSpeed end, function(v) PO.setSpeed(v) end,
  function(v) return v==0 and 'frozen' or string.format('%.2fx', v) end)
 button(g,'STOP POSE', function() PO.stop(); repaintAll() end)

 -- WALL WALK
 p = pages.WALL
 g = group(p,'WALL WALK', true)
 toggle(g,'Wall walk', function() return WWM.isOn() end, function(v) WWM.set(v) end)
 choice(g,{'Normal','Crawl','Sprint','Ninja'},4, function() return S.wallStyle end, function(v) S.wallStyle = v end)
 note(g,'Walk into a wall to step onto it. Tricks, moonwalk and helicopter work on walls too.')
 g = group(p,'WALL SETTINGS', false)
 toggle(g,'Tilt the camera with you', function() return S.wallTilt end, function(v) WWM.setTilt(v) end)
 toggle(g,'Step onto walls you walk into', function() return S.climb end, function(v) S.climb = v end)
 toggle(g,'Wrap round outside edges', function() return S.wrap end, function(v) S.wrap = v end)
 slider(g,'TURN SMOOTHNESS',4,30,1, function() return S.turnSmooth end, function(v) S.turnSmooth = v end, function(v) return tostring(v) end)

 -- RAIN
 p = pages.RAIN
 g = group(p,'RAIN', true)
 toggle(g,'Rain', function() return S.rain end, function(v) R.setRain(v) end)
 toggle(g,'Storm', function() return S.stormSky end, function(v) S.stormSky = v; S.thunder = v; S.bolts = v; R.updateStorm() end)
 button(g,'LIGHTNING NOW', function() R.strike() end)
 g = group(p,'RAIN SETTINGS', false)
 slider(g,'AMOUNT',50,800,10, function() return S.rainAmount end, function(v) S.rainAmount = v; R.setAmount() end, function(v) return v..' drops' end)
 slider(g,'WIND',-60,60,1, function() return S.wind end, function(v) S.wind = v end, function(v) return (v>0 and '+' or '')..v end)
 toggle(g,'Splashes + puddles', function() return S.splashes end, function(v) S.splashes = v; S.puddles = v end)
 toggle(g,'Drops on screen', function() return S.screenDrops end, function(v) S.screenDrops = v end)

 -- SETTINGS
 p = pages.SETTINGS
 g = group(p,'BACKGROUND', true)
 choice(g, BG_ORDER, 3, function() return bgImage.Image ~= '' and '' or S.bgPreset end, function(v)
  S.bgPreset = v; S.bgUrl = ''; S.bgFile = ''; setBgImage('')
 end)
 local bgBox = input(g, 'Image link (.png / .jpg) or Roblox image ID', 'SET', function(txt)
  setStatus('Loading background...')
  task.spawn(function() local ok, msg = loadBackground(txt); setStatus(msg); if ok then save() end; repaintAll() end)
 end)
 bgBox.Text = S.bgUrl
 buttonPair(g,'REMOVE IMAGE', function() S.bgUrl = ''; S.bgFile = ''; setBgImage(''); bgBox.Text = ''; save(); repaintAll() end,
  'RESET LOOK', function()
   for _,k in ipairs({'accent','tint','glass','sheen','blurBehind','blurSize','bgPreset','bgShow','bgUrl','bgFile'}) do S[k] = DEFAULTS[k] end
   setBgImage(''); bgBox.Text = ''; applyGlass(); updateBlur(); save(); repaintAll()
  end)
 slider(g,'BACKGROUND STRENGTH',0,1,0.05, function() return S.bgShow end, function(v) S.bgShow = v; applyGlass() end, fmtPct)
 note(g,'Links must go straight to a .png or .jpg. For Roblox images use the Image ID, not a Decal ID.')
 g = group(p,'KEY SCREEN', false)
 local function textSetting(placeholder, key)
  local b = input(g, placeholder, 'SET', function(txt, box)
   txt = (txt or ''):gsub('^%s+',''):gsub('%s+$','')
   if txt == '' then txt = DEFAULTS[key]; box.Text = txt end
   S[key] = txt:sub(1, 40); save(); setStatus('Key screen updated')
  end)
  b.Text = S[key]
 end
 textSetting('Title (last word is coloured)', 'keyTitle')
 textSetting('Subtitle', 'keySub')
 textSetting('Button text', 'keyBtn')
 choice(g, ACCENT_ORDER, 3, function() return S.keyAccent end, function(v) S.keyAccent = v end)
 choice(g, BG_ORDER, 3, function() return S.keyBg end, function(v) S.keyBg = v end)
 toggle(g,'Use my menu background image', function() return S.keyUseMenuBg end, function(v) S.keyUseMenuBg = v end)
 toggle(g,'Remember the key on this PC', function() return S.keyRemember end, function(v) S.keyRemember = v end)
 buttonPair(g,'PREVIEW', function() task.spawn(showKeyScreen, S, true) end,
  'FORGET SAVED KEY', function()
   pcall(function() if delfile and isfile(KEY_FILE) then delfile(KEY_FILE) elseif writefile then writefile(KEY_FILE, '') end end)
   setStatus('Saved key forgotten. The key screen shows next time.')
  end)
 g = group(p,'LOOK', false)
 choice(g, ACCENT_ORDER, 3, function() return S.accent end, function(v) S.accent = v; applyGlass(); repaintAll() end)
 choice(g, TINT_ORDER, 4, function() return S.tint end, function(v) S.tint = v; applyGlass() end)
 slider(g,'GLASS SEE-THROUGH',0,0.9,0.05, function() return S.glass end, function(v) S.glass = v; applyGlass() end, fmtPct)
 toggle(g,'Moving shine', function() return S.sheen end, function(v) S.sheen = v; applyGlass() end)
 toggle(g,'Blur the game behind the menu', function() return S.blurBehind end, function(v) S.blurBehind = v; updateBlur() end)
 g = group(p,'KEYBINDS', false)
 note(g,'Click a key, then press the new one. Backspace removes it.')
 keyRow(g,'Menu','menuKey')
 keyRow(g,'Backflip','backflipKey')
 keyRow(g,'Front flip','frontflipKey')
 keyRow(g,'Cartwheel (A / D / straight)','cartwheelKey')
 keyRow(g,'Spin jump','spinjumpKey')
 keyRow(g,'Side flip','sideflipKey')
 keyRow(g,'Double backflip','dblflipKey')
 keyRow(g,'Ragdoll','ragdollKey')
 keyRow(g,'Wall walk','wallWalkKey')
 keyRow(g,'Rain','rainKey')
 keyRow(g,'Moonwalk','moonwalkKey')
 keyRow(g,'Worm','wormKey')
 keyRow(g,'Glitch mode','glitchKey')
 keyRow(g,'Fake lag','lagKey')
 keyRow(g,'Bouncy ball','bouncyKey')
 keyRow(g,'Helicopter','heliKey')
 keyRow(g,'Jelly walk','jellyKey')
 keyRow(g,'Slide','slideKey')
 keyRow(g,'Dive roll','rollKey')
 g = group(p,'RESET', false)
 button(g,'RESET EVERYTHING', function()
  for k,v in pairs(DEFAULTS) do S[k] = v end
  PO.stop(); PK.stop(); RD.set(false); FN.allOff(); WWM.set(false); R.setRain(false); setBgImage(''); bgBox.Text = ''
  applyGlass(); updateBlur(); save(); repaintAll()
  setStatus('Everything reset')
 end)
end

------------------------------------------------------------------ KEYS / WINDOW / CLEANUP
-- shrink the window to fit small screens
local function fitScale()
 local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
 return math.min(1, (vp.X-40)/W, (vp.Y-40)/H)
end
local menuShown = false
local function setMenuVisible(on)
 menuShown = on
 local f = fitScale()
 if on then
  win.Visible = true; scale.Scale = f*0.92
  tween(scale,0.35,{Scale=f},Enum.EasingStyle.Back)
 else
  tween(scale,0.18,{Scale=f*0.92},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
  task.delay(0.18,function() if not menuShown then win.Visible = false; updateBlur() end end)
 end
 updateBlur()
end

local TRICK_KEYS = {backflipKey='Backflip', frontflipKey='Front flip', cartwheelKey='Cartwheel', spinjumpKey='Spin jump',
 sideflipKey='Side flip', dblflipKey='Double backflip'}
connect(UIS.InputBegan,function(input, processed)
 if listening and input.UserInputType==Enum.UserInputType.Keyboard then
  local which = listening; listening = nil
  if input.KeyCode==Enum.KeyCode.Escape then setStatus('Cancelled')
  elseif input.KeyCode==Enum.KeyCode.Backspace then S[which] = 'None'; setStatus('Key removed'); save()
  else
   local name = input.KeyCode.Name
   for _,k in ipairs(KEYS) do if k ~= which and S[k]==name then S[k] = S[which] end end -- already used? swap them
   S[which] = name; setStatus('Bound to '..name); save()
  end
  repaintAll(); return
 end
 if processed or UIS:GetFocusedTextBox() then return end
 local kc = input.KeyCode
 if kc==keyCode(S.menuKey) then setMenuVisible(not win.Visible); return end
 for key, trick in pairs(TRICK_KEYS) do if kc==keyCode(S[key]) then TR.go(trick); return end end
 if kc==keyCode(S.slideKey) then PK.slide()
 elseif kc==keyCode(S.rollKey) then PK.roll()
 elseif kc==keyCode(S.ragdollKey) then if RD.active then RD.set(false) else RD.set(true, 'ragdoll') end; repaintAll()
 elseif kc==keyCode(S.wallWalkKey) then WWM.set(not WWM.isOn()); setStatus('Wall walk '..(WWM.isOn() and 'ON' or 'OFF'))
 elseif kc==keyCode(S.rainKey) then R.setRain(not S.rain); repaintAll(); save()
 else
  for _,n in ipairs(FN.list) do
   if kc==keyCode(S[n..'Key']) then FN.set(n, not FN.on[n]); setStatus(FN.names[n]..' '..(FN.on[n] and 'ON' or 'OFF')); return end
  end
 end
end)

connect(minBtn.MouseButton1Click,function()
 minimized = not minimized
 minBtn.Text = minimized and '+' or '–'
 body.Visible = not minimized
 tween(win,0.35,{Size=UDim2.fromOffset(W, minimized and 70 or H)})
 updateBlur()
end)
local armed = false
connect(closeBtn.MouseButton1Click,function()
 if armed then SHARED.KaysTrollCleanup(); return end
 armed = true; closeBtn.Text = '?'; setStatus('Click × again to close')
 task.delay(2.5,function() if closeBtn.Parent then armed = false; closeBtn.Text = '×'; setStatus('') end end)
end)

connect(RunService.RenderStepped,function(dt)
 local t = os.clock()
 if S.sheen then sheenGrad.Offset = Vector2.new(((t*0.12) % 2.6) - 1.3, 0) end
 edgeGrad.Rotation = (edgeGrad.Rotation + dt*25) % 360
 bgGradient.Rotation = 35 + math.sin(t*0.3)*20
end)

SHARED.KaysTrollCleanup = function()
 running = false
 pcall(PO.stop); pcall(PK.stop); pcall(RD.set, false); pcall(FN.allOff)
 pcall(WWM.set, false); pcall(WWM.cleanup)
 SPA.state = nil
 for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end
 pcall(R.cleanup)
 pcall(function() blur:Destroy() end)
 pcall(function() gui:Destroy() end)
 SHARED.KaysTrollCleanup = nil
end

-- start
WWM.paint = repaintAll
PO.onChange = repaintAll
FN.onChange = repaintAll
PO.onMsg = function(msg) setStatus(msg) end
restoreBackground()
applyGlass()
R.setRain(S.rain)
showTab('TROLL')
repaintAll()
setMenuVisible(true)
setStatus((S.menuKey ~= 'None' and (S.menuKey..' hides the menu') or '')..'  •  '..(S.backflipKey ~= 'None' and (S.backflipKey..' backflip') or ''))
