# Olist E-Commerce Analysis in SQL

A SQL project that answers business questions about a real Brazilian online marketplace: which categories earn the most, where customers are, how people pay, how orders grew, and whether late delivery hurts customer reviews.

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0). It holds about 100,000 real, anonymised orders placed between 2016 and 2018, split across related tables. I used 8 of the 9 files: orders, customers, order items, products, sellers, payments, reviews and the category-name translation table. I left out the geolocation file because it wasn't needed for these questions.

The raw data is not included in this repository because of its size and licence. To reproduce the project, download it from Kaggle and import the CSV files into SQLite.

All money values are in Brazilian reais (R$). "Revenue" below means item price and does not include freight.

## Tools

SQLite, written and run in a desktop SQL client (Letos).

## Questions and findings

**1. How many orders are delivered?** Of 99,441 orders, 96,478 (97.0%) were delivered. Only 625 were canceled.

**2. How do customers pay?** Credit card makes up about 74% of payments and about 78% of the money.

| Payment type | Payments | Total value (R$) | Average payment (R$) |
|---|---|---|---|
| Credit card | 76,795 | 12,542,084.19 | 163.32 |
| Boleto | 19,784 | 2,869,361.27 | 145.03 |
| Voucher | 5,775 | 379,436.87 | 65.70 |
| Debit card | 1,529 | 217,989.79 | 142.57 |

**3. Where are the customers?** Orders are heavily concentrated: São Paulo (SP) has 41,746 orders, about 42% of the total, followed by Rio de Janeiro (12,852) and Minas Gerais (11,635). The top three states account for about 67% of all orders.

**4. Which categories earn the most?**

| Category | Items sold | Revenue (R$) |
|---|---|---|
| health_beauty | 9,670 | 1,258,681.34 |
| watches_gifts | 5,991 | 1,205,005.68 |
| bed_bath_table | 11,115 | 1,036,988.68 |
| sports_leisure | 8,641 | 988,048.97 |
| computers_accessories | 7,827 | 911,954.32 |

Volume and value differ: bed_bath_table sells the most items (11,115) but ranks third on revenue, while watches_gifts earns more from about half as many items.

**5. Does late delivery hurt reviews?** Yes, strongly. Late orders average a review score of **2.57**, against **4.29** for on-time orders, a gap of 1.72 points. About 8% of delivered orders (7,700 of 96,353) arrived late. This shows an association, not proof of cause, because late orders may also differ in other ways.

| Delivery | Orders | Average review score |
|---|---|---|
| Late | 7,700 | 2.57 |
| On time | 88,653 | 4.29 |

**6. How did orders grow?** Monthly orders rose from 800 in January 2017 to over 4,300 by August 2017, and jumped 62.9% in November 2017 compared with October.

**7. Who are the top sellers?** The top ten sellers each earned between R$135,000 and R$229,000. Nine of the ten are based in São Paulo state. The second-ranked seller (Bahia) earned R$222,776 from only 358 orders, far fewer than the others, which suggests high-priced items.

![Olist query results](olist-image.png)

## Recommendations (if these patterns hold)

- Late delivery is the clearest problem in the data. Reducing it would likely improve review scores, so monitor late deliveries by seller and region.
- Plan stock and logistics ahead of the November peak.
- Reliance on São Paulo is a risk for both customers and sellers, so consider building seller and customer bases elsewhere.

## Data quality notes

- The CSV import stored every column as text. Comparisons such as `payment_value > 0` ran without errors but gave wrong results until I converted values with `CAST(... AS REAL)`. I found the problem when a zero-value row didn't disappear after filtering.
- Missing delivery dates came through as empty text, not NULL, so I filtered them with `<> ''`.
- Monthly growth uses January 2017 to August 2018 only, because the months outside that range are incomplete.

## SQL skills used

JOINs across up to three tables, GROUP BY aggregations (COUNT, SUM, AVG), CASE expressions, CTEs, window functions (LAG), filtering with WHERE, type conversion with CAST, and checking results against expectations.

## Files

- `queries.sql`: all seven queries, commented

## About me

**Akolawole Ijituyi**, aspiring data analyst, Computer Science student at Oduduwa University, Ipetumodu.
Portfolio: https://ijituyiakolawole-cloud.github.io
LinkedIn: https://www.linkedin.com/in/akolawole-ijituyi-571158321
