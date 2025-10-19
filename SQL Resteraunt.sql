select * from ResterauntTable;

--1.Find all orders with a price greater than 10 .
Select Order_ID,
Customer_Name,
Food_Item,
Category,
Quantity,
ROUND(Price,2) as roundedprice,
Payment_Method,
FORMAT(Order_Time,'MM/dd/yyyy') as formateddate
from ResterauntTable
where Price>10;
--2.Show all customers who ordered "Pizza".
select * from ResterauntTable
where Food_Item='Pizza'
--3.Find people who paid with "Cash" and ordered "Dessert".
select * from ResterauntTable
where Category='Dessert' and Payment_Method='Cash'
--4.Show customers who placed an order between Order Time 18:00–22:00.
SELECT * FROM ResterauntTable
WHERE CAST(Order_Time AS TIME) BETWEEN '18:00:00' AND '22:00:00';
--5.Find the dish with the highest Price and the customer who ordered it.
SELECT TOP 1 Customer_Name, Food_Item, Price
FROM ResterauntTable
ORDER BY Price DESC;
--6.Calculate the total revenue (Quantity * Price).
select Order_ID,
Customer_Name,
Food_Item,
Category,
Quantity,
ROUND(Price,2) as roundedprice,
Payment_Method,
FORMAT(Order_Time,'MM/dd/yyyy') as formateddate,
Quantity * ROUND(Price,2) as total_revenue
from ResterauntTable
--7.Find how many times each Food Item was ordered.
select Food_Item,
COUNT(Distinct Order_ID) as food_order
from ResterauntTable
group by Food_Item
--8.Calculate the average price (AVG(Price)) for each Category.
select Category,
Round(AVG(Price),2) as avg_price
from ResterauntTable
group by Category
--9.Find the total number of orders placed during the day.
SELECT CAST(Order_Time AS date) AS Order_Date,
       COUNT(DISTINCT Order_ID) AS day_order_count
FROM ResterauntTable
GROUP BY CAST(Order_Time AS date);
--10.Which Category brings in the most revenue?
select TOP 1  Category,
SUM(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by Category
order by total_revenue DESC
--11.Calculate the total revenue for each Payment Method.
select   Payment_Method,
SUM(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by Payment_Method
order by total_revenue DESC
--12.Find the number of orders for each Customer Name 
select Customer_Name,
 COUNT(Order_ID) as customer_order_count
from ResterauntTable
group by Customer_Name,Order_ID
--13.Show those with an average price of more than for each Category.
select Category,
FORMAT(AVG(Price), 'N2') as category_avg_price
from ResterauntTable
group by Category
order by category_avg_price desc;
--14.Find the total quantity sold for each Food Item and show only those with more than 50 sold.
select Food_Item,
COUNT(Order_ID) as food_order_count
from ResterauntTable
group by Food_Item
having COUNT(Order_ID)>50
order by food_order_count desc;
--15.Find the average order price for each Payment Method.
select Payment_Method ,
FORMAT(AVG(Price), 'N2') as avg_paymentmethod_price
from ResterauntTable
group by Payment_Method
order by avg_paymentmethod_price desc;
--16.Find the customer with the highest total cost.
select 
Customer_Name,
Round(Price,2) * Quantity as revenue
from ResterauntTable
group by Customer_Name,Price,Quantity
order by revenue desc;
--17.Find dishes that are more expensive than average.
SELECT Food_Item,
       FORMAT(AVG(Price), 'N2') AS avg_price
FROM ResterauntTable
GROUP BY Food_Item
HAVING FORMAT(AVG(Price), 'N2') > (
    SELECT FORMAT(AVG(Price), 'N2')
    FROM ResterauntTable
);
--18
SELECT DISTINCT Food_Item
FROM ResterauntTable
WHERE Category = (
    SELECT TOP 1 Category
    FROM ResterauntTable
    GROUP BY Category
    ORDER BY COUNT(Order_ID) DESC
);
--19.Find the Payment Method that brings in the most revenue.
select  TOP 1 Payment_Method,
SUM(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by Payment_Method
order by total_revenue DESC
--20.Find the names of customers whose total revenue is more than 100.
select Customer_Name,
SUM(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by Customer_Name
having SUM(Quantity * ROUND(Price,2))>100
order by total_revenue desc
--21.Find the total cost and rank (RANK() OVER) for each Customer Name.
select Customer_Name,
SUM(Quantity * ROUND(Price,2)) as total_revenue,
RANK() Over(order by SUM(Quantity * ROUND(Price,2))) as rnk
from ResterauntTable
group by Customer_Name
--22.Find the most expensive dish within each Category 
SELECT Category, Food_Item, Price
FROM (
select
       Category,
       Food_Item,
	   Price,
       DENSE_RANK() Over(Partition by Category Order by Price  DESC) as rnk
from ResterauntTable
)as ranked
where rnk=1;
--23.Show the difference (AVG() OVER()) with the average order value for each Payment Method.
select Payment_Method,
avg(Quantity * ROUND(Price,2)) as avg_price_payment_method,
rank() over (order by avg(Quantity * ROUND(Price,2)) desc) as avg_rnk
from ResterauntTable
group by Payment_Method
--24.Use CASE WHEN to group meals into “Low Price” (<10), “Mid Price” (10–20), “High Price” (>20). 
select Food_Item,Category,Price ,
case 
when Price<10 then 'low value'
when Price>10 and Price<=20 then 'middle value'
when Price>20 then 'high value'
end as price_category
from ResterauntTable;
--25.Calculate the total revenue by category, then select the one that generates the most revenue. 
select TOP 1 Category,
SUM(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by Category
order by total_revenue desc
--26.Calculate the average revenue for each day and show the growth trend
select CAST(Order_Time AS date) AS Order_Date ,
AVG(Quantity * ROUND(Price,2)) as total_revenue
from ResterauntTable
group by CAST(Order_Time AS date)
order by Order_Date desc
--27.Find the evening (after 6:00 PM) revenue share using CASE.
SELECT 
ROUND(
        SUM(CASE WHEN CAST(Order_Time AS TIME) > '18:00:00' THEN Quantity * ROUND(Price, 2) ELSE 0 END) * 100.0
        / SUM(Quantity * ROUND(Price, 2)),
        2
    ) AS evening_sales_percentage
FROM ResterauntTable;
--28.What is the most used Payment Method for each Category?
WITH PM_CTE AS (
    SELECT 
        Category,
        Payment_Method,
        COUNT(DISTINCT Order_Id) AS count_paymentmethod_category,
        RANK() OVER (
            PARTITION BY Category 
            ORDER BY COUNT(DISTINCT Order_Id) DESC
        ) AS rnk
    FROM ResterauntTable
    GROUP BY Category, Payment_Method
)
SELECT Category, Payment_Method, count_paymentmethod_category
FROM PM_CTE
WHERE rnk = 1;
--29.Who are the 3 most stable customers by revenue?
select TOP 3
Customer_Name,
Quantity * ROUND(Price,2) as total_revenue
from ResterauntTable
group by Customer_Name,Quantity,Price
order by total_revenue desc 
--30.What percentage of total revenue do “Dessert” products account for?
SELECT 
ROUND(
        SUM(CASE WHEN Category = 'Dessert' THEN Quantity * ROUND(Price, 2) ELSE 0 END) * 100.0
        / SUM(Quantity * ROUND(Price, 2)),
        2
    ) AS desert_sales_percentage
FROM ResterauntTable

