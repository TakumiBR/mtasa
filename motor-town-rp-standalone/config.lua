Config = {}

-- ============================================
-- FRAMEWORK E BANCO DE DADOS (STANDALONE)
-- ============================================
Config.Framework = 'standalone' -- standalone (apenas oxmysql, ox_lib, ox_inventory)
Config.Database = 'oxmysql'

-- ============================================
-- UI E DESIGN
-- ============================================
Config.UI = {
    Theme = 'dark', -- dark, light
    PrimaryColor = '#00b4d8',
    SecondaryColor = '#0077b6',
    Font = 'Inter',
    AnimationSpeed = 300, -- ms
    Locale = 'pt-BR'
}

-- ============================================
-- EMPREGOS E DEPARTAMENTOS
-- ============================================
Config.Jobs = {
    Police = { 'police', 'sheriff' },
    EMS = { 'ambulance', 'ems' },
    Fire = { 'fire', 'firefighter' },
    Mechanic = { 'mechanic' },
    Trucker = { 'trucker' },
    Taxi = { 'taxi' },
    Pizza = { 'pizza' },
    Garbage = { 'garbage', 'dot' }
}

-- Lista completa de empregos disponíveis
Config.AllJobs = {
    'police', 'sheriff', 'ems', 'ambulance', 'fire', 'firefighter',
    'mechanic', 'trucker', 'taxi', 'pizza', 'garbage', 'dot'
}

-- ============================================
-- SISTEMA DE XP
-- ============================================
Config.XP = {
    XPPerKM = 10, -- XP por km dirigido
    ManualMultiplier = 2.0, -- Bônus por direção manual
    AutoPilotMultiplier = 0.5, -- Redutor no piloto automático
    BaseLevelUpXP = 100, -- XP base necessário para subir de nível
    MaxLevel = 100,
    -- Fórmula: level = floor(sqrt(xp / 10)) + 1
    XPTable = {
        [1] = 0,
        [2] = 30,
        [3] = 80,
        [4] = 150,
        [5] = 240,
        [10] = 990,
        [20] = 3990,
        [30] = 8990,
        [40] = 15990,
        [50] = 24990,
        [60] = 35990,
        [70] = 48990,
        [80] = 63990,
        [90] = 80990,
        [100] = 99990
    },
    GroupShareRange = 50.0, -- metros para compartilhar XP em grupo
    GroupSharePercentage = 0.25 -- 25% de XP compartilhado com grupo
}

-- ============================================
-- BLIPS DOS JOGADORES
-- ============================================
Config.Blips = {
    Enable = true,
    UpdateInterval = 5000, -- ms
    MaxDistance = 1000, -- metros
    ShowCivilians = true,
    ShowDistance = true,
    Colors = {
        ['police'] = 38, -- Azul
        ['sheriff'] = 38,
        ['fire'] = 1, -- Vermelho
        ['firefighter'] = 1,
        ['ems'] = 2, -- Verde
        ['ambulance'] = 2,
        ['mechanic'] = 5, -- Amarelo
        ['trucker'] = 6, -- Laranja
        ['taxi'] = 81, -- Cyan
        ['pizza'] = 7, -- Light Pink
        ['garbage'] = 24, -- Light Green
        ['dot'] = 24,
        ['civilian'] = 0 -- Branco
    },
    Sprite = 1, -- Tipo de sprite do blip
    Scale = 0.7,
    Alpha = 200
}

-- ============================================
-- SISTEMA DE RÁDIO
-- ============================================
Config.Radio = {
    Enable = true,
    DefaultRange = 20, -- metros
    MaxRange = 100, -- metros máximos
    CallsignFormat = {
        ['police'] = '10-%d',
        ['sheriff'] = 'S-%d',
        ['fire'] = 'B-%d',
        ['firefighter'] = 'B-%d',
        ['ems'] = 'E-%d',
        ['ambulance'] = 'E-%d'
    },
    EmergencyChannel = 911,
    SoundEffects = true,
    TalkKey = 'T', -- Tecla para falar no rádio
    StaticNoise = 0.15, -- Volume da estática
    ChannelRange = { -- Alcance por tipo de canal
        ['normal'] = 20,
        ['emergency'] = 50,
        ['company'] = 30
    },
    DefaultChannels = {
        ['police'] = 100,
        ['ems'] = 200,
        ['fire'] = 300,
        ['mechanic'] = 400,
        ['trucker'] = 500,
        ['taxi'] = 600
    }
}

-- ============================================
-- EMPRESAS E MOTORISTAS IA
-- ============================================
Config.Companies = {
    MinLevel = 10,
    Cost = 100000,
    Types = {
        ['transport'] = { name = 'Transportadora', multiplier = 1.0 },
        ['bus'] = { name = 'Empresa de Ônibus', multiplier = 1.2 },
        ['mechanic'] = { name = 'Oficina Mecânica', multiplier = 1.1 },
        ['taxi'] = { name = 'Empresa de Táxi', multiplier = 1.0 },
        ['trash'] = { name = 'Coleta de Lixo', multiplier = 0.9 }
    },
    AI_Drivers = {
        Max = 5,
        Salary = 500, -- por semana (tempo do servidor)
        Efficiency = {
            [1] = 0.5,
            [5] = 1.0,
            [10] = 1.5
        }
    },
    PassiveIncomeInterval = 3600, -- segundos (1 hora)
    BaseIncome = 1000, -- renda base por ciclo
    UpgradeCosts = {
        ['driver_slot'] = 25000,
        ['income_boost'] = 50000
    }
}

-- ============================================
-- CONTRATOS
-- ============================================
Config.Contracts = {
    MinLevel = 3,
    RewardMultiplier = 1.5, -- 50% a mais que missões normais
    TimeLimit = {
        ['Easy'] = 60, -- minutos
        ['Medium'] = 120,
        ['Hard'] = 240
    },
    PenaltyDelay = 0.7, -- 30% de redução na recompensa por atraso
    EarlyBonus = 1.2, -- 20% de bônus por conclusão antecipada
    Types = {
        ['delivery'] = { name = 'Entrega', xpMult = 1.0 },
        ['transport'] = { name = 'Transporte', xpMult = 1.2 },
        ['rescue'] = { name = 'Resgate', xpMult = 1.3 },
        ['construction'] = { name = 'Construção', xpMult = 1.1 }
    },
    MaxGroupSize = 4
}

-- ============================================
-- SISTEMA DE VOZ
-- ============================================
Config.Voice = {
    ProximityRange = 20, -- metros
    RadioEffect = true,
    EmergencyChannel = 911,
    DefaultChannels = {
        ['police'] = 100,
        ['ems'] = 200,
        ['fire'] = 300,
        ['mechanic'] = 400
    },
    AudioQuality = 'high', -- low, medium, high
    NoiseSuppression = true
}

-- ============================================
-- PROPRIEDADES E VEÍCULOS
-- ============================================
Config.Vehicles = {
    MaxVehicles = 10,
    InsuranceCost = 500, -- por semana
    TuningUnlockLevel = 5,
    ImpoundFee = 250,
    FuelPrice = 1.5, -- preço por litro
    GarageZones = {
        vector3(-1034.5, -2735.6, 12.8),
        vector3(215.7, -807.6, 30.5)
    },
    SpawnPoints = {
        vector3(-1030.5, -2730.6, 12.8),
        vector3(220.7, -800.6, 30.5)
    }
}

Config.Properties = {
    MinPrice = 50000,
    MaxPrice = 500000,
    RentPrice = 1000, -- por dia
    TaxRate = 0.05, -- 5% de imposto semanal
    BuyableHouses = {
        { id = 1, pos = vector3(-1024.5, -2745.6, 12.8), price = 50000, label = 'Casa Popular' },
        { id = 2, pos = vector3(-1044.5, -2735.6, 12.8), price = 75000, label = 'Casa Média' },
        { id = 3, pos = vector3(-1064.5, -2725.6, 12.8), price = 150000, label = 'Casa de Luxo' },
        { id = 4, pos = vector3(-1084.5, -2715.6, 12.8), price = 350000, label = 'Mansão' }
    },
    InteriorCoords = {
        [1] = vector3(-1024.5, -2745.6, 50.8),
        [2] = vector3(-1044.5, -2735.6, 50.8),
        [3] = vector3(-1064.5, -2725.6, 50.8),
        [4] = vector3(-1084.5, -2715.6, 50.8)
    }
}

-- ============================================
-- PONTOS DE SPAWN E ZONAS DE TRABALHO
-- ============================================
Config.SpawnLocations = {
    ['Default'] = vector3(-1034.5, -2735.6, 12.8), -- Centro de Empregos
    ['Police'] = vector3(440.2, -1016.4, 28.7),
    ['Sheriff'] = vector3(1856.3, 3672.1, 34.2),
    ['EMS'] = vector3(289.1, -1432.7, 29.8),
    ['Fire'] = vector3(743.2, -1478.3, 26.6),
    ['Mechanic'] = vector3(1108.5, -1986.7, 30.0),
    ['Trucker'] = vector3(1138.5, -1984.7, 30.0),
    ['Taxi'] = vector3(-1034.5, -2735.6, 12.8),
    ['Pizza'] = vector3(269.3, -1320.5, 29.8),
    ['Garbage'] = vector3(-1318.4, -1675.0, 10.4)
}

Config.JobZones = {
    ['Police_Station'] = {
        Pos = vector3(440.2, -1016.4, 28.7),
        Radius = 3.0,
        Label = "Delegacia de Polícia",
        Job = "police",
        Type = 'station'
    },
    ['Sheriff_Station'] = {
        Pos = vector3(1856.3, 3672.1, 34.2),
        Radius = 3.0,
        Label = "Departamento do Xerife",
        Job = "sheriff",
        Type = 'station'
    },
    ['Fire_Station'] = {
        Pos = vector3(743.2, -1478.3, 26.6),
        Radius = 3.0,
        Label = "Quartel dos Bombeiros",
        Job = "fire",
        Type = 'station'
    },
    ['EMS_Station'] = {
        Pos = vector3(289.1, -1432.7, 29.8),
        Radius = 3.0,
        Label = "Hospital Central",
        Job = "ems",
        Type = 'station'
    },
    ['Mechanic_Shop'] = {
        Pos = vector3(1108.5, -1986.7, 30.0),
        Radius = 3.0,
        Label = "Oficina Mecânica",
        Job = "mechanic",
        Type = 'shop'
    },
    ['Trucker_Depot'] = {
        Pos = vector3(1138.5, -1984.7, 30.0),
        Radius = 3.0,
        Label = "Depósito de Cargas",
        Job = "trucker",
        Type = 'depot'
    },
    ['Taxi_Stand'] = {
        Pos = vector3(-1034.5, -2735.6, 12.8),
        Radius = 3.0,
        Label = "Ponto de Táxi",
        Job = "taxi",
        Type = 'stand'
    },
    ['Pizza_Shop'] = {
        Pos = vector3(269.3, -1320.5, 29.8),
        Radius = 3.0,
        Label = "Pizzaria",
        Job = "pizza",
        Type = 'shop'
    },
    ['Garbage_Depot'] = {
        Pos = vector3(-1318.4, -1675.0, 10.4),
        Radius = 3.0,
        Label = "Central de Resíduos",
        Job = "garbage",
        Type = 'depot'
    }
}

-- ============================================
-- INCIDENTES/OCORRÊNCIAS
-- ============================================
Config.Incidents = {
    Enable = true,
    MaxActive = 20,
    DespawnTime = 600, -- segundos até despawnar se não aceito
    NPCGeneration = {
        Enabled = true,
        Interval = 120, -- segundos entre gerações
        MaxPerType = 5
    },
    Types = {
        ['accident'] = { 
            name = 'Acidente de Trânsito', 
            services = { 'police', 'ems', 'mechanic' },
            reward = { min = 500, max = 1500 },
            xp = { min = 100, max = 300 }
        },
        ['fire'] = { 
            name = 'Incêndio', 
            services = { 'fire' },
            reward = { min = 400, max = 1200 },
            xp = { min = 80, max = 250 }
        },
        ['crime'] = { 
            name = 'Crime em Andamento', 
            services = { 'police' },
            reward = { min = 600, max = 2000 },
            xp = { min = 150, max = 400 }
        },
        ['breakdown'] = { 
            name = 'Veículo Quebrado', 
            services = { 'mechanic' },
            reward = { min = 200, max = 600 },
            xp = { min = 50, max = 150 }
        },
        ['medical'] = { 
            name = 'Emergência Médica', 
            services = { 'ems' },
            reward = { min = 300, max = 800 },
            xp = { min = 75, max = 200 }
        },
        ['trash'] = { 
            name = 'Coleta de Lixo', 
            services = { 'garbage' },
            reward = { min = 150, max = 400 },
            xp = { min = 40, max = 100 }
        }
    },
    PriorityColors = {
        ['low'] = { r = 0, g = 255, b = 0 }, -- Verde
        ['medium'] = { r = 255, g = 255, b = 0 }, -- Amarelo
        ['high'] = { r = 255, g = 165, b = 0 }, -- Laranja
        ['critical'] = { r = 255, g = 0, b = 0 } -- Vermelho
    }
}

-- ============================================
-- COMANDOS E TECLAS
-- ============================================
Config.Commands = {
    OpenMDT = 'mdt',
    OpenRadar = 'radar',
    Radio = 'radio',
    RadioOff = 'radiooff',
    Callsign = 'callsign',
    CallEmergency = 'chamar',
    SpawnVehicle = 'veh',
    Garage = 'garagem',
    Duty = 'duty',
    Company = 'empresa',
    Contract = 'contrato',
    Fine = 'multa',
    Report = 'relatorio',
    ToggleBlips = 'blips',
    Help = 'ajuda'
}

Config.Keys = {
    OpenMDT = 'F6',
    RadioTalk = 'T',
    Interact = 'E',
    Sprint = 'SHIFT',
    Crouch = 'CONTROL'
}

-- ============================================
-- NOTIFICAÇÕES
-- ============================================
Config.Notifications = {
    Style = 'ox_lib', -- ox_lib, default
    Duration = 5000, -- ms
    Position = 'top-right', -- top-right, bottom-right, top-left, bottom-left
    Sounds = {
        ['incident'] = true,
        ['message'] = true,
        ['alert'] = true
    }
}

-- ============================================
-- TUTORIAL
-- ============================================
Config.Tutorial = {
    Enable = true,
    ShowOnFirstJoin = true,
    Steps = {
        { title = 'Bem-vindo!', desc = 'Bem-vindo ao Motor Town RP!' },
        { title = 'Escolha seu Emprego', desc = 'Visite as estações de emprego para começar sua carreira.' },
        { title = 'Sistema de XP', desc = 'Complete tarefas para ganhar XP e subir de nível.' },
        { title = 'MDT', desc = 'Pressione F6 para abrir o MDT e ver ocorrências.' },
        { title = 'Rádio PX', desc = 'Use a tecla T para falar no rádio do seu departamento.' },
        { title = 'Empresas', desc = 'No nível 10, você pode comprar sua própria empresa!' }
    }
}

-- ============================================
-- ADMINISTRAÇÃO
-- ============================================
Config.Admin = {
    AllowedGroups = { 'admin', 'mod', 'god' },
    LogActions = true,
    LogFile = 'motortown_admin.log'
}

-- ============================================
-- LOCAIS DE INTERESSE (Para ocorrências NPCs)
-- ============================================
Config.InterestPoints = {
    vector3(440.2, -1016.4, 28.7), -- Delegacia
    vector3(289.1, -1432.7, 29.8), -- Hospital
    vector3(743.2, -1478.3, 26.6), -- Bombeiros
    vector3(1108.5, -1986.7, 30.0), -- Mecânico
    vector3(-1034.5, -2735.6, 12.8), -- Centro
    vector3(269.3, -1320.5, 29.8), -- Pizzaria
    vector3(-1318.4, -1675.0, 10.4), -- Lixo
    vector3(1138.5, -1984.7, 30.0), -- Caminhoneiro
    vector3(1856.3, 3672.1, 34.2), -- Xerife
    vector3(-100.0, -1000.0, 30.0), -- Área Industrial
    vector3(1000.0, -1000.0, 30.0), -- Porto
    vector3(0.0, 0.0, 30.0) -- Centro da Cidade
}

-- ============================================
-- RETORNAR CONFIG
-- ============================================
return Config
