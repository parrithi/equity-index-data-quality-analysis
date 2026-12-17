-- Equity index data quality | Parrithi Ela
-- Run once in a fresh PostgreSQL connection. All objects are temporary.
-- Historical inputs: issuers and evidence. Simulations: fixtures and tickets.
-- Embedded rows mirror the four matching CSV files in data/.
-- Units are whole equity shares. Percentage fields use 13.37 for 13.37%.

CREATE TEMP TABLE issuers (
    ticker text PRIMARY KEY,
    yr integer NOT NULL,
    opening bigint NOT NULL CHECK (opening > 0),
    issued bigint NOT NULL CHECK (issued >= 0),
    cancelled bigint NOT NULL CHECK (cancelled BETWEEN 0 AND opening + issued),
    reported bigint NOT NULL CHECK (reported > 0),
    prom_pre bigint NOT NULL CHECK (prom_pre BETWEEN 0 AND opening),
    prom_post bigint NOT NULL CHECK (prom_post BETWEEN 0 AND reported),
    other_post bigint NOT NULL CHECK (other_post >= 0),
    sources text NOT NULL
);

INSERT INTO issuers VALUES
('INFY', 2025, 4154401349, 223060, 100000000, 4054624409, 542029249, 542029249, 3512595160, 'A + B'),
('TCS', 2023, 3659051373, 0, 40963855, 3618087518, 2645386073, 2619958628, 998128890, 'C'),
('WIPRO', 2023, 5488841993, 0, 269662921, 5219179072, 4001950248, 3808420449, 1410758623, 'D');

CREATE TEMP TABLE evidence (
    id text PRIMARY KEY,
    document text NOT NULL,
    locator text NOT NULL,
    url text NOT NULL
);

INSERT INTO evidence VALUES
('A', 'Infosys buyback', 'Shareholding table and footnotes, section 4.1', 'https://www.infosys.com/investors/shareholder-services/documents/buyback-2025/post-public-advertisement.pdf'),
('B', 'Infosys RSU allotment', '21 Nov 2025, p. 1. Effective 20 Nov', 'https://www.infosys.com/investors/documents/exchange-filings/2025/allotment-equity-shares-21nov2025.pdf'),
('C', 'TCS cancellation', '13 Dec 2023, Annexure B', 'https://www.tcs.com/content/dam/tcs/pdf/discover-tcs/investor-relations/corporate-actions/2023-24/certificate-extinguishment-for-buyback-2023.pdf'),
('D', 'Wipro cancellation', '11 Jul 2023, Annexure A', 'https://www.wipro.com/content/dam/nexus/en/investor/buy-back/buyback2023/extinguishment-of-equity-shares-pursuant-to-buyback.pdf'),
('E', 'FTSE Russell restrictions', 'Shareholder restrictions', 'https://www.lseg.com/content/dam/ftse-russell/en_us/documents/policy-documents/free-float-restrictions.pdf'),
('F', 'FTSE Russell maintenance', 'FAQ sections 2.1, 2.2 and 21', 'https://www.lseg.com/content/dam/ftse-russell/en_us/documents/policy-documents/shares-and-free-float-maintenance-faq.pdf');

CREATE TEMP TABLE fixtures (
    id text PRIMARY KEY,
    item text NOT NULL,
    observed numeric,
    op text NOT NULL CHECK (op IN ('=', '<=', '>=')),
    target numeric,
    expected text NOT NULL,
    remedy text NOT NULL
);

INSERT INTO fixtures VALUES
('Q01', 'Missing allotment', 4054401349, '=', 4054624409, 'Correct', 'Add the employee allotment once.'),
('Q02', 'Treasury deducted twice', 90, '=', 100, 'Correct', 'The 100 outstanding already excludes 10 treasury.'),
('Q03', 'Promoter %', 13.05, '=', 13.37, 'Correct', 'Use the closing share count for INFY.'),
('Q04', 'Ownership total %', 104, '=', 100, 'Hold', 'Check overlapping categories.'),
('Q05', 'Source count', 0, '>=', 1, 'Request', 'Obtain the original filing.'),
('Q06', 'Evidence year', 2024, '=', 2025, 'Request', 'Obtain the 2025 disclosure for this cycle.'),
('Q07', 'Copies of event', 2, '=', 1, 'Hold', 'Compare IDs before removing a duplicate.'),
('Q08', 'Shares in units', 10, '=', 100000000, 'Correct', 'Convert 10 crore to individual shares.'),
('Q09', 'Effective day', 12, '<=', 10, 'Defer', 'The event falls after the snapshot.'),
('Q10', 'Publication day', 11, '<=', 10, 'Review', 'Check rules for late evidence.'),
('Q11', 'Public % after buy', 60, '=', 40, 'Correct', 'Founder buys 20 of 100 from the public.'),
('Q12', 'Public % after sale', 40, '=', 60, 'Correct', 'Founder sells 20 back to the public.'),
('Q13', 'Country conflicts', 1, '=', 0, 'Escalate', 'Confirm incorporation and eligible listings.'),
('Q14', 'Segment reports', 0, '>=', 1, 'Research', 'Obtain revenue detail for ICB review.'),
('Q15', 'Float evidence', 0, '>=', 1, 'Hold', 'Review the holder register before using a float.'),
('Q16', 'TCS closing', 3618087518, '=', 3618087518, 'Pass', 'Matched control record.'),
('Q17', 'Wipro closing', 5219179072, '=', 5219179072, 'Pass', 'Matched control record.'),
('Q18', 'Cutoff boundary', 10, '<=', 10, 'Pass', 'Same-day event allowed in this exercise.');

CREATE TEMP TABLE tickets (
    ticket text PRIMARY KEY,
    id text NOT NULL REFERENCES fixtures (id),
    topic text NOT NULL,
    limit_h integer NOT NULL CHECK (limit_h > 0),
    elapsed_h integer NOT NULL CHECK (elapsed_h >= 0),
    state text NOT NULL CHECK (state IN ('Open', 'Closed'))
);

INSERT INTO tickets VALUES
('T01', 'Q01', 'Missing shares', 4, 3, 'Closed'),
('T02', 'Q03', 'Promoter percentage', 8, 5, 'Closed'),
('T03', 'Q05', 'Evidence request', 8, 10, 'Open'),
('T04', 'Q15', 'Float challenge', 12, 6, 'Open'),
('T05', 'Q14', 'Industry question', 24, 18, 'Closed');

-- 1. Rebuild the close independently of the filed closing balance.
-- Positive shortfall = shares missing in the buyback-only sample.
-- Signed residual = rebuilt minus filed. Investigate either sign.
CREATE TEMP VIEW recon AS
SELECT i.*,
       opening + issued - cancelled AS rebuilt,
       reported - (opening - cancelled) AS buyback_only_gap,
       opening + issued - cancelled - reported AS residual,
       prom_post + other_post - reported AS holder_gap,
       round(100.0 * prom_pre / opening, 4) AS before_pct,
       round(100.0 * prom_post / reported, 4) AS after_pct
FROM issuers i;

-- 2. Independently check the two plans and the intermediate balance in source B.
-- The November 20 balance already includes the allotment. Do not add it twice.
CREATE TEMP VIEW infy_check AS
WITH filing_b AS (
    SELECT 165354::bigint AS plan_2015, 57706::bigint AS plan_2019,
           4154624409::bigint AS nov20_total
)
SELECT plan_2015 + plan_2019 AS plan_sum,
       issued - (plan_2015 + plan_2019) AS plan_gap,
       opening + issued - nov20_total AS nov20_gap,
       nov20_total - cancelled AS second_close,
       nov20_total - cancelled - reported AS second_gap,
       opening - cancelled - reported AS sample_minus_filed,
       round(100.0 * prom_post / reported, 5) AS filed_pct,
       round(100.0 * prom_post / nullif(opening - cancelled, 0), 5) AS sample_pct,
       round(100.0 * prom_post / reported, 2) AS filed_display,
       round(100.0 * prom_post / nullif(opening - cancelled, 0), 2) AS sample_display
FROM issuers CROSS JOIN filing_b
WHERE ticker = 'INFY';

-- 3. Use unrounded proportions for basis points and the fixed-close scenario.
-- Net declines are proxies for sales. The counterfactual assumes a transfer
-- between holders at the observed closing total, with no further cancellation.
CREATE TEMP VIEW ownership AS
WITH ratios AS (
    SELECT i.*,
           prom_pre::numeric / opening AS pre_fraction,
           prom_post::numeric / reported AS post_fraction
    FROM issuers i
)
SELECT ticker, reported - opening AS total_change, prom_post - prom_pre AS promoter_change,
       round(100 * pre_fraction, 2) AS before_pct,
       round(100 * post_fraction, 2) AS after_pct,
       round(10000 * (post_fraction - pre_fraction), 1) AS gain_bp,
       round((prom_pre - pre_fraction * reported) / 1000000, 2) AS needed_m,
       round((prom_pre - prom_post) / 1000000.0, 2) AS net_reduction_m,
       round((prom_post - pre_fraction * reported) / 1000000, 2) AS extra_m,
       round(100.0 * other_post / reported, 4) AS non_promoter_pct
FROM ratios;

-- 4. Test the value first. The expected labels are used only for verification.
-- An unknown failure needs review. Missing observations cannot pass.
CREATE TEMP VIEW decisions AS
WITH flags AS (
    SELECT f.*,
           CASE op WHEN '=' THEN observed = target
                   WHEN '<=' THEN observed <= target
                   WHEN '>=' THEN observed >= target END AS valid
    FROM fixtures f
)
SELECT flags.*,
       CASE
           WHEN valid IS NULL THEN 'Missing'
           WHEN valid THEN 'Pass'
           WHEN item IN ('Ownership total %', 'Copies of event', 'Float evidence') THEN 'Hold'
           WHEN item IN ('Source count', 'Evidence year') THEN 'Request'
           WHEN item IN ('Effective day', 'Cutoff boundary') THEN 'Defer'
           WHEN item = 'Publication day' THEN 'Review'
           WHEN item = 'Country conflicts' THEN 'Escalate'
           WHEN item = 'Segment reports' THEN 'Research'
           WHEN item IN ('Missing allotment', 'Treasury deducted twice', 'Promoter %',
                         'Shares in units', 'Public % after buy', 'Public % after sale',
                         'TCS closing', 'Wipro closing') THEN 'Correct'
           ELSE 'Review'
       END AS decision
FROM flags;

CREATE TEMP VIEW test_results AS
SELECT id, item, decision, expected, decision = expected AS test_ok FROM decisions;

-- 5. Closed cases use time to resolution. Open cases use time since receipt.
CREATE TEMP VIEW follow_up AS
SELECT t.*, limit_h - elapsed_h AS hours_left,
       CASE WHEN state = 'Closed' THEN
                 CASE WHEN elapsed_h > limit_h THEN 'Late' ELSE 'Met' END
            WHEN elapsed_h > limit_h THEN 'Overdue'
            ELSE 'Within time' END AS timing
FROM tickets t;

-- 6. Return the exhibits and the analyst's work queue.
SELECT * FROM recon ORDER BY ticker;
SELECT * FROM infy_check;
SELECT * FROM ownership ORDER BY ticker;
SELECT id, item, observed, op, target, decision, remedy
FROM decisions WHERE decision <> 'Pass' ORDER BY id;
SELECT decision, count(*) AS cases FROM decisions GROUP BY decision ORDER BY decision;
SELECT * FROM follow_up WHERE state = 'Open' ORDER BY hours_left, ticket;

-- 7. Fail the run if any of the published baseline checks drift.
DO $checks$
BEGIN
    IF (SELECT count(*) FROM recon) <> 3
       OR EXISTS (SELECT FROM recon WHERE residual <> 0 OR holder_gap <> 0)
       OR (SELECT buyback_only_gap FROM recon WHERE ticker = 'INFY') IS DISTINCT FROM 223060
    THEN RAISE EXCEPTION 'Check the closing share bridge and holder totals'; END IF;

    IF NOT EXISTS (SELECT FROM infy_check
                   WHERE plan_gap = 0 AND nov20_gap = 0 AND second_gap = 0
                     AND sample_minus_filed = -223060
                     AND filed_pct = 13.36817 AND sample_pct = 13.36891
                     AND filed_display = 13.37 AND filed_display = sample_display)
    THEN RAISE EXCEPTION 'Check the allotment, second close or rounding example'; END IF;

    IF EXISTS (
        SELECT * FROM (VALUES ('INFY', 32.1, 13.02), ('TCS', 11.6, 4.19), ('WIPRO', 5.9, 3.08)) AS baseline
        EXCEPT SELECT ticker, gain_bp, extra_m FROM ownership
    ) THEN RAISE EXCEPTION 'Check ownership changes against exhibits 3 and 4'; END IF;

    IF (SELECT count(*) FROM test_results) <> 18
       OR (SELECT count(*) FROM test_results WHERE decision <> 'Pass') <> 15
       OR EXISTS (SELECT FROM test_results WHERE test_ok IS NOT TRUE)
    THEN RAISE EXCEPTION 'Check the simulated decisions against the expected actions'; END IF;

    IF (SELECT count(*) FROM follow_up) <> 5
       OR (SELECT count(*) FROM follow_up WHERE timing = 'Met') <> 3
       OR NOT EXISTS (SELECT FROM follow_up WHERE ticket = 'T03' AND timing = 'Overdue' AND hours_left = -2)
       OR NOT EXISTS (SELECT FROM follow_up WHERE ticket = 'T04' AND timing = 'Within time' AND hours_left = 6)
    THEN RAISE EXCEPTION 'Check the simulated service queue'; END IF;
END
$checks$;

SELECT * FROM test_results ORDER BY id;
