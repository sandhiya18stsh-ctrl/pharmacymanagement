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
%>
<!DOCTYPE html>
<html>
<head>
    <title>Sell Medicine - Smart Pharmacy</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            transition: all 0.3s ease;
        }
        body.dark-mode {
            background: #1a202c;
        }
        .navbar {
            background: white;
            padding: 15px 30px;
            border-radius: 15px;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        body.dark-mode .navbar {
            background: #2d3748;
            color: white;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        .card {
            background: white;
            border-radius: 15px;
            padding: 20px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            animation: fadeIn 0.5s ease;
        }
        body.dark-mode .card {
            background: #2d3748;
            color: white;
        }
        h2 {
            color: #333;
            margin-bottom: 20px;
            border-bottom: 2px solid #667eea;
            padding-bottom: 10px;
        }
        body.dark-mode h2 {
            color: white;
        }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; color: #555; }
        body.dark-mode label { color: #ccc; }
        select, input {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        body.dark-mode select, body.dark-mode input {
            background: #1a202c;
            color: white;
            border-color: #4a5568;
        }
        button {
            background: #667eea;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s;
        }
        button:hover { transform: translateY(-2px); background: #5a67d8; }
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 15px 0;
        }
        th, td {
            padding: 10px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        body.dark-mode th, body.dark-mode td {
            border-bottom-color: #4a5568;
        }
        th { background: #f5f5f5; }
        body.dark-mode th { background: #1a202c; color: white; }
        .total {
            text-align: right;
            font-size: 20px;
            font-weight: bold;
            margin-top: 15px;
            padding-top: 10px;
            border-top: 2px solid #ddd;
        }
        .btn-remove {
            background: #e74c3c;
            padding: 5px 10px;
            font-size: 12px;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 15px;
            margin-left: 20px;
            color: white;
            text-decoration: none;
        }
        .empty-cart {
            text-align: center;
            color: #999;
            padding: 20px;
        }
        .dark-mode-btn {
            background: #667eea;
            padding: 8px 15px;
            border-radius: 20px;
            border: none;
            cursor: pointer;
        }
        
        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: white;
            border-radius: 15px;
            padding: 25px;
            max-width: 500px;
            width: 90%;
            max-height: 80vh;
            overflow-y: auto;
            animation: slideUp 0.3s ease;
        }
        body.dark-mode .modal-content {
            background: #2d3748;
            color: white;
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #667eea;
        }
        .close-modal {
            font-size: 24px;
            cursor: pointer;
            color: #999;
        }
        .modal-buttons {
            display: flex;
            gap: 10px;
            margin-top: 20px;
            justify-content: flex-end;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(50px); }
            to { opacity: 1; transform: translateY(0); }
        }
        #toast {
            position: fixed;
            bottom: 20px;
            right: 20px;
            padding: 12px 20px;
            border-radius: 8px;
            display: none;
            z-index: 1001;
            animation: slideUp 0.3s ease;
        }
        @media print {
            .navbar, .back-link, .modal-buttons, button, .dark-mode-btn { display: none; }
            .modal { position: relative; display: block; background: white; }
            .modal-content { box-shadow: none; padding: 0; }
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🏥 Smart Pharmacy</h2>
        <div style="display: flex; gap: 15px; align-items: center;">
            <button onclick="toggleDarkMode()" class="dark-mode-btn">🌙 Dark Mode</button>
            <div>Welcome, <%= user.getFullName() %></div>
        </div>
    </div>
    
    <a href="<%= contextPath %>/dashboard" class="back-link">← Back to Dashboard</a>
    
    <div class="container">
        <!-- Left Panel -->
        <div class="card">
            <h2>➕ Add Items</h2>
            
            <% if (batches == null || batches.isEmpty()) { %>
                <p>No medicines available.</p>
            <% } else { %>
                <div class="form-group">
                    <label>Select Medicine</label>
                    <select id="medicineSelect">
                        <option value="">-- Select Medicine --</option>
                        <% for (Batch b : batches) { 
                            double price = b.getPurchasePrice() * 1.5;
                        %>
                            <option value="<%= b.getBatchId() %>" 
                                    data-medicineid="<%= b.getMedicineId() %>"
                                    data-name="<%= b.getMedicineName() %>"
                                    data-price="<%= price %>"
                                    data-stock="<%= b.getQuantity() %>">
                                <%= b.getMedicineName() %> - Batch: <%= b.getBatchNumber() %> 
                                (Stock: <%= b.getQuantity() %>, Price: $<%= String.format("%.2f", price) %>)
                            </option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label>Quantity</label>
                    <input type="number" id="quantity" value="1" min="1">
                </div>
                
                <button onclick="addToCart()" style="width: 100%;">➕ Add to Cart</button>
            <% } %>
        </div>
        
        <!-- Right Panel - Cart -->
        <div class="card">
            <h2>🛒 Shopping Cart</h2>
            
            <table id="cartTable">
                <thead>
                    <tr><th>Medicine</th><th>Qty</th><th>Price</th><th>Subtotal</th><th></th></tr>
                </thead>
                <tbody id="cartBody">
                    <tr><td colspan="5" class="empty-cart">Cart is empty</td></tr>
                </tbody>
            </table>
            
            <div class="total" id="totalAmount">Total: $0.00</div>
            
            <div style="display: flex; gap: 10px; margin-bottom: 15px;">
                <button onclick="showInvoice()" style="flex:1; background:#48bb78;">📄 Preview Invoice</button>
                <button onclick="clearCart()" style="flex:1; background:#e74c3c;">🗑️ Clear Cart</button>
            </div>
            
            <form id="saleForm" action="<%= contextPath %>/sales" method="post">
                <input type="hidden" name="action" value="process">
                <div id="hiddenFields"></div>
                
                <div class="form-group">
                    <input type="text" name="customerName" placeholder="Customer Name (optional)" style="width:100%">
                </div>
                <div class="form-group">
                    <input type="text" name="customerPhone" placeholder="Phone (optional)" style="width:100%">
                </div>
                <div class="form-group">
                    <select name="paymentMethod" style="width:100%">
                        <option value="cash">💵 Cash</option>
                        <option value="card">💳 Card</option>
                        <option value="online">📱 Online</option>
                    </select>
                </div>
                
                <button type="submit" style="width:100%; margin-top:10px;">💰 Complete Sale</button>
            </form>
        </div>
    </div>
    
    <!-- Invoice Modal -->
    <div id="invoiceModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>🧾 Invoice Preview</h3>
                <span class="close-modal" onclick="closeInvoice()">&times;</span>
            </div>
            <div id="invoiceContent"></div>
            <div class="modal-buttons">
                <button onclick="printInvoice()">🖨️ Print</button>
                <button onclick="closeInvoice()" style="background:#a0aec0;">Close</button>
            </div>
        </div>
    </div>
    
    <div id="toast"></div>
    
    <script>
        let cart = [];
        
        // Dark Mode
        function toggleDarkMode() {
            document.body.classList.toggle('dark-mode');
            localStorage.setItem('darkMode', document.body.classList.contains('dark-mode'));
            showToast(localStorage.getItem('darkMode') === 'true' ? 'Dark mode enabled' : 'Light mode enabled', 'success');
        }
        if (localStorage.getItem('darkMode') === 'true') document.body.classList.add('dark-mode');
        
        function showToast(message, type) {
            let toast = document.getElementById('toast');
            toast.textContent = message;
            toast.style.background = type === 'success' ? '#48bb78' : '#e53e3e';
            toast.style.color = 'white';
            toast.style.display = 'block';
            setTimeout(() => toast.style.display = 'none', 3000);
        }
        
        function addToCart() {
            const select = document.getElementById('medicineSelect');
            const quantity = parseInt(document.getElementById('quantity').value);
            if (!select.value) { alert('Please select a medicine'); return; }
            
            const opt = select.options[select.selectedIndex];
            const batchId = parseInt(select.value);
            const medicineId = parseInt(opt.dataset.medicineid);
            const medicineName = opt.dataset.name;
            const price = parseFloat(opt.dataset.price);
            const maxStock = parseInt(opt.dataset.stock);
            
            if (quantity < 1 || isNaN(quantity)) { alert('Enter valid quantity'); return; }
            if (quantity > maxStock) { alert('Only ' + maxStock + ' units available'); return; }
            
            let found = false;
            for (let i = 0; i < cart.length; i++) {
                if (cart[i].batchId === batchId) {
                    if (cart[i].quantity + quantity > maxStock) { alert('Total would exceed stock'); return; }
                    cart[i].quantity += quantity;
                    cart[i].subtotal = cart[i].quantity * cart[i].price;
                    found = true;
                    break;
                }
            }
            if (!found) {
                cart.push({ batchId, medicineId, medicineName, quantity, price, subtotal: price * quantity });
            }
            updateCartDisplay();
            document.getElementById('quantity').value = 1;
            showToast(medicineName + ' added to cart', 'success');
        }
        
        function removeFromCart(index) {
            cart.splice(index, 1);
            updateCartDisplay();
            showToast('Item removed', 'info');
        }
        
        function clearCart() {
            if (cart.length > 0 && confirm('Clear entire cart?')) {
                cart = [];
                updateCartDisplay();
                showToast('Cart cleared', 'info');
            }
        }
        
        function updateCartDisplay() {
            const tbody = document.getElementById('cartBody');
            let total = 0, html = '';
            if (cart.length === 0) {
                html = '<tr><td colspan="5" class="empty-cart">Cart is empty</td></tr>';
            } else {
                for (let i = 0; i < cart.length; i++) {
                    total += cart[i].subtotal;
                    html += '<tr>' +
                        '<td>' + cart[i].medicineName + '</td>' +
                        '<td>' + cart[i].quantity + '</td>' +
                        '<td>$' + cart[i].price.toFixed(2) + '</td>' +
                        '<td>$' + cart[i].subtotal.toFixed(2) + '</td>' +
                        '<td><button onclick="removeFromCart(' + i + ')" class="btn-remove">Remove</button></td>' +
                        '</tr>';
                }
            }
            tbody.innerHTML = html;
            document.getElementById('totalAmount').innerHTML = 'Total: $' + total.toFixed(2);
            
            let hiddenHtml = '';
            for (let i = 0; i < cart.length; i++) {
                hiddenHtml += '<input type="hidden" name="batchId" value="' + cart[i].batchId + '">';
                hiddenHtml += '<input type="hidden" name="medicineId" value="' + cart[i].medicineId + '">';
                hiddenHtml += '<input type="hidden" name="quantity" value="' + cart[i].quantity + '">';
                hiddenHtml += '<input type="hidden" name="price" value="' + cart[i].price + '">';
            }
            document.getElementById('hiddenFields').innerHTML = hiddenHtml;
        }
        
        function showInvoice() {
            if (cart.length === 0) { alert('Cart is empty!'); return; }
            let html = '<table style="width:100%; border-collapse:collapse;">' +
                '<tr style="background:#f5f5f5;"><th>Item</th><th>Qty</th><th>Price</th><th>Total</th></tr>';
            let total = 0;
            for (let item of cart) {
                html += '<tr><td>' + item.medicineName + '</td><td>' + item.quantity + '</td><td>$' + item.price.toFixed(2) + '</td><td>$' + item.subtotal.toFixed(2) + '</td></tr>';
                total += item.subtotal;
            }
            html += '<tr><td colspan="3" style="text-align:right"><strong>Grand Total:</strong></td><td><strong>$' + total.toFixed(2) + '</strong></td></tr>';
            html += '</table>';
            document.getElementById('invoiceContent').innerHTML = html;
            document.getElementById('invoiceModal').style.display = 'flex';
        }
        
        function closeInvoice() { document.getElementById('invoiceModal').style.display = 'none'; }
        function printInvoice() { window.print(); }
        
        document.getElementById('saleForm').onsubmit = function() {
            if (cart.length === 0) { alert('Cart is empty!'); return false; }
            showToast('Processing sale...', 'info');
            return true;
        };
        
        document.getElementById('quantity').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') addToCart();
        });
        
        console.log('sellMedicine.jsp loaded');
    </script>
</body>
</html>