🛒 Olist E-Commerce Data Analysis | SQL & Power BI

📌 Project Overview

This project focuses on analyzing the Olist Brazilian E-Commerce dataset to uncover meaningful business insights related to sales performance, customer behavior, product categories, payment methods, seller performance, and delivery operations.

The project follows an end-to-end data analytics workflow, including data exploration, data cleaning, data quality validation, SQL-based analysis, data modeling, and interactive Power BI dashboard development.

🎯 Business Objectives

- Analyze overall sales and revenue performance.
- Identify top-performing product categories and sellers.
- Understand customer purchasing and repeat purchase behavior.
- Evaluate payment methods and installment patterns.
- Analyze delivery performance and delivery delays.
- Understand customer satisfaction through review scores.
- Identify regional sales trends across Brazilian states.

🛠️ Tools & Technologies

- SQL (SQLite): Data analysis, querying, aggregations, CTEs, and window functions.
- Power BI: Interactive dashboards and data visualization.
- Python (Pandas): Data cleaning and preprocessing.
- Apache Parquet: Efficient storage of cleaned datasets and analytical tables.
- JSON: Data quality reporting.
- GitHub: Project documentation and version control.

🔄 Project Workflow

1. Data exploration and understanding.
2. Data cleaning and preprocessing.
3. Data quality checks and validation.
4. Conversion of cleaned datasets into Parquet format.
5. Creation of analytical fact tables.
6. Business-focused SQL analysis.
7. Interactive Power BI dashboard development.
8. Business insights and performance analysis.

🧹 Data Cleaning & Preparation

The original Olist dataset was provided in CSV format.

After data cleaning and preparation, the cleaned datasets were stored in Apache Parquet format.

Key preparation activities included:

- Handling missing and inconsistent values.
- Identifying and handling duplicate records.
- Preparing structured datasets for analysis.
- Aggregating order items and payment information.
- Deduplicating review records.
- Creating analytical tables for business reporting.
- Generating a data quality report in JSON format.

🗂️ Data Modeling

The project includes analytical fact tables designed to support business analysis.

Key fact tables:

- fact_orders: Order-level analytical table, containing one row per order.
- fact_order_items: Item-level information for product and seller analysis.
- fact_payments: Payment-level information for payment analysis.

The order-level fact table uses pre-aggregated item and payment information and deduplicated latest review data to prevent join fan-out.

📊 SQL Analysis

The project includes 10 analytical SQL queries covering the following business areas:

No.| Analysis
1| Executive KPI Summary
2| Order Status Breakdown
3| Monthly Revenue & MoM Growth
4| Top 10 Product Categories by Revenue
5| Revenue & Delivery Performance by Brazilian State
6| Payment Method Distribution
7| Repeat Customer Rate & Customer LTV
8| Top 10 Sellers by Revenue
9| Delivery Delays vs Review Scores
10| Freight Ratio & Price Analysis

SQL Concepts Used

- Aggregate Functions
- GROUP BY and HAVING
- Common Table Expressions (CTEs)
- CASE WHEN Statements
- Subqueries
- Window Functions (LAG)
- NULLIF and ROUND
- Data Segmentation
- Revenue and KPI Calculations

SQL File: "analytical_queries.sql"

📈 Power BI Dashboard

An interactive Power BI dashboard was developed to analyze key business metrics and performance indicators.

The dashboard consists of five report pages:

1. Executive Overview

Provides a high-level overview of business performance, including revenue, orders, customers, average order value, review scores, and delivery performance.

"Executive Overview" (Executive%20Overview.png)

2. Sales Analysis

Explores monthly revenue trends, order performance, and sales patterns.

"Sales Analysis" (Sales%20Analysis.png)

3. Customer Analysis

Analyzes customer purchasing behavior, customer distribution, and repeat purchases.

"Customer Analysis" (Customer%20Analysis.png)

4. Product & Seller Analysis

Highlights top-performing product categories and seller performance.

"Product & Seller Analysis" (Product%20%26%20Seller%20Analysis.png)

5. Delivery & Review Analysis

Evaluates delivery performance, delivery delays, and customer satisfaction through review scores.

"Delivery & Review Analysis" (Delivery%20%26%20Review%20Analysis.png)

💡 Key Business Areas Explored

- Overall revenue and average order value.
- Monthly sales growth.
- Product category performance.
- Customer retention and repeat purchases.
- Seller revenue contribution.
- Regional business performance across Brazilian states.
- Delivery efficiency and customer reviews.
- Payment behavior and freight costs.

📁 Dataset Information

Dataset: Olist Brazilian E-Commerce Public Dataset.

The dataset contains information about:

- Orders
- Customers
- Products
- Sellers
- Payments
- Reviews
- Delivery operations

📥 Download Complete Project Files

The complete project package is available on Google Drive, including:

- Original and cleaned datasets (where included).
- Cleaned datasets in Apache Parquet format.
- Analytical fact tables.
- Data quality report (JSON).
- Interactive Power BI dashboard (.pbix).

📂 "Download Complete Project Files" (https://drive.google.com/drive/folders/1aHEx32aU3QiNliFQh74Avi-62IMGPrd8?usp=drive_link)

Note: Download the data files and open the ".pbix" file using Microsoft Power BI Desktop.

👨‍💻 Author

Ayush Shah

Aspiring Data Analyst | SQL | Power BI | Python

GitHub: "Ayush Shah" (https://github.com/ayushshah3018)

---

⭐ Thank you for exploring my project!
