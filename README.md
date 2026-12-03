# Olist Order Funnel Analysis

A small SQL project: a funnel analysis of the [Brazilian e-commerce public dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), built in SQL Server.

## The question

Out of every order placed, how many actually reach the customer, and where do orders drop out of the funnel?

## The funnel

Four stages, tracked with the date columns in the orders table (`orders_raw`, imported from `olist_orders_dataset.csv`). A filled-in date means the order reached that stage:

1. **Order placed** (`order_purchase_timestamp`)
2. **Order approved** (`order_approved_at`)
3. **Handed to carrier** (`order_delivered_carrier_date`)
4. **Delivered to customer** (`order_delivered_customer_date`)

## The queries

One file: [`olist_order_funnel.sql`](olist_order_funnel.sql)

- **Query 1** counts orders at each stage with `UNION ALL`.
- **Query 2** turns the counts into conversion rates: a CTE holds the stage counts, and the window functions `LAG` (vs the previous stage) and `FIRST_VALUE` (vs placed orders) give the step-by-step and overall conversion.

## Results

| Step | Stage | Orders | % of previous stage | % of placed |
|------|-------|--------|--------------------|-------------|
| 1 | Order placed | 99,441 | - | 100.00 |
| 2 | Order approved | 99,281 | 99.84 | 99.84 |
| 3 | Handed to carrier | 97,658 | 98.37 | 98.21 |
| 4 | Delivered to customer | 96,476 | 98.79 | 97.02 |

## Findings

- **97.02% of placed orders are delivered** to the customer.
- The **biggest drop is between approval and carrier handoff** (98.37% conversion, about 1,600 orders lost), not at delivery itself.
- This data shows **where** orders drop, not **why**. The why would need order status and cancellation reasons.

## Tools

SQL Server Express + SQL Server Management Studio (SSMS).

## How to run

1. Download the dataset from Kaggle and load `olist_orders_dataset.csv` into a SQL Server table called `orders_raw` (text columns are fine).
2. Open `olist_order_funnel.sql` in SSMS and execute.
