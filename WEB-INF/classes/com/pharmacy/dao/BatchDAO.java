package com.pharmacy.dao;

import com.pharmacy.model.Batch;
import com.pharmacy.util.DBConnection;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class BatchDAO {
    
    // Add new batch
    public boolean addBatch(Batch batch) {
        String sql = "INSERT INTO batches (batch_id, medicine_id, batch_number, quantity, purchase_price, manufacturing_date, expiry_date) VALUES (seq_batches.NEXTVAL, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, batch.getMedicineId());
            ps.setString(2, batch.getBatchNumber());
            ps.setInt(3, batch.getQuantity());
            ps.setDouble(4, batch.getPurchasePrice());
            ps.setDate(5, batch.getManufacturingDate() != null ? Date.valueOf(batch.getManufacturingDate()) : null);
            ps.setDate(6, Date.valueOf(batch.getExpiryDate()));
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    // Get all available batches (non-expired with stock > 0)
    public List<Batch> getAvailableBatches() {
        List<Batch> batches = new ArrayList<>();
        String sql = "SELECT b.*, m.medicine_name FROM batches b JOIN medicines m ON b.medicine_id = m.medicine_id WHERE b.expiry_date > SYSDATE AND b.quantity > 0 ORDER BY b.expiry_date";
        Connection conn = null;
        Statement st = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            st = conn.createStatement();
            rs = st.executeQuery(sql);
            
            while (rs.next()) {
                Batch b = new Batch();
                b.setBatchId(rs.getInt("batch_id"));
                b.setMedicineId(rs.getInt("medicine_id"));
                b.setMedicineName(rs.getString("medicine_name"));
                b.setBatchNumber(rs.getString("batch_number"));
                b.setQuantity(rs.getInt("quantity"));
                b.setPurchasePrice(rs.getDouble("purchase_price"));
                
                Date expDate = rs.getDate("expiry_date");
                if (expDate != null) {
                    b.setExpiryDate(expDate.toLocalDate());
                }
                batches.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, st, rs);
        }
        return batches;
    }
    
    // Get batches by medicine ID
    public List<Batch> getBatchesByMedicineId(int medicineId) {
        List<Batch> batches = new ArrayList<>();
        String sql = "SELECT b.*, m.medicine_name FROM batches b JOIN medicines m ON b.medicine_id = m.medicine_id WHERE b.medicine_id = ? AND b.quantity > 0 ORDER BY b.expiry_date";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, medicineId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Batch b = new Batch();
                b.setBatchId(rs.getInt("batch_id"));
                b.setMedicineId(rs.getInt("medicine_id"));
                b.setMedicineName(rs.getString("medicine_name"));
                b.setBatchNumber(rs.getString("batch_number"));
                b.setQuantity(rs.getInt("quantity"));
                b.setPurchasePrice(rs.getDouble("purchase_price"));
                
                Date expDate = rs.getDate("expiry_date");
                if (expDate != null) {
                    b.setExpiryDate(expDate.toLocalDate());
                }
                batches.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return batches;
    }
    
    // Reduce stock after sale
    public boolean reduceStock(int batchId, int quantity) {
        String sql = "UPDATE batches SET quantity = quantity - ? WHERE batch_id = ? AND quantity >= ?";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, quantity);
            ps.setInt(2, batchId);
            ps.setInt(3, quantity);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    // Update batch quantity
    public boolean updateBatchQuantity(int batchId, int newQuantity) {
        String sql = "UPDATE batches SET quantity = ? WHERE batch_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, newQuantity);
            ps.setInt(2, batchId);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
    
    // Get expiring batches (within given days)
    public List<Batch> getExpiringBatches(int days) {
        List<Batch> batches = new ArrayList<>();
        String sql = "SELECT b.*, m.medicine_name FROM batches b JOIN medicines m ON b.medicine_id = m.medicine_id WHERE b.expiry_date BETWEEN SYSDATE AND SYSDATE + ? AND b.quantity > 0 ORDER BY b.expiry_date";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, days);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Batch b = new Batch();
                b.setBatchId(rs.getInt("batch_id"));
                b.setMedicineId(rs.getInt("medicine_id"));
                b.setMedicineName(rs.getString("medicine_name"));
                b.setBatchNumber(rs.getString("batch_number"));
                b.setQuantity(rs.getInt("quantity"));
                b.setPurchasePrice(rs.getDouble("purchase_price"));
                
                Date expDate = rs.getDate("expiry_date");
                if (expDate != null) {
                    b.setExpiryDate(expDate.toLocalDate());
                }
                batches.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return batches;
    }
    
    // Get all batches (including expired)
    public List<Batch> getAllBatches() {
        List<Batch> batches = new ArrayList<>();
        String sql = "SELECT b.*, m.medicine_name FROM batches b JOIN medicines m ON b.medicine_id = m.medicine_id ORDER BY b.expiry_date";
        Connection conn = null;
        Statement st = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            st = conn.createStatement();
            rs = st.executeQuery(sql);
            
            while (rs.next()) {
                Batch b = new Batch();
                b.setBatchId(rs.getInt("batch_id"));
                b.setMedicineId(rs.getInt("medicine_id"));
                b.setMedicineName(rs.getString("medicine_name"));
                b.setBatchNumber(rs.getString("batch_number"));
                b.setQuantity(rs.getInt("quantity"));
                b.setPurchasePrice(rs.getDouble("purchase_price"));
                
                Date mfgDate = rs.getDate("manufacturing_date");
                if (mfgDate != null) {
                    b.setManufacturingDate(mfgDate.toLocalDate());
                }
                
                Date expDate = rs.getDate("expiry_date");
                if (expDate != null) {
                    b.setExpiryDate(expDate.toLocalDate());
                }
                batches.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, st, rs);
        }
        return batches;
    }
    
    // Check if batch exists
    public boolean batchExists(int batchId) {
        String sql = "SELECT COUNT(*) FROM batches WHERE batch_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, batchId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return false;
    }
    
    // Get total stock for a medicine
    public int getTotalStockByMedicine(int medicineId) {
        String sql = "SELECT NVL(SUM(quantity), 0) FROM batches WHERE medicine_id = ? AND expiry_date > SYSDATE";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, medicineId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.closeConnection(conn, ps, rs);
        }
        return 0;
    }
    
    // Delete batch (if needed)
    public boolean deleteBatch(int batchId) {
        String sql = "DELETE FROM batches WHERE batch_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, batchId);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.closeConnection(conn, ps, null);
        }
    }
}