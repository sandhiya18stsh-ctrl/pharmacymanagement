package com.pharmacy.model;

import java.util.ArrayList;
import java.util.List;

public class Sale {
    private int saleId;
    private int userId;
    private String userName;
    private String customerName;
    private String customerPhone;
    private double totalAmount;
    private String paymentMethod;
    private String saleDate;
    private List<SaleDetail> saleDetails;
    
    public Sale() {
        this.saleDetails = new ArrayList<>();
    }
    
    // Getters and Setters
    public int getSaleId() { return saleId; }
    public void setSaleId(int saleId) { this.saleId = saleId; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }
    
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    
    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
    
    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    
    public String getSaleDate() { return saleDate; }
    public void setSaleDate(String saleDate) { this.saleDate = saleDate; }
    
    public List<SaleDetail> getSaleDetails() { return saleDetails; }
    public void setSaleDetails(List<SaleDetail> saleDetails) { this.saleDetails = saleDetails; }
    
    public void addSaleDetail(SaleDetail detail) {
        this.saleDetails.add(detail);
        this.totalAmount += detail.getSubtotal();
    }
}

// Make SaleDetail a separate public class (still in same file, but now public)
class SaleDetail {
    private int saleDetailId;
    private int saleId;
    private int medicineId;
    private String medicineName;
    private int batchId;
    private String batchNumber;
    private int quantity;
    private double unitPrice;
    private double subtotal;
    
    // Getters and Setters
    public int getSaleDetailId() { return saleDetailId; }
    public void setSaleDetailId(int saleDetailId) { this.saleDetailId = saleDetailId; }
    
    public int getSaleId() { return saleId; }
    public void setSaleId(int saleId) { this.saleId = saleId; }
    
    public int getMedicineId() { return medicineId; }
    public void setMedicineId(int medicineId) { this.medicineId = medicineId; }
    
    public String getMedicineName() { return medicineName; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }
    
    public int getBatchId() { return batchId; }
    public void setBatchId(int batchId) { this.batchId = batchId; }
    
    public String getBatchNumber() { return batchNumber; }
    public void setBatchNumber(String batchNumber) { this.batchNumber = batchNumber; }
    
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    
    public double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }
    
    public double getSubtotal() { return subtotal; }
    public void setSubtotal(double subtotal) { this.subtotal = subtotal; }
}