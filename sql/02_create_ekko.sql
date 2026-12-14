-- 02_create_ekko.sql
-- Purpose: purchase order header (1 row = 1 purchase order)
CREATE TABLE sap.ekko (
    ebeln  varchar(10) PRIMARY KEY,  -- purchase order number
    bukrs  varchar(4),               -- company code
    bsart  varchar(4),               -- order type (NB = standard purchase order)
    lifnr  varchar(10),              -- vendor number
    aedat  date,                     -- creation date (date only, no time, as in SAP)
    ernam  varchar(12),              -- user who created the order
    waers  varchar(3)                -- currency
);
