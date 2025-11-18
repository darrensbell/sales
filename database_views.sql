-- SQL scripts for creating database views for the Sales Dashboard

-- The user wants to create several SQL views in the 'dbce_sales' schema.
-- The base table is assumed to be 'dbce_sales.sales' with the following relevant columns:
-- event_name, sold_tickets, comp_tickets, sold_gross_value, transaction_completed_date_time, performance_start_time.

-- 1. Summary by event_name
-- This view summarizes sales data for each event.
CREATE OR REPLACE VIEW dbce_sales.event_summary AS
SELECT
    event_name,
    SUM(sold_tickets) AS total_tickets_sold,
    SUM(comp_tickets) AS total_comp_tickets,
    SUM(sold_gross_value) AS total_gross_value,
    -- Calculate Average Ticket Price (ATP), avoiding division by zero.
    SUM(sold_gross_value) / NULLIF(SUM(sold_tickets), 0) AS average_ticket_price
FROM
    dbce_sales.sales
GROUP BY
    event_name;

-- 2. Sales from Yesterday
-- This view shows all sales data where the transaction occurred yesterday.
CREATE OR REPLACE VIEW dbce_sales.sales_yesterday AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '1 day';

-- 3. Sales from 2 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_2_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '2 days';

-- 4. Sales from 3 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_3_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '3 days';

-- 5. Sales from 7 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_7_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '7 days';

-- 6. Sales from 14 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_14_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '14 days';

-- 7. Sales from 21 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_21_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '21 days';

-- 8. Sales from 28 Days Ago
CREATE OR REPLACE VIEW dbce_sales.sales_28_days_ago AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    CAST(transaction_completed_date_time AS DATE) = CURRENT_DATE - INTERVAL '28 days';

-- 9. Subtotal by Event, Transaction Date, and Show Time
-- This view provides subtotals grouped by event, the date of the transaction, and a 'show_time' classification (matinee/evening).
CREATE OR REPLACE VIEW dbce_sales.subtotal_by_event_date_showtime AS
SELECT
    event_name,
    CAST(transaction_completed_date_time AS DATE) as transaction_date,
    CASE
        WHEN CAST(performance_start_time AS TIME) < '17:00:00' THEN 'Matinee'
        ELSE 'Evening'
    END AS show_time,
    SUM(sold_tickets) AS total_tickets_sold,
    SUM(comp_tickets) AS total_comp_tickets,
    SUM(sold_gross_value) AS total_gross_value,
    SUM(sold_gross_value) / NULLIF(SUM(sold_tickets), 0) AS average_ticket_price
FROM
    dbce_sales.sales
GROUP BY
    event_name,
    CAST(transaction_completed_date_time AS DATE),
    CASE
        WHEN CAST(performance_start_time AS TIME) < '17:00:00' THEN 'Matinee'
        ELSE 'Evening'
    END;

-- 10. Subtotal by Transaction Date and Event
-- This view provides subtotals grouped by the transaction date and then the event name.
CREATE OR REPLACE VIEW dbce_sales.subtotal_by_date_event AS
SELECT
    CAST(transaction_completed_date_time AS DATE) as transaction_date,
    event_name,
    SUM(sold_tickets) AS total_tickets_sold,
    SUM(comp_tickets) AS total_comp_tickets,
    SUM(sold_gross_value) AS total_gross_value,
    SUM(sold_gross_value) / NULLIF(SUM(sold_tickets), 0) AS average_ticket_price
FROM
    dbce_sales.sales
GROUP BY
    CAST(transaction_completed_date_time AS DATE),
    event_name;

-- 11. Individual Views for each Event Name
-- To create a view for each unique event_name, you first need to get a list of all distinct event names.
-- You can get this list by running the following query in your Supabase SQL editor:
-- SELECT DISTINCT event_name FROM dbce_sales.sales;
--
-- Then, for each event name returned, use the template below to create a specific view for it.
-- Replace 'Your_Event_Name' with the actual event name and 'view_event_your_event_name' with a suitable view name.

/*
-- TEMPLATE:
CREATE OR REPLACE VIEW dbce_sales.view_event_your_event_name AS
SELECT
    *
FROM
    dbce_sales.sales
WHERE
    event_name = 'Your_Event_Name';
*/

-- 12. Event Summary by Show Time
-- This view summarizes sales data for each event, broken down by show time (Matinee/Evening).
CREATE OR REPLACE VIEW dbce_sales.event_summary_by_showtime AS
SELECT
    event_name,
    CASE
        WHEN CAST(performance_start_time AS TIME) < '17:00:00' THEN 'Matinee'
        ELSE 'Evening'
    END AS show_time,
    SUM(sold_tickets) AS total_tickets_sold,
    SUM(comp_tickets) AS total_comp_tickets,
    SUM(sold_gross_value) AS total_gross_value,
    -- Calculate Average Ticket Price (ATP), avoiding division by zero.
    SUM(sold_gross_value) / NULLIF(SUM(sold_tickets), 0) AS average_ticket_price
FROM
    dbce_sales.sales
GROUP BY
    event_name,
    CASE
        WHEN CAST(performance_start_time AS TIME) < '17:00:00' THEN 'Matinee'
        ELSE 'Evening'
    END;
