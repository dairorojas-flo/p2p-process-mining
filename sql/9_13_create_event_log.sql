-- 13_create_event_log.sql
-- Purpose: unify SAP tables into a single process mining event log

CREATE OR REPLACE VIEW sap.v_event_log AS

-- 1. Create Purchase Requisition (from EBAN)
SELECT
    e.ebeln || '-' || e.ebelp AS case_id,
    'Create Purchase Requisition' AS activity,
    (b.badat + TIME '08:00:00')::timestamp AS event_timestamp,
    b.ernam AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    'With PR' AS source_type
FROM sap.ekpo e
JOIN sap.ekko k ON k.ebeln = e.ebeln
JOIN sap.eban b ON b.banfn = e.banfn AND b.bnfpo = e.bnfpo
WHERE e.banfn IS NOT NULL

UNION ALL

-- 2. Approve Purchase Requisition (from CDHDR / CDPOS)
SELECT
    e.ebeln || '-' || e.ebelp AS case_id,
    'Approve Purchase Requisition' AS activity,
    (h.udate + h.utime)::timestamp AS event_timestamp,
    h.username AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    'With PR' AS source_type
FROM sap.ekpo e
JOIN sap.ekko k ON k.ebeln = e.ebeln
JOIN sap.cdhdr h ON h.objectclas = 'BANF' AND h.objectid = e.banfn
JOIN sap.cdpos p ON p.objectclas = h.objectclas AND p.objectid = h.objectid AND p.changenr = h.changenr
WHERE e.banfn IS NOT NULL AND p.fname = 'FRGZU'

UNION ALL

-- 3. Create Purchase Order (from EKKO)
SELECT
    e.ebeln || '-' || e.ebelp AS case_id,
    'Create Purchase Order' AS activity,
    (k.aedat + TIME '09:00:00')::timestamp AS event_timestamp,
    k.ernam AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    CASE WHEN e.banfn IS NULL THEN 'Direct PO' ELSE 'With PR' END AS source_type
FROM sap.ekpo e
JOIN sap.ekko k ON k.ebeln = e.ebeln

UNION ALL

-- 4. Change Purchase Order (from CDHDR / CDPOS)
SELECT
    e.ebeln || '-' || e.ebelp AS case_id,
    'Change Purchase Order' AS activity,
    (h.udate + h.utime)::timestamp AS event_timestamp,
    h.username AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    CASE WHEN e.banfn IS NULL THEN 'Direct PO' ELSE 'With PR' END AS source_type
FROM sap.ekpo e
JOIN sap.ekko k ON k.ebeln = e.ebeln
JOIN sap.cdhdr h ON h.objectclas = 'EINKBELEG' AND h.objectid = e.ebeln
WHERE h.tcode = 'ME22N'

UNION ALL

-- 5. Receive Goods (from EKBE, vgabe = 1)
SELECT
    m.ebeln || '-' || m.ebelp AS case_id,
    'Receive Goods' AS activity,
    (m.budat + m.cputm)::timestamp AS event_timestamp,
    m.ernam AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    CASE WHEN e.banfn IS NULL THEN 'Direct PO' ELSE 'With PR' END AS source_type
FROM sap.ekbe m
JOIN sap.ekpo e ON e.ebeln = m.ebeln AND e.ebelp = m.ebelp
JOIN sap.ekko k ON k.ebeln = e.ebeln
WHERE m.vgabe = '1'

UNION ALL

-- 6. Receive Invoice (from EKBE, vgabe = 2)
SELECT
    m.ebeln || '-' || m.ebelp AS case_id,
    'Receive Invoice' AS activity,
    (m.budat + m.cputm)::timestamp AS event_timestamp,
    m.ernam AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    CASE WHEN e.banfn IS NULL THEN 'Direct PO' ELSE 'With PR' END AS source_type
FROM sap.ekbe m
JOIN sap.ekpo e ON e.ebeln = m.ebeln AND e.ebelp = m.ebelp
JOIN sap.ekko k ON k.ebeln = e.ebeln
WHERE m.vgabe = '2'

UNION ALL

-- 7. Pay Invoice (from BSAK)
SELECT
    e.ebeln || '-' || e.ebelp AS case_id,
    'Pay Invoice' AS activity,
    (b.augdt + TIME '16:00:00')::timestamp AS event_timestamp,
    'AP01' AS user_id,
    e.matnr,
    e.werks,
    k.lifnr,
    CASE WHEN e.banfn IS NULL THEN 'Direct PO' ELSE 'With PR' END AS source_type
FROM sap.bsak b
JOIN sap.ekbe m ON m.belnr = b.belnr AND m.gjahr = b.gjahr AND m.buzei = b.buzei AND m.vgabe = '2'
JOIN sap.ekpo e ON e.ebeln = m.ebeln AND e.ebelp = m.ebelp
JOIN sap.ekko k ON k.ebeln = e.ebeln;
