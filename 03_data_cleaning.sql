/* ============================================================================
   FILE    : 03_data_cleaning.sql
   PURPOSE : Clean the raw Zepto dataset so it is analysis-ready:
               (a) remove invalid/zero-priced listings
               (b) normalize currency units from paise to rupees
   ============================================================================ */

-- 1. Inspect invalid rows where price fields are zero (data entry errors)
SELECT *
FROM zepto
WHERE mrp = 0
   OR discountedSellingPrice = 0;

-- 2. Remove invalid rows — a product cannot legitimately have an MRP of ₹0
DELETE FROM zepto
WHERE mrp = 0;

-- 3. Normalize currency: source values are stored in paise (1 rupee = 100 paise)
UPDATE zepto
SET mrp                    = mrp / 100.0,
    discountedSellingPrice = discountedSellingPrice / 100.0;

-- 4. Verify the conversion
SELECT mrp, discountedSellingPrice
FROM zepto
LIMIT 10;
