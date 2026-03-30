package com.pharmacy.controller;

import com.pharmacy.dao.BatchDAO;
import com.pharmacy.dao.SaleDAO;
import com.pharmacy.model.*;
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

@WebServlet("/sales")
public class SaleServlet extends HttpServlet {
    private BatchDAO batchDAO = new BatchDAO();
    private SaleDAO saleDAO = new SaleDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("new".equals(action)) {
            List<Batch> batches = batchDAO.getAvailableBatches();
            request.setAttribute("batches", batches);
            request.getRequestDispatcher("/sellMedicine.jsp").forward(request, response);
        } else if ("report".equals(action)) {
            List<Sale> sales = saleDAO.getAllSales();
            request.setAttribute("sales", sales);
            request.getRequestDispatcher("/salesReport.jsp").forward(request, response);
        } else if ("weeklydata".equals(action)) {
            getWeeklyData(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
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
        
        if ("process".equals(action)) {
            processSale(request, response);
        }
    }
    
    private void processSale(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        Sale sale = new Sale();
        sale.setUserId(user.getUserId());
        
        String customerName = request.getParameter("customerName");
        String customerPhone = request.getParameter("customerPhone");
        sale.setCustomerName(customerName != null && !customerName.trim().isEmpty() ? customerName : "Walk-in");
        sale.setCustomerPhone(customerPhone != null ? customerPhone : "");
        sale.setPaymentMethod(request.getParameter("paymentMethod"));
        
        String[] batchIds = request.getParameterValues("batchId");
        String[] medicineIds = request.getParameterValues("medicineId");
        String[] quantities = request.getParameterValues("quantity");
        String[] prices = request.getParameterValues("price");
        
        if (batchIds == null || batchIds.length == 0) {
            response.sendRedirect(request.getContextPath() + "/sales?action=new&error=empty");
            return;
        }
        
        for (int i = 0; i < batchIds.length; i++) {
            try {
                int batchId = Integer.parseInt(batchIds[i]);
                int medicineId = Integer.parseInt(medicineIds[i]);
                int quantity = Integer.parseInt(quantities[i]);
                double price = Double.parseDouble(prices[i]);
                
                SaleDetail detail = new SaleDetail();
                detail.setBatchId(batchId);
                detail.setMedicineId(medicineId);
                detail.setQuantity(quantity);
                detail.setUnitPrice(price);
                detail.setSubtotal(quantity * price);
                sale.addSaleDetail(detail);
            } catch (NumberFormatException e) {}
        }
        
        if (sale.getSaleDetails().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/sales?action=new&error=invalid");
            return;
        }
        
        boolean success = saleDAO.processSale(sale);
        
        if (success) {
            response.sendRedirect(request.getContextPath() + "/sales?action=report&success=true");
        } else {
            response.sendRedirect(request.getContextPath() + "/sales?action=new&error=failed");
        }
    }
    
    private void getWeeklyData(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String[] days = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};
        List<Double> amounts = new ArrayList<>();
        
        for (int i = 0; i < 7; i++) {
            amounts.add(0.0);
        }
        
        List<Sale> sales = saleDAO.getAllSales();
        
        if (sales != null) {
            for (Sale s : sales) {
                String saleDateStr = s.getSaleDate();
                if (saleDateStr != null && saleDateStr.length() >= 10) {
                    try {
                        java.time.LocalDate date = java.time.LocalDate.parse(saleDateStr.substring(0, 10));
                        int dayOfWeek = date.getDayOfWeek().getValue() - 1;
                        if (dayOfWeek >= 0 && dayOfWeek < 7) {
                            amounts.set(dayOfWeek, amounts.get(dayOfWeek) + s.getTotalAmount());
                        }
                    } catch (Exception e) {}
                }
            }
        }
        
        Map<String, Object> data = new HashMap<>();
        data.put("days", days);
        data.put("amounts", amounts);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(new Gson().toJson(data));
    }
}