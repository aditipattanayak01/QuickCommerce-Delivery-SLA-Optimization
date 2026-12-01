# ⚡ Hyperlocal Quick-Commerce Delivery SLA & Fulfillment Diagnostic

An end-to-end data analytics project evaluating 15,000+ quick-commerce delivery logs to identify fulfillment bottlenecks, reduce 15-minute SLA breaches, and minimize cancellation-driven GMV leakage across 6 Bengaluru dark stores.

---

## 📊 Executive Power BI Dashboard
![Quick-Commerce Delivery Dashboard](power_bi/dashboard_preview.jpg)

---

## 📌 Business Context
Quick-commerce companies (e.g., Zepto, Blinkit, Swiggy Instamart) promise delivery within **10–15 minutes**. When delivery times breach this threshold, customer frustration spikes, leading to immediate order cancellations, high churn, and substantial revenue loss. 

This project performs an in-depth **root-cause diagnostic** to understand where delays occur:
1. **Inside the Dark Store:** Picking and packing bottlenecks during peak surge hours.
2. **On the Road:** Rider transit delays triggered by traffic gridlocks and monsoon weather.

---

## 🛠️ Tech Stack & Tools
* **Database & Querying:** MySQL (CTEs, Window Functions `DENSE_RANK`, `CASE WHEN`, Aggregations)
* **Visualization & Reporting:** Power BI Desktop (DAX Measures, Data Modeling, KPI Dashboard)
* **Spreadsheet & ETL:** Advanced Excel / Power Query

---

## 📊 Key Business Performance Indicators (KPIs)
* **Total Order Volume:** 15,000 orders
* **SLA Compliance Rate:** ~78.5%
* **SLA Breach Rate (>15 mins):** ~21.5%
* **Average Fulfillment Time:** ~13.8 minutes
* **Revenue Leakage (Cancelled Delays):** ~₹2.4 Lakhs in lost GMV

---

## 🔍 Key Insights from SQL Analysis

1. **The Evening Surge Bottleneck (7 PM – 10 PM):**
   * While the morning rush (7–10 AM) maintained an SLA compliance rate above **86%**, the evening surge experienced breach rates jumping to **34.2%**.
   * Root cause: Dark store packing times spiked from an average of **3.8 mins to 7.6 mins** due to understaffed pickers handling large basket sizes.

2. **Dark Store Benchmarking (`DENSE_RANK`):**
   * **Whitefield (DS_WHT04)** and **Bellandur (DS_BLR06)** exhibited the highest breach rates due to larger delivery radius coverage (>3.2 km average) and severe traffic jams.
   * **Indiranagar (DS_IND02)** had the fastest transit times but suffered from store packing bottlenecks during weekend surges.

3. **Basket Size vs Packing Delays:**
   * Orders with **6+ items** took **82% longer to pack**, directly pushing fulfillment past the 15-minute SLA regardless of traffic conditions.

4. **Rainfall Impact on Rider Transit:**
   * Heavy Rain events reduced average rider transit velocity by **45%**, increasing average transit time from 8.2 minutes to 16.4 minutes.

---

## 💡 Strategic Recommendations for Stakeholders

* **Dynamic Basket Throttling:** Introduce a 2-minute dynamic SLA buffer during peak 7–10 PM surge hours for baskets with >6 items.
* **Store Zone Batch-Picking:** Re-organize top 50 high-velocity SKUs (dairy, bread, snacks) into "Express Bins" nearest to the packing station to cut picker walking time by 30%.
* **Monsoon Surge Rider Allocation:** Deploy geo-fenced rain incentives and tighten delivery radius from 3.5 km to 2.2 km during heavy downpours.

---

## 📁 Repository Structure
```
├── data/
│   └── quick_commerce_orders.csv     # 15,000 delivery records dataset
├── sql/
│   ├── 01_create_schema.sql           # Table definition & indexing
│   ├── 02_load_data.sql               # Data loading script & Workbench instructions
│   └── 03_analytical_queries.sql      # 7 advanced business SQL queries
├── power_bi/
│   └── DASHBOARD_GUIDE.md             # Power BI layout & DAX measures guide
└── README.md                          # Project documentation
```
