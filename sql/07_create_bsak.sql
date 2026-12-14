-- 07_create_bsak.sql
-- Purpose: vendor payments (closes the P2P process)
CREATE TABLE sap.bsak (
    bukrs  varchar(4),               -- company code
    lifnr  varchar(10),              -- vendor number (links to EKKO)
    belnr  varchar(10),              -- invoice document number (links to EKBE)
    gjahr  varchar(4),               -- fiscal year of the invoice (links to EKBE)
    buzei  varchar(4),               -- invoice item number (links to EKBE)
    augdt  date,                     -- clearing date (payment date)
    augcp  date,                     -- posting date of the clearing
    augbl  varchar(10),              -- clearing document number
    zfbdt  date,                     -- baseline date for payment
    zbd1t  integer,                  -- payment terms in days
    dmbtr  numeric(13,2),            -- amount paid in local currency
    waers  varchar(3),               -- currency
    PRIMARY KEY (bukrs, lifnr, belnr, gjahr, buzei)
);
