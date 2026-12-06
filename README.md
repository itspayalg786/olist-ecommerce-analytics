**Olist E-Commerce Data Analytics Project**

**Project Overview**

An end-to-end Data Analytics project using the Brazilian Olist E-Commerce dataset to analyze sales performance, customer behavior, delivery efficiency, and payment trends.

The project combines Python, PostgreSQL, and Power BI to transform raw data into actionable business insights.

**Tools & Technologies**

- Python: Pandas, data inspection and cleaning
- PostgreSQL: Data storage and SQL business analysis
- Power BI: Interactive dashboard and DAX measures
- VS Code & Jupyter Notebook: Development and documentation

**Project Workflow**

1. Imported and inspected 9 raw CSV datasets.
2. Cleaned missing values and removed duplicate geolocation records using Python.
3. Imported cleaned data into PostgreSQL.
4. Solved 14 business analysis questions using SQL.
5. Developed an interactive Power BI dashboard with KPI cards, visualizations, and a Year slicer.


## Key Business Insights

| Business Metric | Value |
|---|---:|
| Delivered Orders | 96,478 |
| Total Sales Revenue | R$15.42M |
| Average Order Value | R$159.83 |
| Unique Customers | 93,358 |
| On-Time Delivery Rate | 91.89% |
| Average Delivery Time | 12.56 days |
| Repeat Customer Rate | 3.00% |
**Sales Insights**

- November 2017 recorded approximately R$1.15M in sales.
- Health & Beauty was the highest-revenue product category.
- São Paulo (SP) generated the highest sales revenue, approximately R$5.77M.

**Customer & Delivery Insights**

- Approximately 91.89% of delivered orders with valid delivery dates arrived on time.
- Late deliveries had an average review score of 2.57, compared with 4.29 for on-time or early deliveries.
- Credit cards were the most commonly used payment method.

**Power BI Dashboard**

The dashboard includes:

- Total Delivered Orders
- Total Sales Revenue
- Average Order Value
- Total Unique Customers
- Monthly Sales Revenue Trend
- Top Product Categories and Customer States
- Delivery Performance
- Customer Ratings Distribution
- Payment Methods Distribution
- Interactive Year Filter

Dashboard file: "powerbi/olist_ecommerce_dashboard.pbix"
![Olist E-Commerce Power BI Dashboard](images/dashboard.png)

## Project Structure

```text
Olist Data Analyst Project/
├── Raw_Data/
├── Cleaned_Data/
├── images/
│   └── dashboard.png
├── notebooks/
│   └── 01_Data_Inspection.ipynb
├── scripts/
│   └── clean_data.py
├── sql/
│   └── 01_create_tables.sql
├── SQL_Analysis/
│   └── 01_sales_analysis.sql
├── powerbi/
│   └── olist_ecommerce_dashboard.pbix
└── README.md
```

**Business Recommendations**

- Investigate delivery delays to improve customer satisfaction.
- Prioritize high-performing product categories for marketing campaigns.
- Explore customer retention strategies to increase repeat purchases.
- Use regional sales performance to guide inventory and logistics planning.
## Dataset Source

This project uses the Brazilian E-Commerce
Public Dataset by Olist, available on Kaggle.

[Download Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Conclusion**

This project demonstrates an end-to-end data analytics workflow, from raw data preparation to SQL-based business analysis and interactive Power BI reporting.