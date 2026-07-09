local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Ear Game",
    LoadingTitle = "Automation by Dazzling",
    LoadingSubtitle = "Ready to Deploy",
    ConfigurationSaving = {
        Enabled = false
    }
})

-- Abas do Painel
local TabCards = Window:CreateTab("Cartões & Portas", nil)
local TabScraps = Window:CreateTab("Itens", nil)
local TabTeleports = Window:CreateTab("Teleportes", nil)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------------
-- SISTEMA DE ANTIVVOID / FLY TEMPORÁRIO
------------------------------------------------------------------------
local flyVelocity, flyGyro

local function ativarFlyTemporario(rootPart)
    if not rootPart then return end
    -- Remove instâncias antigas se houverem
    if flyVelocity then flyVelocity:Destroy() end
    if flyGyro then flyGyro:Destroy() end

    -- Força para segurar a gravidade e estabilizar o corpo no ar
    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Velocity = Vector3.new(0, 0, 0)
    flyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyVelocity.Parent = rootPart

    flyGyro = Instance.new("BodyGyro")
    flyGyro.CFrame = rootPart.CFrame
    flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyGyro.Parent = rootPart
end

local function desativarFlyTemporario()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyGyro then flyGyro:Destroy(); flyGyro = nil end
end

------------------------------------------------------------------------
-- CONFIGURAÇÕES & MAPEAMENTO (CARTÕES)
------------------------------------------------------------------------
local configuracaoPortas = {
    {Porta = "DoorKeyCard",  CartaoNecessario = "Level2KeyCard",  NomeExibicao = "Portão 1 (Nível 2)"},
    {Porta = "DoorKeyCard2", CartaoNecessario = "StorageKeyCard", NomeExibicao = "Portão 2 (Storage)"},
    {Porta = "DoorKeyCard3", CartaoNecessario = "Level3KeyCard",  NomeExibicao = "Portão 3 (Nível 3)"}
}

local nomesNoInventario = {"Level2KeyCard", "StorageKeyCard", "Level3KeyCard", "Card"}

local function equiparCartaoEspecifico(nomeCartao)
    local char = LocalPlayer.Character
    if not char then return false end
    if char:FindFirstChild(nomeCartao) then return true end
    
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local item = backpack and backpack:FindFirstChild(nomeCartao)
    
    if item and char:FindFirstChildOfClass("Humanoid") then
        char:FindFirstChildOfClass("Humanoid"):EquipTool(item)
        task.wait(0.3)
        return true
    end
    return false
end

local function encontrarCardsNoChao()
    local itensEncontrados = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if string.find(v.Name, "Card") and not string.find(v.Name, "Door") then
            if v:IsA("Tool") or v:IsA("BasePart") or v:IsA("Model") then
                local parteFisica = v:FindFirstChildWhichIsA("BasePart") or v
                if parteFisica then
                    table.insert(itensEncontrados, parteFisica)
                end
            end
        end
    end
    return itensEncontrados
end

------------------------------------------------------------------------
-- FUNÇÕES DE AÇÃO DA ABA 1 (CARTÕES)
------------------------------------------------------------------------
local function iniciarColetaCards()
    local char = LocalPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local cardsNoChao = encontrarCardsNoChao()
    if #cardsNoChao == 0 then
        Rayfield:Notify({Name = "Info", Content = "Nenhum 'Card' foi encontrado no chão.", Duration = 3})
        return
    end

    local posicaoOriginal = rootPart.CFrame
    ativarFlyTemporario(rootPart) -- Ativa o Fly de segurança antes do loop

    for i, itemFisico in ipairs(cardsNoChao) do
        local posicaoItem = itemFisico:IsA("BasePart") and itemFisico.CFrame or itemFisico:GetPivot()
        rootPart.CFrame = posicaoItem + Vector3.new(0, 2, 0)
        task.wait(0.8)
        
        local prompt = itemFisico.Parent:FindFirstChildWhichIsA("ProximityPrompt") or itemFisico:FindFirstChildWhichIsA("ProximityPrompt")
        if prompt then
            fireproximityprompt(prompt)
            task.wait(0.5)
        end
    end

    task.wait(0.5)
    rootPart.CFrame = posicaoOriginal
    desativarFlyTemporario() -- Devolve o controle normal ao jogador
end

local function abrirTodasAsPortas()
    local char = LocalPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local posicaoOriginal = rootPart.CFrame
    ativarFlyTemporario(rootPart) -- Segurança extra contra quedas nos portões

    for _, config in ipairs(configuracaoPortas) do
        local pastaPorta = Workspace:FindFirstChild(config.Porta)
        if pastaPorta and equiparCartaoEspecifico(config.CartaoNecessario) then
            local alvoInteracao = pastaPorta:FindFirstChild("Acess") or pastaPorta:FindFirstChild("Casca") or pastaPorta:FindFirstChild("Door1") or pastaPorta:FindFirstChildWhichIsA("BasePart")
            if alvoInteracao then
                rootPart.CFrame = alvoInteracao:GetPivot()
                task.wait(0.5)
                equiparCartaoEspecifico(config.CartaoNecessario)
                task.wait(0.2)
                
                local promptPorta = pastaPorta:FindFirstChildWhichIsA("ProximityPrompt", true)
                if promptPorta then
                    fireproximityprompt(promptPorta)
                    task.wait(0.5)
                end
            end
        end
    end
    rootPart.CFrame = posicaoOriginal
    desativarFlyTemporario()
end

------------------------------------------------------------------------
-- LÓGICA E FUNÇÕES DA ABA 2 (SCRAPS)
------------------------------------------------------------------------
local function iniciarColetaScraps()
    local char = LocalPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        Rayfield:Notify({Name = "Erro", Content = "Seu personagem não está carregado.", Duration = 3})
        return
    end

    local pastaScraps = Workspace:FindFirstChild("Scraps")
    if not pastaScraps then
        Rayfield:Notify({Name = "Erro", Content = "Pasta 'Scraps' não encontrada no Workspace.", Duration = 3})
        return
    end

    local itensFiltrados = {}
    for _, v in pairs(pastaScraps:GetChildren()) do
        if v:IsA("Tool") or v:IsA("BasePart") or v:IsA("Model") then
            if not itensFiltrados[v.Name] then
                local parteAlvo = v:FindFirstChildWhichIsA("BasePart") or v
                if parteAlvo then
                    itensFiltrados[v.Name] = {Instancia = v, ParteFisica = parteAlvo}
                end
            end
        end
    end

    local listaParaColeta = {}
    for nome, dados in pairs(itensFiltrados) do
        table.insert(listaParaColeta, dados)
    end

    if #listaParaColeta == 0 then
        Rayfield:Notify({Name = "Scraps", Content = "Nenhum scrap disponível para coleta.", Duration = 3})
        return
    end

    local posicaoOriginal = rootPart.CFrame
    Rayfield:Notify({Name = "Scraps", Content = "Calculado: " .. #listaParaColeta .. " tipos únicos detectados. Ativando Fly...", Duration = 3})
    task.wait(0.5)

    ativarFlyTemporario(rootPart) -- Ativa o Fly para não cair no Void durante os teletransportes dos scraps

    for _, dado in ipairs(listaParaColeta) do
        local nomeItem = dado.Instancia.Name
        Rayfield:Notify({Name = "Coletando Scrap", Content = "Buscando: " .. nomeItem, Duration = 1.5})
        
        local posicaoItem = dado.ParteFisica:IsA("BasePart") and dado.ParteFisica.CFrame or dado.ParteFisica:GetPivot()
        rootPart.CFrame = posicaoItem + Vector3.new(0, 1.5, 0)
        task.wait(0.6)
        
        local prompt = dado.Instancia:FindFirstChildWhichIsA("ProximityPrompt", true) or dado.Instancia.Parent:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            fireproximityprompt(prompt)
            task.wait(0.4)
        end
    end

    rootPart.CFrame = posicaoOriginal
    desativarFlyTemporario() -- Desativa o Fly após retornar com segurança
    Rayfield:Notify({Name = "Scraps", Content = "Coleta finalizada! Posição restaurada.", Duration = 4})
end

------------------------------------------------------------------------
-- CRIAÇÃO DOS BOTÕES NO PAINEL VISUAL
------------------------------------------------------------------------
TabCards:CreateButton({
   Name = "1. Coletar todos os Cards",
   Callback = function()
       pcall(iniciarColetaCards)
   end,
})

TabCards:CreateButton({
   Name = "2. Equipar Cartões e Abrir Portas",
   Callback = function()
       pcall(abrirTodasAsPortas)
   end,
})

TabScraps:CreateButton({
   Name = "Coletar todos os Itens",
   Callback = function()
       pcall(iniciarColetaScraps)
   end,
})

------------------------------------------------------------------------
-- ABA 3: TELEPORTES MANUAIS (1 Opção por vez)
------------------------------------------------------------------------
TabTeleports:CreateSection("Teleportar para Portões")

for _, config in ipairs(configuracaoPortas) do
    TabTeleports:CreateButton({
        Name = "Ir até: " .. config.NomeExibicao,
        Callback = function()
            local char = LocalPlayer.Character
            local rootPart = char and char:FindFirstChild("HumanoidRootPart")
            local pastaPorta = Workspace:FindFirstChild(config.Porta)
            
            if rootPart and pastaPorta then
                local alvo = pastaPorta:FindFirstChild("Acess") or pastaPorta:FindFirstChild("Casca") or pastaPorta:FindFirstChildWhichIsA("BasePart") or pastaPorta
                rootPart.CFrame = alvo:GetPivot()
                Rayfield:Notify({Name = "Teleporte", Content = "Teleportado para " .. config.NomeExibicao, Duration = 2})
            else
                Rayfield:Notify({Name = "Erro", Content = "Não foi possível teleportar para este portão.", Duration = 2})
            end
        end
    })
end

TabTeleports:CreateSection("Teleportar para Cards Soltos")

TabTeleports:CreateButton({
    Name = "Ir até o próximo Card",
    Callback = function()
        local char = LocalPlayer.Character
        local rootPart = char and char:FindFirstChild("HumanoidRootPart")
        
        if rootPart then
            local cards = encontrarCardsNoChao()
            if #cards > 0 then
                rootPart.CFrame = cards[1]:GetPivot() + Vector3.new(0, 1.5, 0)
                Rayfield:Notify({Name = "Teleporte", Content = "Teleportado para o Card com sucesso!", Duration = 2})
            else
                Rayfield:Notify({Name = "Info", Content = "Nenhum cartão solto foi achado no chão atualmente.", Duration = 2})
            end
        end
    end
})
