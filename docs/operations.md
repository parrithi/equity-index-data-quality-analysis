# Investigating a share-count exception

[Project overview](../README.md) · [Filing references](evidence.md) · [Test records](../data/fixtures.csv)

## Q01 · Infosys employee allotment

**Review date for the balance** · 4 December 2025  
**Field** · Total issued equity shares  
**Security** · Infosys Limited, INE009A01021

| Review entry | Finding |
|:--|:--|
| Submitted balance | 4,054,401,349 shares in the simulated file |
| Independently filed balance | 4,054,624,409 shares |
| Signed difference | −223,060 shares, calculated as submitted less filed |
| Cause in the simulation | The calculation deducted the buyback from the record-date balance and skipped both employee plans. |
| Proposed correction | Record the 20 November allotment once. Retain the 4 December cancellation. |
| Confirmation | The reconstructed close matches the issuer. The promoter and other holdings also sum to the same total. |
| Remaining decision | A separate review would be required to determine any index implementation date. |

The difference points to the allotment. In a live investigation I would also request the submitted event history and confirm the basis of the opening balance before attributing the error to a specific process.

### Two ways to check the correction

1. Use the record-date balance. Add the 165,354 and 57,706 shares from the two plans, then subtract 100,000,000.
2. Use the issuer’s 20 November balance of 4,154,624,409. Subtract 100,000,000. This starting point already includes both plans.

A further ownership check adds 542,029,249 promoter shares to 3,512,595,160 other shares. Both balances and the ownership check give **4,054,624,409**.

## Review procedure

| Step | Test and response |
|:--|:--|
| Identify the security | Check the company, ISIN, share class, unit, reporting basis and date. Distinguish issued capital from shares outstanding net of treasury holdings. |
| Establish the sequence | Record effective date, publication date, document reference and any revision. Match events by security, event type, date and reference. Investigate repeated records before removing anything. |
| Rebuild the total | Add eligible allotments and subtract cancellations. Keep the filed close separate. In this exercise, hold any unexplained difference of one share or more in either direction. |
| Challenge the result | Reconcile holder totals and compare individual events with a second source. Two offsetting errors can leave the closing total unchanged. |
| Check the review window | Apply the relevant series, rule version and calendar. Separate late evidence from a future event. The day-10 cutoff in the tests is illustrative. |
| Record the decision | Keep the submitted value, proposed value, evidence and reason. Obtain a second review, rerun the checks and communicate the outcome before closing a live request. |

## Handover at the sample review time

The [five simulated requests](../results/follow_up.csv) are a separate snapshot of follow-up work. A test result describes the original record. Ticket status describes what happened afterward. No real approval or client interaction is implied.

| Priority | Request | Time remaining | Next action |
|:--|:--|--:|:--|
| 1 | T03 · Filing missing | −2 hours | Escalate the delay and ask for the dated primary filing. Keep the change pending. |
| 2 | T04 · Free float | 6 hours | Request holder-level evidence and review restrictions before assigning a factor. |

The other three requests closed within their sample limits. The workbook’s 100% measure covers those three closed requests only.

### Example response for T03

> Could you share the original issuer filing, the relevant page, the share class and the effective date? I’ll keep the proposed change under review until I can reconcile it with the disclosed balance.

### Example response for T04

> The filing shows that other shareholders held 86.63% of Infosys after the buyback. I still need the holder breakdown to check for further restrictions before confirming an investable percentage.

## When the filing cannot answer the question

For Q13, conflicting country information calls for an incorporation and listing review under the relevant index rules. For Q14, an industry classification requires evidence of revenue by business activity. The buyback tables alone do not settle either question. The [decision log](../results/results.csv) therefore records escalation and research.
