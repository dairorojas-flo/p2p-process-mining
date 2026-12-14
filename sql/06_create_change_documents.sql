-- 06_create_change_documents.sql
-- Purpose: change documents (approvals and purchase order changes)

-- Header: who changed something and when
CREATE TABLE sap.cdhdr (
    mandant     varchar(3),          -- client
    objectclas  varchar(15),         -- object class: BANF = requisition, EINKBELEG = purchase order
    objectid    varchar(90),         -- object number (requisition or order number)
    changenr    varchar(10),         -- change document number
    username    varchar(12),         -- user who made the change
    udate       date,                -- date of the change
    utime       time,                -- time of the change
    tcode       varchar(20),         -- transaction used (ME54N = release requisition, ME22N = change order)
    PRIMARY KEY (objectclas, objectid, changenr)
);

-- Items: what changed (old and new value)
CREATE TABLE sap.cdpos (
    mandant     varchar(3),          -- client
    objectclas  varchar(15),         -- object class (links to CDHDR)
    objectid    varchar(90),         -- object number (links to CDHDR)
    changenr    varchar(10),         -- change document number (links to CDHDR)
    tabname     varchar(30),         -- table that was changed (EBAN, EKPO)
    tabkey      varchar(70),         -- key of the changed row: client + key fields
    fname       varchar(30),         -- field that was changed (FRGZU, MENGE, NETPR)
    chngind     varchar(1),          -- change type: U = update
    value_new   varchar(254),        -- new value
    value_old   varchar(254),        -- old value
    PRIMARY KEY (objectclas, objectid, changenr, tabname, tabkey, fname)
);
