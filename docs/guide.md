# Report, workbook and reproducibility

[Project overview](../README.md) · [Download the PDF](../reports/Parrithi_Ela_Infosys_Buyback_Review.pdf) · [Excel workbook](../workbook/Equity_Review.xlsx) · [PostgreSQL script](../sql/review.sql)

## Report preview

| Share reconciliation | Ownership changes | Exception decisions |
|:--:|:--:|:--:|
| [![Page 1 showing two balances that round to the same ownership percentage](images/page-1.png)](images/page-1.png) | [![Page 2 comparing Infosys, TCS and Wipro](images/page-2.png)](images/page-2.png) | [![Page 3 showing 18 sample cases](images/page-3.png)](images/page-3.png) |

## Follow the workbook

The previews are rendered from the saved files. Download the workbook to inspect formulas. Keep an unchanged copy for comparison.

| Sheet | Where to look |
|:--|:--|
| Overview | C6:C16 summarises counts, ownership and the sample queue. |
| Bridge | H6 shows the buyback-only sample. I6 is the shortfall. J6 is the corrected residual. |
| Ownership | F6:G8 compares stakes. J6:J8 models restricted shares. K6:K8 checks whether holdings balance. |
| Cases | G6:G23 contains the decisions. H holds fixed expectations. I compares the two. |
| Tickets | H shows time remaining and I shows status against the sample limit. |
| Filings | Rows 6–8 hold inputs for separate buyback periods. |
| Evidence | Rows 6–11 link to the six sources used in the workbook. |

[![The Cases worksheet showing the observed values, rules, decisions and actions for Q01 to Q18](images/Cases.png)](images/Cases.png)

### Try two changes in a copy

1. Change **Cases D14** from 12 to 10. Q09 should switch from **Defer** to **Pass** because the cutoff includes day 10. The fixed baseline still says Defer, so I14 should show **Check**. Restore 12.
2. Change **Ownership I6** from 0 to 1,000,000. The hypothetical float in J6 should fall from 86.6318% to 86.6072%. Clear the input to see **Review**. Restore 0.

## Running the checks

Run these commands from a clone of the repository, using a PostgreSQL database where you can create temporary tables. Replace `your_database` with its name.

```bash
psql -X -v ON_ERROR_STOP=1 -d your_database -f sql/review.sql -f sql/scenarios.sql
```

In pgAdmin, open a fresh Query Tool session and execute [review.sql](../sql/review.sql) in full. For the optional stress tests, execute [scenarios.sql](../sql/scenarios.sql) in the same session after the first file completes. The second file uses its own transaction and rolls back the test changes. Start a new connection for another run.

The first script embeds the rows from [issuers](../data/issuers.csv), [evidence](../data/evidence.csv), [fixtures](../data/fixtures.csv) and [tickets](../data/tickets.csv). Editing a CSV does not update the workbook or the script. In the case inputs, 13.37 means 13.37%. The ownership worksheet stores proportions and formats them as percentages.

### Expected results

| Query in the same session | Captured output | Check |
|:--|:--|:--|
| `SELECT * FROM recon ORDER BY ticker;` | [Share counts](../results/bridge.csv) | All three residuals and all three holder gaps equal zero. |
| `SELECT * FROM infy_check;` | [Second balance and rounding](../results/rounding.csv) | The plan total is 223,060. The second balance is 4,054,624,409. Both percentages display as 13.37. |
| `SELECT * FROM ownership ORDER BY ticker;` | [Promoter changes](../results/ownership.csv) | Gains of 32.1, 11.6 and 5.9 bp in ticker order. Columns ending in `_m` are millions of shares. |
| `SELECT * FROM test_results ORDER BY id;` | [Decisions](../results/results.csv) | All 18 decisions match the expected actions. Three records pass the business rules. |
| `SELECT * FROM follow_up ORDER BY ticket;` | [Service queue](../results/follow_up.csv) | Three requests closed on time. T03 is overdue and T04 is open within its limit. |

The test inputs are deliberately selected examples. A matching decision means a rule behaved as expected, even when the submitted value was wrong. The rules use observed values, thresholds and case types supplied by an analyst. They do not extract facts from filings or determine a country or industry classification automatically.

### Why test a zero residual?

An extra 223,060 shares issued and an extra 223,060 shares cancelled would leave the reconstructed close unchanged. The [scenario script](../sql/scenarios.sql) introduces those two errors together. The plan reconciliation and the second starting balance still flag them. Other tests cover a corrected submission, late and missing information, a duplicate allotment and a one-share error.

### Verification and file integrity

The SQL ran on PostgreSQL 19 through PGlite 0.6.3. The saved results of all 116 workbook formulas were checked against calculations or SQL outputs. The workbook was inspected programmatically and rendered for preview. A desktop Excel recalculation was outside this test.

The [checksum manifest](../SHA256SUMS) covers every other distributed file. From the repository root, run `sha256sum -c SHA256SUMS` on Linux. In PowerShell, compare `Get-FileHash .\workbook\Equity_Review.xlsx -Algorithm SHA256` with the workbook entry. Compare against a trusted commit to detect later changes. A checksum on its own cannot establish authorship or protect an external filing from revision.
