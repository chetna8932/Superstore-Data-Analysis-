SELECT 
    *
FROM
    ww.`superstore data 23rd may - superstore`;

use ww;

alter table `superstore data 23rd may - superstore`
rename to superstore;

alter table `superstore data 23rd may - target`
rename to Target;

create database Superstore_Data; 

RENAME TABLE ww.customer TO Superstore_Data.Customer;

RENAME table ww.superstore to Superstore_Data.Superstore;

rename table ww.superstore_product_clean to Superstore_Data.Product

rename table ww.Target to Superstore_Data.target;

drop database ww;

-- Q1. View the first 10 rows of the dataset.

SELECT 
    *
FROM
    Superstore
LIMIT 10;

-- Q2. How many total orders are in the dataset?

SELECT 
    COUNT(*) AS `total orders`
FROM
    Superstore;

-- Q3. What is the total sales revenue generated?
 
SELECT 
    ROUND(SUM(Sales), 0)
FROM
    Superstore AS `total revenue`;

-- Q4. What is the total profit earned?

SELECT 
    ROUND(SUM(Profit), 0) AS `Total Profit`
FROM
    Superstore;

-- Q5. What are the different shipping modes available? 

SELECT DISTINCT
    (`Ship Mode`) AS `Ship Mode`
FROM
    Superstore;

SELECT 
    COUNT(DISTINCT (`Ship Mode`)) AS `Ship Mode`
FROM
    Superstore;

-- Q6. How many orders were shipped via each shipping mode?

SELECT 
    `Ship Mode`, COUNT(`Order ID`) AS `Shipped Order`
FROM
    Superstore
GROUP BY `Ship Mode`;

-- Q7. List all orders where Sales is greater than $1,000.

SELECT 
    `Order ID`, ROUND(Sales, 0) AS `Sales Amount`
FROM
    Superstore
WHERE
    Sales >= 2000;
 
 -- Q8. What is the average order value (average sales per order)?
 
SELECT 
    ROUND(AVG(Sales), 2) AS `Avg Sale`
FROM
    Superstore;
 
 -- Q9. Find the single highest-selling order.
 
SELECT 
    `Order ID`, ROUND(Sales, 0)
FROM
    Superstore
WHERE
    Sales = (SELECT 
            MAX(Sales)
        FROM
            Superstore);
            
-- Q10. How many orders had a discount applied?

SELECT 
    COUNT(*) AS `Discounter C`
FROM
    Superstore
WHERE
    Discount > 0;
 
 -- Q11. Calculate total sales and total profit for each product category (FUR, OFF, TEC).
 
SELECT 
    ROUND(SUM(Sales), 2) AS S,
    ROUND(SUM(Profit), 2) AS P,
    SUBSTRING(`Product code`, 1, 3) AS `Product category`
FROM
    Superstore
GROUP BY SUBSTRING(`Product code`, 1, 3);
 
 -- Q12. Find the average shipping time (in days) for each shipping mode.

SELECT 
    `Ship Mode`,
    ROUND(AVG(DATEDIFF(`Ship Date`, `Order Date`)),
            2) AS `Avg Shipping Days`
FROM
    Superstore
GROUP BY `Ship Mode`;

 -- Q13. Identify customers who have placed more than 5 orders. 
 
SELECT 
    `Customer code`, COUNT(*) AS Orders
FROM
    Superstore
GROUP BY `Customer code`
HAVING COUNT(*) > 5;
 
 -- Q14. Find yearly total sales and profit, and calculate the profit margin for each year.

SELECT 
    YEAR(`Order Date`) AS year,
    ROUND(SUM(Sales), 0) AS Sales,
    ROUND(SUM(Profit), 0) AS Profit,
    CONCAT(ROUND((SUM(Profit) / SUM(Sales)) * 100, 2),
            '%') AS Margin
FROM
    Superstore
GROUP BY YEAR(`Order Date`);

-- Q15. Find the sub-category (from product code) with the highest total loss (most negative profit).

SELECT 
    SUBSTRING(`Product code`, 5, 2) AS Product,
    ROUND(SUM(Profit), 0) AS Profit
FROM
    Superstore
GROUP BY SUBSTRING(`Product code`, 5, 2)
HAVING SUM(Profit) < 0;

-- Q16. List all orders where the discount was 50% or more and the order still made a profit.

SELECT 
    `Order ID`, `Product code`, `Customer code`, Sales, Quantity
FROM
    Superstore
WHERE
    Discount >= 0.5 AND Profit > 0;

-- Q17. Find customers who have never made a profit (all their orders are losses).

SELECT 
    `Customer code`, SUM(Profit) AS Profit
FROM
    Superstore
GROUP BY `Customer code`
HAVING SUM(Profit) < 0;

-- Q18. Find the most expensive sub category (highest single sale) in each category.

SELECT 
    p.Category,
    p.`Sub-Category` AS `Sub Category`,
    ROUND(MAX(s.Sales), 2) AS Max_sale
FROM
    Superstore s
        JOIN
    product p ON p.`Product ID` = s.`Product code`
GROUP BY p.Category , p.`Sub-Category`;

-- Q19. Count how many orders each customer has placed.

SELECT 
    C.`Customer Name`, COUNT(*)
FROM
    Superstore S
        JOIN
    Customer C ON S.`Customer code` = C.ID
GROUP BY C.`Customer Name`;


-- Q20. Find Sub category under each category that have been ordered more than 10 times.

SELECT 
    P.Category, P.`Sub-Category`, COUNT(S.`Order ID`) AS orders
FROM
    Superstore S
        JOIN
    product P ON S.`Product code` = P.`Product ID`
GROUP BY P.Category , P.`Sub-Category`
HAVING COUNT(S.`Order ID`) > 10
ORDER BY COUNT(S.`Order ID`) DESC;

-- Q21. Find the most profitable product in each category using window functions.

with CTE as 
  (SELECT 
    P.Category, P.`Sub-Category`, round(SUM(S.Profit),0) AS Profit,
    Rank() over(partition by Category order by  SUM(S.Profit)desc) as rnk
FROM
    Superstore S
        JOIN
    product P ON S.`Product code` = P.`Product ID`
GROUP BY P.Category , P.`Sub-Category`)
select Category,`Sub-Category`,Profit from CTE where rnk = 1;

-- Q22. Find customers who bought from all 3 categories (Furniture, Office Supplies, Technology).

SELECT 
    S.`Customer code`
FROM
    product P
        JOIN
    Superstore S ON P.`Product ID` = S.`Product code`
GROUP BY S.`Customer code`
HAVING COUNT(DISTINCT P.Category) = 3;

-- Q23. Calculate month-over-month sales growth using LAG.

with CTE as (select year(`Order Date`) as yr,
month(`Order Date`) as M,
round(sum(Sales),2) as Sales from Superstore 
group by yr,M),
LEG as 
(Select *, lag(Sales) over (order by yr,M) as Prev_Sale from CTE)
select *, Prev_Sale, round(((Sales - Prev_Sale)/nullif(Prev_Sale,0))*100,2) as Growth from LEG ;

-- Q24. Find customers who have purchased from all 3 categories.

SELECT 
    S.`Customer code`, COUNT(DISTINCT P.Category)
FROM
    Superstore S
        JOIN
    product P ON P.`Product ID` = S.`Product code`
GROUP BY S.`Customer code`
HAVING COUNT(DISTINCT P.Category) = 3;

-- Q25. Calculate the running total of sales ordered by date with product name.

With cte as 
(SELECT DISTINCT
    P.`Product ID`, S.`Order Date`, SUM(S.Sales) AS Sales
FROM
    Superstore S
        JOIN
    product P ON P.`Product ID` = S.`Product code`
GROUP BY P.`Product ID` , S.`Order Date`)
select *, round(sum(Sales) over (order by `Order Date`),0) as running_total from cte;

-- Q26. Find sub-categories where high discount (>30%) is applied but profit is still positive.

SELECT 
    P.`Sub-Category`, ROUND(AVG(S.Discount), 2) AS Avg_D
FROM
    Superstore S
        JOIN
    product P ON P.`Product ID` = S.`Product code`
GROUP BY P.`Sub-Category`
HAVING AVG(S.Discount) > 0.30;

-- Q27. Rank customers by total profit within each product category.

with top as 
(SELECT 
    S.`Customer code`, P.Category, SUM(S.Profit) as prft, rank() over (partition by P.Category order by SUM(S.Profit) desc) as rnk
FROM
    Superstore S
        JOIN
    product P ON S.`Product code` = P.`Product ID`
GROUP BY S.`Customer code` , P.Category
ORDER BY P.Category) select * from top where rnk <= 5;

-- Q28. Find month-over-month sales growth percentage using LAG.

 with growth as (select year(`Order Date`) as Yr, 
  month(`Order Date`) as m, 
  round(sum(Sales),2) as Sales 
  from Superstore group by Yr,m), 
  M_growth as (select *, lag(Sales) over (order by Yr, m) as Prev_sale from growth)
  select *, round(((Sales - Prev_sale)/nullif(Prev_sale,0))*100,2) as Grow from M_growth;

-- Q29. Find customers whose total sales are above the average customer sales.

with t_sales as 
(select `Customer code`, round(sum(Sales),2) 
as Sales from Superstore 
group by `Customer code`) 
select * 
from t_sales where Sales > (select avg(Sales) from t_sales);

-- Q30. Three-table JOIN — Complete order details with customer and product information 
SELECT 
    S.`Order ID`,
    S.`Order Date`,
    S.`Ship Date`,
    S.`Ship Mode`,
    C.`Customer Name`,
    P.`Product ID`,
    SUM(Sales) AS Sales,
    SUM(Quantity) AS Qty,
    SUM(Profit) AS prft
FROM
    Superstore S
        JOIN
    product P ON P.`Product ID` = S.`Product code`
        JOIN
    Customer C ON C.ID = S.`Customer code`
GROUP BY `Order Date`
ORDER BY `Order Date`;
