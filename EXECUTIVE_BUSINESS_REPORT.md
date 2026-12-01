# 📄 EXECUTIVE BUSINESS REPORT: HYPERLOCAL DELIVERY SLA DIAGNOSTIC

**Project:** Quick-Commerce 15-Minute SLA Breach & Dark Store Fulfillment Analysis  
**Prepared By:** Aditi Pattanayak (Data & Business Analyst)  
**Location:** Bengaluru, Karnataka  
**Data Scope:** 15,000 Delivery Orders across 6 Dark Stores (March – May 2024)  

---

## 1. Executive Summary
In the hyper-competitive quick-commerce sector (Zepto, Blinkit, Instamart), fulfilling orders within the promised **15-minute Service Level Agreement (SLA)** is critical to customer retention. 

This diagnostic analyzed **15,000 real-world delivery logs** across Bengaluru's top retail corridors. While the company achieved a baseline SLA compliance of **64.57%**, over **35.43% of orders (5,315 orders)** breached the 15-minute SLA. Crucially, late deliveries directly triggered **129 customer cancellations**, resulting in a direct **Gross Merchandise Value (GMV) revenue leakage of ₹1,05,390**.

---

## 2. Key Analytical Findings

### Finding 1: The Evening Rush Collapse (7 PM – 10 PM)
* **Morning Shifts (7 AM – 11 AM):** On-time compliance was healthy at **81.8%** with average fulfillment times of ~11.2 minutes.
* **Evening Surge (7 PM – 10 PM):** Breach rates skyrocketed to **83.8%**, peaking at Hour 19 (7 PM) where **907 out of 1,082 orders were delayed**.

### Finding 2: Root-Cause Attribution (Store vs Road)
Contrary to the general assumption that Bangalore road traffic is the primary culprit, data proved:
* **Dark Store Packing Bottlenecks:** Drove **45.10%** of all delays (2,397 orders).
* **Severe Weather / Monsoon:** Drove **27.94%** of delays (1,485 orders).
* **Traffic Congestion:** Accounted for only **20.38%** of delays (1,083 orders).
* **Rider Availability Lag:** Accounted for **6.59%** of delays (350 orders).

### Finding 3: The "Large Basket" Choke Point
* **Small Baskets (1–2 items):** Average store packing time was **4.76 minutes** (16.2% breach rate).
* **Medium Baskets (3–5 items):** Average packing time was **4.75 minutes** (16.1% breach rate).
* **Large Baskets (6+ items):** Average packing time spiked to **6.76 minutes (+42%)**, with **2,624 orders exceeding the 7-minute prep threshold**. 
* **Operational Impact:** When store prep consumes 7–8 minutes of a 15-minute promise, riders are left with an unfeasible 7-minute transit window.

### Finding 4: Financial & Cancellation Impact
* **On-Time Orders:** **0% cancellation rate** (0 out of 9,685 orders cancelled).
* **Breached Orders:** **2.43% cancellation rate** (129 orders cancelled).
* **Financial Loss:** Direct GMV leakage of **₹1,05,390** from delayed cancellations alone.

---

## 3. Dark Store Performance Ranking (`DENSE_RANK`)

| Rank | Store ID | Location | Order Volume | Breached Orders | Avg Prep Time | Breach Rate % | Primary Bottleneck |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | DS_WHT04 | Whitefield | 2,652 | 933 | 5.49 min | **35.18%** | Transit Radius (>3.5 km) |
| **2** | DS_IND02 | Indiranagar | 2,496 | 890 | 5.53 min | **35.65%** | Packing Congestion |
| **3** | DS_HSR03 | HSR Layout | 2,450 | 880 | 5.53 min | **35.91%** | Surge Volume |
| **4** | DS_JAY05 | Jayanagar | 2,479 | 885 | 5.45 min | **35.70%** | Transit Road Blocks |
| **5** | DS_KOR01 | Koramangala | 2,444 | 869 | 5.55 min | **35.55%** | Prep Delay |
| **6** | DS_BLR06 | Bellandur | 2,479 | 858 | 5.47 min | **34.61%** | Ring Road Congestion |

---

## 4. Strategic Recommendations for Operations Leadership

1. **Fast-Moving SKU "Express Bins":**
   * Relocate the top 20% high-velocity items (Milk, Bread, Eggs, Cold Drinks) to dedicated picking bins immediately adjacent to the packing bench. This cuts picker transit by ~35%.
2. **Dynamic Surge SLA Buffers:**
   * Implement automated app logic: For orders containing **>5 items placed between 7 PM and 10 PM**, dynamically display a **18–20 minute SLA** instead of a flat 15 minutes to manage customer expectations and eliminate cancellations.
3. **Monsoon Geo-Fenced Radius Reduction:**
   * When rainfall exceeds 15 mm/hr, temporarily throttle delivery radiuses from 4.0 km to 2.2 km to protect rider safety and prevent SLA breaches.
4. **Picker Surge Staffing:**
   * Reallocate 2 additional warehouse pickers during the 6:30 PM – 10:00 PM shift window to prevent the 2,600+ prep delay bottlenecks identified.
