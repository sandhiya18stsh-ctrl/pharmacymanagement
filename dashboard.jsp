<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.pharmacy.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.pharmacy.model.Batch" %>
<%@ page import="com.pharmacy.model.Medicine" %>
<%@ page import="com.pharmacy.dao.BatchDAO" %>
<%@ page import="com.pharmacy.dao.MedicineDAO" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String contextPath = request.getContextPath();
    
    BatchDAO batchDAO = new BatchDAO();
    MedicineDAO medicineDAO = new MedicineDAO();
    List<Batch> expiringBatches = batchDAO.getExpiringBatches(30);
    List<Medicine> lowStockMedicines = medicineDAO.getLowStockMedicines();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Smart Pharmacy</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            transition: all 0.3s ease;
        }
        body.dark-mode { background: #1a202c; }
        .navbar {
            background: white;
            padding: 15px 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        body.dark-mode .navbar { background: #2d3748; color: white; }
        .navbar h1 { color: #333; font-size: 24px; }
        body.dark-mode .navbar h1 { color: white; }
        .user-info { display: flex; align-items: center; gap: 20px; }
        .user-info span { color: #666; }
        body.dark-mode .user-info span { color: #ccc; }
        .user-info strong { color: #667eea; }
        .logout-btn, .dark-mode-btn {
            background: #f56565;
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            text-decoration: none;
            transition: all 0.3s;
            border: none;
            cursor: pointer;
            font-size: 14px;
        }
        .dark-mode-btn { background: #667eea; }
        .logout-btn:hover, .dark-mode-btn:hover { transform: translateY(-2px); }
        .container { max-width: 1200px; margin: 30px auto; padding: 0 20px; }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            animation: fadeIn 0.5s ease;
        }
        body.dark-mode .stat-card { background: #2d3748; color: white; }
        .stat-card h3 { color: #666; font-size: 16px; margin-bottom: 10px; }
        body.dark-mode .stat-card h3 { color: #ccc; }
        .stat-card .number { color: #333; font-size: 36px; font-weight: bold; }
        body.dark-mode .stat-card .number { color: white; }
        .charts-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }
        .chart-card {
            background: white;
            padding: 20px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        body.dark-mode .chart-card { background: #2d3748; color: white; }
        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }
        .chart-card h3 { color: #666; }
        body.dark-mode .chart-card h3 { color: #ccc; }
        .expand-btn {
            background: #667eea;
            color: white;
            border: none;
            padding: 5px 12px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 12px;
        }
        canvas { height: 200px; width: 100%; }
        .alert {
            padding: 15px;
            border-radius: 10px;
            margin-bottom: 20px;
            animation: slideIn 0.3s ease;
        }
        .alert-warning { background: #fff3cd; color: #856404; border-left: 4px solid #ffc107; }
        .alert-danger { background: #f8d7da; color: #721c24; border-left: 4px solid #dc3545; }
        .alert a { color: inherit; text-decoration: underline; }
        .menu-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
        }
        .menu-card {
            background: white;
            padding: 30px;
            border-radius: 15px;
            text-align: center;
            transition: all 0.3s;
            text-decoration: none;
            color: inherit;
            display: block;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        body.dark-mode .menu-card { background: #2d3748; color: white; }
        .menu-card:hover { transform: translateY(-5px); box-shadow: 0 10px 30px rgba(0,0,0,0.2); }
        .menu-card .icon { font-size: 48px; margin-bottom: 15px; }
        .menu-card h3 { color: #333; margin-bottom: 10px; font-size: 20px; }
        body.dark-mode .menu-card h3 { color: white; }
        .menu-card p { color: #666; font-size: 14px; }
        body.dark-mode .menu-card p { color: #ccc; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes slideIn { from { opacity: 0; transform: translateX(-20px); } to { opacity: 1; transform: translateX(0); } }
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.9);
            z-index: 2000;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: white;
            border-radius: 15px;
            padding: 25px;
            width: 90%;
            height: 90%;
            position: relative;
        }
        body.dark-mode .modal-content { background: #2d3748; }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        .close-modal {
            background: #e74c3c;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 5px;
            cursor: pointer;
        }
        .fullscreen-canvas { width: 100%; height: calc(100% - 60px); }
        #toast {
            position: fixed;
            bottom: 20px;
            right: 20px;
            padding: 12px 20px;
            border-radius: 8px;
            display: none;
            z-index: 2001;
            animation: slideIn 0.3s ease;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>🏥 Smart Pharmacy Management System</h1>
        <div class="user-info">
            <span>Welcome, <strong><%= user.getFullName() %></strong> (<%= user.getRole() %>)</span>
            <button onclick="toggleDarkMode()" class="dark-mode-btn">🌙 Dark Mode</button>
            <a href="<%= contextPath %>/logout" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <% if (!expiringBatches.isEmpty()) { %>
            <div class="alert alert-warning">
                <strong>⚠️ Expiry Alert!</strong> <%= expiringBatches.size() %> medicine(s) are expiring within 30 days.
                <a href="<%= contextPath %>/batches?action=expiring">View Details →</a>
            </div>
        <% } %>
        <% if (!lowStockMedicines.isEmpty()) { %>
            <div class="alert alert-danger">
                <strong>📦 Low Stock Alert!</strong> <%= lowStockMedicines.size() %> medicine(s) are below reorder level.
                <a href="<%= contextPath %>/medicines?action=lowstock">View Details →</a>
            </div>
        <% } %>
        
        <div class="stats-grid">
            <div class="stat-card"><h3>Total Medicines</h3><div class="number" id="totalMedicines">0</div></div>
            <div class="stat-card"><h3>Today's Sales</h3><div class="number" id="todaySales">$0</div></div>
            <div class="stat-card"><h3>Low Stock Items</h3><div class="number"><%= lowStockMedicines.size() %></div></div>
            <div class="stat-card"><h3>Expiring Soon</h3><div class="number"><%= expiringBatches.size() %></div></div>
        </div>
        
        <div class="charts-grid">
            <div class="chart-card">
                <div class="chart-header">
                    <h3>📊 Stock Distribution</h3>
                    <button onclick="expandStockChart()" class="expand-btn">🔍 Full Screen</button>
                </div>
                <canvas id="stockChart"></canvas>
            </div>
            <div class="chart-card">
                <div class="chart-header">
                    <h3>📈 Weekly Sales Trend</h3>
                    <button onclick="expandSalesChart()" class="expand-btn">🔍 Full Screen</button>
                </div>
                <canvas id="salesChart"></canvas>
            </div>
        </div>
        
        <h2 style="margin-bottom: 20px; color: white;">Quick Actions</h2>
        <div class="menu-grid">
            <a href="<%= contextPath %>/medicines?action=add" class="menu-card"><div class="icon">➕</div><h3>Add Medicine</h3><p>Add new medicine to inventory</p></a>
            <a href="<%= contextPath %>/batches?action=add" class="menu-card"><div class="icon">📦</div><h3>Add Stock Batch</h3><p>Add new batch with expiry date</p></a>
            <a href="<%= contextPath %>/sales?action=new" class="menu-card"><div class="icon">💰</div><h3>Sell Medicine</h3><p>Process customer sales</p></a>
            <a href="<%= contextPath %>/medicines" class="menu-card"><div class="icon">📋</div><h3>View Stock</h3><p>Check current inventory status</p></a>
            <a href="<%= contextPath %>/batches" class="menu-card"><div class="icon">🔍</div><h3>View Batches</h3><p>Check all batches with expiry</p></a>
            <a href="<%= contextPath %>/sales?action=report" class="menu-card"><div class="icon">📊</div><h3>Sales Report</h3><p>View sales history and reports</p></a>
        </div>
    </div>
    
    <div id="chartModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="modalTitle">Chart Title</h3>
                <button class="close-modal" onclick="closeModal()">✕ Close</button>
            </div>
            <canvas id="fullscreenCanvas" class="fullscreen-canvas"></canvas>
        </div>
    </div>
    <div id="toast"></div>
    
    <script>
        let stockChart = null, salesChart = null, fullscreenChart = null;
        
        function toggleDarkMode() {
            document.body.classList.toggle('dark-mode');
            localStorage.setItem('darkMode', document.body.classList.contains('dark-mode'));
            showToast(localStorage.getItem('darkMode') === 'true' ? 'Dark mode enabled' : 'Light mode enabled', 'success');
            setTimeout(() => location.reload(), 500);
        }
        if (localStorage.getItem('darkMode') === 'true') document.body.classList.add('dark-mode');
        
        function showToast(message, type) {
            let toast = document.getElementById('toast');
            toast.textContent = message;
            toast.style.background = type === 'success' ? '#48bb78' : '#e53e3e';
            toast.style.display = 'block';
            setTimeout(() => toast.style.display = 'none', 3000);
        }
        
        function expandStockChart() {
            const modal = document.getElementById('chartModal');
            document.getElementById('modalTitle').innerText = 'Stock Distribution - Full View';
            if (stockChart) {
                const ctx = document.getElementById('fullscreenCanvas').getContext('2d');
                if (fullscreenChart) fullscreenChart.destroy();
                fullscreenChart = new Chart(ctx, {
                    type: 'doughnut',
                    data: stockChart.data,
                    options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'right' }, tooltip: { callbacks: { label: function(context) { return context.label + ': ' + context.raw + ' units'; } } } } }
                });
            }
            modal.style.display = 'flex';
        }
        
        function expandSalesChart() {
            const modal = document.getElementById('chartModal');
            document.getElementById('modalTitle').innerText = 'Weekly Sales Trend - Full View';
            if (salesChart) {
                const ctx = document.getElementById('fullscreenCanvas').getContext('2d');
                if (fullscreenChart) fullscreenChart.destroy();
                fullscreenChart = new Chart(ctx, {
                    type: 'line',
                    data: salesChart.data,
                    options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'top' }, tooltip: { callbacks: { label: function(context) { return '$' + context.raw.toFixed(2); } } } }, scales: { y: { beginAtZero: true, ticks: { callback: function(value) { return '$' + value; } } } } }
                });
            }
            modal.style.display = 'flex';
        }
        
        function closeModal() { document.getElementById('chartModal').style.display = 'none'; if (fullscreenChart) { fullscreenChart.destroy(); fullscreenChart = null; } }
        
        fetch('<%= contextPath %>/dashboard?action=stats')
            .then(response => response.json())
            .then(data => { document.getElementById('totalMedicines').innerText = data.totalMedicines || 0; document.getElementById('todaySales').innerText = '$' + (data.todaySales || 0); })
            .catch(err => console.log('Stats error:', err));
        
        fetch('<%= contextPath %>/medicines?action=stockdata')
            .then(response => response.json())
            .then(data => {
                const ctx = document.getElementById('stockChart').getContext('2d');
                stockChart = new Chart(ctx, { type: 'doughnut', data: { labels: data.names, datasets: [{ data: data.stocks, backgroundColor: ['#667eea', '#48bb78', '#ed8936', '#e53e3e', '#9f7aea', '#38b2ac', '#fbbf24', '#4fd1c5', '#f687b3', '#a0aec0'] }] }, options: { responsive: true, maintainAspectRatio: true, plugins: { legend: { position: 'bottom', labels: { font: { size: 10 } } }, tooltip: { callbacks: { label: function(context) { return context.label + ': ' + context.raw + ' units'; } } } } } });
            }).catch(err => console.log('Stock chart error:', err));
        
        fetch('<%= contextPath %>/sales?action=weeklydata')
            .then(response => response.json())
            .then(data => {
                const ctx = document.getElementById('salesChart').getContext('2d');
                salesChart = new Chart(ctx, { type: 'line', data: { labels: data.days || ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'], datasets: [{ label: 'Sales Amount ($)', data: data.amounts || [0, 0, 0, 0, 0, 0, 0], borderColor: '#667eea', backgroundColor: 'rgba(102,126,234,0.1)', fill: true, tension: 0.4, pointBackgroundColor: '#667eea', pointBorderColor: 'white', pointRadius: 5, pointHoverRadius: 8 }] }, options: { responsive: true, maintainAspectRatio: true, plugins: { legend: { position: 'top' }, tooltip: { callbacks: { label: function(context) { return '$' + context.raw.toFixed(2); } } } }, scales: { y: { beginAtZero: true, ticks: { callback: function(value) { return '$' + value; } } } } } });
            }).catch(err => console.log('Sales chart error:', err));
        
        document.addEventListener('keydown', function(e) { if (e.ctrlKey && e.key === 'd') { e.preventDefault(); window.location.href = '<%= contextPath %>/dashboard'; showToast('Dashboard shortcut (Ctrl+D)', 'info'); } if (e.ctrlKey && e.key === 's') { e.preventDefault(); window.location.href = '<%= contextPath %>/sales?action=new'; showToast('Sell medicine shortcut (Ctrl+S)', 'info'); } });
    </script>
</body>
</html>