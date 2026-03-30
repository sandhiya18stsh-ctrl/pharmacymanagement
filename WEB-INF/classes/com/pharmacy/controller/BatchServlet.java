package com.pharmacy.controller;

import com.pharmacy.dao.BatchDAO;
import com.pharmacy.dao.MedicineDAO;
import com.pharmacy.model.Batch;
import com.pharmacy.model.Medicine;
import com.pharmacy.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/batches")
public class BatchServlet extends HttpServlet {
    private BatchDAO batchDAO = new BatchDAO();
    private MedicineDAO medicineDAO = new MedicineDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        if (action == null) action = "list";
        
        switch (action) {
            case "add":
                showAddForm(request, response);
                break;
            case "byMedicine":
                showByMedicine(request, response);
                break;
            case "new":
                showNewSaleForm(request, response);
                break;
            default:
                listBatches(request, response);
                break;
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addBatch(request, response);
        }
    }
    
    /**
     * Show form to add new batch
     */
    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Medicine> medicines = medicineDAO.getAllMedicines();
        request.setAttribute("medicines", medicines);
        request.getRequestDispatcher("/addBatch.jsp").forward(request, response);
    }
    
    /**
     * Add a new batch to inventory
     */
    private void addBatch(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            int medicineId = Integer.parseInt(request.getParameter("medicineId"));
            String batchNumber = request.getParameter("batchNumber");
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            double purchasePrice = Double.parseDouble(request.getParameter("purchasePrice"));
            LocalDate manufacturingDate = LocalDate.parse(request.getParameter("manufacturingDate"));
            LocalDate expiryDate = LocalDate.parse(request.getParameter("expiryDate"));
            
            // Validate expiry date
            if (expiryDate.isBefore(LocalDate.now())) {
                response.sendRedirect(request.getContextPath() + "/batches?action=add&error=expired");
                return;
            }
            
            // Validate manufacturing date
            if (manufacturingDate.isAfter(LocalDate.now())) {
                response.sendRedirect(request.getContextPath() + "/batches?action=add&error=future");
                return;
            }
            
            // Validate quantity
            if (quantity <= 0) {
                response.sendRedirect(request.getContextPath() + "/batches?action=add&error=quantity");
                return;
            }
            
            Batch batch = new Batch();
            batch.setMedicineId(medicineId);
            batch.setBatchNumber(batchNumber);
            batch.setQuantity(quantity);
            batch.setPurchasePrice(purchasePrice);
            batch.setManufacturingDate(manufacturingDate);
            batch.setExpiryDate(expiryDate);
            
            if (batchDAO.addBatch(batch)) {
                response.sendRedirect(request.getContextPath() + "/batches?success=added");
            } else {
                response.sendRedirect(request.getContextPath() + "/batches?action=add&error=true");
            }
        } catch (NumberFormatException e) {
            System.err.println("Number format error in addBatch: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/batches?action=add&error=invalid");
        } catch (Exception e) {
            System.err.println("Error adding batch: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/batches?action=add&error=true");
        }
    }
    
    /**
     * List all available batches (non-expired with stock > 0)
     */
    private void listBatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Batch> batches = batchDAO.getAvailableBatches();
        request.setAttribute("batches", batches);
        request.getRequestDispatcher("/viewBatches.jsp").forward(request, response);
    }
    
    /**
     * Show batches for a specific medicine
     */
    private void showByMedicine(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            int medicineId = Integer.parseInt(request.getParameter("medicineId"));
            List<Batch> batches = batchDAO.getBatchesByMedicineId(medicineId);
            Medicine medicine = medicineDAO.getMedicineById(medicineId);
            request.setAttribute("batches", batches);
            request.setAttribute("medicineName", medicine != null ? medicine.getMedicineName() : null);
            request.getRequestDispatcher("/viewBatches.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/batches");
        }
    }
    
    /**
     * Show batches for sale (used by sellMedicine.jsp)
     */
    private void showNewSaleForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Batch> batches = batchDAO.getAvailableBatches();
        request.setAttribute("batches", batches);
        request.getRequestDispatcher("/sellMedicine.jsp").forward(request, response);
    }
}