/* ============================================================================
   PROJECT   : Zepto Inventory & Pricing Analysis
   FILE      : 01_schema_and_setup.sql
   PURPOSE   : Create the database schema for the raw Zepto product catalog
               scraped from the Zepto quick-commerce platform.
   AUTHOR    : <Your Name>
   DATASET   : data/zepto_v2.csv (3,732 SKUs across 14 categories)
   ============================================================================ */

DROP TABLE IF EXISTS zepto;

CREATE TABLE zepto (
    sku_id                  SERIAL PRIMARY KEY,          -- unique identifier per SKU listing
    category                VARCHAR(120),                -- product category (e.g. Fruits & Vegetables)
    name                    VARCHAR(150) NOT NULL,        -- product display name
    mrp                     NUMERIC(8,2),                 -- maximum retail price (raw values stored in paise)
    discountPercent         NUMERIC(5,2),                 -- % discount applied to MRP
    availableQuantity       INTEGER,                      -- units currently available in inventory
    discountedSellingPrice  NUMERIC(8,2),                 -- actual selling price after discount (in paise)
    weightInGms             INTEGER,                      -- product weight in grams
    outOfStock              BOOLEAN,                      -- TRUE if the SKU is currently out of stock
    quantity                INTEGER                       -- package quantity/unit count
);

/* ----------------------------------------------------------------------------
   Import instructions (psql):
   \copy zepto(category, name, mrp, discountPercent, availableQuantity,
               discountedSellingPrice, weightInGms, outOfStock, quantity)
   FROM 'data/zepto_v2.csv' WITH (FORMAT csv, HEADER true);
   ---------------------------------------------------------------------------- */
