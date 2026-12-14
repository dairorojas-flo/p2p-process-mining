-- 08_create_master_data.sql
-- Purpose: master data (vendors, materials, plants) for descriptive joins

-- Vendors (links to EKKO.lifnr and BSAK.lifnr)
CREATE TABLE sap.lfa1 (
    lifnr  varchar(10) PRIMARY KEY,  -- vendor number
    name1  varchar(40),              -- vendor name
    ort01  varchar(35),              -- city
    land1  varchar(3),               -- country key (ES, DE, US...)
    waers  varchar(3)                -- vendor currency
);

-- Materials (links to EKPO.matnr and EBAN.matnr)
CREATE TABLE sap.mara (
    matnr  varchar(18) PRIMARY KEY,  -- material number
    mtart  varchar(4),               -- material type (ROH = raw material, HIBE = operating supplies...)
    matkl  varchar(9),               -- material group
    meins  varchar(3),               -- base unit of measure
    txz01  varchar(40)               -- short text
);

-- Plants (links to EKPO.werks and EBAN.werks)
CREATE TABLE sap.t001w (
    werks  varchar(4) PRIMARY KEY,   -- plant code
    name1  varchar(30),              -- plant name
    ort01  varchar(35),              -- city
    land1  varchar(3)                -- country
);
