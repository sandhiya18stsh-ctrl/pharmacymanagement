package com.pharmacy.model;

public class Medicine {
    private int medicineId;
    private String medicineName;
    private String genericName;
    private String category;
    private String manufacturer;
    private double unitPrice;
    private int reorderLevel;
    
    public Medicine() {}
    
    public Medicine(String medicineName, String genericName, String category, 
                   String manufacturer, double unitPrice, int reorderLevel) {
        this.medicineName = medicineName;
        this.genericName = genericName;
        this.category = category;
        this.manufacturer = manufacturer;
        this.unitPrice = unitPrice;
        this.reorderLevel = reorderLevel;
    }
    
    // Getters and Setters
    public int getMedicineId() { return medicineId; }
    public void setMedicineId(int medicineId) { this.medicineId = medicineId; }
    
    public String getMedicineName() { return medicineName; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }
    
    public String getGenericName() { return genericName; }
    public void setGenericName(String genericName) { this.genericName = genericName; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public String getManufacturer() { return manufacturer; }
    public void setManufacturer(String manufacturer) { this.manufacturer = manufacturer; }
    
    public double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }
    
    public int getReorderLevel() { return reorderLevel; }
    public void setReorderLevel(int reorderLevel) { this.reorderLevel = reorderLevel; }
}