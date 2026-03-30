<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.pharmacy.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.pharmacy.model.Sale" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String contextPath = request.getContextPath();
    List<Sale> sales = (List<Sale>) request.getAttribute("sales");
    double grandTotal = 0;
    if (sales != null) {
        for (Sale s : sales) grandTotal += s.getTotalAmount();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Sales Report - Smart Pharmacy</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            transition: all 0.3s ease;
        }
        body.dark-mode { background: #1a202c; }
        .navbar {
            background: white;
            padding: 15px 30px;
            border-radius: 15px;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        body.dark-mode .navbar { background: #2d3748; color: white; }
        .navbar h2 { color: #333; }
        body.dark-mode .navbar h2 { color: white; }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        body.dark-mode .container { background: #2d3748; color: white; }
        h2 { margin-bottom: 20px; color: #333; border-bottom: 2px solid #667eea; padding-bottom: 10px; }
        body.dark-mode h2 { color: white; }
        h3 { margin: 15px 0 10px 0; color: #555; }
        body.dark-mode h3 { color: #ccc; }
        .action-bar {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        button, .btn {
            background: #667eea;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s;
        }
        button:hover { transform: translateY(-2px); }
        .btn-export { background: #48bb78; }
        .btn-print { background: #ed8936; }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th { background: #f5f5f5; }
        body.dark-mode th { background: #1a202c; color: white; }
        body.dark-mode td { border-bottom-color: #4a5568; }
        .grand-total {
            text-align: right;
            font-size: 20px;
            font-weight: bold;
            margin-top: 20px;
            padding-top: 15px;
            border-top: 2px solid #ddd;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 15px;
            margin-left: 20px;
            color: white;
            text-decoration: none;
            font-weight: 500;
        }
        .back-link:hover { text-decoration: underline; }
        .chart-container {
            margin-bottom: 25px;
            padding: 20px;
            background: #f9fafb;
            border-radius: 10px;
            position: relative;
        }
        body.dark-mode .chart-container { background: #1a202c; }
        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }
        .expand-btn {
            background: #667eea;
            padding: 5px 12px;
            font-size: 12px;
        }
        canvas { max-height: 250px; width: 100%; }
        @media print {
            .navbar, .action-bar, .back-link, button, .expand-btn { display: none; }
            body { background: white; padding: 0; }
            .container { box-shadow: none; }
        }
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
        @keyframes slideIn {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🏥 Smart Pharmacy</h2>
        <div style="display: flex; gap: 15px; align-items: center;">
            <button onclick="toggleDarkMode()">🌙 Dark Mode</button>
            <div>Welcome, <%= user.getFullName() %></div>
        </div>
    </div>
    
    <a href="<%= contextPath %>/dashboard" class="back-link">← Back to Dashboard</a>
    
    <div class="container">
        <h2>📊 Sales Report</h2>
        
        <div class="action-bar">
            <button onclick="exportToCSV()" class="btn-export">📊 Export to CSV</button>
            <button onclick="window.print()" class="btn-print">🖨️ Print Report</button>
            <button onclick="loadSalesData()">🔄 Refresh</button>
        </div>
        
        <div class="chart-container">
            <div class="chart-header">
                <h3>📈 Weekly Sales Trend</h3>
                <button onclick="expandChart()" class="expand-btn">🔍 Full Screen</button>
            </div>
            <canvas id="weeklyChart"></canvas>
        </div>
        
        <h3>📋 Sales Details</h3>
        <table id="salesTable">
            <thead>
                <tr><th>Sale ID</th><th>Date</th><th>Customer</th><th>Cashier</th><th>Payment</th><th>Amount</th></tr>
            </thead>
            <tbody>
                <% if (sales != null && !sales.isEmpty()) {
                    for (Sale s : sales) { %>
                        <tr><td><%= s.getSaleId() %></td><td><%= s.getSaleDate() %></td>
                        <td><%= s.getCustomerName() != null ? s.getCustomerName() : "Walk-in" %></td>
                        <td><%= s.getUserName() %></td><td><%= s.getPaymentMethod() %></td>
                        <td>$<%= String.format("%.2f", s.getTotalAmount()) %></td></tr>
                <%  }
                } else { %>
                    <tr><td colspan="6" style="text-align:center">No sales data available</td></tr>
                <% } %>
            </tbody>
        </table>
        
        <div class="grand-total">
            Grand Total: $<%= String.format("%.2f", grandTotal) %>
        </div>
    </div>
    
    <div id="chartModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="modalTitle">Weekly Sales Trend - Full View</h3>
                <button class="close-modal" onclick="closeModal()">✕ Close</button>
            </div>
            <canvas id="fullscreenCanvas" class="fullscreen-canvas"></canvas>
        </div>
    </div>
    
    <div id="toast"></div>
    
    <script>
        let weeklyChart = null;
        let fullscreenChart = null;
        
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
        
        function exportToCSV() {
            let table = document.getElementById('salesTable');
            let rows = table.querySelectorAll('tr');
            let csv = [];
            for (let row of rows) {
                let rowData = [];
                let cols = row.querySelectorAll('td, th');
                for (let col of cols) rowData.push('"' + col.innerText + '"');
                csv.push(rowData.join(','));
            }
            let blob = new Blob([csv.join('\n')], {type: 'text/csv'});
            let a = document.createElement('a');
            a.href = URL.createObjectURL(blob);
            a.download = 'sales_report_' + new Date().toISOString().split('T')[0] + '.csv';
            a.click();
            showToast('Report exported!', 'success');
        }
        
        function expandChart() {
            const modal = document.getElementById('chartModal');
            if (weeklyChart) {
                const ctx = document.getElementById('fullscreenCanvas').getContext('2d');
                if (fullscreenChart) fullscreenChart.destroy();
                fullscreenChart = new Chart(ctx, {
                    type: 'bar',
                    data: weeklyChart.data,
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: { position: 'top' },
                            tooltip: { callbacks: { label: function(context) { return '$' + context.raw.toFixed(2); } } }
                        },
                        scales: { y: { beginAtZero: true, ticks: { callback: function(value) { return '$' + value; } } } }
                    }
                });
            }
            modal.style.display = 'flex';
        }
        
        function closeModal() {
            document.getElementById('chartModal').style.display = 'none';
            if (fullscreenChart) { fullscreenChart.destroy(); fullscreenChart = null; }
        }
        
        function loadSalesData() {
            fetch('<%= contextPath %>/sales?action=weeklydata')
                .then(response => response.json())
                .then(data => {
                    const ctx = document.getElementById('weeklyChart').getContext('2d');
                    if (weeklyChart) weeklyChart.destroy();
                    weeklyChart = new Chart(ctx, {
                        type: 'bar',
                        data: {
                            labels: data.days || ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                            datasets: [{
                                label: 'Sales Amount ($)',
                                data: data.amounts || [0, 0, 0, 0, 0, 0, 0],
                                backgroundColor: '#667eea',
                                borderRadius: 8,
                                barPercentage: 0.7
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: true,
                            plugins: {
                                legend: { position: 'top' },
                                tooltip: { callbacks: { label: function(context) { return '$' + context.raw.toFixed(2); } } }
                            },
                            scales: { y: { beginAtZero: true, ticks: { callback: function(value) { return '$' + value; } } } }
                        }
                    });
                })
                .catch(err => { console.log('Chart error:', err); showToast('Error loading chart data', 'error'); });
        }
        
        loadSalesData();
    </script>
</body>
</html>