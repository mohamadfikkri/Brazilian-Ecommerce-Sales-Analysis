# Review Notes — Original SQL Preserved

These notes are **separate** from the preserved SQL queries. They identify interpretation issues and practical next steps, not changes already made.

## Data coverage findings

| Relationship / check | Recorded finding | Interpretation |
|---|---:|---|
| Orders → Customers | 0 unmatched | All checked orders have a matching customer. |
| Order Items → Orders | 0 unmatched | All checked order items have a matching order. |
| Order Items → Products | 1,604 unmatched rows | Missing matches involve 611 distinct product IDs in `product_staging`. |
| Translation categories → Products | 0 unmatched translation rows | The preserved RIGHT JOIN checks this direction only. |
| Products → Category translations | 13 unmatched product rows | These include products with no matching category translation; they do not necessarily represent 13 sold items. |

The unmatched order-item check was performed across all order statuses; the count of affected **delivered** order items and their sales value was not established by these scripts.

## Impact on the existing EDA

- Sales by state and monthly sales: the original queries join customers, orders, and order items, not products, so the missing product matches do not directly exclude their rows.
- Repeat customer analysis: uses customer records only, so the product match issue does not affect that result.
- Product-category ranking and top-five concentration: `INNER JOIN product_analysis` removes unmatched product IDs. The reported 40.36% is a share of **category-matched delivered product sales**, not all delivered product sales. The original percentage calculation also adds rounded shares.
- The product sales query does not join the English translation view, so the 13 unmatched translations do **not** directly remove records from that particular original EDA query. They would matter if an INNER JOIN to English translations were added.

## Power BI / documentation checklist

- [ ] Keep all delivered order-item sales in overall KPIs, regardless of product match.
- [ ] Show sales without matching category information under **Uncategorized**, rather than dropping the order items.
- [ ] Compute top-five share using a clearly stated denominator; distinguish all delivered sales from category-matched sales.
- [ ] Explain that `SUM(price)` excludes freight and is a product sales proxy, not reconciled payment revenue.
- [ ] State that original repeat-order frequency covers recorded customer orders, not only delivered orders.

## Presentation / implementation notes

- The cleaning script includes source inspections, backup statements, checks, and modifications; it intentionally preserves repeated `SELECT *` and other exploratory code.
- The second script creates SQL views using `CREATE VIEW`; if already created, it will need an appropriate rerun strategy (`DROP VIEW` or `CREATE OR REPLACE VIEW`) **before** re-execution. The original statements are unchanged here.
- Some initial date-validation queries count empty strings as invalid datetime strings; the workflow subsequently converts those blanks to NULL. Do not describe those initial figures as confirmed malformed nonempty dates.
- `ORDER BY` in the second sales CTE is not required for correctness because the outer query orders its top-five derived table; retained as originally written.
