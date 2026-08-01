/* ============================================================================
   FILE    : 04_business_analysis.sql
   PURPOSE : Answer business questions around pricing strategy, inventory
             health, and revenue contribution using the cleaned Zepto dataset.
   ============================================================================ */

-- ============================================================================
-- SECTION A: PRICING & DISCOUNT STRATEGY
-- ============================================================================

-- Q1. Top 10 best-value products based on discount percentage
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;

-- Q2. High-MRP products that are currently out of stock (potential lost revenue)
SELECT DISTINCT name, mrp
FROM zepto
WHERE outOfStock = TRUE
  AND mrp > 300
ORDER BY mrp DESC;

-- Q3. Products with MRP > ₹500 but discount below 10% (under-discounted premium items)
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500
  AND discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC;

-- Q4. Top 5 categories offering the highest average discount percentage
SELECT category,
       ROUND(AVG(discountPercent), 2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;

-- ============================================================================
-- SECTION B: REVENUE & INVENTORY
-- ============================================================================

-- Q5. Estimated revenue per category (selling price x available quantity)
SELECT category,
       SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue DESC;

-- Q6. Price-per-gram for products above 100g — surfaces the best value-for-money items
SELECT DISTINCT name, weightInGms, discountedSellingPrice,
       ROUND(discountedSellingPrice / weightInGms, 2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram;

-- Q7. Classify products into weight tiers: Low (<1kg), Medium (1-5kg), Bulk (>5kg)
SELECT DISTINCT name, weightInGms,
       CASE
           WHEN weightInGms < 1000 THEN 'Low'
           WHEN weightInGms < 5000 THEN 'Medium'
           ELSE 'Bulk'
       END AS weight_category
FROM zepto;

-- Q8. Total inventory weight per category (relevant for logistics/warehousing)
SELECT category,
       SUM(weightInGms * availableQuantity) AS total_weight_grams
FROM zepto
GROUP BY category
ORDER BY total_weight_grams DESC;

-- ============================================================================
-- SECTION C: ADVANCED ANALYSIS (Window Functions & CTEs)
-- ============================================================================

-- Q9. Rank products by discount percentage WITHIN each category
--     Useful for merchandising: highlight the single best deal per category.
WITH ranked_discounts AS (
    SELECT category,
           name,
           discountPercent,
           DENSE_RANK() OVER (
               PARTITION BY category
               ORDER BY discountPercent DESC
           ) AS discount_rank
    FROM zepto
)
SELECT category, name, discountPercent
FROM ranked_discounts
WHERE discount_rank = 1
ORDER BY category;

-- Q10. Each category's share of total estimated revenue (%)
--      Answers: "which categories should we prioritize for stock replenishment?"
WITH category_revenue AS (
    SELECT category,
           SUM(discountedSellingPrice * availableQuantity) AS total_revenue
    FROM zepto
    GROUP BY category
)
SELECT category,
       total_revenue,
       ROUND(
           100.0 * total_revenue / SUM(total_revenue) OVER (), 2
       ) AS revenue_share_pct
FROM category_revenue
ORDER BY revenue_share_pct DESC;

-- Q11. Out-of-stock rate per category — flags categories with the highest
--      fulfillment/inventory risk relative to their total SKU count.
SELECT category,
       COUNT(*) AS total_skus,
       SUM(CASE WHEN outOfStock = TRUE THEN 1 ELSE 0 END) AS out_of_stock_skus,
       ROUND(
           100.0 * SUM(CASE WHEN outOfStock = TRUE THEN 1 ELSE 0 END) / COUNT(*), 2
       ) AS out_of_stock_rate_pct
FROM zepto
GROUP BY category
ORDER BY out_of_stock_rate_pct DESC;
