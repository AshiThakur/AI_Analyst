CREATE TABLE customers (
    id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,

    email VARCHAR(254) NOT NULL UNIQUE,

    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    name VARCHAR(200) NOT NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    category VARCHAR(100) NOT NULL,

    price NUMERIC(12, 2) NOT NULL
        CHECK (price > 0),

    cost_price NUMERIC(12, 2) NOT NULL
        CHECK (cost_price >= 0),

    stock_quantity INTEGER NOT NULL DEFAULT 0
        CHECK (stock_quantity >= 0),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    customer_id BIGINT NOT NULL,

    order_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    status VARCHAR(20) NOT NULL
        CHECK (
            status IN (
                'Pending',
                'Confirmed',
                'Shipped',
                'Delivered',
                'Cancelled',
                'Returned'
            )
        ),

    total_amount NUMERIC(14, 2) NOT NULL DEFAULT 0
        CHECK (total_amount >= 0),

    shipping_city VARCHAR(100) NOT NULL,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(id)
        ON DELETE RESTRICT
);


CREATE TABLE order_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,

    quantity INTEGER NOT NULL
        CHECK (quantity > 0),

    unit_price NUMERIC(12, 2) NOT NULL
        CHECK (unit_price > 0),

    unit_cost NUMERIC(12, 2) NOT NULL
        CHECK (unit_cost >= 0),

    line_total NUMERIC(14, 2)
        GENERATED ALWAYS AS (
            quantity * unit_price
        ) STORED,

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_order_product
        UNIQUE (order_id, product_id)
);

CREATE TABLE payments (
    id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    order_id BIGINT NOT NULL,

    amount NUMERIC(14, 2) NOT NULL
        CHECK (amount > 0),

    payment_method VARCHAR(30) NOT NULL
        CHECK (
            payment_method IN (
                'UPI',
                'CreditCard',
                'DebitCard',
                'NetBanking',
                'CashOnDelivery'
            )
        ),

    status VARCHAR(20) NOT NULL
        CHECK (
            status IN (
                'Pending',
                'Successful',
                'Failed',
                'Refunded'
            )
        ),

    transaction_reference VARCHAR(100)
        NOT NULL UNIQUE,

    payment_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT
);

COMMENT ON TABLE orders IS
'Customer orders. Delivered orders are used for
recognized sales revenue in this demo.';

COMMENT ON COLUMN orders.total_amount IS
'Sum of order item line totals before any
external tax or shipping charges.';

COMMENT ON COLUMN order_items.unit_price IS
'Selling price per unit at the time of purchase.';

COMMENT ON COLUMN order_items.unit_cost IS
'Product cost per unit at the time of purchase.';

COMMENT ON TABLE payments IS
'Individual payment attempts and their outcomes.
Failed payments do not represent collected revenue.';