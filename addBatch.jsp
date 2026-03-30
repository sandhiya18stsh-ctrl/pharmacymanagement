<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.pharmacy.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.pharmacy.model.Medicine" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("/pharmacymanagement/login.jsp");
        return;
    }
    String contextPath = "/pharmacymanagement";
    List<Medicine> medicines = (List<Medicine>) request.getAttribute("medicines");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Batch - Smart Pharmacy</title>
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
            max-width: 600px;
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
            margin-bottom: 30px;
            text-align: center;
            font-size: 28px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        label {
            display: block;
            margin-bottom: 8px;
            color: #555;
            font-weight: 500;
        }
        input, select {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 10px;
            font-size: 16px;
            transition: all 0.3s;
        }
        input:focus, select:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
        }
        .btn-group {
            display: flex;
            gap: 15px;
            margin-top: 30px;
        }
        .btn {
            flex: 1;
            padding: 14px;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            text-decoration: none;
            text-align: center;
        }
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102,126,234,0.4);
        }
        .btn-secondary {
            background: #f0f0f0;
            color: #666;
        }
        .btn-secondary:hover {
            background: #e0e0e0;
            transform: translateY(-2px);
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
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🏥 Smart Pharmacy</h2>
        <div>Welcome, <%= user.getFullName() %></div>
    </div>
    
    <div class="container">
        <a href="<%= contextPath %>/dashboard" class="back-link">← Back to Dashboard</a>
        <h2>Add New Batch</h2>
        
        <form action="<%= contextPath %>/batches" method="post">
            <input type="hidden" name="action" value="add">
            
            <div class="form-group">
                <label for="medicineId">Select Medicine *</label>
                <select id="medicineId" name="medicineId" required>
                    <option value="">-- Select Medicine --</option>
                    <% if (medicines != null) {
                        for (Medicine m : medicines) { %>
                            <option value="<%= m.getMedicineId() %>"><%= m.getMedicineName() %></option>
                    <%  }
                    } %>
                </select>
            </div>
            
            <div class="form-group">
                <label for="batchNumber">Batch Number *</label>
                <input type="text" id="batchNumber" name="batchNumber" required placeholder="e.g., B2024001">
            </div>
            
            <div class="form-group">
                <label for="quantity">Quantity *</label>
                <input type="number" id="quantity" name="quantity" required min="1">
            </div>
            
            <div class="form-group">
                <label for="purchasePrice">Purchase Price ($) *</label>
                <input type="number" id="purchasePrice" name="purchasePrice" step="0.01" required>
            </div>
            
            <div class="form-group">
                <label for="manufacturingDate">Manufacturing Date *</label>
                <input type="date" id="manufacturingDate" name="manufacturingDate" required>
            </div>
            
            <div class="form-group">
                <label for="expiryDate">Expiry Date *</label>
                <input type="date" id="expiryDate" name="expiryDate" required>
            </div>
            
            <div class="btn-group">
                <button type="submit" class="btn btn-primary">Add Batch</button>
                <a href="<%= contextPath %>/dashboard" class="btn btn-secondary">Cancel</a>
            </div>
        </form>
    </div>
    
    <script>
        // Set minimum dates
        const today = new Date().toISOString().split('T')[0];
        document.getElementById('manufacturingDate').max = today;
        document.getElementById('expiryDate').min = today;
    </script>
</body>
</html>