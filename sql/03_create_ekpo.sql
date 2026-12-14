-- 03_create_ekpo.sql
-- Purpose: purchase order items (1 item = 1 case in process mining)
CREATE TABLE sap.ekpo (
    ebeln  varchar(10),              -- purchase order number (links to EKKO)
    ebelp  varchar(5),               -- item number: 00010, 00020...
    matnr  varchar(18),              -- material number
    txz01  varchar(40),              -- short text of the material
    menge  numeric(13,3),            -- ordered quantity
    meins  varchar(3),               -- unit of measure
    netpr  numeric(11,2),            -- net price
    peinh  integer,                  -- price unit (price applies per this many units)
    werks  varchar(4),               -- plant
    banfn  varchar(10),              -- purchase requisition number (can be empty)
    bnfpo  varchar(5),               -- requisition item number (can be empty)
    PRIMARY KEY (ebeln, ebelp)       -- an item is unique only within its order
);
