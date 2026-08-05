Config = {}

-- FRAMEWORK E BANCO DE DADOS
Config.Framework = 'QBCore' -- QBCore, ESX, QBOX
Config.Database = 'oxmysql'

-- UI E DESIGN
Config.UI = {
    Theme = 'dark', -- dark, light
    PrimaryColor = '#00b4d8',
    SecondaryColor = '#0077b6',
    Font = 'Inter',
    AnimationSpeed = 300 -- ms
}

-- EMPREGOS E DEPARTAMENTOS
Config.Jobs = {
    Police = { 'police', 'sheriff' },
    EMS = { 'ambulance', 'ems' },
    Fire = { 'fire', 'firefighter' },
    Mechanic = { 'mechanic' },
    DOT = { 'dot' }
}

-- SISTEMA DE XP
Config.XP = {
    XPPerKM = 10, -- XP por km dirigido
    ManualMultiplier = 2.0, -- Bônus por direção manual
    AutoPilotMultiplier = 0.5, -- Redutor no piloto automático
    LevelUpXP = 100 -- XP necessário para subir de nível
}

-- BLIPS DOS JOGADORES
Config.Blips = {
    Enable = true,
    UpdateInterval = 5000,
    MaxDistance = 1000,
    ShowCivilians = true,
    ShowDistance = true,
    Colors = {
        ['police'] = 38, -- Azul
        ['fire'] = 1, -- Vermelho
        ['ems'] = 2, -- Verde
        ['mechanic'] = 5, -- Amarelo
        ['civilian'] = 0 -- Branco
    }
}

-- SISTEMA DE RÁDIO
Config.Radio = {
    Enable = true,
    DefaultRange = 20,
    CallsignFormat = {
        ['police'] = '10-%d',
        ['fire'] = 'B-%d',
        ['ems'] = 'E-%d'
    },
    EmergencyChannel = 911,
    SoundEffects = true,
    TalkKey = 'T' -- Tecla para falar no rádio
}

-- EMPRESAS E MOTORISTAS IA
Config.Companies = {
    MinLevel = 10,
    Cost = 100000,
    AI_Drivers = {
        Max = 5,
        Salary = 500,
        Efficiency = {
            ['Level 1'] = 0.5,
            ['Level 5'] = 1.0,
            ['Level 10'] = 1.5
        }
    },
    PassiveIncomeInterval = 3600
}

-- CONTRATOS
Config.Contracts = {
    MinLevel = 3,
    RewardMultiplier = 1.5,
    TimeLimit = {
        ['Easy'] = 60,
        ['Medium'] = 120,
        ['Hard'] = 240
    },
    PenaltyDelay = 0.7
}

-- SISTEMA DE VOZ
Config.Voice = {
    ProximityRange = 20,
    RadioEffect = true,
    EmergencyChannel = 911,
    DefaultChannels = {
        ['police'] = 100,
        ['ems'] = 200,
        ['fire'] = 300,
        ['mechanic'] = 400
    }
}

-- PROPRIEDADES E VEÍCULOS
Config.Vehicles = {
    MaxVehicles = 10,
    InsuranceCost = 500,
    TuningUnlockLevel = 5,
    GarageZones = {
        vector3(-1034.5, -2735.6, 12.8),
        vector3(215.7, -807.6, 30.5)
    }
}

Config.Properties = {
    MinPrice = 50000,
    MaxPrice = 500000,
    RentPrice = 1000,
    BuyableHouses = {
        { pos = vector3(-1024.5, -2745.6, 12.8), price = 50000 },
        { pos = vector3(-1044.5, -2735.6, 12.8), price = 75000 }
    }
}

-- PONTOS DE SPAWN E ZONAS DE TRABALHO
Config.SpawnLocations = {
    ['Default'] = vector3(-1034.5, -2735.6, 12.8)
}

Config.JobZones = {
    ['Police_Station'] = {
        Pos = vector3(440.2, -1016.4, 28.7),
        Radius = 3.0,
        Label = "Delegacia de Polícia",
        Job = "police"
    },
    ['Fire_Station'] = {
        Pos = vector3(743.2, -1478.3, 26.6),
        Radius = 3.0,
        Label = "Quartel dos Bombeiros",
        Job = "fire"
    },
    ['EMS_Station'] = {
        Pos = vector3(289.1, -1432.7, 29.8),
        Radius = 3.0,
        Label = "Hospital Central",
        Job = "ems"
    },
    ['Mechanic_Shop'] = {
        Pos = vector3(1108.5, -1986.7, 30.0),
        Radius = 3.0,
        Label = "Oficina Mecânica",
        Job = "mechanic"
    },
    ['Trucker_Depot'] = {
        Pos = vector3(1138.5, -1984.7, 30.0),
        Radius = 3.0,
        Label = "Depósito de Cargas",
        Job = "trucker"
    },
    ['Garbage_Depot'] = {
        Pos = vector3(-1318.4, -1675.0, 10.4),
        Radius = 3.0,
        Label = "Central de Resíduos",
        Job = "garbage"
    }
}

-- COMANDOS E TECLAS
Config.Commands = {
    OpenMDT = 'mdt',
    OpenRadar = 'radar',
    Radio = 'radio',
    Callsign = 'callsign',
    CallEmergency = 'chamar',
    SpawnVehicle = 'veh',
    Garage = 'garagem'
}

-- RETORNAR CONFIG
return Config
