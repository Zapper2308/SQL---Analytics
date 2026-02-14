-- ============================================================
-- RETAILMART ANALYTICS SCHEMA
-- Purpose: Create analytics infrastructure
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================

-- Create dedicated analytics schema
CREATE SCHEMA IF NOT EXISTS analytics;

-- ============================================================
-- TABLE 1: KPI Metadata
-- Stores definition of each KPI for documentation
-- ============================================================
DROP TABLE IF EXISTS analytics.kpi_metadata CASCADE;
CREATE TABLE analytics.kpi_metadata (
    kpi_id          SERIAL PRIMARY KEY,
    kpi_name        VARCHAR(100) NOT NULL UNIQUE,
    kpi_category    VARCHAR(50) NOT NULL,
    description     TEXT,
    formula         TEXT,
    source_tables   TEXT,
    owner           VARCHAR(100) DEFAULT CURRENT_USER,
    created_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE 2: Query Execution Log
-- Tracks when each KPI query was run
-- ============================================================
DROP TABLE IF EXISTS analytics.execution_log CASCADE;
CREATE TABLE analytics.execution_log (
    log_id          SERIAL PRIMARY KEY,
    kpi_name        VARCHAR(100),
    executed_at     TIMESTAMP DEFAULT NOW(),
    execution_time_ms INTEGER,
    rows_returned   INTEGER,
    status          VARCHAR(20) DEFAULT 'SUCCESS',
    error_message   TEXT
);

-- ============================================================
-- TABLE 3: Dashboard Refresh History
-- Tracks when dashboard data was last updated
-- ============================================================
DROP TABLE IF EXISTS analytics.refresh_history CASCADE;
CREATE TABLE analytics.refresh_history (
    refresh_id      SERIAL PRIMARY KEY,
    data_file       VARCHAR(100),
    refreshed_at    TIMESTAMP DEFAULT NOW(),
    record_count    INTEGER,
    file_size_kb    NUMERIC(10,2)
);


-- ============================================================
-- Insert KPI Metadata (Documentation)
-- ============================================================
INSERT INTO analytics.kpi_metadata (kpi_name, kpi_category, description, formula, source_tables) VALUES
('total_revenue', 'Sales', 'Total revenue from all completed orders', 'SUM(total_amount) WHERE status != Cancelled', 'sales.orders'),
('order_count', 'Sales', 'Total number of orders', 'COUNT(DISTINCT order_id)', 'sales.orders'),
('avg_order_value', 'Sales', 'Average value per order', 'SUM(total_amount) / COUNT(order_id)', 'sales.orders'),
('customer_lifetime_value', 'Customer', 'Total revenue per customer', 'SUM(total_amount) GROUP BY cust_id', 'sales.orders, customers.customers'),
('customer_count', 'Customer', 'Total unique customers', 'COUNT(DISTINCT cust_id)', 'customers.customers'),
('store_revenue', 'Store', 'Revenue by store', 'SUM(total_amount) GROUP BY store_id', 'sales.orders, stores.stores'),
('product_sales', 'Product', 'Units sold by product', 'SUM(quantity) GROUP BY prod_id', 'sales.order_items, products.products');

-- Verify creation
SELECT 'Analytics schema created successfully!' AS status;
SELECT * FROM analytics.kpi_metadata;

