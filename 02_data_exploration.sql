/* ============================================================================
   FILE    : 02_data_exploration.sql
   PURPOSE : Initial (EDA) exploration of the raw Zepto dataset — understand
             volume, structure, category spread, and stock status before any
             cleaning is applied.
   ============================================================================ */

-- 1. How many SKUs are in the raw dataset?
SELECT COUNT(*) AS total_skus
FROM zepto;

-- 2. Preview a sample of the raw data
SELECT *
FROM zepto
LIMIT 10;

-- 3. Check for missing/null values across all critical columns
SELECT *
FROM zepto
WHERE name IS NULL
   OR category IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR availableQuantity IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;

-- 4. What product categories exist in the catalog?
SELECT DISTINCT category
FROM zepto
ORDER BY category;

-- 5. Stock status breakdown — how many SKUs are in stock vs. out of stock?
SELECT outOfStock,
       COUNT(sku_id) AS sku_count
FROM zepto
GROUP BY outOfStock;

-- 6. Products listed multiple times (same name, different SKU/pack size)
SELECT name,
       COUNT(sku_id) AS number_of_skus
FROM zepto
GROUP BY name
HAVING COUNT(sku_id) > 1
ORDER BY number_of_skus DESC;
