<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.pharmacy.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.pharmacy.model.Medicine" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String contextPath = request.getContextPath();
    List<Medicine> medicines = (List<Medicine>) request.getAttribute("medicines");
%>
<!DOCTYPE html>
<html>
<head>
    <title>View Stock - Smart Pharmacy</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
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
        }
        body.dark-mode .navbar { background: #2d3748; color: white; }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        body.dark-mode .container { background: #2d3748; color: white; }
        h2 { margin-bottom: 20px; }
        .search-bar {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }
        .search-bar input {
            flex: 1;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 16px;
        }
        .search-bar button {
            padding: 12px 25px;
            background: #667eea;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 12px;
            text-align: left;
        }
        td {
            padding: 10px 12px;
            border-bottom: 1px solid #ddd;
        }
        tr:hover { background: #f5f5f5; }
        body.dark-mode tr:hover { background: #1a202c; }
        .status-good { color: #2ecc71; font-weight: bold; }
        .status-warning { color: #f39c12; font-weight: bold; }
        .btn {
            padding: 5px 12px;
            background: #667eea;
            color: white;
            border: none;
            border-radius: 5px;
            text-decoration: none;
            font-size: 12px;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 15px;
            margin-left: 20px;
            color: white;
            text-decoration: none;
        }
        .dark-mode-btn {
            background: #667eea;
            padding: 8px 15px;
            border-radius: 20px;
            border: none;
            cursor: pointer;
        }
        #toast {
            position: fixed;
            bottom: 20px;
            right: 20px;
            padding: 12px 20px;
            border-radius: 8px;
            display: none;
            z-index: 1000;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🏥 Smart Pharmacy</h2>
        <div style="display: flex; gap: 15px;">
            <button onclick="toggleDarkMode()" class="dark-mode-btn">🌙 Dark Mode</button>
            <div>Welcome, <%= user.getFullName() %></div>
        </div>
    </div>
    
    <a href="<%= contextPath %>/dashboard" class="back-link">← Back to Dashboard</a>
    
    <div class="container">
        <h2>📦 Current Stock Status</h2>
        
        <div class="search-bar">
            <input type="text" id="searchInput" placeholder="🔍 Search by medicine name..." onkeyup="filterStock()">
            <button onclick="filterStock()">Search</button>
            <button onclick="clearSearch()">Clear</button>
        </div>
        
         <table id="stockTable">
            <thead>
                <tr><th>ID</th><th>Medicine Name</th><th>Generic Name</th><th>Category</th><th>Price</th><th>Reorder Level</th><th>Status</th><th>Action</th></tr>
            </thead>
            <tbody>
                <% if (medicines != null) {
                    for (Medicine m : medicines) { %>
                        <tr>
                            <td><%= m.getMedicineId() %></td>
                            <td class="medicine-name"><%= m.getMedicineName() %></td>
                            <td><%= m.getGenericName() != null ? m.getGenericName() : "-" %></td>
                            <td><%= m.getCategory() != null ? m.getCategory() : "-" %></td>
                            <td>$<%= String.format("%.2f", m.getUnitPrice()) %></td>
                            <td><%= m.getReorderLevel() %></td>
                            <td class="status-good">Active</td>
                            <td><a href="<%= contextPath %>/batches?action=byMedicine&medicineId=<%= m.getMedicineId() %>" class="btn">View Batches</a></td>
                        </tr>
                <%  }
                } %>
            </tbody>
        </table>
        
        <div style="margin-top: 20px; text-align: center; font-size: 12px; color: #999;">
            Total: <%= medicines != null ? medicines.size() : 0 %> medicines
        </div>
    </div>
    
    <div id="toast"></div>
    
    <script>
        function toggleDarkMode() {
            document.body.classList.toggle('dark-mode');
            localStorage.setItem('darkMode', document.body.classList.contains('dark-mode'));
        }
        if (localStorage.getItem('darkMode') === 'true') document.body.classList.add('dark-mode');
        
        function showToast(message, type) {
            let toast = document.getElementById('toast');
            toast.textContent = message;
            toast.style.background = type === 'success' ? '#48bb78' : '#e53e3e';
            toast.style.display = 'block';
            setTimeout(() => toast.style.display = 'none', 3000);
        }
        
        function filterStock() {
            let input = document.getElementById('searchInput');
            let filter = input.value.toUpperCase();
            let table = document.getElementById('stockTable');
            let tr = table.getElementsByTagName('tr');
            let visibleCount = 0;
            
            for (let i = 1; i < tr.length; i++) {
                let td = tr[i].getElementsByTagName('td')[1];
                if (td) {
                    let txtValue = td.textContent || td.innerText;
                    if (txtValue.toUpperCase().indexOf(filter) > -1) {
                        tr[i].style.display = '';
                        visibleCount++;
                    } else {
                        tr[i].style.display = 'none';
                    }
                }
            }
            showToast(`Found ${visibleCount} matching medicines`, 'success');
        }
        
        function clearSearch() {
            document.getElementById('searchInput').value = '';
            filterStock();
        }
    </script>
</body>
</html>