-- 04_create_eban.sql
-- Purpose: purchase requisition items (the process starts here)
CREATE TABLE sap.eban (
    banfn  varchar(10),              -- purchase requisition number
    bnfpo  varchar(5),               -- requisition item number: 00010, 00020...
    bsart  varchar(4),               -- requisition type (NB = standard)
    badat  date,                     -- requisition date (date only, no time)
    ernam  varchar(12),              -- user who created the requisition (requester)
    matnr  varchar(18),              -- material number
    menge  numeric(13,3),            -- requested quantity
    meins  varchar(3),               -- unit of measure
    werks  varchar(4),               -- plant
    PRIMARY KEY (banfn, bnfpo)       -- an item is unique only within its requisition
);
