# Evidence and calculation notes

[Project overview](../README.md) · [Input figures](../data/issuers.csv) · [Source register](../data/evidence.csv) · [Report](../reports/Parrithi_Ela_Infosys_Buyback_Review.pdf)

## How to verify the inputs

The letters match the **Evidence** worksheet. The report numbers sources in order of use. Each company has its own buyback period. All counts are individual equity shares.

| Workbook | Report | Primary document | Where to look |
|:--|:--|:--|:--|
| B | 1 | [Infosys employee allotment, 21 Nov 2025](https://www.infosys.com/investors/documents/exchange-filings/2025/allotment-equity-shares-21nov2025.pdf) | Page 1 gives 165,354 and 57,706 shares, the 20 November effective date and the new balance of 4,154,624,409. |
| A | 2 | [Infosys post-buyback announcement, 5 Dec 2025](https://www.infosys.com/investors/shareholder-services/documents/buyback-2025/post-public-advertisement.pdf) | Section 2.7 gives the cancellation date. Sections 3.1 and 4.1 give capital and ownership. Read the notes on the record date and allotment. |
| Supplement | 3 | [Infosys extinguishment notice, 11 Dec 2025](https://www.infosys.com/investors/shareholder-services/documents/buyback-2025/extinguishment-equity-shares.pdf) | Page 1 confirms that the post-buyback total already includes the employee shares. This corroborates A and B. |
| C | 4 | [TCS extinguishment certificate, 13 Dec 2023](https://www.tcs.com/content/dam/tcs/pdf/discover-tcs/investor-relations/corporate-actions/2023-24/certificate-extinguishment-for-buyback-2023.pdf#page=8) | Page 1 gives the number cancelled. Annexure B on page 8 gives holdings before and after. |
| D | 5 | [Wipro extinguishment filing, 11 Jul 2023](https://www.wipro.com/content/dam/nexus/en/investor/buy-back/buyback2023/extinguishment-of-equity-shares-pursuant-to-buyback.pdf#page=2) | Page 1 gives the capital movement. Annexure A on page 2 gives the ownership comparison. |
| E | 6 | [FTSE Russell Free Float Restrictions](https://www.lseg.com/content/dam/ftse-russell/en_us/documents/policy-documents/free-float-restrictions.pdf#page=2) | Version 3.6, October 2026, page 2. Context for assessing potentially restricted holdings. |
| F | 7 | [FTSE Russell share and free float updates FAQ](https://www.lseg.com/content/dam/ftse-russell/en_us/documents/policy-documents/shares-and-free-float-maintenance-faq.pdf#page=4) | Version 3.6, section 2 on update timing and question 21 on the query period. |

The [Infosys buyback archive](https://www.infosys.com/investors/shareholder-services/buyback-2025.html) also lists the announcement and extinguishment notice. The [security master](../data/security_master.csv) links to later NSE filings solely to check issuer names and ISINs. Historical balances come from the event documents above.

Policy documents can change at the same URL. The 2026 references provide context for the exercise. Reconstructing a historical index decision would require the rules, calendar and available evidence at the relevant date.

## Which sign does the gap use?

| Measure | Calculation | Infosys |
|:--|:--|--:|
| Sample gap in the report | Simulated close − filed close | −223,060 |
| Omitted shares in Excel and SQL | Filed close − simulated close | +223,060 |
| Residual after correction | Opening + issued − cancelled − filed close | 0 |
| Holder gap | Closing promoter shares + other shares − filed close | 0 |

The first two rows describe the same omission from opposite directions. The original sample stays visible after the correction. A zero in the issuance field for TCS or Wipro means that no additional issuance is needed to balance the selected period.

## Ownership calculations

Use the opening and closing balances appropriate to each date. Divide the number held by promoters by the total number of shares on that date. A basis point equals 0.01 percentage point.

- **Rounding test** · Hold 542,029,249 promoter shares constant. Divide by 4,054,624,409 for the filed case and by 4,054,401,349 for the sample. Multiply by 100. The results are 13.36817% and 13.36891% at five decimal places.
- **Change in basis points** · Subtract the opening ownership fraction from the closing fraction and multiply by 10,000 before rounding. TCS gains 11.6 bp even though the two displayed percentages differ by only 0.11 percentage point.
- **Free float scenario** · Assume all promoter shares are restricted. The other 3,512,595,160 shares represent 86.6318% of the filed Infosys total. This is an upper bound under that assumption. Further restrictions, voting rights, ownership limits and the applicable index methodology require separate review.

### Keeping the original ownership percentage

Exhibit 4 holds the closing total fixed and asks how many shares would have to move from promoters to other holders to preserve the original fraction. This hypothetical transfer would leave total capital unchanged. It implies no obligation or intent to sell.

| Quantity | Calculation |
|:--|:--|
| Target promoter holding | Opening promoter fraction × filed closing shares |
| Reduction needed | Opening promoter shares − target holding |
| Net reduction, labelled “Sold” in the report | Opening promoter shares − closing promoter shares |
| Extra transfer | Closing promoter shares − target holding |

The net reduction is a proxy inferred from the two holdings. The comparison alone cannot establish gross sales or individual transactions. For Wipro, subtracting the inferred 193.53 million reduction from the 196.61 million required reduction gives **3.08 million** more shares. The [SQL output](../results/ownership.csv) calculates each value before rounding to millions.
