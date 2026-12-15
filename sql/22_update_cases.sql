-- 22_update_cases.sql
-- Purpose: case table with duration and deviation flags
DROP VIEW IF EXISTS sap.v_cases;

CREATE VIEW sap.v_cases AS
WITH base AS (
    SELECT
        case_id,
        MIN(event_timestamp) AS start_time,
        MAX(event_timestamp) AS end_time,
        COUNT(*)             AS n_events,
        string_agg(activity, ' > ' ORDER BY event_timestamp) AS variant,
        MAX(matnr) AS matnr, MAX(werks) AS werks, MAX(lifnr) AS lifnr, MAX(source_type) AS source_type
    FROM sap.v_event_log
    GROUP BY case_id
)
SELECT
    case_id, start_time, start_time::date AS start_date, end_time, n_events, variant,
    ROUND((EXTRACT(EPOCH FROM (end_time - start_time)) / 86400.0)::numeric, 2) AS duration_days,
    matnr, werks, lifnr, source_type,

    -- case outcome
    variant LIKE '%Pay Invoice'                      AS is_completed,
    variant LIKE '%Reject Purchase Requisition%'     AS is_rejected,
    variant LIKE '%Cancel Purchase Order%'           AS is_cancelled,
    NOT (variant LIKE '%Pay Invoice'
         OR variant LIKE '%Reject Purchase Requisition%'
         OR variant LIKE '%Cancel Purchase Order%')  AS is_open,

    -- deviations
    source_type = 'Direct PO'                        AS is_direct_po,          -- PO without requisition
    variant LIKE '%Change PO%'                       AS has_rework,            -- PO quantity or price changed
    (position('Receive Invoice' IN variant) > 0
     AND position('Receive Goods' IN variant) > 0
     AND position('Receive Invoice' IN variant) < position('Receive Goods' IN variant)) AS invoice_before_gr,
    (position('Receive Goods' IN variant) > 0
     AND position('Change PO' IN variant) > position('Receive Goods' IN variant))       AS change_after_gr,
    (length(variant) - length(replace(variant, 'Approve Purchase Requisition', '')))
        > length('Approve Purchase Requisition')     AS has_double_approval,
    (length(variant) - length(replace(variant, 'Receive Goods', '')))
        > length('Receive Goods')                    AS has_partial_gr,

    -- happy path
    variant = 'Create Purchase Requisition > Approve Purchase Requisition > Create Purchase Order > Receive Goods > Receive Invoice > Pay Invoice' AS is_happy_path
FROM base;
