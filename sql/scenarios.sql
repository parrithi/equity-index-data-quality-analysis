-- Run after review.sql in the same fresh session.
-- These tests intentionally change temporary inputs, then roll everything back.
BEGIN;

DO $scenarios$
BEGIN
    -- Fix the submission. The old expectation stays fixed to expose the change.
    UPDATE fixtures SET observed = target WHERE id = 'Q01';
    IF NOT EXISTS (SELECT FROM test_results WHERE id = 'Q01' AND decision = 'Pass' AND NOT test_ok)
    THEN RAISE EXCEPTION 'Corrected submission did not change the decision'; END IF;

    -- Day 10 is inclusive. A missing value must still be investigated.
    UPDATE fixtures SET observed = 10 WHERE id = 'Q09';
    UPDATE fixtures SET observed = NULL WHERE id = 'Q10';
    IF (SELECT decision FROM decisions WHERE id = 'Q09') IS DISTINCT FROM 'Pass'
       OR (SELECT decision FROM decisions WHERE id = 'Q10') IS DISTINCT FROM 'Missing'
    THEN RAISE EXCEPTION 'Boundary or missing-value check failed'; END IF;

    -- A second posting of the same allotment reverses the direction of the error.
    UPDATE issuers SET issued = 2 * issued WHERE ticker = 'INFY';
    IF (SELECT residual FROM recon WHERE ticker = 'INFY') IS DISTINCT FROM 223060
    THEN RAISE EXCEPTION 'Duplicate allotment did not create a positive residual'; END IF;

    -- Offsetting mistakes can fool the closing total. Source B must still catch them.
    UPDATE issuers SET cancelled = cancelled + 223060 WHERE ticker = 'INFY';
    IF (SELECT residual FROM recon WHERE ticker = 'INFY') IS DISTINCT FROM 0
       OR NOT EXISTS (SELECT FROM infy_check WHERE plan_gap = 223060 AND second_gap = -223060)
    THEN RAISE EXCEPTION 'Offsetting events escaped the independent checks'; END IF;

    -- One missing share must be caught even when a percentage would appear unchanged.
    UPDATE issuers SET issued = 0, cancelled = 100000000 WHERE ticker = 'INFY';
    UPDATE issuers SET cancelled = cancelled + 1 WHERE ticker = 'TCS';
    IF (SELECT residual FROM recon WHERE ticker = 'INFY') IS DISTINCT FROM -223060
       OR (SELECT residual FROM recon WHERE ticker = 'TCS') IS DISTINCT FROM -1
    THEN RAISE EXCEPTION 'Negative residual check failed'; END IF;
END
$scenarios$;

ROLLBACK;
SELECT ticker, residual, holder_gap FROM recon ORDER BY ticker;
