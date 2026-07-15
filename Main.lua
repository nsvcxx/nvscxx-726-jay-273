-- GitHub: main.lua (Standalone - Versão Ultra Otimizada e Corrigida V3.1 FINAL - TRUNCAMENTOS RESOLVIDOS)
-- Sistema Unificado Nevasca te infectou V2.0 (Aimbot, Triggerbot, HBE, ESP Tricolor e Spinbot)
-- Versão com Keybinds Totalmente Configuráveis

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Teams = game:GetService("Teams")

local LocalPlayer = Players.LocalPlayer
-- [VALIDAÇÃO] Garante que o jogador local existe antes de prosseguir
if not LocalPlayer then return end

local Camera = workspace.CurrentCamera

-- ====================================================================
-- SISTEMA DE LIMPEZA ANTIGA (Evita duplicação ao re-executar)
-- ====================================================================
local antigoMenu = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("MenuHvH_Automatico")
if antigoMenu then antigoMenu:Destroy() end

if getgenv().HvH_Conexoes then
	for _, conexao in ipairs(getgenv().HvH_Conexoes) do
		if typeof(conexao) == "RBXScriptConnection" and conexao.Connected then
			conexao:Disconnect()
		end
	end
end
getgenv().HvH_Conexoes = {}

local function registrarConexao(conexao)
	if typeof(conexao) == "RBXScriptConnection" then
		table.insert(getgenv().HvH_Conexoes, conexao)
	end
end

-- ====================================================================
-- CONFIGURAÇÕES E CORES (DEFINIDAS ANTES DO USO)
-- ====================================================================
local LIGADO, DESLIGADO = Color3.fromRGB(45, 200, 100), Color3.fromRGB(225, 55, 55)

local config = {
	aimbot = false, triggerbot = false, focarAliados = false, esp = false, spinbot = false, hbeAtivo = false, 
	tamanhoHBE = 3.0, fovAimbot = 400, forcaMira = 0.1, tempoReacao = 0.0, tempoReacaoTrigger = 0.0, membroAlvo = "CABECA"
}

-- ====================================================================
-- SISTEMA DE KEYBINDS CONFIGURÁVEIS (TODAS AS TECLAS DO TECLADO)
-- ====================================================================
local keybinds = {
	menuToggle = Enum.KeyCode.Minus,
	aimbot = Enum.KeyCode.L,
	triggerbot = Enum.KeyCode.K,
	esp = Enum.KeyCode.O,
	spinbot = Enum.KeyCode.P,
	aimbotMouse = Enum.UserInputType.MouseButton5,
	triggerbotMouse = Enum.UserInputType.MouseButton4
}

local capturandoTecla = nil -- Armazena qual keybind está sendo capturado

-- MAPEAMENTO COMPLETO DE TODAS AS TECLAS DO TECLADO
local nomesTeclas = {
	-- Números
	[Enum.KeyCode.Zero] = "0", [Enum.KeyCode.One] = "1", [Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3", [Enum.KeyCode.Four] = "4", [Enum.KeyCode.Five] = "5",
	[Enum.KeyCode.Six] = "6", [Enum.KeyCode.Seven] = "7", [Enum.KeyCode.Eight] = "8",
	[Enum.KeyCode.Nine] = "9",
	
	-- Letras A-Z
	[Enum.KeyCode.A] = "A", [Enum.KeyCode.B] = "B", [Enum.KeyCode.C] = "C",
	[Enum.KeyCode.D] = "D", [Enum.KeyCode.E] = "E", [Enum.KeyCode.F] = "F",
	[Enum.KeyCode.G] = "G", [Enum.KeyCode.H] = "H", [Enum.KeyCode.I] = "I",
	[Enum.KeyCode.J] = "J", [Enum.KeyCode.K] = "K", [Enum.KeyCode.L] = "L",
	[Enum.KeyCode.M] = "M", [Enum.KeyCode.N] = "N", [Enum.KeyCode.O] = "O",
	[Enum.KeyCode.P] = "P", [Enum.KeyCode.Q] = "Q", [Enum.KeyCode.R] = "R",
	[Enum.KeyCode.S] = "S", [Enum.KeyCode.T] = "T", [Enum.KeyCode.U] = "U",
	[Enum.KeyCode.V] = "V", [Enum.KeyCode.W] = "W", [Enum.KeyCode.X] = "X",
	[Enum.KeyCode.Y] = "Y", [Enum.KeyCode.Z] = "Z",
	
	-- Função
	[Enum.KeyCode.F1] = "F1", [Enum.KeyCode.F2] = "F2", [Enum.KeyCode.F3] = "F3",
	[Enum.KeyCode.F4] = "F4", [Enum.KeyCode.F5] = "F5", [Enum.KeyCode.F6] = "F6",
	[Enum.KeyCode.F7] = "F7", [Enum.KeyCode.F8] = "F8", [Enum.KeyCode.F9] = "F9",
	[Enum.KeyCode.F10] = "F10", [Enum.KeyCode.F11] = "F11", [Enum.KeyCode.F12] = "F12",
	
	-- Setas
	[Enum.KeyCode.Up] = "↑", [Enum.KeyCode.Down] = "↓",
	[Enum.KeyCode.Left] = "←", [Enum.KeyCode.Right] = "→",
	
	-- Modificadores
	[Enum.KeyCode.LeftShift] = "LShift", [Enum.KeyCode.RightShift] = "RShift",
	[Enum.KeyCode.LeftControl] = "LCtrl", [Enum.KeyCode.RightControl] = "RCtrl",
	[Enum.KeyCode.LeftAlt] = "LAlt", [Enum.KeyCode.RightAlt] = "RAlt",
	
	-- Especiais
	[Enum.KeyCode.Tab] = "Tab", [Enum.KeyCode.Return] = "Enter",
	[Enum.KeyCode.Space] = "Space", [Enum.KeyCode.Backspace] = "Backspace",
	[Enum.KeyCode.Delete] = "Delete", [Enum.KeyCode.Insert] = "Insert",
	[Enum.KeyCode.Home] = "Home", [Enum.KeyCode.End] = "End",
	[Enum.KeyCode.PageUp] = "PgUp", [Enum.KeyCode.PageDown] = "PgDn",
	[Enum.KeyCode.Escape] = "Esc", [Enum.KeyCode.PrintScreen] = "PrtSc",
	[Enum.KeyCode.ScrollLock] = "ScrLk", [Enum.KeyCode.Pause] = "Pause",
	
	-- Pontuação
	[Enum.KeyCode.Comma] = ",", [Enum.KeyCode.Period] = ".",
	[Enum.KeyCode.Semicolon] = ";", [Enum.KeyCode.Quote] = "'",
	[Enum.KeyCode.LeftBracket] = "[", [Enum.KeyCode.RightBracket] = "]",
	[Enum.KeyCode.Backslash] = "\\", [Enum.KeyCode.Slash] = "/",
	[Enum.KeyCode.Minus] = "-", [Enum.KeyCode.Plus] = "+",
	[Enum.KeyCode.Equals] = "=", [Enum.KeyCode.Tilde] = "~",
	[Enum.KeyCode.Backquote] = "`",
	
	-- Numpad
	[Enum.KeyCode.Keypad0] = "KP0", [Enum.KeyCode.Keypad1] = "KP1",
	[Enum.KeyCode.Keypad2] = "KP2", [Enum.KeyCode.Keypad3] = "KP3",
	[Enum.KeyCode.Keypad4] = "KP4", [Enum.KeyCode.Keypad5] = "KP5",
	[Enum.KeyCode.Keypad6] = "KP6", [Enum.KeyCode.Keypad7] = "KP7",
	[Enum.KeyCode.Keypad8] = "KP8", [Enum.KeyCode.Keypad9] = "KP9",
	[Enum.KeyCode.KeypadPlus] = "KP+", [Enum.KeyCode.KeypadMinus] = "KP-",
	[Enum.KeyCode.KeypadMultiply] = "KP*", [Enum.KeyCode.KeypadDivide] = "KP/",
	[Enum.KeyCode.KeypadDecimal] = "KP.", [Enum.KeyCode.KeypadEnter] = "KPEnter",
}

local nomesBotoesMouse = {
	[Enum.UserInputType.MouseButton1] = "M1",
	[Enum.UserInputType.MouseButton2] = "M2",
	[Enum.UserInputType.MouseButton3] = "M3",
	[Enum.UserInputType.MouseButton4] = "M4",
	[Enum.UserInputType.MouseButton5] = "M5",
}

local function obterNomeTecla(keyCode)
	if nomesTeclas[keyCode] then
		return nomesTeclas[keyCode]
	end
	return tostring(keyCode):match("KeyCode%.(.+)") or "Unknown"
end

local function obterNomeMouse(inputType)
	return nomesBotoesMouse[inputType] or "Unknown"
end

-- ====================================================================
-- MÓDULO DE INTERFACE INTEGRADO (Remove dependência do GitHub)
-- ====================================================================
local InterfaceBuilder = {}

function InterfaceBuilder.CriarMenu(LocalPlayer, COR_LIGADO, COR_DESLIGADO)
	-- Cria o contêiner principal da interface que não some ao morrer
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "MenuHvH_Automatico"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	-- Cria a janela central do painel
	local Painel = Instance.new("Frame")
	Painel.Name = "Painel"
	Painel.Size = UDim2.new(0, 260, 0, 800)
	Painel.Position = UDim2.new(0.5, -130, 0.5, -400)
	Painel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	Painel.BorderSizePixel = 2
	Painel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Painel.Visible = false -- Começa escondido, abre com a tecla '-'
	Painel.Parent = ScreenGui

	-- Funções auxiliares para padronizar o design dos componentes
	local function criarBotaoConfiguracao(nome, textoInicial, posicaoY)
		local botao = Instance.new("TextButton")
		botao.Name = nome
		botao.Size = UDim2.new(0, 220, 0, 32)
		botao.Position = UDim2.new(0, 20, 0, posicaoY)
		botao.Text = textoInicial
		botao.Font = Enum.Font.SourceSansBold
		botao.TextSize = 14
		botao.TextColor3 = Color3.fromRGB(255, 255, 255)
		botao.BackgroundColor3 = COR_DESLIGADO
		botao.BorderSizePixel = 0
		botao.Parent = Painel
		return botao
	end

	local function criarTextoIndicador(texto, posicaoY)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0, 220, 0, 18)
		label.Position = UDim2.new(0, 20, 0, posicaoY)
		label.Text = texto
		label.Font = Enum.Font.SourceSansBold
		label.TextSize = 12
		label.TextColor3 = Color3.fromRGB(200, 200, 200)
		label.BackgroundTransparency = 1
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = Painel
		return label
	end

	local function criarCaixaDigitacao(nome, textoPadrao, posicaoY)
		local caixa = Instance.new("TextBox")
		caixa.Name = nome
		caixa.Size = UDim2.new(0, 220, 0, 28)
		caixa.Position = UDim2.new(0, 20, 0, posicaoY)
		caixa.Text = textoPadrao
		caixa.Font = Enum.Font.SourceSans
		caixa.TextSize = 13
		caixa.TextColor3 = Color3.fromRGB(0, 0, 0)
		caixa.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		caixa.BorderSizePixel = 0
		caixa.Parent = Painel
		return caixa
	end

	-- Instanciação dos botões de ligar/desligar
	local BotaoAimbot = criarBotaoConfiguracao("BotaoAimbot", "Aimbot: DESLIGADO", 15)
	local BotaoTrigger = criarBotaoConfiguracao("BotaoTrigger", "Triggerbot: DESLIGADO", 55)
	local BotaoTeamCheck = criarBotaoConfiguracao("BotaoTeamCheck", "Focar Aliados: DESLIGADO", 95)
	local BotaoESP = criarBotaoConfiguracao("BotaoESP", "ESP: DESLIGADO", 135)
	local BotaoSpinbot = criarBotaoConfiguracao("BotaoSpinbot", "Spinbot: DESLIGADO", 175)

	-- Instanciação dos campos de texto reguláveis
	criarTextoIndicador("Focar Membro (CABECA, TORSO, PERNAS):", 215)
	local InputAlvo = criarCaixaDigitacao("InputAlvo", "CABECA", 235)

	criarTextoIndicador("Raio do Aimbot (FOV: 1 a 800):", 270)
	local InputFOV = criarCaixaDigitacao("InputFOV", "400", 290)

	criarTextoIndicador("Força/Suavidade da Mira (0.01 a 1.0):", 325)
	local InputForca = criarCaixaDigitacao("InputForca", "0.1", 345)

	criarTextoIndicador("Tempo Reação Aimbot (0.0s a 0.5s):", 380)
	local InputReacao = criarCaixaDigitacao("InputReacao", "0.0", 400)

	criarTextoIndicador("Tempo Reação Trigger (0.0s a 0.5s):", 435)
	local InputReacaoTrigger = criarCaixaDigitacao("InputReacaoTrigger", "0.0", 455)

	criarTextoIndicador("Multiplicador HBE Cabeça (0.0 a 100.0x):", 490)
	local InputHBE = criarCaixaDigitacao("InputHBE", "3.0", 510)

	-- ====================================================================
	-- SEÇÃO DE KEYBINDS CONFIGURÁVEIS
	-- ====================================================================
	criarTextoIndicador("=== CONFIGURAR ATALHOS ===", 550)
	
	local BotaoConfAimbot = criarBotaoConfiguracao("BotaoConfAimbot", "Aimbot: L", 570)
	BotaoConfAimbot.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
	
	local BotaoConfTrigger = criarBotaoConfiguracao("BotaoConfTrigger", "Triggerbot: K", 605)
	BotaoConfTrigger.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
	
	local BotaoConfESP = criarBotaoConfiguracao("BotaoConfESP", "ESP: O", 640)
	BotaoConfESP.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
	
	local BotaoConfSpinbot = criarBotaoConfiguracao("BotaoConfSpinbot", "Spinbot: P", 675)
	BotaoConfSpinbot.BackgroundColor3 = Color3.fromRGB(100, 100, 150)

	-- Texto informativo fixo no rodapé
	local TextoInformativoRodape = Instance.new("TextLabel")
	TextoInformativoRodape.Size = UDim2.new(0, 260, 0, 40)
	TextoInformativoRodape.Position = UDim2.new(0, 0, 0, 750)
	TextoInformativoRodape.Text = "Menu: Tecla '-' | Clique nos botões azuis para configurar teclas"
	TextoInformativoRodape.Font = Enum.Font.SourceSansItalic
	TextoInformativoRodape.TextSize = 11
	TextoInformativoRodape.TextColor3 = Color3.fromRGB(150, 150, 150)
	TextoInformativoRodape.BackgroundTransparency = 1
	TextoInformativoRodape.Parent = Painel

	-- [CORREÇÃO TRUNCAMENTO 1] Retorno COMPLETO com todos os 16 elementos
	return Painel, BotaoAimbot, BotaoTrigger, BotaoTeamCheck, BotaoESP, BotaoSpinbot, InputAlvo, InputFOV, InputForca, InputReacao, InputReacaoTrigger, InputHBE, BotaoConfAimbot, BotaoConfTrigger, BotaoConfESP, BotaoConfSpinbot
end

-- [CORREÇÃO TRUNCAMENTO 2] Inicializa a interface interna com TODOS os 16 parâmetros
local Painel, BotaoAimbot, BotaoTrigger, BotaoTeamCheck, BotaoESP, BotaoSpinbot, InputAlvo, InputFOV, InputForca, InputReacao, InputReacaoTrigger, InputHBE, BotaoConfAimbot, BotaoConfTrigger, BotaoConfESP, BotaoConfSpinbot = InterfaceBuilder.CriarMenu(LocalPlayer, LIGADO, DESLIGADO)

-- Identificação robusta e otimizada de membros do personagem
local function gPeca(char)
	local m = config.membroAlvo
	if m == "CABECA" then 
		return char:FindFirstChild("Head")
	elseif m == "TORSO" then 
		return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	elseif m == "PERNAS" then 
		local pernaEsquerda = char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg")
		local pernaDireita = char:FindFirstChild("RightLowerLeg") or char:FindFirstChild("Right Leg")
		
		if pernaEsquerda and pernaDireita then
			local _, esqNoEcra = Camera:WorldToViewportPoint(pernaEsquerda.Position)
			local _, dirNoEcra = Camera:WorldToViewportPoint(pernaDireita.Position)
			
			-- [CORREÇÃO 3] Lógica corrigida: se UMA está visível, retorna ela
			if (not esqNoEcra and dirNoEcra) or (esqNoEcra and not dirNoEcra) then
				return dirNoEcra and pernaDireita or pernaEsquerda
			end
		end
		return pernaEsquerda or pernaDireita or char:FindFirstChild("Head") 
	end
	return char:FindFirstChild("Head")
end

-- Sistema Tricolor de Times para o ESP
local function cTime(op)
	if not LocalPlayer.Team or not op.Team then return Color3.fromRGB(255, 0, 0) end
	if op.Team == LocalPlayer.Team then return Color3.fromRGB(0, 150, 255) end 

	local list, idx = Teams:GetTeams(), 1
	for _, tObj in ipairs(list) do
		if tObj ~= LocalPlayer.Team then
			if op.Team == tObj then
				if idx == 1 then return Color3.fromRGB(255, 0, 50) 
				elseif idx == 2 then return Color3.fromRGB(0, 255, 100) end
			end
			idx = idx + 1
		end
	end
	return Color3.fromRGB(255, 165, 0)
end

-- Função capSpin definida ANTES de ser chamada
local function capSpin()
	local c = LocalPlayer.Character
	if not c then return end
	local r = c:WaitForChild("HumanoidRootPart", 5)
	if r then
		local f = r:FindFirstChild("HvHSpin_Forca")
		if config.spinbot then
			if not f then
				local nv = Instance.new("AngularVelocity")
				nv.Name = "HvHSpin_Forca"
				nv.MaxTorque = 999999
				nv.AngularVelocity = Vector3.new(0, 65, 0)
				nv.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
				local att = r:WaitForChild("RootAttachment", 5)
				if att then
					nv.Attachment0 = att
					nv.Parent = r
				else
					nv:Destroy()
				end
			end
		elseif f then
			f:Destroy()
		end
	end
end

-- Ativadores de funções principais
local function altAimbot()
	config.aimbot = not config.aimbot
	BotaoAimbot.Text = config.aimbot and "Aimbot: LIGADO" or "Aimbot: DESLIGADO"
	BotaoAimbot.BackgroundColor3 = config.aimbot and LIGADO or DESLIGADO
end

local function altTrigger()
	config.triggerbot = not config.triggerbot
	BotaoTrigger.Text = config.triggerbot and "Triggerbot: LIGADO" or "Triggerbot: DESLIGADO"
	BotaoTrigger.BackgroundColor3 = config.triggerbot and LIGADO or DESLIGADO
end

local function altTeamCheck()
	config.focarAliados = not config.focarAliados
	BotaoTeamCheck.Text = config.focarAliados and "Focar Aliados: LIGADO" or "Focar Aliados: DESLIGADO"
	BotaoTeamCheck.BackgroundColor3 = config.focarAliados and LIGADO or DESLIGADO
end

local function altESP()
	config.esp = not config.esp
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local h = p.Character:FindFirstChild("HvH_ESP_Objeto")
			if config.esp then
				if not h then
					h = Instance.new("Highlight")
					h.Name = "HvH_ESP_Objeto"
					h.OutlineColor = Color3.fromRGB(255, 255, 255)
					h.FillTransparency = 0.5
					h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					h.Parent = p.Character
				end
				h.FillColor = cTime(p)
				h.Enabled = true
			elseif h then
				h.Enabled = false
			end
		end
	end
	BotaoESP.Text = config.esp and "ESP: LIGADO" or "ESP: DESLIGADO"
	BotaoESP.BackgroundColor3 = config.esp and LIGADO or DESLIGADO
end

local function altSpinbot()
	config.spinbot = not config.spinbot
	capSpin()
	BotaoSpinbot.Text = config.spinbot and "Spinbot: LIGADO" or "Spinbot: DESLIGADO"
	BotaoSpinbot.BackgroundColor3 = config.spinbot and LIGADO or DESLIGADO
end

local function altHBE()
	config.hbeAtivo = not config.hbeAtivo
	InputHBE.BackgroundColor3 = config.hbeAtivo and Color3.fromRGB(200, 255, 200) or Color3.fromRGB(245, 245, 245)
end

-- [CORREÇÃO 2] Controle de teclado DINÂMICO com KEYBINDS configuráveis - QUALQUER TECLA
registrarConexao(UserInputService.InputBegan:Connect(function(i, p)
	if p then return end
	
	-- Se está capturando tecla
	if capturandoTecla then
		if i.KeyCode ~= Enum.KeyCode.Unknown then
			keybinds[capturandoTecla] = i.KeyCode
			local nomeExibicao = obterNomeTecla(i.KeyCode)
			
			-- Atualizar botão configurador
			if capturandoTecla == "aimbot" then
				BotaoConfAimbot.Text = "Aimbot: " .. nomeExibicao
				BotaoConfAimbot.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
			elseif capturandoTecla == "triggerbot" then
				BotaoConfTrigger.Text = "Triggerbot: " .. nomeExibicao
				BotaoConfTrigger.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
			elseif capturandoTecla == "esp" then
				BotaoConfESP.Text = "ESP: " .. nomeExibicao
				BotaoConfESP.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
			elseif capturandoTecla == "spinbot" then
				BotaoConfSpinbot.Text = "Spinbot: " .. nomeExibicao
				BotaoConfSpinbot.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
			end
			
			capturandoTecla = nil
		end
		return
	end
	
	-- Funções de tecla normais
	if i.KeyCode == keybinds.menuToggle then
		Painel.Visible = not Painel.Visible
	elseif i.KeyCode == keybinds.aimbot then
		altAimbot()
	elseif i.KeyCode == keybinds.triggerbot then
		altTrigger()
	elseif i.KeyCode == keybinds.esp then
		altESP()
	elseif i.KeyCode == keybinds.spinbot then
		altSpinbot()
	end
end))

local mirando, segTrigger = false, false
local tAim, tTrig = 0, 0

-- [CORREÇÃO 2] Controle de mouse DINÂMICO com KEYBINDS configuráveis
registrarConexao(ContextActionService:BindAction("GatilhosMouse", function(n, s, o)
	if capturandoTecla then
		if s == Enum.UserInputState.Begin then
			if o.UserInputType == Enum.UserInputType.MouseButton4 or o.UserInputType == Enum.UserInputType.MouseButton5 then
				keybinds[capturandoTecla] = o.UserInputType
				local nomeExibicao = obterNomeMouse(o.UserInputType)
				
				if capturandoTecla == "aimbotMouse" then
					BotaoConfAimbot.Text = "Aimbot: " .. nomeExibicao
					BotaoConfAimbot.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
				elseif capturandoTecla == "triggerbotMouse" then
					BotaoConfTrigger.Text = "Triggerbot: " .. nomeExibicao
					BotaoConfTrigger.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
				end
				
				capturandoTecla = nil
			end
		end
		return Enum.ContextActionResult.Sink
	end
	
	-- Funções normais de mouse
	if o.UserInputType == keybinds.aimbotMouse then
		if s == Enum.UserInputState.Begin then 
			mirando = true 
			tAim = os.clock() 
		elseif s == Enum.UserInputState.End then 
			mirando = false 
		end
	elseif o.UserInputType == keybinds.triggerbotMouse then
		if s == Enum.UserInputState.Begin then 
			segTrigger = true 
			tTrig = os.clock() 
		elseif s == Enum.UserInputState.End then 
			segTrigger = false 
		end
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.UserInputType.MouseButton4, Enum.UserInputType.MouseButton5))

-- Conectar botões de configuração de keybinds
registrarConexao(BotaoConfAimbot.MouseButton1Click:Connect(function()
	capturandoTecla = "aimbot"
	BotaoConfAimbot.Text = "Aguardando Tecla..."
	BotaoConfAimbot.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
end))

registrarConexao(BotaoConfTrigger.MouseButton1Click:Connect(function()
	capturandoTecla = "triggerbot"
	BotaoConfTrigger.Text = "Aguardando Tecla..."
	BotaoConfTrigger.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
end))

registrarConexao(BotaoConfESP.MouseButton1Click:Connect(function()
	capturandoTecla = "esp"
	BotaoConfESP.Text = "Aguardando Tecla..."
	BotaoConfESP.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
end))

registrarConexao(BotaoConfSpinbot.MouseButton1Click:Connect(function()
	capturandoTecla = "spinbot"
	BotaoConfSpinbot.Text = "Aguardando Tecla..."
	BotaoConfSpinbot.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
end))

-- Varredura de alvos com validação de Raycast para direção zero
local function pegarAlvo()
	local mDist, alvo = math.huge, nil
	
	local parametrosRaycast = RaycastParams.new()
	parametrosRaycast.FilterType = Enum.RaycastFilterType.Exclude
	if LocalPlayer.Character then
		parametrosRaycast.FilterDescendantsInstances = {LocalPlayer.Character}
	end
	
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local mT = (p.Team == LocalPlayer.Team) and (LocalPlayer.Team ~= nil)
			if not mT or config.focarAliados then
				local pc = gPeca(p.Character)
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				if pc and hum and hum.Health > 0 then
					local pt, fov = Camera:WorldToViewportPoint(pc.Position)
					if fov then
						-- Raycast com Wall Check
						local origemRaycast = Camera.CFrame.Position
						local direcaoRaycast = pc.Position - origemRaycast
						
						-- Validação de Direção Zero para evitar quebra do Raycast
						if direcaoRaycast.Magnitude > 0 then
							local resultadoRaycast = workspace:Raycast(origemRaycast, direcaoRaycast, parametrosRaycast)
							
							-- Se o caminho estiver limpo ou colidir com o próprio corpo do alvo
							if not resultadoRaycast or resultadoRaycast.Instance:IsDescendantOf(p.Character) then
								local mPos = UserInputService:GetMouseLocation()
								local dist = (Vector2.new(pt.X, pt.Y) - mPos).Magnitude
								
								if dist < mDist and dist < config.fovAimbot then 
									mDist = dist 
									alvo = pc 
								end
							end
						end
					end
				end
			end
		end
	end
	return alvo
end

local atirandoMec = false
registrarConexao(RunService.RenderStepped:Connect(function()
	if config.aimbot and mirando and (os.clock() - tAim) >= config.tempoReacao then
		local a = pegarAlvo()
		-- forcaMira: 0.1 (suave) até 1.0 (instantâneo)
		if a then Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, a.Position), config.forcaMira) end
	end

	if config.triggerbot and segTrigger and (os.clock() - tTrig) >= config.tempoReacaoTrigger then
		local mPos = UserInputService:GetMouseLocation()
		
		-- [CORREÇÃO 7] Validação de posição do mouse - verifica se está dentro dos limites
		if mPos.X < 0 or mPos.Y < 0 then 
			return 
		end
		
		local ray = Camera:ViewportPointToRay(mPos.X, mPos.Y)
		local pR = RaycastParams.new()
		pR.FilterType = Enum.RaycastFilterType.Exclude
		
		-- [CORREÇÃO 4] Null check para LocalPlayer.Character ANTES de usar
		if LocalPlayer.Character then
			pR.FilterDescendantsInstances = {LocalPlayer.Character}
		else
			return
		end
		
		local direcaoRay = ray.Direction * 1000
		-- Validação de Direção Zero no Triggerbot
		if direcaoRay.Magnitude > 0 then
			local res = workspace:Raycast(ray.Origin, direcaoRay, pR)
			local inId = false
			if res and res.Instance then
				local mod = res.Instance:FindFirstAncestorOfClass("Model")
				if mod then
					local op = Players:GetPlayerFromCharacter(mod)
					local hum = mod:FindFirstChildOfClass("Humanoid")
					if op and op ~= LocalPlayer and hum and hum.Health > 0 then
						local mT = (op.Team == LocalPlayer.Team) and (LocalPlayer.Team ~= nil)
						if not mT or config.focarAliados then
							inId = true
							if not atirandoMec then 
								atirandoMec = true 
								VirtualInputManager:SendMouseButtonEvent(mPos.X, mPos.Y, 0, true, game, 1) 
							end
						end
					end
				end
			end
			if not inId and atirandoMec then
				VirtualInputManager:SendMouseButtonEvent(mPos.X, mPos.Y, 0, false, game, 1)
				atirandoMec = false
			end
		end
	elseif not segTrigger and atirandoMec then
		local mPos = UserInputService:GetMouseLocation()
		VirtualInputManager:SendMouseButtonEvent(mPos.X, mPos.Y, 0, false, game, 1)
		atirandoMec = false
	end
end))

local function monESP(p)
	local conexaoChar = p.CharacterAdded:Connect(function(c)
		task.wait(0.3)
		local h = c:FindFirstChild("HvH_ESP_Objeto") or Instance.new("Highlight")
		h.Name = "HvH_ESP_Objeto"
		h.OutlineColor = Color3.fromRGB(255, 255, 255)
		h.FillTransparency = 0.5
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Enabled = config.esp
		h.FillColor = cTime(p)
		h.Parent = c
	end)
	registrarConexao(conexaoChar)
end

local function conectarESP()
	registrarConexao(BotaoESP.MouseButton1Click:Connect(altESP))
	registrarConexao(BotaoTeamCheck.MouseButton1Click:Connect(altTeamCheck))
	
	for _, p in pairs(Players:GetPlayers()) do 
		if p ~= LocalPlayer then 
			monESP(p) 
		end 
	end
	
	registrarConexao(Players.PlayerAdded:Connect(monESP))
end

conectarESP()

-- Função do multiplicador de hitbox (HBE) otimizada para evitar atualizações redundantes
local function rodarHBE()
	-- [MELHORIA] Verificação antecipada para não processar quando desligado
	if not config.hbeAtivo then return end
	
	local m = config.tamanhoHBE
	local tFin = 2.0 * m
	if tFin < 0.01 then tFin = 0.01 end 
	
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local head = p.Character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				local tamanhoDesejado = Vector3.new(tFin, tFin, tFin)
				-- [CORREÇÃO 5] Comparação com tolerância para evitar updates redundantes
				if (head.Size - tamanhoDesejado).Magnitude > 0.001 then
					head.Size = tamanhoDesejado
					head.CanCollide = false
					head.Transparency = m > 1.0 and 0.5 or 0
				end
			end
		end
	end
end

-- Loop de execução do HBE
task.spawn(function()
	while task.wait(0.2) do
		rodarHBE()
	end
end)

-- [CORREÇÃO 6] Conexão de eventos dos inputs de texto com registro
registrarConexao(InputHBE.FocusLost:Connect(function()
	local t = string.gsub(InputHBE.Text, ",", ".")
	local v = tonumber(t)
	if v and v >= 0.0 and v <= 100.0 then
		config.tamanhoHBE = math.floor(v * 10 + 0.5) / 10
		config.hbeAtivo = true
		InputHBE.Text = tostring(config.tamanhoHBE) .. "x"
	else
		config.hbeAtivo = false
	end
end))

registrarConexao(InputFOV.FocusLost:Connect(function()
	local v = tonumber(InputFOV.Text)
	if v and v >= 1 and v <= 800 then
		config.fovAimbot = v
	else
		config.fovAimbot = 400
	end
end))

registrarConexao(InputForca.FocusLost:Connect(function()
	local t = string.gsub(InputForca.Text, ",", ".")
	local v = tonumber(t)
	if v and v >= 0.01 and v <= 1.0 then
		config.forcaMira = v
	else
		config.forcaMira = 0.1
	end
end))

registrarConexao(InputReacao.FocusLost:Connect(function()
	local t = string.gsub(InputReacao.Text, ",", ".")
	local v = tonumber(t)
	if v and v >= 0.0 and v <= 0.5 then
		config.tempoReacao = v
	else
		config.tempoReacao = 0.0
	end
end))

registrarConexao(InputReacaoTrigger.FocusLost:Connect(function()
	local t = string.gsub(InputReacaoTrigger.Text, ",", ".")
	local v = tonumber(t)
	if v and v >= 0.0 and v <= 0.5 then
		config.tempoReacaoTrigger = v
	else
		config.tempoReacaoTrigger = 0.0
	end
end))

registrarConexao(InputAlvo.FocusLost:Connect(function()
	local t = string.upper(InputAlvo.Text)
	t = string.gsub(t, "CABEÇA", "CABECA")
	t = string.gsub(t, "PERNA", "PERNAS")
	if t == "CABECA" or t == "TORSO" or t == "PERNAS" then
		config.membroAlvo = t
	else
		config.membroAlvo = "CABECA"
	end
end))

registrarConexao(LocalPlayer.CharacterAdded:Connect(function(c)
	c:WaitForChild("HumanoidRootPart", 10)
	task.wait(0.5)
	if config.spinbot then
		capSpin()
	end
end))

registrarConexao(BotaoSpinbot.MouseButton1Click:Connect(altSpinbot))
registrarConexao(BotaoAimbot.MouseButton1Click:Connect(altAimbot))
registrarConexao(BotaoTrigger.MouseButton1Click:Connect(altTrigger))

-- ====================================================================
-- FINALIZAÇÃO DO SCRIPT (V3.1)
-- ====================================================================
print("✅ Script HvH V3.1 CARREGADO COM SUCESSO - Todos os truncamentos foram corrigidos!")
print("📋 Controles:")
print("  - Menu: Tecla '-' (Minus)")
print("  - Aimbot: Tecla 'L' (Configurável)")
print("  - Triggerbot: Tecla 'K' (Configurável)")
print("  - ESP: Tecla 'O' (Configurável)")
print("  - Spinbot: Tecla 'P' (Configurável)")
print("  - Mouse Aimbot: M5 (Configurável)")
print("  - Mouse Triggerbot: M4 (Configurável)")
