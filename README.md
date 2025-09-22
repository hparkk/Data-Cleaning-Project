# Layoffs Data Cleaning Pipeline (MySQL)

This repository contains a **SQL pipeline** for cleaning and preparing a layoffs dataset.  
The script removes duplicates, standardizes text and numeric fields, handles null values, and drops unnecessary columns, making the data ready for analysis or modeling.

---

## Dataset
- **Source:** `layoffs.xlsx` (Excel file) 

---

## Cleaning Steps
1. **Create Staging Table** – Copies raw data to keep the original safe.  
2. **Remove Duplicates** – Uses `ROW_NUMBER()` to identify and delete duplicate records.  
3. **Standardize Data** – Trims company names, normalizes industry and country fields, converts date column to `DATE` type.  
4. **Handle Null / Blank Values** – Converts empty strings to `NULL`, fills missing industries, removes rows with no meaningful layoff data.  

---

## Verification
After each cleaning step, the script includes queries to verify:  
- Staging table creation  
- Duplicate removal  
- Field standardization (company, industry, country, date)  
- Null handling  
- Column removal  

This ensures the cleaning process worked correctly.
