Here are 50 prompts organised by category — paste any of them directly into the chat interface:

---

**Sales & Revenue (10)**

1. What is the total revenue generated today across all regions?
2. Show me the top 10 stores by total revenue this week
3. Break down total sales by region for the last 7 days
4. What is the average order value by country?
5. Compare revenue between GOLD, SILVER, STANDARD and GUEST customers
6. Which channel — POS, Kiosk, Mobile App, or Online — generates the most revenue?
7. Show me all orders placed today with their total amounts and currencies
8. What percentage of orders were cancelled or refunded this month?
9. Which delivery partner — DoorDash, Uber Eats, Talabat, Deliveroo, or Zomato — has the highest order value?
10. Show me daily revenue totals for the past 30 days

---

**Kitchen Performance (10)**

11. Which stores have the worst kitchen SLA percentage today?
12. What is the average cook time in seconds broken down by station?
13. Show me the top 10 stores with the most kitchen remakes this week
14. What is the P90 cook time for the GRILL station across all regions?
15. Which region has the fastest average kitchen fulfilment time?
16. Show kitchen metrics for Dubai stores including SLA percentage and average cook time
17. How many kitchen events were processed today per region?
18. Which station — GRILL, FRYER, ASSEMBLY, DRINKS, or PACKAGING — has the highest average wait time?
19. Show me stores where SLA percentage dropped below 80 percent
20. What is the peak hour for kitchen orders across all stores?

---

**Regional & Geographic (10)**

21. How many orders came from the Middle East this week?
22. Compare total sales between Europe and the United States this month
23. Show me all stores in Africa with their order counts and revenue
24. What is the average fulfilment time for orders in Australia?
25. Which city has the highest number of orders today?
26. Show kitchen performance metrics for all European stores this week
27. How does the US_EAST region compare to US_WEST in total revenue?
28. List all active store IDs and their cities for the Middle East Gulf region
29. What is the total revenue from London stores this month?
30. Show me order counts by country code sorted by highest to lowest

---

**Order Analytics (10)**

31. How many orders were placed through the Mobile App versus POS today?
32. Show me all cancelled orders from the past 7 days with store and region
33. What is the breakdown of payment methods used across all orders?
34. How many orders are currently marked as delivered versus cancelled?
35. Show me orders with a discount applied sorted by largest discount first
36. What is the average number of items per order by channel?
37. Which orders took longer than 10 minutes to fulfil?
38. Show me the busiest hour of the day by order count across all stores
39. How many partner orders came through Talabat versus Zomato this week?
40. What percentage of orders used mobile payment methods like Apple Pay or Google Pay?

---

**Customer & Loyalty (5)**

41. How many GOLD tier customers placed orders this week?
42. What is the average spend per order broken down by customer tier?
43. Show me the top 5 stores by number of GOLD customer orders this month
44. What is the order count split between loyalty customers and guests?
45. Which region has the highest proportion of GOLD tier customers?

---

**Trend & Comparison (5)**

46. Compare today's order count to yesterday's order count by region
47. Which stores improved their kitchen SLA the most between last week and this week?
48. Show me the 5 stores with the highest average order value this month
49. What are the top 5 SKUs by total quantity sold across all kitchen events?
50. Show me stores that have both high revenue and poor kitchen SLA so I can identify operational problems

---

Prompts **11, 19, 47** and **50** are particularly good for stress-testing the LLM's SQL generation because they involve multi-condition filtering, subqueries, or comparisons across time windows. Prompt **50** especially tests whether Claude can write a JOIN between `gb_sales_summary` and `gb_kitchen_metrics` on `store_id` — a query that would be impossible to express cleanly through a single REST API call.