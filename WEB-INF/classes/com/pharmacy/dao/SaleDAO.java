package com.pharmacy.dao;

import com.pharmacy.model.Sale;
import com.pharmacy.model.SaleDetail;
import com.pharmacy.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SaleDAO {
    private BatchDAO batchDAO = new BatchDAO();
    
    public boolean processSale(Sale sale) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Insert sale
            String saleSql = "INSERT INTO sales (sale_id, user_id, customer_name, customer_phone, total_amount, payment_method) VALUES (seq_sales.NEXTVAL, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(saleSql);
            ps.setInt(1, sale.getUserId());
            ps.setString(2, sale.getCustomerName());
            ps.setString(3, sale.getCustomerPhone());
            ps.setDouble(4, sale.getTotalAmount());
            ps.setString(5, sale.getPaymentMethod());
            ps.executeUpdate();
            
            // Get sale ID
            Statement st = conn.createStatement();
            rs = st.executeQuery("SELECT seq_sales.CURRVAL FROM DUAL");
            int saleId = 0;
            if (rs.next()) {
                saleId = rs.getInt(1);
            }
            st.close();
            
            // Insert sale details
            String detailSql = "INSERT INTO sales_details (sale_detail_id, sale_id, medicine_id, batch_id, quantity, unit_price, subtotal) VALUES (seq_sales_details.NEXTVAL, ?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(detailSql);
            
            for (SaleDetail detail : sale.getSaleDetails()) {
                // Reduce stock
                boolean stockUpdated = batchDAO.reduceStock(detail.getBatchId(), detail.getQuantity());
                if (!stockUpdated) {
                    conn.rollback();
                    return false;
                }
                
                ps.setInt(1, saleId);
                ps.setInt(2, detail.getMedicineId());
                ps.setInt(3, detail.getBatchId());
                ps.setInt(4, detail.getQuantity());
                ps.setDouble(5, detail.getUnitPrice());
                ps.setDouble(6, detail.getSubtotal());
                ps.addBatch();
            }
            
            ps.executeBatch();
            conn.commit();
            sale.setSaleId(saleId);
            return true;
            
        } catch (SQLException e) {
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            return false;
        } finally {
            try { if (conn != null) conn.setAutoCommit(true); } catch (SQLException e) {}
            DBConnection.closeConnection(conn, ps, rs);
        }
    }
    
    public List<Sale> getAllSales() {
        List<Sale> sales = new ArrayList<>();
        String sql = "SELECT s.*, u.full_name FROM sales s JOIN users u ON s.user_id = u.user_id ORDER BY s.sale_date DESC";
        Connection conn = null;
        Statement st = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            st = conn.createStatement();
            rs = st.executeQuery(sql);
            
            while (rs.next()) {
                Sale s = new Sale();
                s.setSaleId(rs.getInt("sale_id"));
                s.setUserId(rs.getInt("user_id"));
                s.setUserName(rs.getString("full_name"));
                s.setCustomerName(rs.getString("customer_name"));
                s.setCustomerPhone(rs.getString("customer_phone"));
                s.setTotalAmount(rs.getDouble("total_amount"));
                s.setPaymentMethod(rs.getString("payment_method"));
                s.setSaleDate(rs.getString("sale_date"));
                sales.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, st, rs);
        }
        return sales;
    }
    
    public double getDailyTotal(String date) {
        String sql = "SELECT NVL(SUM(total_amount), 0) FROM sales WHERE TRUNC(sale_date) = TO_DATE(?, 'YYYY-MM-DD')";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, date);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return 0;
    }
}