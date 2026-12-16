CREATE ROLE analyst_reader
WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION
    NOBYPASSRLS
    CONNECTION LIMIT 5;

REVOKE CONNECT, TEMPORARY
ON DATABASE ecommerce_demo
FROM PUBLIC;

GRANT CONNECT
ON DATABASE ecommerce_demo
TO analyst_reader;

REVOKE CREATE
ON SCHEMA public
FROM PUBLIC;

GRANT USAGE
ON SCHEMA public
TO analyst_reader;

GRANT SELECT ON TABLE
    public.customers,
    public.products,
    public.orders,
    public.order_items,
    public.payments
TO analyst_reader;

--Additonal checks--

ALTER ROLE analyst_reader
IN DATABASE ecommerce_demo
SET default_transaction_read_only = ON;

ALTER ROLE analyst_reader
IN DATABASE ecommerce_demo
SET statement_timeout = '10s';

ALTER ROLE analyst_reader
IN DATABASE ecommerce_demo
SET lock_timeout = '2s';

ALTER ROLE analyst_reader
IN DATABASE ecommerce_demo
SET idle_in_transaction_session_timeout = '30s';

ALTER ROLE analyst_reader
IN DATABASE ecommerce_demo
SET search_path = pg_catalog, public;