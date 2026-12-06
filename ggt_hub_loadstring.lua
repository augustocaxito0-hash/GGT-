-- GGT HUB v2 | loadstring (cole tudo e execute)
local ok, err = pcall(function()
	local fn, e = loadstring([==[
-- GGT HUB v2 | Poop Para Brainrots
-- Interface azul vibrante, perfil, minimizar/fechar, abas Auto Farm e Adicionais.
-- Acha a sua base e varre o jogo (prompts, remotes) em vez de usar nomes fixos.

local function svc(n) local s = game:GetService(n) return (cloneref and cloneref(s)) or s end
local Players, RunService, UIS, VirtualUser = svc("Players"), svc("RunService"), svc("UserInputService"), svc("VirtualUser")
local RS = svc("ReplicatedStorage")
local lp = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G

if genv.GGT_Cleanup then pcall(genv.GGT_Cleanup) end

local conns, alive = {}, true
local function track(c) conns[#conns + 1] = c return c end

local S = {
	collect = false, upBrain = false, upPoop = false, bestBrain = false, pet = false,
	rebirth = false, upBase = false, rebLevel = 0,
	min = 0, areaIdx = 1,
	speed = false, speedVal = 32, inf = false, noclip = false, afk = false,
}
local savedCF

-- ===== util =====
local function hrp() local c = lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = lp.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function m(str, ...)
	str = tostring(str):lower()
	for _, k in ipairs({ ... }) do if str:find(k, 1, true) then return true end end
	return false
end
local VAL = { "value", "price", "cost", "amount", "cash", "money", "income" }
local function valueOf(i)
	if not i then return 0 end
	for _, k in ipairs(VAL) do
		for a, v in pairs(i:GetAttributes()) do
			if type(v) == "number" and a:lower():find(k, 1, true) then return v end
		end
		for _, c in ipairs(i:GetChildren()) do
			if c:IsA("ValueBase") and type(c.Value) == "number" and c.Name:lower():find(k, 1, true) then return c.Value end
		end
	end
	return 0
end
local function okMin(i)
	if S.min <= 0 then return true end
	return valueOf(i) >= S.min or valueOf(i:FindFirstAncestorOfClass("Model")) >= S.min
end
local function posOf(i)
	local p = i:IsA("BasePart") and i or i:FindFirstChildWhichIsA("BasePart", true)
	return p
end

-- ===== varredura =====
local cache = { parts = {}, prompts = {}, clicks = {}, remotes = {} }
local function scan()
	local p, pr, cl, rm = {}, {}, {}, {}
	local mine = lp.Character
	for _, d in ipairs(workspace:GetDescendants()) do
		if not (mine and d:IsDescendantOf(mine)) then
			if d:IsA("BasePart") and d:FindFirstChildOfClass("TouchTransmitter") then p[#p + 1] = d
			elseif d:IsA("ProximityPrompt") then pr[#pr + 1] = d
			elseif d:IsA("ClickDetector") then cl[#cl + 1] = d end
		end
	end
	for _, d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteEvent") then rm[#rm + 1] = d end
	end
	cache.parts, cache.prompts, cache.clicks, cache.remotes = p, pr, cl, rm
end

local areas = {}
local function scanAreas()
	areas = {}
	for _, d in ipairs(workspace:GetChildren()) do
		if (d:IsA("Folder") or d:IsA("Model")) and m(d.Name, "area", "zone", "world", "stage", "map", "island", "floor") then
			for _, c in ipairs(d:GetChildren()) do
				if c:IsA("BasePart") or c:IsA("Model") then areas[#areas + 1] = c end
			end
		end
	end
	table.sort(areas, function(a, b) return a.Name < b.Name end)
end

-- ===== base e estatisticas =====
local base, baseHow = nil, "não achada"
local function centerOf(i)
	if i:IsA("Model") then return i:GetPivot().Position end
	local p = posOf(i)
	return p and p.Position
end
local function owns(i)
	local ids = { lp.Name:lower(), lp.DisplayName:lower(), tostring(lp.UserId) }
	local function eq(v)
		if v == lp then return true end
		if type(v) == "string" or type(v) == "number" then
			local x = tostring(v):lower()
			for _, id in ipairs(ids) do if x == id then return true end end
		end
		return false
	end
	for a, v in pairs(i:GetAttributes()) do
		if m(a, "owner", "player", "user", "dono") and eq(v) then return true end
	end
	for _, c in ipairs(i:GetChildren()) do
		if c:IsA("ValueBase") and m(c.Name, "owner", "player", "user", "dono") and eq(c.Value) then return true end
	end
	return eq(i.Name)
end
local function findBase()
	local cands = {}
	for _, d in ipairs(workspace:GetChildren()) do
		if (d:IsA("Folder") or d:IsA("Model")) and m(d.Name, "base", "plot", "tycoon") then
			if d:IsA("Folder") or m(d.Name, "bases", "plots", "tycoons") then
				for _, c in ipairs(d:GetChildren()) do
					if c:IsA("Model") or c:IsA("Folder") then cands[#cands + 1] = c end
				end
			else
				cands[#cands + 1] = d
			end
		end
	end
	for _, c in ipairs(cands) do
		if owns(c) then return c, "dono confirmado" end
	end
	local r = hrp()
	if r then
		local best, bd
		for _, c in ipairs(cands) do
			local pos = centerOf(c)
			if pos then
				local d = (pos - r.Position).Magnitude
				if not bd or d < bd then best, bd = c, d end
			end
		end
		if best then return best, "mais próxima de você" end
	end
	return nil, "não achada"
end
local function inBase(i) return base ~= nil and i:IsDescendantOf(base) end
local function stat(pred)
	for a, v in pairs(lp:GetAttributes()) do
		if type(v) == "number" and pred(a:lower()) then return v end
	end
	for _, c in ipairs(lp:GetDescendants()) do
		if c:IsA("ValueBase") and type(c.Value) == "number" and pred(c.Name:lower()) then return c.Value end
	end
end

-- ===== acoes =====
local function touch(part)
	local r = hrp()
	if r and firetouchinterest then
		firetouchinterest(r, part, 0)
		firetouchinterest(r, part, 1)
	end
end
local function press(pr)
	if fireproximityprompt then fireproximityprompt(pr) end
end

local function collectBy(pats)
	for _, p in ipairs(cache.parts) do
		if p.Parent and m(p.Name, table.unpack(pats)) and okMin(p) then touch(p) end
	end
	for _, pr in ipairs(cache.prompts) do
		local o = pr.Parent
		if o and pr.Enabled and m(o.Name .. pr.ObjectText, table.unpack(pats)) and okMin(o) then press(pr) end
	end
end

local COLLECT_WORDS = { "coin", "cash", "money", "collect", "claim", "coletar", "income" }
local function collectBase()
	if not base then return end
	for _, p in ipairs(cache.parts) do
		if p.Parent and p:IsDescendantOf(base) and m(p.Name .. " " .. p.Parent.Name, table.unpack(COLLECT_WORDS)) and okMin(p) then
			touch(p)
		end
	end
	for _, pr in ipairs(cache.prompts) do
		local o = pr.Parent
		if o and pr.Enabled and inBase(pr) and m(pr.ActionText .. pr.ObjectText .. o.Name, table.unpack(COLLECT_WORDS)) and okMin(o) then
			press(pr)
		end
	end
end

local UPG = { "upgrade", "improve", "melhor", "evolve" }
local function upgradeBy(spec)
	for _, r in ipairs(cache.remotes) do
		if m(r.Name, table.unpack(UPG)) and m(r.Name, spec.remote) then
			pcall(function() r:FireServer() end)
		end
	end
	for _, pr in ipairs(cache.prompts) do
		local path = pr:GetFullName()
		local bad = spec.excl and m(path, table.unpack(spec.excl))
		if pr.Enabled and m(pr.ActionText .. pr.ObjectText, table.unpack(UPG)) and m(path, spec.prompt)
			and not bad and (not spec.inside or inBase(pr)) then
			press(pr)
		end
	end
	for _, cd in ipairs(cache.clicks) do
		local path = cd:GetFullName()
		local bad = spec.excl and m(path, table.unpack(spec.excl))
		if m(path, table.unpack(UPG)) and m(path, spec.prompt) and not bad
			and (not spec.inside or inBase(cd)) and fireclickdetector then
			pcall(fireclickdetector, cd)
		end
	end
end

local REB = { "rebirth", "renasc", "prestige", "ascend" }
local function doRebirth()
	local lv = stat(function(n) return m(n, "level", "nivel", "lvl") and not m(n, "poop", "base", "brain", "pet") end)
	if S.rebLevel > 0 and lv and lv < S.rebLevel then return end
	for _, r in ipairs(cache.remotes) do
		if m(r.Name, table.unpack(REB)) then pcall(function() r:FireServer() end) end
	end
	for _, pr in ipairs(cache.prompts) do
		if pr.Enabled and m(pr.ActionText .. pr.ObjectText .. pr:GetFullName(), table.unpack(REB)) then press(pr) end
	end
end

local function pickBestBrainrot()
	local best, bv, bpart
	for _, pr in ipairs(cache.prompts) do
		local o = pr.Parent
		local model = o and (o:FindFirstAncestorOfClass("Model") or o)
		if model and pr.Enabled and m(pr:GetFullName(), "brain") and not inBase(pr)
			and not m(pr:GetFullName(), "plot", "tycoon")
			and not m(pr.ActionText .. pr.ObjectText, "upgrade", "melhor") then
			local v = valueOf(model)
			if not best or v > bv then best, bv, bpart = pr, v, posOf(o) end
		end
	end
	if best then
		local r = hrp()
		if r and bpart and (r.Position - bpart.Position).Magnitude > 12 then
			r.CFrame = bpart.CFrame + Vector3.new(0, 4, 0)
			task.wait(0.15)
		end
		press(best)
	end
end

local function areaPos(a) return a:GetPivot().Position end
local function tpTo(pos)
	local r = hrp()
	if r then r.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)) end
end
local function bestArea()
	if #areas == 0 then scanAreas() end
	local origin = Vector3.zero
	local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if sp then origin = sp.Position end
	local best, bd
	for _, a in ipairs(areas) do
		local p = areaPos(a)
		local d = Vector3.new(p.X - origin.X, 0, p.Z - origin.Z).Magnitude
		if not best or d > bd then best, bd = a, d end
	end
	return best
end

-- ===== loops =====
local function loop(flag, interval, fn)
	task.spawn(function()
		while alive do
			if S[flag] then pcall(fn) end
			task.wait(interval)
		end
	end)
end
task.spawn(function()
	while alive do
		pcall(scan)
		pcall(function()
			if not (base and base.Parent and baseHow == "dono confirmado") then base, baseHow = findBase() end
		end)
		task.wait(4)
	end
end)
loop("collect", 0.4, collectBase)
loop("pet", 0.6, function() collectBy({ "pet" }) end)
loop("upBrain", 1.0, function() upgradeBy({ remote = "brain", prompt = "brain", inside = true }) end)
loop("upPoop", 1.0, function()
	local lv = stat(function(n) return m(n, "poop") and m(n, "level", "nivel", "lvl") end)
	if lv and lv ~= 1 then return end
	upgradeBy({ remote = "poop", prompt = "poop", inside = false })
end)
loop("bestBrain", 1.2, pickBestBrainrot)
loop("rebirth", 2.0, doRebirth)
loop("upBase", 1.5, function()
	upgradeBy({ remote = "base", prompt = "", inside = true, excl = { "brain", "poop", "pet", "rebirth" } })
end)

-- ===== adicionais =====
track(RunService.Heartbeat:Connect(function()
	local h = hum()
	if h and S.speed then h.WalkSpeed = S.speedVal end
end))
track(RunService.Stepped:Connect(function()
	if not S.noclip or not lp.Character then return end
	for _, p in ipairs(lp.Character:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
end))
track(UIS.JumpRequest:Connect(function()
	local h = hum()
	if S.inf and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
track(lp.Idled:Connect(function()
	if S.afk then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end))

-- ===== interface =====
local C = {
	bg = Color3.fromRGB(12, 24, 56), head = Color3.fromRGB(6, 14, 36), panel = Color3.fromRGB(22, 52, 120),
	side = Color3.fromRGB(16, 38, 92), txt = Color3.fromRGB(230, 240, 255), blue = Color3.fromRGB(0, 170, 255),
	on = Color3.fromRGB(0, 140, 255), off = Color3.fromRGB(70, 90, 130), white = Color3.fromRGB(255, 255, 255),
	tab = Color3.fromRGB(32, 74, 160),
}
local function new(class, props, kids)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	for _, x in ipairs(kids or {}) do x.Parent = i end
	return i
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
local function label(parent, text, size, pos, ts, bold, color, align)
	return new("TextLabel", {
		Size = size, Position = pos or UDim2.new(), BackgroundTransparency = 1, Text = text, TextSize = ts or 13,
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextColor3 = color or C.txt,
		TextXAlignment = align or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = parent,
	})
end

local parent = (gethui and gethui()) or (pcall(function() return game.CoreGui end) and game.CoreGui) or lp:WaitForChild("PlayerGui")
local gui = new("ScreenGui", { Name = "GGTHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
gui.Parent = parent

local FULL, MINI = UDim2.fromOffset(440, 320), UDim2.fromOffset(440, 34)
local main = new("Frame", { Size = FULL, Position = UDim2.new(0.5, -220, 0.5, -160), BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true, Parent = gui }, { corner(12), new("UIStroke", { Color = C.on, Thickness = 2 }) })

-- cabecalho
local head = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.head, BorderSizePixel = 0, Parent = main }, { corner(12) })
label(head, "GGT HUB", UDim2.new(0, 200, 1, 0), UDim2.fromOffset(12, 0), 18, true, C.blue)
label(head, "Poop Para Brainrots", UDim2.new(0, 150, 1, 0), UDim2.fromOffset(110, 0), 11, false, C.txt)
local function hbtn(text, x)
	return new("TextButton", { Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, x, 0.5, -11), BackgroundColor3 = C.tab, Text = text, TextColor3 = C.txt, Font = Enum.Font.GothamBold, TextSize = 14, Parent = head }, { corner(6) })
end
local btnMin, btnClose = hbtn("–", -64), hbtn("×", -32)

local body = new("Frame", { Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Parent = main })

-- arrastar
do
	local drag, start, orig
	track(head.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, start, orig = true, i.Position, main.Position
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			main.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end))
end

-- barra lateral (perfil + abas)
local side = new("Frame", { Size = UDim2.new(0, 130, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = body }, { corner(10) })
local av = new("ImageLabel", { Size = UDim2.fromOffset(60, 60), Position = UDim2.new(0.5, -30, 0, 8), BackgroundColor3 = C.panel, Parent = side }, { corner(30) })
task.spawn(function()
	local ok, img = pcall(function()
		return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok then av.Image = img end
end)
local execName = (identifyexecutor and select(1, identifyexecutor())) or "desconhecido"
label(side, lp.DisplayName, UDim2.new(1, -8, 0, 16), UDim2.fromOffset(4, 72), 13, true, C.txt, Enum.TextXAlignment.Center)
label(side, "@" .. lp.Name, UDim2.new(1, -8, 0, 14), UDim2.fromOffset(4, 88), 10, false, C.txt, Enum.TextXAlignment.Center)
label(side, "Conta: " .. lp.AccountAge .. " dias", UDim2.new(1, -8, 0, 14), UDim2.fromOffset(4, 104), 10, false, C.txt, Enum.TextXAlignment.Center)
label(side, "ID: " .. lp.UserId, UDim2.new(1, -8, 0, 14), UDim2.fromOffset(4, 118), 10, false, C.txt, Enum.TextXAlignment.Center)
label(side, "Executor: " .. tostring(execName), UDim2.new(1, -8, 0, 14), UDim2.fromOffset(4, 132), 10, false, C.txt, Enum.TextXAlignment.Center)

local content = new("Frame", { Size = UDim2.new(1, -144, 1, -8), Position = UDim2.fromOffset(138, 4), BackgroundTransparency = 1, Parent = body })
local pages, tabBtns = {}, {}
local function page(name)
	local f = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = content })
	new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f })
	pages[name] = f
	return f
end
local function show(name)
	for n, f in pairs(pages) do f.Visible = (n == name) end
	for n, b in pairs(tabBtns) do b.BackgroundColor3 = (n == name) and C.on or C.tab; b.TextColor3 = (n == name) and C.white or C.txt end
end
local function tabButton(name, y)
	local b = new("TextButton", { Size = UDim2.new(1, -16, 0, 28), Position = UDim2.fromOffset(8, y), BackgroundColor3 = C.tab, Text = name, TextColor3 = C.txt, Font = Enum.Font.GothamBold, TextSize = 12, Parent = side }, { corner(8) })
	tabBtns[name] = b
	track(b.MouseButton1Click:Connect(function() show(name) end))
end

local function toggle(p, text, flag, cb)
	local b = new("TextButton", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.panel, Text = "", AutoButtonColor = false, Parent = p }, { corner(8) })
	label(b, text, UDim2.new(1, -60, 1, 0), UDim2.fromOffset(10, 0), 12)
	local pill = new("TextLabel", { Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -48, 0.5, -10), BackgroundColor3 = C.off, Text = "OFF", TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 11, Parent = b }, { corner(10) })
	local function paint() pill.Text = S[flag] and "ON" or "OFF"; pill.BackgroundColor3 = S[flag] and C.on or C.off end
	track(b.MouseButton1Click:Connect(function() S[flag] = not S[flag]; paint(); if cb then pcall(cb, S[flag]) end end))
	paint()
end
local function button(p, text, fn)
	local b = new("TextButton", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.tab, Text = text, TextColor3 = C.txt, Font = Enum.Font.GothamBold, TextSize = 12, Parent = p }, { corner(8) })
	track(b.MouseButton1Click:Connect(function() pcall(fn, b) end))
	return b
end
local function input(p, text, default, cb)
	local f = new("Frame", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.panel, Parent = p }, { corner(8) })
	label(f, text, UDim2.new(1, -80, 1, 0), UDim2.fromOffset(10, 0), 12)
	local t = new("TextBox", { Size = UDim2.fromOffset(64, 22), Position = UDim2.new(1, -72, 0.5, -11), BackgroundColor3 = C.bg, Text = tostring(default), TextColor3 = C.txt, Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false, Parent = f }, { corner(6) })
	track(t.FocusLost:Connect(function()
		local n = tonumber(t.Text)
		if n then cb(n) else t.Text = tostring(default) end
	end))
end

-- aba Auto Farm
local farm = page("Auto Farm")
local status = label(farm, "Varrendo o jogo...", UDim2.new(1, -6, 0, 40), nil, 10)
status.TextWrapped = true
status.TextTruncate = Enum.TextTruncate.None
input(farm, "Valor mínimo *", 0, function(n) S.min = n end)
toggle(farm, "Auto Collect (dinheiro da base)", "collect")
toggle(farm, "Auto Upgrade Brainrots (base)", "upBrain")
toggle(farm, "Auto Melhoria Poop (nível 1)", "upPoop")
toggle(farm, "Auto Pick Best Brainrot", "bestBrain")
toggle(farm, "Auto Collect Pet", "pet")
input(farm, "Nível p/ renascer", 0, function(n) S.rebLevel = n end)
toggle(farm, "Auto Renascimento", "rebirth")
toggle(farm, "Auto Upgrade Base", "upBase")
button(farm, "TP para a melhor área", function()
	local a = bestArea()
	if a then tpTo(areaPos(a)) end
end)
local areaBtn
areaBtn = button(farm, "Área: (clique p/ escolher)", function()
	if #areas == 0 then scanAreas() end
	if #areas == 0 then areaBtn.Text = "Nenhuma área encontrada" return end
	S.areaIdx = (S.areaIdx % #areas) + 1
	areaBtn.Text = "Área: " .. areas[S.areaIdx].Name
end)
button(farm, "Teleportar para a área escolhida", function()
	local a = areas[S.areaIdx]
	if a then tpTo(areaPos(a)) end
end)
button(farm, "Copiar diagnóstico", function(b)
	local out = { "Base: " .. (base and base:GetFullName() or "nenhuma") .. " (" .. baseHow .. ")" }
	for _, r in ipairs(cache.remotes) do
		if #out < 150 then out[#out + 1] = "Remote: " .. r:GetFullName() end
	end
	local text = table.concat(out, "\n")
	if setclipboard then setclipboard(text); b.Text = "Copiado!" else print(text); b.Text = "Veja o console (F9)" end
	task.delay(1.5, function() b.Text = "Copiar diagnóstico" end)
end)

-- aba Adicionais
local extra = page("Adicionais")
toggle(extra, "Speed", "speed", f
