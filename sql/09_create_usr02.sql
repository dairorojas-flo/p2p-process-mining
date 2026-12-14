-- 09_create_usr02.sql
-- Purpose: SAP users (adds context to ernam / username fields)
CREATE TABLE sap.usr02 (
    mandt  varchar(3),               -- client (always 100)
    bname  varchar(12) PRIMARY KEY,  -- user ID (matches ernam / username)
    name1  varchar(40),              -- full name
    department varchar(30),          -- department (Purchasing, Finance, Warehouse...)
    role   varchar(20)               -- role in the P2P process (Requester, Approver, Buyer, Receiver, AP Clerk)
);
