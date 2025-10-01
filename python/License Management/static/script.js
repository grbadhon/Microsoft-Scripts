const API_BASE_URL = 'http://localhost:8000';

// Authentication
document.getElementById('authenticate').addEventListener('click', async () => {
    try {
        document.getElementById('authStatus').textContent = 'Initializing authentication...';
        const response = await fetch(`${API_BASE_URL}/auth/init`);
        const data = await response.json();
        
        if (response.ok && data.status === 'success' && data.verification_uri && data.user_code) {
            const authMessage = `
                Please visit: <a href="${data.verification_uri}" target="_blank">${data.verification_uri}</a><br>
                And enter the code: <strong>${data.user_code}</strong>
            `;
            document.getElementById('authStatus').innerHTML = authMessage;
            // Poll for authentication completion
            checkAuthStatus();
        } else {
            const errorMessage = data.detail || data.message || 'Failed to initialize authentication';
            document.getElementById('authStatus').textContent = 'Authentication failed: ' + errorMessage;
        }
    } catch (error) {
        console.error('Authentication error:', error);
        document.getElementById('authStatus').textContent = 'Authentication failed: Network or server error';
    }
});

async function checkAuthStatus() {
    try {
        const response = await fetch(`${API_BASE_URL}/auth/status`);
        const data = await response.json();
        
        if (data.authenticated) {
            document.getElementById('authStatus').textContent = 'Authenticated';
            // Refresh data after successful authentication
            await fetchLicenses();
            await fetchUsers();
            await fetchAnalysis();
            await fetchRecommendations();
        } else {
            document.getElementById('authStatus').textContent = 'Waiting for authentication...';
            setTimeout(checkAuthStatus, 2000); // Poll every 2 seconds
        }
    } catch (error) {
        console.error('Status check error:', error);
        document.getElementById('authStatus').textContent = 'Authentication check failed: ' + (error.message || 'Network or server error');
        setTimeout(checkAuthStatus, 2000); // Retry after error
    }
}

// Fetch Licenses
async function fetchLicenses() {
    const container = document.getElementById('licensesData');
    container.innerHTML = '<div class="loading">Loading licenses...</div>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/licenses`);
        const data = await response.json();
        
        let html = '<table class="data-table">';
        html += '<tr><th>License</th><th>Total</th><th>Used</th><th>Available</th></tr>';
        
        data.forEach(license => {
            html += `
                <tr>
                    <td>${license.name}</td>
                    <td>${license.total}</td>
                    <td>${license.used}</td>
                    <td>${license.available}</td>
                </tr>
            `;
        });
        
        html += '</table>';
        container.innerHTML = html;
    } catch (error) {
        container.innerHTML = '<div class="alert alert-danger">Error loading licenses</div>';
    }
}

// Fetch Users
async function fetchUsers() {
    const container = document.getElementById('usersData');
    container.innerHTML = '<div class="loading">Loading users...</div>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/users`);
        const data = await response.json();
        
        let html = '<table class="data-table">';
        html += '<tr><th>User</th><th>Licenses</th></tr>';
        
        data.forEach(user => {
            html += `
                <tr>
                    <td>${user.displayName}</td>
                    <td>${user.licenses.join(', ')}</td>
                </tr>
            `;
        });
        
        html += '</table>';
        container.innerHTML = html;
    } catch (error) {
        container.innerHTML = '<div class="alert alert-danger">Error loading users</div>';
    }
}

// Fetch Analysis
async function fetchAnalysis() {
    const container = document.getElementById('analysisData');
    container.innerHTML = '<div class="loading">Loading analysis...</div>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/analysis`);
        const data = await response.json();
        
        let html = '<div class="analysis-data">';
        html += `<p><strong>Total Cost:</strong> $${data.totalCost}</p>`;
        html += `<p><strong>Unused Licenses:</strong> ${data.unusedLicenses}</p>`;
        html += `<p><strong>Potential Savings:</strong> $${data.potentialSavings}</p>`;
        html += '</div>';
        
        container.innerHTML = html;
    } catch (error) {
        container.innerHTML = '<div class="alert alert-danger">Error loading analysis</div>';
    }
}

// Fetch Recommendations
async function fetchRecommendations() {
    const container = document.getElementById('recommendationsData');
    container.innerHTML = '<div class="loading">Loading recommendations...</div>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/recommendations`);
        const data = await response.json();
        
        let html = '<ul class="list-group">';
        data.forEach(recommendation => {
            html += `<li class="list-group-item">${recommendation}</li>`;
        });
        html += '</ul>';
        
        container.innerHTML = html;
    } catch (error) {
        container.innerHTML = '<div class="alert alert-danger">Error loading recommendations</div>';
    }
}

// Initial load
document.addEventListener('DOMContentLoaded', () => {
    fetchLicenses();
    fetchUsers();
    fetchAnalysis();
    fetchRecommendations();
});
