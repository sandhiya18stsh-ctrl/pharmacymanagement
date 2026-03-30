package com.pharmacy.controller;

import com.pharmacy.dao.BatchDAO;
import com.pharmacy.dao.MedicineDAO;
import com.pharmacy.dao.SaleDAO;
import com.pharmacy.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import com.google.gson.Gson;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();
    private SaleDAO saleDAO = new SaleDAO();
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
        
        if ("stats".equals(action)) {
            getStats(request, response);
        } else {
            User user = (User) session.getAttribute("user");
            
            // Get stats for dashboard
            request.setAttribute("totalMedicines", medicineDAO.getAllMedicines().size());
            request.setAttribute("todaySales", saleDAO.getDailyTotal(LocalDate.now().toString()));
            request.setAttribute("expiringSoon", batchDAO.getExpiringBatches(30).size());
            
            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
        }
    }
    
    private void getStats(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        Map<String, Object> data = new HashMap<>();
        data.put("totalMedicines", medicineDAO.getAllMedicines().size());
        data.put("todaySales", saleDAO.getDailyTotal(LocalDate.now().toString()));
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(new Gson().toJson(data));
    }
}