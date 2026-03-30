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
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.google.gson.Gson;

@WebServlet("/medicines")
public class MedicineServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();
    private BatchDAO batchDAO = new BatchDAO();
    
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
            case "search":
                searchMedicines(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "delete":
                deleteMedicine(request, response);
                break;
            case "lowstock":
                showLowStock(request, response);
                break;
            case "stockdata":
                getStockData(request, response);
                break;
            default:
                listMedicines(request, response);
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
            addMedicine(request, response);
        } else if ("update".equals(action)) {
            updateMedicine(request, response);
        }
    }
    
    private void listMedicines(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Medicine> medicines = medicineDAO.getAllMedicines();
        request.setAttribute("medicines", medicines);
        request.getRequestDispatcher("/viewStock.jsp").forward(request, response);
    }
    
    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/addMedicine.jsp").forward(request, response);
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Medicine medicine = medicineDAO.getMedicineById(id);
        request.setAttribute("medicine", medicine);
        request.getRequestDispatcher("/editMedicine.jsp").forward(request, response);
    }
    
    private void addMedicine(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String name = request.getParameter("medicineName");
            String generic = request.getParameter("genericName");
            String category = request.getParameter("category");
            String manufacturer = request.getParameter("manufacturer");
            double price = Double.parseDouble(request.getParameter("unitPrice"));
            int reorder = Integer.parseInt(request.getParameter("reorderLevel"));
            
            Medicine medicine = new Medicine(name, generic, category, manufacturer, price, reorder);
            
            if (medicineDAO.addMedicine(medicine)) {
                response.sendRedirect(request.getContextPath() + "/medicines?success=added");
            } else {
                response.sendRedirect(request.getContextPath() + "/medicines?action=add&error=true");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/medicines?action=add&error=invalid");
        }
    }
    
    private void updateMedicine(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("medicineId"));
            String name = request.getParameter("medicineName");
            String generic = request.getParameter("genericName");
            String category = request.getParameter("category");
            String manufacturer = request.getParameter("manufacturer");
            double price = Double.parseDouble(request.getParameter("unitPrice"));
            int reorder = Integer.parseInt(request.getParameter("reorderLevel"));
            
            Medicine medicine = new Medicine(name, generic, category, manufacturer, price, reorder);
            medicine.setMedicineId(id);
            
            if (medicineDAO.updateMedicine(medicine)) {
                response.sendRedirect(request.getContextPath() + "/medicines?success=updated");
            } else {
                response.sendRedirect(request.getContextPath() + "/medicines?action=edit&id=" + id + "&error=true");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/medicines?error=invalid");
        }
    }
    
    private void deleteMedicine(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        if (medicineDAO.deleteMedicine(id)) {
            response.sendRedirect(request.getContextPath() + "/medicines?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/medicines?error=delete");
        }
    }
    
    private void searchMedicines(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<Medicine> medicines = medicineDAO.searchMedicines(keyword);
        request.setAttribute("medicines", medicines);
        request.setAttribute("searchKeyword", keyword);
        request.getRequestDispatcher("/viewStock.jsp").forward(request, response);
    }
    
    private void showLowStock(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Medicine> lowStock = medicineDAO.getLowStockMedicines();
        request.setAttribute("medicines", lowStock);
        request.setAttribute("lowStockAlert", true);
        request.getRequestDispatcher("/viewStock.jsp").forward(request, response);
    }
    
    private void getStockData(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        List<Medicine> medicines = medicineDAO.getAllMedicines();
        List<String> names = new ArrayList<>();
        List<Integer> stocks = new ArrayList<>();
        
        // Get stock for each medicine from batches
        for (Medicine m : medicines) {
            names.add(m.getMedicineName());
            List<Batch> batches = batchDAO.getBatchesByMedicineId(m.getMedicineId());
            int totalStock = 0;
            for (Batch b : batches) {
                totalStock += b.getQuantity();
            }
            stocks.add(totalStock);
        }
        
        Map<String, Object> data = new HashMap<>();
        data.put("names", names);
        data.put("stocks", stocks);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(new Gson().toJson(data));
    }
}