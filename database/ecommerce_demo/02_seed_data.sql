BEGIN;

SELECT SETSEED(0.42);

INSERT INTO customers (
    first_name,
    last_name,
    email,
    city,
    state,
    created_at
)
SELECT
    (ARRAY[
        'Aarav', 'Aditya', 'Rahul', 'Rohan',
        'Arjun', 'Priya', 'Neha', 'Ananya',
        'Simran', 'Ishita'
    ])[1 + FLOOR(RANDOM() * 10)::INT],

    (ARRAY[
        'Sharma', 'Verma', 'Singh', 'Gupta',
        'Thakur', 'Mehta', 'Kapoor', 'Joshi'
    ])[1 + FLOOR(RANDOM() * 8)::INT],

    'customer' || g || '@example.com',

    location.city,
    location.state,

    NOW() - INTERVAL '730 days'
        + RANDOM() * INTERVAL '365 days'

FROM GENERATE_SERIES(1, 1000) AS g

JOIN (
    VALUES
        (0, 'Chandigarh', 'Chandigarh'),
        (1, 'Mohali', 'Punjab'),
        (2, 'Delhi', 'Delhi'),
        (3, 'Mumbai', 'Maharashtra'),
        (4, 'Bengaluru', 'Karnataka'),
        (5, 'Pune', 'Maharashtra'),
        (6, 'Jaipur', 'Rajasthan'),
        (7, 'Shimla', 'Himachal Pradesh'),
        (8, 'Hyderabad', 'Telangana'),
        (9, 'Chennai', 'Tamil Nadu')
) AS location(id, city, state)
ON location.id = g % 10;


WITH product_catalog AS (
    SELECT
        g,

        (ARRAY[
            'Electronics',
            'Clothing',
            'Home',
            'Fitness',
            'Accessories'
        ])[1 + (g - 1) % 5] AS category,

        (ARRAY[
            'Headphones',
            'T-Shirt',
            'Desk Lamp',
            'Dumbbell Set',
            'Backpack'
        ])[1 + (g - 1) % 5] AS product_name,

        ROUND(
            CASE (g - 1) % 5
                WHEN 0 THEN 1000 + RANDOM() * 24000
                WHEN 1 THEN 300 + RANDOM() * 2200
                WHEN 2 THEN 500 + RANDOM() * 4500
                WHEN 3 THEN 500 + RANDOM() * 7500
                ELSE 200 + RANDOM() * 2800
            END::NUMERIC,
            2
        ) AS price

    FROM GENERATE_SERIES(1, 200) AS g
)
INSERT INTO products (
    name,
    sku,
    category,
    price,
    cost_price,
    stock_quantity,
    created_at
)
SELECT
    product_name || ' Model ' || g,

    'SKU-' || LPAD(g::TEXT, 5, '0'),

    category,

    price,

    ROUND(
        price * (0.45 + RANDOM() * 0.40)::NUMERIC,
        2
    ),

    FLOOR(RANDOM() * 500)::INT,

    NOW() - INTERVAL '730 days'

FROM product_catalog;


WITH generated_orders AS MATERIALIZED (
    SELECT
        g,

        1 + FLOOR(
            POWER(RANDOM(), 1.7) * 900
        )::BIGINT AS customer_id,

        NOW() - INTERVAL '365 days'
            + RANDOM() * INTERVAL '365 days'
            AS order_date,

        RANDOM() AS status_probability

    FROM GENERATE_SERIES(1, 10000) AS g
)
INSERT INTO orders (
    customer_id,
    order_date,
    status,
    shipping_city
)
SELECT
    o.customer_id,
    o.order_date,

    CASE
        WHEN o.status_probability < 0.70
            THEN 'Delivered'
        WHEN o.status_probability < 0.80
            THEN 'Shipped'
        WHEN o.status_probability < 0.87
            THEN 'Confirmed'
        WHEN o.status_probability < 0.92
            THEN 'Pending'
        WHEN o.status_probability < 0.97
            THEN 'Cancelled'
        ELSE 'Returned'
    END,

    c.city

FROM generated_orders o

JOIN customers c
    ON c.id = o.customer_id;


INSERT INTO order_items (
    order_id,
    product_id,
    quantity,
    unit_price,
    unit_cost
)
SELECT
    o.id,
    p.id,

    1 + FLOOR(RANDOM() * 4)::INT,

    p.price,
    p.cost_price

FROM orders o

CROSS JOIN GENERATE_SERIES(1, 3) AS item(n)

JOIN products p
    ON p.id = 1 + (
        o.id * 17 + item.n * 37
    ) % 200;



UPDATE orders o
SET total_amount = totals.amount

FROM (
    SELECT
        order_id,
        SUM(line_total) AS amount
    FROM order_items
    GROUP BY order_id
) totals

WHERE o.id = totals.order_id;


UPDATE orders o
SET total_amount = totals.amount

FROM (
    SELECT
        order_id,
        SUM(line_total) AS amount
    FROM order_items
    GROUP BY order_id
) totals

WHERE o.id = totals.order_id;


INSERT INTO payments (
    order_id,
    amount,
    payment_method,
    status,
    transaction_reference,
    payment_date
)
SELECT
    o.id,
    o.total_amount,

    (ARRAY[
        'UPI',
        'CreditCard',
        'DebitCard',
        'NetBanking',
        'CashOnDelivery'
    ])[1 + FLOOR(RANDOM() * 5)::INT],

    CASE
        WHEN o.status = 'Cancelled' THEN 'Failed'
        WHEN o.status = 'Returned' THEN 'Refunded'
        WHEN o.status = 'Pending' THEN 'Pending'
        ELSE 'Successful'
    END,

    'TXN-' || o.id || '-1',

    o.order_date

FROM orders o;


INSERT INTO payments (
    order_id,
    amount,
    payment_method,
    status,
    transaction_reference,
    payment_date
)
SELECT
    o.id,
    o.total_amount,
    'CreditCard',
    'Failed',
    'TXN-' || o.id || '-0',
    o.order_date - INTERVAL '5 minutes'

FROM orders o

JOIN payments p
    ON p.order_id = o.id

WHERE p.status = 'Successful'

ORDER BY o.id

LIMIT 600;

COMMIT;