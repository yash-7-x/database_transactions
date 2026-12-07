-- ============================================
-- DAY 10: DATABASE INDEXING AND B-TREES
-- ============================================

-- Create an isolated table for index experiments

DROP TABLE IF EXISTS index_lab_orders;

CREATE TABLE index_lab_orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    status VARCHAR(30) NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL
);
INSERT INTO index_lab_orders
(customer_id, status, total_amount, created_at)

SELECT
    (random() * 9999 + 1)::INTEGER,

    CASE
        WHEN random() < 0.4 THEN 'completed'
        WHEN random() < 0.7 THEN 'pending'
        ELSE 'cancelled'
    END,

    (random() * 50000 + 100)::NUMERIC(10,2),

    NOW() - (random() * INTERVAL '365 days')

FROM generate_series(1, 100000);