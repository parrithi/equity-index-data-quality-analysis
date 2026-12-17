# Equity index data quality

**How can a share count be wrong by 223,060 and still pass a percentage check?**

I rebuilt Infosys’s December 2025 share count in Excel and PostgreSQL. In a simulated file, I left out an employee allotment but kept the buyback. Both versions showed **13.37%** promoter ownership. Reconciling the share counts exposed the omission.

[Read the three-page report](reports/Parrithi_Ela_Infosys_Buyback_Review.pdf) · [Download Excel](https://github.com/parrithi/equity-index-data-quality-analysis/raw/refs/heads/main/workbook/Equity_Review.xlsx) · [View the SQL](sql/review.sql) · [Check the sources](docs/evidence.md)

![Infosys promoter ownership on 4 December 2025. The filed count gives 13.36817% and the simulated count gives 13.36891%. Both display as 13.37%.](docs/images/rounding.png)

## Rebuilding the closing balance

I started from the [14 November record date](docs/evidence.md) and followed the changes in issued shares. The employee allotment took effect on 20 November, one day before Infosys announced it.

| Date in 2025 | Event | Change in shares | Running balance |
|:--|:--|--:|--:|
| 14 Nov | Opening balance | — | 4,154,401,349 |
| 20 Nov | Two employee plans, 165,354 + 57,706 | +223,060 | 4,154,624,409 |
| 4 Dec | Buyback shares extinguished | −100,000,000 | **4,054,624,409** |

**Decision on the sample file** · Replace 4,054,401,349 with **4,054,624,409** after verification. Starting again from the 20 November filing gives the same close because that balance already includes the allotment. Adding it a second time would overstate the total by 223,060.

The filings are real. I constructed the omission, test records and service requests for this independent study. The example makes no claim of an error by an issuer or data provider.

## What changed for shareholders?

The promoters’ percentage rose in all three buybacks. Wipro illustrates why. Its promoters held **4.84% fewer shares**, while the total share count fell **4.91%**. Their share of the company therefore rose slightly.

| Issuer | Change in promoter shares | Before | After | Change in basis points |
|:--|--:|--:|--:|--:|
| Infosys · 2025 | 0 | 13.05% | 13.37% | +32.1 |
| TCS · 2023 | −25,427,445 | 72.30% | 72.41% | +11.6 |
| Wipro · 2023 | −193,529,799 | 72.91% | 72.97% | +5.9 |

I calculated basis points from unrounded ownership fractions. [See the calculations and the hypothetical sale scenario](docs/evidence.md#ownership-calculations).

## Which records need action?

[Excel](workbook/Equity_Review.xlsx) and [PostgreSQL](sql/review.sql) agreed on all **18** test cases. Three passed and 15 needed action. The test set deliberately includes errors, so these counts say nothing about the error rate of a live feed.

| Example | Decision | Reason |
|:--|:--|:--|
| Q01 · Missing shares | Correct | Two issuer disclosures reconcile the difference. |
| Q09 · Event effective on day 12 | Defer | The sample snapshot closes on day 10. |
| Q10 · Evidence published on day 11 | Review | The publication date alone cannot establish the effective date. |
| Q15 · Free float | Hold | The 86.63% non-promoter share is an upper bound under the stated assumption. Other restrictions still need evidence. |

[Inspect all 18 outcomes](results/results.csv) · [Read the investigation and handover](docs/operations.md)

## Reproduce the analysis

**Excel** · Open the workbook at **Bridge**. Cell `I6` shows the omitted shares and `J6` shows the unexplained difference after correction. Follow the inputs back to **Filings** and **Evidence**.

[![Excel Bridge worksheet with all three reconstructed closing totals and zero residuals](docs/images/Bridge.png)](workbook/Equity_Review.xlsx)

**PostgreSQL** · In a fresh connection, run [review.sql](sql/review.sql). The script uses temporary tables and includes its own inputs. The optional [scenario tests](sql/scenarios.sql) change those inputs and roll them back in the same session.

```bash
psql -X -v ON_ERROR_STOP=1 -d your_database -f sql/review.sql -f sql/scenarios.sql
```

One test deliberately overstates both issuance and cancellation by 223,060. The closing balance still agrees. A separate comparison against the allotment notice catches both errors.

[Workbook and report previews](docs/guide.md) · [Run instructions and expected outputs](docs/guide.md#running-the-checks) · [Source register](data/evidence.csv)

---

**Parrithi Ela** · MBA, Business Analytics & Finance · [LinkedIn](https://www.linkedin.com/in/parrithi-ela-7033312b9/) · [GitHub](https://github.com/parrithi)

Independent portfolio project developed with AI assistance. All numerical inputs for the historical buybacks come from public filings. The study makes no official index or classification decision.
