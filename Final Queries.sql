-- Basic Query #1 
SELECT o.user_id, o.days_since_prior_order
FROM Orders o
WHERE o.days_since_prior_order < 5 AND o.days_since_prior_order <> '';

#Basic Query #2
SELECT p.product_name, COUNT(*) AS order_count
        FROM order_products_prior_sampled opp
        JOIN products p ON p.product_id = opp.product_id
        GROUP BY p.product_id
        ORDER BY order_count DESC
        LIMIT 10;
        
#Advanced Query #1 
SELECT 
	d.department, 
	COUNT(*) AS total_products_sold, 
	RANK() OVER (ORDER BY COUNT(*) DESC) AS `rank`
FROM order_products_prior_sampled opp
JOIN products p USING(product_id)
JOIN departments d USING(department_id)
GROUP BY d.department_id
HAVING COUNT(*) > (
	SELECT AVG(total_count) FROM (
		SELECT COUNT(*) AS total_count
		FROM order_products_prior_sampled opp2
		JOIN products p2 USING(product_id)
		JOIN departments d2 USING(department_id)
		GROUP BY d2.department_id
	) AS subquery
)
ORDER BY `rank`;

-- Advanced Query #2
DROP INDEX idx_orders ON Orders;
CREATE INDEX idx_orders ON Orders(order_number, days_since_prior_order(4), order_id);
DROP INDEX idx_prior ON order_products_prior_sampled;
CREATE INDEX idx_prior ON order_products_prior_sampled(order_id, product_id);
DROP INDEX idx_train ON order_products_train_sampled;
CREATE INDEX idx_train ON order_products_train_sampled(order_id, product_id);
DROP INDEX idx_products ON products;
CREATE INDEX idx_products ON products(product_id);

EXPLAIN ANALYZE SELECT o.order_id, p.product_id, p.product_name, o.order_dow
FROM products p
JOIN order_products_prior_sampled pr ON p.product_id = pr.product_id
JOIN Orders o ON pr.order_id = o.order_id
WHERE o.order_dow IN (
	SELECT o2.order_dow
	FROM Orders o2
    WHERE o2.order_dow = 0 OR o2.order_dow = 6
)
UNION 
SELECT o.order_id, p.product_id, p.product_name, o.order_dow
FROM products p 
JOIN order_products_train_sampled tr ON p.product_id = tr.product_id
JOIN Orders o ON tr.order_id = o.order_id
WHERE o.order_dow IN (
	SELECT o2.order_dow
    FROM Orders o2
    WHERE o2.order_dow = 0 OR o2.order_dow = 6
);


#Advanced Query #3
WITH hourly AS (
	SELECT order_hour_of_day, count(order_hour_of_day) AS total_sold_this_hour
    FROM Orders
    GROUP BY order_hour_of_day
)
SELECT order_hour_of_day, total_sold_this_hour
FROM hourly
ORDER BY total_sold_this_hour DESC;

#Advanced Query #4
WITH daily AS (
	SELECT order_dow, count(order_dow) AS total_sold_this_day
    FROM Orders
    GROUP BY order_dow
)
SELECT order_dow, total_sold_this_day
FROM daily
ORDER BY order_dow ASC;

-- Advanced Query #5
SELECT user_id, max(order_number) OVER (
	PARTITION BY user_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS num_orders_made
FROM Orders
ORDER BY num_orders_made DESC;

-- Advanced Query #6
SELECT o.order_id, p.product_id, p.product_name, o.order_hour_of_day
FROM products p
JOIN order_products_prior_sampled pr ON p.product_id = pr.product_id
JOIN Orders o ON pr.order_id = o.order_id
WHERE o.order_hour_of_day IN (
    SELECT o2.order_hour_of_day
    FROM Orders o2 
    WHERE o2.order_hour_of_day IN (10, 11, 13, 14, 15, 16)
)

UNION 

SELECT o.order_id, p.product_id, p.product_name, o.order_hour_of_day
FROM products p 
JOIN order_products_train_sampled tr ON p.product_id = tr.product_id
JOIN Orders o ON tr.order_id = o.order_id
WHERE o.order_hour_of_day IN (
    SELECT o2.order_hour_of_day
    FROM Orders o2
    WHERE o2.order_hour_of_day IN (10, 11, 13, 14, 15, 16)
);