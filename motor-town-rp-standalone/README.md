# Motor Town RP - Standalone

Framework de Roleplay completo para FiveM, utilizando apenas **oxmysql**, **ox_lib** e **ox_inventory**.

## 📋 Requisitos

- [oxmysql](https://github.com/overextended/oxmysql)
- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_inventory](https://github.com/overextended/ox_inventory)
- [pma-voice](https://github.com/AvarianKnight/pma-voice) (para sistema de rádio)

## 🚀 Instalação

### 1. Clone ou baixe o recurso
```bash
cd resources
git clone <repository-url> motor-town-rp-standalone
```

### 2. Execute o script SQL
No seu servidor MySQL/MariaDB:
```bash
mysql -u seu_usuario -p seu_banco < motor-town-rp-standalone/sql/schema.sql
```

Ou execute manualmente através do phpMyAdmin ou similar.

### 3. Adicione ao server.cfg
```cfg
ensure oxmysql
ensure ox_lib
ensure ox_inventory
ensure pma-voice
ensure motor-town-rp-standalone
```

## 🎮 Comandos Disponíveis

### Gerais
- `/mdt` - Abrir MDT (Mobile Data Terminal)
- `/duty` - Entrar/Sair de serviço
- `/radio [frequência]` - Configurar rádio PX
- `/radio off` - Desligar rádio
- `/callsign [nome]` - Definir callsign
- `/chamar [serviço] [motivo]` - Chamar emergência
- `/empresa` - Gerenciar empresa
- `/contrato` - Ver contratos
- `/garagem` - Gerenciar veículos
- `/propriedade` - Gerenciar imóveis
- `/blips [filtro]` - Configurar blips

### Emergência
- `/911` - Canal de emergência
- `/chamar police [motivo]` - Chamar polícia
- `/chamar fire [motivo]` - Chamar bombeiros
- `/chamar ems [motivo]` - Chamar EMS
- `/chamar mechanic [motivo]` - Chamar mecânico

## 💼 Empregos Disponíveis

- **Polícia** (police, sheriff)
- **Bombeiros** (fire, firefighter)
- **EMS** (ems, ambulance)
- **Mecânico** (mechanic)
- **Caminhoneiro** (trucker)
- **Taxista** (taxi)
- **Entregador de Pizza** (pizza)
- **Lixeiro** (garbage, dot)

## 🏢 Sistema de Empresas

- Compre sua própria empresa no nível 10
- Contrate motoristas IA
- Ganhe renda passiva
- Tipos: Transportadora, Ônibus, Mecânica, Táxi, Lixo

## 📊 Sistema de XP

- Ganhe XP dirigindo veículos do seu emprego
- Bônus por direção manual (2x)
- Penalidade no piloto automático (0.5x)
- 100 níveis disponíveis
- Compartilhamento de XP em grupo

## 🚗 Veículos e Propriedades

- Sistema de garagem completo
- Seguro de veículos
- Tuning desbloqueável no nível 5
- Compra de casas e propriedades
- Armazenamento via ox_inventory

## 🎯 Características Principais

✅ **Standalone** - Sem dependências de frameworks como ESX ou QB  
✅ **Otimizado** - Uso eficiente de recursos  
✅ **Configurável** - Tudo no config.lua  
✅ **MDT Integrado** - Sistema completo de ocorrências  
✅ **Rádio PX** - Integração com pma-voice  
✅ **Empresas** - Sistema de negócios com IA  
✅ **Contratos** - Missões de longo prazo  
✅ **XP e Níveis** - Progressão de carreira  

## 🔧 Configuração

Edite `config.lua` para personalizar:
- Valores de XP e recompensas
- Preços de veículos e propriedades
- Zonas de trabalho
- Canais de rádio padrão
- Temas da UI

## 📁 Estrutura de Arquivos

```
motor-town-rp-standalone/
├── client/           # Scripts client-side
├── server/           # Scripts server-side
├── html/             # Interface NUI (MDT)
├── sql/              # Script do banco de dados
├── config.lua        # Configurações principais
└── fxmanifest.lua    # Manifesto do recurso
```

## 🐛 Problemas Conhecidos

- Algumas funções de veículos requerem integração adicional
- Sistema de combustível é placeholder (integrar com seu script)
- NPCs de missões ainda em desenvolvimento

## 🤝 Contribuição

Sinta-se à vontade para reportar bugs ou sugerir melhorias!

## 📄 Licença

MIT License - Use livremente em seu servidor!

---

**Motor Town RP Standalone** - Criado para a comunidade brasileira de FiveM! 🇧🇷
