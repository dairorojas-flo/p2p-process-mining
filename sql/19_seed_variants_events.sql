-- 19_seed_variants_events.sql (corrected)
-- Purpose: assign 12 variants to each case and generate EBAN, CDHDR/CDPOS, EKBE, BSAK

DO $$
DECLARE
    r RECORD;
    v_idx INT := 0;
    v_ebeln TEXT;
    v_ebelp TEXT;
    v_eban  TEXT;
    v_matnr TEXT;
    v_werks TEXT;
    v_lifnr TEXT;
    v_menge NUMERIC(13,3);
    v_netpr NUMERIC(11,2);
    v_date_req DATE;
    v_date_app DATE;
    v_date_po  DATE;
    v_date_chg DATE;
    v_date_gr  DATE;
    v_date_ir  DATE;
    v_date_pay DATE;
    v_belnr_gr TEXT;
    v_belnr_ir TEXT;
    v_changenr TEXT;
    v_user_req TEXT;
    v_user_buy TEXT;
    v_user_app TEXT;
    v_var INT;
    v_has_req BOOLEAN;
    v_has_app BOOLEAN;
    v_two_app BOOLEAN;
    v_has_chg_qty BOOLEAN;
    v_has_chg_price BOOLEAN;
    v_partial_gr BOOLEAN;
    v_ir_before_gr BOOLEAN;
    v_delay_app BOOLEAN;
    v_delay_pay BOOLEAN;
    v_cancel_po BOOLEAN;
    v_reject_pr BOOLEAN;
    v_open_case BOOLEAN;
    v_sod_anomaly BOOLEAN;
    v_terms INT;
    v_dmbtr NUMERIC(13,2);
    v_qty_new NUMERIC(13,3);
    v_price_new NUMERIC(11,2);
	v_gap_app INT; 
BEGIN
    FOR r IN (
        SELECT k.ebeln, e.ebelp, e.matnr, e.werks, e.menge, e.netpr, k.lifnr, k.aedat, k.ernam
        FROM sap.ekpo e
        JOIN sap.ekko k ON k.ebeln = e.ebeln
        ORDER BY k.ebeln, e.ebelp
    ) LOOP
        v_idx := v_idx + 1;
        v_ebeln := r.ebeln;
        v_ebelp := r.ebelp;
        -- Unique 10-char banfn per case (8 digits of PO + 2 digits of item)
        v_eban  := SUBSTR(v_ebeln, 3, 8) || SUBSTR(v_ebelp, 4, 2);
        v_matnr := r.matnr;
        v_werks := r.werks;
        v_lifnr := r.lifnr;
        v_menge := r.menge;
        v_netpr := r.netpr;
        v_date_po := r.aedat;
        v_user_req := CASE (v_idx % 3) WHEN 0 THEN 'REQ01' WHEN 1 THEN 'REQ02' ELSE 'REQ03' END;
        v_user_buy := r.ernam;
        v_user_app := 'APR01';
        v_terms := CASE (v_idx % 3) WHEN 0 THEN 15 WHEN 1 THEN 30 ELSE 60 END;

        -- Default flags
        v_has_req := TRUE;
        v_has_app := TRUE;
        v_two_app := FALSE;
        v_has_chg_qty := FALSE;
        v_has_chg_price := FALSE;
        v_partial_gr := FALSE;
        v_ir_before_gr := FALSE;
        v_delay_app := FALSE;
        v_delay_pay := FALSE;
        v_cancel_po := FALSE;
        v_reject_pr := FALSE;
        v_open_case := FALSE;
        v_sod_anomaly := FALSE;

        v_var := v_idx % 100;

        IF v_var < 35 THEN NULL;
        ELSIF v_var < 45 THEN v_has_chg_qty := TRUE;
        ELSIF v_var < 53 THEN v_has_chg_price := TRUE;
        ELSIF v_var < 65 THEN v_has_req := FALSE; v_has_app := FALSE;
        ELSIF v_var < 71 THEN v_delay_app := TRUE;
        ELSIF v_var < 76 THEN v_two_app := TRUE;
        ELSIF v_var < 81 THEN v_partial_gr := TRUE;
        ELSIF v_var < 85 THEN v_ir_before_gr := TRUE;
        ELSIF v_var < 89 THEN v_delay_pay := TRUE;
        ELSIF v_var < 92 THEN v_cancel_po := TRUE;
        ELSIF v_var < 95 THEN v_reject_pr := TRUE;
        ELSIF v_var < 98 THEN v_open_case := TRUE;
        ELSE v_sod_anomaly := TRUE; v_user_app := v_user_req;
        END IF;

		v_gap_app  := CASE WHEN v_delay_app THEN 7 + (v_idx % 8) ELSE 1 + (v_idx % 2) END;
		v_date_app := v_date_po - 2 - (v_idx % 2);   -- approval always before the PO
		v_date_req := v_date_app - v_gap_app;        -- requisition goes back as far as needed
	
        v_date_chg := v_date_po + (1 + (v_idx % 5));
        v_date_gr  := v_date_po + (3 + (v_idx % 12));
        v_date_ir  := v_date_gr + (1 + (v_idx % 5));
        v_date_pay := v_date_ir + v_terms + (v_idx % 5);

        IF v_ir_before_gr THEN
            v_date_ir := v_date_po + 2;
            v_date_gr := v_date_po + 6;
            v_date_pay := v_date_ir + v_terms;
        END IF;
        IF v_delay_pay THEN
            v_date_pay := v_date_ir + v_terms + 15 + (v_idx % 20);
        END IF;

        -- 1. EBAN
        IF v_has_req THEN
            INSERT INTO sap.eban (banfn, bnfpo, bsart, badat, ernam, matnr, menge, meins, werks, frgzu, loekz)
            VALUES (
                v_eban, '00010', 'NB', v_date_req, v_user_req, v_matnr, v_menge, 'UN', v_werks,
                CASE WHEN v_reject_pr THEN 'R' WHEN v_has_app THEN 'X' ELSE ' ' END,
                CASE WHEN v_reject_pr THEN 'L' ELSE NULL END
            );

                UPDATE sap.ekpo
                SET banfn = v_eban, bnfpo = '00010'
                WHERE ebeln = v_ebeln AND ebelp = v_ebelp;
            
        END IF;

        -- 2. Reject PR
        IF v_reject_pr THEN
            v_changenr := LPAD(v_idx::TEXT, 10, '0');
            INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
            VALUES ('100', 'BANF', v_eban, v_changenr, v_user_app, v_date_app, TIME '09:30:00', 'ME54N');
            INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
            VALUES ('100', 'BANF', v_eban, v_changenr, 'EBAN', '100' || v_eban || '00010', 'FRGZU', 'U', 'R', ' ');
            UPDATE sap.ekpo SET loekz = 'L' WHERE ebeln = v_ebeln AND ebelp = v_ebelp;
            CONTINUE;
        END IF;

        -- 3. Approve PR
        IF v_has_app THEN
            v_changenr := LPAD((v_idx + 100000)::TEXT, 10, '0');
            INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
            VALUES ('100', 'BANF', v_eban, v_changenr, v_user_app, v_date_app, TIME '09:30:00', 'ME54N');
            INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
            VALUES ('100', 'BANF', v_eban, v_changenr, 'EBAN', '100' || v_eban || '00010', 'FRGZU', 'U', 'X', ' ');

            IF v_two_app THEN
                v_changenr := LPAD((v_idx + 200000)::TEXT, 10, '0');
                INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
                VALUES ('100', 'BANF', v_eban, v_changenr, 'APR02', v_date_app + 1, TIME '14:00:00', 'ME54N');
                INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
                VALUES ('100', 'BANF', v_eban, v_changenr, 'EBAN', '100' || v_eban || '00010', 'FRGZU', 'U', 'X', ' ');
                
            END IF;
        END IF;

        -- 4. Change PO Qty / Price
        IF v_has_chg_qty THEN
            v_changenr := LPAD((v_idx + 300000)::TEXT, 10, '0');
            v_qty_new := v_menge + 5;
            INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, v_user_buy, v_date_chg, TIME '11:15:00', 'ME22N');
            INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, 'EKPO', '100' || v_ebeln || v_ebelp, 'MENGE', 'U', v_qty_new::TEXT, v_menge::TEXT);
        END IF;

        IF v_has_chg_price THEN
            v_changenr := LPAD((v_idx + 400000)::TEXT, 10, '0');
            v_price_new := v_netpr + 2.50;
            INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, v_user_buy, v_date_chg, TIME '11:15:00', 'ME22N');
            INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, 'EKPO', '100' || v_ebeln || v_ebelp, 'NETPR', 'U', v_price_new::TEXT, v_netpr::TEXT);
        END IF;

        -- 5. Cancel PO
        IF v_cancel_po THEN
            v_changenr := LPAD((v_idx + 500000)::TEXT, 10, '0');
            INSERT INTO sap.cdhdr (mandant, objectclas, objectid, changenr, username, udate, utime, tcode)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, v_user_buy, v_date_po + 2, TIME '16:00:00', 'ME22N');
            INSERT INTO sap.cdpos (mandant, objectclas, objectid, changenr, tabname, tabkey, fname, chngind, value_new, value_old)
            VALUES ('100', 'EINKBELEG', v_ebeln, v_changenr, 'EKPO', '100' || v_ebeln || v_ebelp, 'LOEKZ', 'U', 'L', ' ');
            UPDATE sap.ekpo SET loekz = 'L' WHERE ebeln = v_ebeln AND ebelp = v_ebelp;
            CONTINUE;
        END IF;

        -- 6. Goods Receipt
        IF NOT v_open_case THEN
            v_belnr_gr := '50' || LPAD(v_idx::TEXT, 8, '0');
            IF v_partial_gr AND NOT v_ir_before_gr THEN
                INSERT INTO sap.ekbe (ebeln, ebelp, zekkn, vgabe, gjahr, belnr, buzei, budat, cpudt, cputm, ernam, menge, dmbtr, waers)
                VALUES (v_ebeln, v_ebelp, '01', '1', '2024', v_belnr_gr, '0001', v_date_gr, v_date_gr, TIME '10:00:00', 'REC01', ROUND(v_menge * 0.6, 3), 0, 'EUR');
                INSERT INTO sap.ekbe (ebeln, ebelp, zekkn, vgabe, gjahr, belnr, buzei, budat, cpudt, cputm, ernam, menge, dmbtr, waers)
                VALUES (v_ebeln, v_ebelp, '02', '1', '2024', v_belnr_gr, '0002', v_date_gr + 3, v_date_gr + 3, TIME '10:00:00', 'REC01', ROUND(v_menge * 0.4, 3), 0, 'EUR');
            ELSE
                INSERT INTO sap.ekbe (ebeln, ebelp, zekkn, vgabe, gjahr, belnr, buzei, budat, cpudt, cputm, ernam, menge, dmbtr, waers)
                VALUES (v_ebeln, v_ebelp, '01', '1', '2024', v_belnr_gr, '0001', v_date_gr, v_date_gr, TIME '10:00:00', 'REC01', v_menge, 0, 'EUR');
            END IF;
        END IF;

        -- 7. Invoice & Payment
        IF NOT v_open_case THEN
            v_belnr_ir := '51' || LPAD(v_idx::TEXT, 8, '0');
            v_dmbtr := (v_menge * v_netpr)::NUMERIC(13,2);
            INSERT INTO sap.ekbe (ebeln, ebelp, zekkn, vgabe, gjahr, belnr, buzei, budat, cpudt, cputm, ernam, menge, dmbtr, waers)
            VALUES (v_ebeln, v_ebelp, '01', '2', '2024', v_belnr_ir, '0001', v_date_ir, v_date_ir, TIME '14:30:00', 'AP01', v_menge, v_dmbtr, 'EUR');

            INSERT INTO sap.bsak (bukrs, lifnr, belnr, gjahr, buzei, augdt, augcp, augbl, zfbdt, zbd1t, dmbtr, waers)
            VALUES ('1000', v_lifnr, v_belnr_ir, '2024', '0001', v_date_pay, v_date_pay, '80' || LPAD(v_idx::TEXT, 8, '0'), v_date_ir, v_terms, v_dmbtr, 'EUR');
        END IF;
    END LOOP;
END $$;
