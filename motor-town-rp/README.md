# Motor Town RP - Framework Completa para FiveM

Uma framework completa inspirada no jogo **Motor Town: Behind The Wheel**, trazendo liberdade e variedade de empregos para seu servidor FiveM.

## 🚀 Funcionalidades Principais

### Sistema de Empregos
- **Civis**: Caminhoneiro, Taxista, Entregador de Pizza, Coletor de Lixo
- **Serviços**: Mecânico/Reboque
- **Emergência**: Policial, Bombeiro, EMS

### Sistema de XP e Progressão
- Níveis de 1 a 100 por emprego
- Bônus por direção manual (2x XP)
- Redutor no piloto automático (0.5x XP)
- Desbloqueio de veículos e melhorias por nível

### MDT (Mobile Data Terminal)
- Interface moderna com React/Tailwind CSS
- MDTs especializados por departamento
- Consulta de placas e histórico
- Gerenciamento de ocorrências em tempo real

### Sistema de Rádio PX
- Canais de frequência (1-9999)
- Callsigns obrigatórios para emergência
- Efeitos sonoros de estática
- Integração com pma-voice

### Blips no Mapa
- Todos os jogadores visíveis no mapa
- Cores por emprego (Polícia=Azul, Bombeiros=Vermelho, etc.)
- Filtros personalizáveis

### Sistema de Empresas
- Compra de empresas (nível 10+)
- Motoristas de IA para renda passiva
- Expansão de frota

### Contratos e Missões
- Missões de longo prazo
- Recompensas especiais
- Trabalho em grupo

### Propriedades e Veículos
- Compra de casas e garagens
- Sistema de aluguel
- Tuning de veículos
- Seguro veicular

## 📋 Requisitos

### Dependências Obrigatórias
- oxmysql
- ox_lib
- pma-voice (sistema de rádio)

### Frameworks Suportados
- QBCore
- ESX
- QBOX

### Inventários Suportados
- ox_inventory
- qb-inventory

## 📁 Estrutura de Arquivos

```
motor-town-rp/
├── client/           # Scripts do cliente
│   ├── main.lua      # Principal
│   ├── jobs.lua      # Sistema de empregos
│   ├── xp.lua        # Sistema de XP
│   ├── blips.lua     # Blips dos jogadores
│   ├── radio.lua     # Sistema de rádio
│   ├── mdt.lua       # MDT
│   ├── companies.lua # Empresas
│   ├── contracts.lua # Contratos
│   ├── properties.lua# Propriedades
│   ├── vehicles.lua  # Veículos
│   └── zones.lua     # Zonas de interação
├── server/           # Scripts do servidor
│   ├── main.lua      # Principal
│   └── ...           # Outros módulos
├── html/             # Interface NUI
│   ├── index.html
│   ├── style.css
│   └── app.js
├── config.lua        # Configuração central
└── fxmanifest.lua    # Manifesto do recurso
```

## ⚙️ Instalação

1. **Clone ou extraia** a pasta `motor-town-rp` para sua pasta `resources`

2. **Adicione ao server.cfg**:
```cfg
ensure motor-town-rp
```

3. **Configure o banco de dados** (oxmysql já deve estar configurado)

4. **Ajuste o config.lua** conforme necessário:
```lua
Config.Framework = 'QBCore' -- ou 'ESX' ou 'QBOX'
Config.UI.Theme = 'dark' -- ou 'light'
Config.Blips.Enable = true
Config.Radio.Enable = true
```

## 🎮 Comandos Disponíveis

| Comando | Descrição |
|---------|-----------|
| `/mdt` | Abre o MDT |
| `/radio [canal]` | Entra/sai do canal de rádio |
| `/callsign [nome]` | Define seu callsign |
| `/chamar [serviço] [motivo]` | Chama emergência |
| `/missao [tipo]` | Inicia missão de emprego |
| `/onduty` | Entra/Sai de serviço |
| `/comprarempresa [tipo]` | Compra empresa |
| `/casas` | Lista propriedades disponíveis |
| `/garagem` | Acessa garagem pessoal |

## 🔧 Configuração

O arquivo `config.lua` contém todas as configurações principais:

- Framework e banco de dados
- UI e temas
- Empregos e departamentos
- Sistema de XP
- Blips e cores
- Rádio e canais
- Empresas e motoristas IA
- Contratos e recompensas
- Propriedades e veículos
- Zonas de spawn e trabalho

## 🎨 Personalização da UI

A interface é desenvolvida com HTML/CSS/JS puro e pode ser facilmente personalizada:

- Cores primárias e secundárias no `config.lua`
- Temas claro/escuro
- Fontes e animações

## 📞 Suporte

Para suporte e atualizações, consulte a documentação completa ou entre em contato com a equipe de desenvolvimento.

## 📄 Licença

Este projeto é distribuído sob licença MIT. Sinta-se livre para modificar e distribuir.

---

**Motor Town RP** - Criado para trazer a experiência definitiva de RolePlay de empregos ao FiveM!
