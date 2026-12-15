-- 21_create_cases.sql
-- Purpose: case table, one row per case (Case ID = EBELN-EBELP)
CREATE VIEW sap.v_cases AS
SELECT
    case_id,
    MIN(event_timestamp)  AS start_time,     -- first event of the case
    MAX(event_timestamp)  AS end_time,       -- last event of the case
    COUNT(*)              AS n_events,
    string_agg(activity, ' > ' ORDER BY event_timestamp) AS variant,
    MAX(matnr)            AS matnr,          -- case attributes
    MAX(werks)            AS werks,
    MAX(lifnr)            AS lifnr,
    MAX(source_type)      AS source_type
FROM sap.v_event_log
GROUP BY case_id;
