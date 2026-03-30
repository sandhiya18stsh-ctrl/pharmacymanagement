package com.pharmacy.dao;

import com.pharmacy.model.Medicine;
import com.pharmacy.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicineDAO {
    
    public boolean addMedicine(Medicine medicine) {
        String sql = "INSERT INTO medicines (medicine_id, medicine_name, generic_name, category, manufacturer, unit_price, reorder_level) VALUES (seq_medicines.NEXTVAL, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, medicine.getMedicineName());
            ps.setString(2, medicine.getGenericName());
            ps.setString(3, medicine.getCategory());
            ps.setString(4, medicine.getManufacturer());
            ps.setDouble(5, medicine.getUnitPrice());
            ps.setInt(6, medicine.getReorderLevel());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    public List<Medicine> getAllMedicines() {
        List<Medicine> medicines = new ArrayList<>();
        String sql = "SELECT * FROM medicines ORDER BY medicine_name";
        Connection conn = null;
        Statement st = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            st = conn.createStatement();
            rs = st.executeQuery(sql);
            
            while (rs.next()) {
                Medicine m = new Medicine();
                m.setMedicineId(rs.getInt("medicine_id"));
                m.setMedicineName(rs.getString("medicine_name"));
                m.setGenericName(rs.getString("generic_name"));
                m.setCategory(rs.getString("category"));
                m.setManufacturer(rs.getString("manufacturer"));
                m.setUnitPrice(rs.getDouble("unit_price"));
                m.setReorderLevel(rs.getInt("reorder_level"));
                medicines.add(m);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, st, rs);
        }
        return medicines;
    }
    
    public Medicine getMedicineById(int id) {
        String sql = "SELECT * FROM medicines WHERE medicine_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                Medicine m = new Medicine();
                m.setMedicineId(rs.getInt("medicine_id"));
                m.setMedicineName(rs.getString("medicine_name"));
                m.setGenericName(rs.getString("generic_name"));
                m.setCategory(rs.getString("category"));
                m.setManufacturer(rs.getString("manufacturer"));
                m.setUnitPrice(rs.getDouble("unit_price"));
                m.setReorderLevel(rs.getInt("reorder_level"));
                return m;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return null;
    }
    
    public List<Medicine> searchMedicines(String keyword) {
        List<Medicine> medicines = new ArrayList<>();
        String sql = "SELECT * FROM medicines WHERE LOWER(medicine_name) LIKE LOWER(?) OR LOWER(generic_name) LIKE LOWER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, "%" + keyword + "%");
            ps.setString(2, "%" + keyword + "%");
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Medicine m = new Medicine();
                m.setMedicineId(rs.getInt("medicine_id"));
                m.setMedicineName(rs.getString("medicine_name"));
                m.setGenericName(rs.getString("generic_name"));
                m.setCategory(rs.getString("category"));
                m.setManufacturer(rs.getString("manufacturer"));
                m.setUnitPrice(rs.getDouble("unit_price"));
                m.setReorderLevel(rs.getInt("reorder_level"));
                medicines.add(m);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return medicines;
    }
    
    public boolean updateMedicine(Medicine medicine) {
        String sql = "UPDATE medicines SET medicine_name = ?, generic_name = ?, category = ?, manufacturer = ?, unit_price = ?, reorder_level = ? WHERE medicine_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, medicine.getMedicineName());
            ps.setString(2, medicine.getGenericName());
            ps.setString(3, medicine.getCategory());
            ps.setString(4, medicine.getManufacturer());
            ps.setDouble(5, medicine.getUnitPrice());
            ps.setInt(6, medicine.getReorderLevel());
            ps.setInt(7, medicine.getMedicineId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    public boolean deleteMedicine(int medicineId) {
        String sql = "DELETE FROM medicines WHERE medicine_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, medicineId);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    public List<Medicine> getLowStockMedicines() {
        List<Medicine> lowStock = new ArrayList<>();
        String sql = "SELECT m.*, NVL(SUM(b.quantity), 0) as total_stock FROM medicines m LEFT JOIN batches b ON m.medicine_id = b.medicine_id AND b.expiry_date > SYSDATE GROUP BY m.medicine_id, m.medicine_name, m.generic_name, m.category, m.manufacturer, m.unit_price, m.reorder_level, m.created_at HAVING NVL(SUM(b.quantity), 0) < m.reorder_level";
        Connection conn = null;
        Statement st = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            st = conn.createStatement();
            rs = st.executeQuery(sql);
            
            while (rs.next()) {
                Medicine m = new Medicine();
                m.setMedicineId(rs.getInt("medicine_id"));
                m.setMedicineName(rs.getString("medicine_name"));
                m.setGenericName(rs.getString("generic_name"));
                m.setCategory(rs.getString("category"));
                m.setManufacturer(rs.getString("manufacturer"));
                m.setUnitPrice(rs.getDouble("unit_price"));
                m.setReorderLevel(rs.getInt("reorder_level"));
                lowStock.add(m);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, st, rs);
        }
        return lowStock;
    }
}