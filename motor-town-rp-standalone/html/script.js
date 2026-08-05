// Motor Town RP - MDT JavaScript

let currentTab = 'dashboard';
let incidentsData = [];
let theme = 'dark';

// Initialize
document.addEventListener('DOMContentLoaded', () => {
    setupEventListeners();
    updateDateTime();
    setInterval(updateDateTime, 1000);
});

// Setup Event Listeners
function setupEventListeners() {
    // Navigation buttons
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.addEventListener('click', () => switchTab(btn.dataset.tab));
    });

    // Refresh incidents button
    document.getElementById('refresh-incidents')?.addEventListener('click', () => {
        fetchIncidents();
    });

    // Search buttons
    document.getElementById('search-vehicle-btn')?.addEventListener('click', () => {
        searchVehicle();
    });

    document.getElementById('search-player-btn')?.addEventListener('click', () => {
        searchPlayer();
    });

    // Theme buttons
    document.querySelectorAll('.theme-btn').forEach(btn => {
        btn.addEventListener('click', () => setTheme(btn.dataset.theme));
    });

    // Enter key for searches
    document.getElementById('vehicle-search')?.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') searchVehicle();
    });

    document.getElementById('player-search')?.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') searchPlayer();
    });
}

// Switch Tab
function switchTab(tabName) {
    // Update nav buttons
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.tab === tabName);
    });

    // Update tab content
    document.querySelectorAll('.tab-content').forEach(content => {
        content.classList.remove('active');
    });
    document.getElementById(`${tabName}-tab`)?.classList.add('active');

    currentTab = tabName;

    // Notify Lua
    fetch(`https://${GetParentResourceName()}/changeTab`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ tab: tabName })
    });

    // Load data for specific tabs
    if (tabName === 'incidents') {
        fetchIncidents();
    }
}

// Update DateTime
function updateDateTime() {
    const now = new Date();
    const options = { 
        weekday: 'long', 
        year: 'numeric', 
        month: 'long', 
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    };
    document.getElementById('current-datetime').textContent = now.toLocaleDateString('pt-BR', options);
}

// Fetch Incidents
function fetchIncidents() {
    fetch(`https://${GetParentResourceName()}/getIncidents`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Search Vehicle
function searchVehicle() {
    const plate = document.getElementById('vehicle-search').value.trim();
    
    if (!plate) return;

    fetch(`https://${GetParentResourceName()}/searchVehicle`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ plate: plate.toUpperCase() })
    });
}

// Search Player
function searchPlayer() {
    const query = document.getElementById('player-search').value.trim();
    
    if (!query) return;

    fetch(`https://${GetParentResourceName()}/searchPlayer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ query: query })
    });
}

// Set Theme
function setTheme(newTheme) {
    theme = newTheme;
    
    document.querySelectorAll('.theme-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.theme === theme);
    });

    document.body.classList.remove('dark-theme', 'light-theme');
    document.body.classList.add(`${theme}-theme`);
}

// NUI Message Handler
window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        case 'toggleMDT':
            toggleMDT(data.open);
            break;

        case 'loadMDTData':
            loadMDTData(data.data);
            break;

        case 'updateIncidents':
            updateIncidentsList(data.incidents);
            break;

        case 'showVehicleInfo':
            showVehicleInfo(data.vehicle);
            break;

        case 'showPlayerInfo':
            showPlayerInfo(data.player);
            break;

        case 'newIncident':
            addNewIncident(data.incident);
            break;
    }
});

// Toggle MDT Visibility
function toggleMDT(open) {
    const container = document.getElementById('mdt-container');
    
    if (open) {
        container.classList.remove('hidden');
    } else {
        container.classList.add('hidden');
    }
}

// Load MDT Data
function loadMDTData(data) {
    if (data.player) {
        document.getElementById('user-callsign').textContent = data.player.callsign || '--';
        document.getElementById('user-radio').textContent = `Canal: ${data.player.radioChannel || '--'}`;
    }

    if (data.incidents) {
        updateDashboardStats(data.incidents);
    }
}

// Update Dashboard Stats
function updateDashboardStats(incidents) {
    const activeCount = incidents.filter(i => i.status === 'pending' || i.status === 'accepted').length;
    const completedToday = incidents.filter(i => i.status === 'completed').length;
    const emergencyCount = incidents.filter(i => i.priority === 'critical' || i.priority === 'high').length;

    document.getElementById('active-incidents-count').textContent = activeCount;
    document.getElementById('completed-today').textContent = completedToday;
    document.getElementById('emergency-calls').textContent = emergencyCount;
}

// Update Incidents List
function updateIncidentsList(incidents) {
    incidentsData = incidents;
    
    const listContainer = document.getElementById('all-incidents-list');
    const recentContainer = document.getElementById('recent-incidents-list');

    if (!listContainer) return;

    listContainer.innerHTML = '';
    if (recentContainer) recentContainer.innerHTML = '';

    incidents.forEach(incident => {
        const itemHTML = createIncidentItem(incident);
        listContainer.innerHTML += itemHTML;

        if (recentContainer && incident.created_at > Date.now() / 1000 - 3600) {
            recentContainer.innerHTML += itemHTML;
        }
    });
}

// Create Incident Item HTML
function createIncidentItem(incident) {
    const priorityLabels = {
        'critical': 'Crítica',
        'high': 'Alta',
        'medium': 'Média',
        'low': 'Baixa'
    };

    const typeLabels = {
        'accident': 'Acidente',
        'fire': 'Incêndio',
        'crime': 'Crime',
        'medical': 'Médico',
        'breakdown': 'Quebra',
        'other': 'Outro'
    };

    return `
        <div class="incident-item priority-${incident.priority}">
            <div class="incident-info">
                <h4>${typeLabels[incident.type] || incident.type}</h4>
                <p><i class="fas fa-map-marker-alt"></i> ${incident.location}</p>
                <p><i class="fas fa-clock"></i> ${formatTime(incident.created_at)}</p>
                <p><span class="badge">${priorityLabels[incident.priority]}</span></p>
            </div>
            <div class="incident-actions">
                ${incident.status === 'pending' ? `
                    <button class="btn-small btn-accept" onclick="acceptIncident(${incident.id})">
                        <i class="fas fa-check"></i> Aceitar
                    </button>
                ` : ''}
                ${incident.status === 'accepted' ? `
                    <button class="btn-small btn-accept" onclick="completeIncident(${incident.id})">
                        <i class="fas fa-flag-checkered"></i> Completar
                    </button>
                ` : ''}
            </div>
        </div>
    `;
}

// Accept Incident
function acceptIncident(incidentId) {
    fetch(`https://${GetParentResourceName()}/acceptIncident`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ incidentId: incidentId })
    });
}

// Complete Incident
function completeIncident(incidentId) {
    fetch(`https://${GetParentResourceName()}/completeIncident`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ incidentId: incidentId })
    });
}

// Show Vehicle Info
function showVehicleInfo(vehicle) {
    const resultContainer = document.getElementById('vehicle-result');
    
    if (!resultContainer) return;

    resultContainer.innerHTML = `
        <div class="stat-card" style="display: block;">
            <h3 style="margin-bottom: 15px;">${vehicle.plate || 'N/A'}</h3>
            <p><strong>Modelo:</strong> ${vehicle.model || 'N/A'}</p>
            <p><strong>Proprietário:</strong> ${vehicle.owner || 'N/A'}</p>
            <p><strong>Cor:</strong> ${vehicle.color || 'N/A'}</p>
            <p><strong>Status:</strong> ${vehicle.insured ? '✅ Segurado' : '❌ Sem seguro'}</p>
        </div>
    `;
}

// Show Player Info
function showPlayerInfo(player) {
    const resultContainer = document.getElementById('player-result');
    
    if (!resultContainer) return;

    resultContainer.innerHTML = `
        <div class="stat-card" style="display: block;">
            <h3 style="margin-bottom: 15px;">${player.name || 'N/A'}</h3>
            <p><strong>ID:</strong> ${player.id || 'N/A'}</p>
            <p><strong>Emprego:</strong> ${player.job || 'Civil'}</p>
            <p><strong>Nível:</strong> ${player.level || 1}</p>
            <p><strong>Callsign:</strong> ${player.callsign || '--'}</p>
        </div>
    `;
}

// Add New Incident (real-time update)
function addNewIncident(incident) {
    incidentsData.unshift(incident);
    updateIncidentsList(incidentsData);
    
    // Show notification
    showNotification('Nova Ocorrência', `${incident.type} - ${incident.location}`, 'warning');
}

// Show Notification
function showNotification(title, message, type = 'info') {
    // This would integrate with the game's notification system
    console.log(`[${type}] ${title}: ${message}`);
}

// Format Time
function formatTime(timestamp) {
    const date = new Date(timestamp * 1000);
    return date.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' });
}

// Get Parent Resource Name (for FiveM)
function GetParentResourceName() {
    return window.GetParentResourceName ? window.GetParentResourceName() : 'motor-town-rp-standalone';
}
