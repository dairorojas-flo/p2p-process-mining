-- 05_create_ekbe.sql
-- Purpose: purchase order history (goods receipts and invoice receipts)

CREATE TABLE sap.ekbe (
	ebeln varchar(10),       -- purchase order number (links to EKPO)
	ebelp varchar(5),        -- item number (links to EKPO)
	zekkn varchar(2),        -- account assignment sequence number
	vgabe varchar(1),        -- transaction type: 1 = goods receipt, 2 = invoice receipt
	gjahr varchar(4),        -- fiscal year of the document
	belnr varchar(10),       -- material or invoice document number
	buzei varchar(4),        -- item number inside the document 
	budat date,              -- posting date
	cpudt date,              -- date the document was entered
	cputm time,              -- time the document was entered
	ernam varchar(12),       -- user who posted the document
	menge numeric(13,3),      -- quantity
	dmbtr numeric(13,2),      -- amount in local currency
	waers varchar(3),        -- currency
	PRIMARY KEY (ebeln, ebelp, zekkn, vgabe, gjahr, belnr, buzei)
	
);
