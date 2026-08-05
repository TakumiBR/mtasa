// Motor Town RP - MDT JavaScript Application

let currentMDTType = null;
let mdtData = {};

// Event Listeners
document.addEventListener('DOMContentLoaded', () => {
    setupEventListeners();
});

function setupEventListeners() {
    // Close button
    document.getElementById('close-btn').addEventListener('click', () => {
        closeMDT();
    });

    // Sidebar navigation
    document.querySelectorAll('.sidebar li').forEach(item => {
        item.addEventListener('click', () => {
            switchTab(item.dataset.tab);
        });
    });

    // Search plate button
    document.getElementById('search-plate-btn').addEventListener('click', () => {
        searchPlate();
    });

    // Enter key for search
    document.getElementById('plate-search').addEventListener('keypress', (e) => {
        if (e.key === 'Enter') searchPlate();
    });

    // New report button
    document.getElementById('new-report-btn').addEventListener('click', () => {
        createNewReport();
    });

    // Listen for NUI messages
    window.addEventListener('message', (event) => {
        const data = event.data;
        handleNuiMessage(data);
    });
}

// Handle messages from Lua
function handleNuiMessage(data) {
    switch(data.action) {
        case 'openMDT':
            openMDT(data);
            break;
        case 'closeMDT':
            closeMDT();
            break;
        case 'updateIncidents':
            updateIncidents(data.incidents);
            break;
        case 'updateXP':
            updateXPDisplay(data);
            break;
        case 'radioTransmit':
            showRadioTransmit(data);
            break;
    }
}

// Open MDT
function openMDT(data) {
    currentMDTType = data.type;
    
    document.getElementById('mdt-container').classList.remove('hidden');
    
    // Set theme
    document.getElementById('app').className = `theme-${data.theme}`;
    
    // Load MDT data
    fetchMDTData();
}

// Close MDT
function closeMDT() {
    document.getElementById('mdt-container').classList.add('hidden');
    
    fetch('/closeMDT', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Fetch MDT data from Lua
function fetchMDTData() {
    fetch('/getMDTData', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    })
    .then(response => response.json())
    .then(data => {
        mdtData = data;
        updateUserInfo(data);
    });
}

// Update user info in header
function updateUserInfo(data) {
    document.getElementById('user-name').innerHTML = `<i class="fas fa-user"></i> ${data.player.name}`;
    document.getElementById('user-job').innerHTML = `<i class="fas fa-briefcase"></i> ${data.player.job}`;
    
    if (data.radio && data.radio.channel) {
        document.getElementById('radio-status').innerHTML = `<i class="fas fa-broadcast-tower"></i> Canal ${data.radio.channel}`;
    }
}

// Switch tabs
function switchTab(tabName) {
    // Remove active class from all tabs and nav items
    document.querySelectorAll('.tab-content').forEach(tab => {
        tab.classList.remove('active');
    });
    document.querySelectorAll('.sidebar li').forEach(item => {
        item.classList.remove('active');
    });
    
    // Add active class to selected
    document.getElementById(`tab-${tabName}`).classList.add('active');
    document.querySelector(`.sidebar li[data-tab="${tabName}"]`).classList.add('active');
}

// Update incidents list
function updateIncidents(incidents) {
    const list = document.getElementById('incidents-list');
    list.innerHTML = '';
    
    incidents.forEach(incident => {
        const card = document.createElement('div');
        card.className = `incident-card priority-${incident.priority}`;
        card.innerHTML = `
            <div class="incident-header">
                <span class="incident-title">${incident.title}</span>
                <span class="incident-status">${incident.status}</span>
            </div>
            <p>${incident.description}</p>
            <small><i class="fas fa-map-marker-alt"></i> ${incident.location}</small>
        `;
        
        card.addEventListener('click', () => {
            takeIncident(incident.id);
        });
        
        list.appendChild(card);
    });
    
    // Update dashboard count
    document.getElementById('active-incidents').textContent = incidents.length;
}

// Search plate
function searchPlate() {
    const plate = document.getElementById('plate-search').value.toUpperCase();
    
    if (!plate) return;
    
    fetch('/searchPlate', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ plate })
    });
}

// Take incident
function takeIncident(incidentId) {
    fetch('/takeIncident', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ incidentId })
    });
}

// Create new report
function createNewReport() {
    // Implement report creation modal
    console.log('Creating new report...');
}

// Update XP display
function updateXPDisplay(data) {
    document.getElementById('current-level').textContent = data.level;
}

// Show radio transmit indicator
function showRadioTransmit(data) {
    const radioDisplay = document.getElementById('radio-display');
    radioDisplay.classList.remove('hidden');
    
    setTimeout(() => {
        radioDisplay.classList.add('hidden');
    }, 2000);
}

// Initialize with demo data (for development)
function initDemoData() {
    const demoIncidents = [
        {
            id: 1,
            title: 'Acidente de Trânsito',
            description: 'Colisão múltipla na rodovia principal',
            location: 'Rodovia Principal, KM 45',
            priority: 'high',
            status: 'Pendente'
        },
        {
            id: 2,
            title: 'Roubo em Andamento',
            description: 'Assalto a loja de conveniência',
            location: 'Centro da Cidade',
            priority: 'high',
            status: 'Em Progresso'
        },
        {
            id: 3,
            title: 'Veículo Abandonado',
            description: 'Carro abandonado obstruindo via',
            location: 'Rua das Flores, 123',
            priority: 'low',
            status: 'Pendente'
        }
    ];
    
    updateIncidents(demoIncidents);
}

// Uncomment for development testing
// initDemoData();

console.log('Motor Town MDT initialized');
