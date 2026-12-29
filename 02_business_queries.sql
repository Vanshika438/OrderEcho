SELECT name
FROM sqlite_master
WHERE type = 'table';


SELECT * FROM orders LIMIT 5;
SELECT * FROM customers LIMIT 5;
SELECT * FROM items LIMIT 5;
SELECT * FROM products LIMIT 5;

-- One time Buyer Or Repeat Buyer
WITH customer_orders AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    INNER JOIN orders o 
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_orders > 1 THEN 'Repeat Buyer'
        ELSE 'One-Time Buyer'
    END AS customer_type,
    COUNT(*) AS num_customers,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS pct_of_customers
FROM customer_orders
GROUP BY customer_type;


-- Late Delivery Rate By State
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    SUM(o.is_late) AS late_orders,
    ROUND(SUM(o.is_late) * 100.0 / COUNT(o.order_id), 2) AS late_pct,
    ROUND(AVG(o.delivery_delay_days), 1) AS avg_delay_days
FROM orders o
INNER JOIN customers c 
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
HAVING COUNT(o.order_id) >= 100
ORDER BY late_pct DESC
LIMIT 10;

-- Top 5 Product Category
WITH monthly_cat_rev AS (
    SELECT 
        strftime('%Y-%m', o.order_purchase_timestamp) AS order_month,
        p.product_category_name_english AS category,
        ROUND(SUM(i.price), 2) AS revenue
    FROM orders o
    INNER JOIN items i 
        ON o.order_id = i.order_id
    LEFT JOIN products p 
        ON i.product_id = p.product_id
    GROUP BY order_month, category
),
rev_with_lag AS (
    SELECT 
        order_month,
        category,
        revenue,
        LAG(revenue) OVER (
            PARTITION BY category 
            ORDER BY order_month
        ) AS prev_revenue
    FROM monthly_cat_rev
),
ranked_growth AS (
    SELECT 
        order_month,
        category,
        revenue,
        prev_revenue,
        ROUND(
            (revenue - prev_revenue) * 100.0 / NULLIF(prev_revenue, 0),
            2
        ) AS mom_growth_pct,
        ROW_NUMBER() OVER (
            PARTITION BY order_month 
            ORDER BY (revenue - prev_revenue) * 100.0 / NULLIF(prev_revenue, 0) DESC
        ) AS rn
    FROM rev_with_lag
    WHERE prev_revenue > 500 -- ignore tiny categories that distort % growth
)
SELECT 
    order_month,
    category,
    revenue,
    prev_revenue,
    mom_growth_pct
FROM ranked_growth
WHERE rn <= 5
ORDER BY order_month DESC, mom_growth_pct DESC
LIMIT 15;