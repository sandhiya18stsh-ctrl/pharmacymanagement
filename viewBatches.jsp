<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.pharmacy.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.pharmacy.model.Batch" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String contextPath = request.getContextPath();
    List<Batch> batches = (List<Batch>) request.getAttribute("batches");
    String medicineName = (String) request.getAttribute("medicineName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Batches - Smart Pharmacy</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .navbar {
            background: white;
            padding: 15px 30px;
            border-radius: 15px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: slideUp 0.5s ease;
        }
        @keyframes slideUp {
            from { transform: translateY(50px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        h2 {
            color: #333;
            margin-bottom: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px;
            text-align: left;
        }
        td {
            padding: 12px 15px;
            border-bottom: 1px solid #e0e0e0;
        }
        tr:hover {
            background: #f7fafc;
        }
        .status-good {
            color: #2ecc71;
            font-weight: bold;
        }
        .status-warning {
            color: #f39c12;
            font-weight: bold;
        }
        .status-danger {
            color: #e74c3c;
            font-weight: bold;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: #667eea;
            text-decoration: none;
            font-weight: 500;
        }
        .back-link:hover {
            text-decoration: underline;
        }
        .no-data {
            text-align: center;
            padding: 40px;
            color: #999;
            font-size: 16px;
        }
        .batch-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 10px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🏥 Smart Pharmacy</h2>
        <div>Welcome, <%= user.getFullName() %></div>
    </div>
    
    <div class="container">
        <a href="<%= contextPath %>/dashboard" class="back-link">← Back to Dashboard</a>
        <h2>
            <% if (medicineName != null) { %>
                Batches for: <%= medicineName %>
            <% } else { %>
                All Batches
            <% } %>
        </h2>
        
        <% if (batches != null && !batches.isEmpty()) { %>
            <table>
                <thead>
                    <tr>
                        <th>Batch ID</th>
                        <th>Medicine</th>
                        <th>Batch Number</th>
                        <th>Quantity</th>
                        <th>Purchase Price</th>
                        <th>Expiry Date</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Batch b : batches) { 
                        boolean isExpired = b.isExpired();
                        String statusClass = isExpired ? "status-danger" : 
                                             (b.getExpiryDate().isBefore(java.time.LocalDate.now().plusDays(30)) ? "status-warning" : "status-good");
                        String statusText = isExpired ? "EXPIRED" : 
                                           (b.getExpiryDate().isBefore(java.time.LocalDate.now().plusDays(30)) ? "Expiring Soon" : "Good");
                    %>
                        <tr>
                            <td><%= b.getBatchId() %></td>
                            <td><%= b.getMedicineName() %></td>
                            <td><%= b.getBatchNumber() %></td>
                            <td><%= b.getQuantity() %></td>
                            <td>$<%= String.format("%.2f", b.getPurchasePrice()) %></td>
                            <td><%= b.getExpiryDate() %></td>
                            <td class="<%= statusClass %>"><%= statusText %></td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        <% } else { %>
            <div class="no-data">
                <p>No batches found.</p>
                <p><a href="<%= contextPath %>/batches?action=add" style="color: #667eea;">Click here to add a new batch</a></p>
            </div>
        <% } %>
        
        <div style="margin-top: 20px; display: flex; gap: 10px; justify-content: center;">
            <a href="<%= contextPath %>/batches?action=add" class="btn" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 10px 20px; text-decoration: none; border-radius: 8px;">Add New Batch</a>
            <a href="<%= contextPath %>/medicines" class="btn" style="background: #f0f0f0; color: #666; padding: 10px 20px; text-decoration: none; border-radius: 8px;">View Medicines</a>
        </div>
    </div>
</body>
</html>