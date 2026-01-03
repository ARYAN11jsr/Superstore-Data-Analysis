--1 Find the total sales and profit across all orders.
SELECT 
    round(SUM(Sales),0) AS Total_Sales,
    round(SUM(Profit),0) AS Total_Profit
FROM Orders;

--2. Find the number of unique customers.
SELECT COUNT(DISTINCT Customer_ID) AS Unique_Customers
FROM Orders;

--3. Get the total number of orders placed in each region.
SELECT Region, COUNT(Order_ID) AS Total_Orders
FROM Orders
GROUP BY Region
ORDER BY Total_Orders DESC;

--4.Find the top 5 products by total sales.
SELECT TOP(5) Product_Name, SUM(Sales) AS Total_Sales
FROM Orders
GROUP BY Product_Name
ORDER BY Total_Sales DESC;

--5.Find the orders which resulted in a negative profit.
SELECT Order_ID, Product_Name, Sales, ROUND(Profit,2) AS Profit
FROM Orders
WHERE Profit < 0;

--6. Find the return rate (percentage of orders returned) for each region.
SELECT r.Region,
       COUNT(r.Order_ID) * 100.0 / COUNT(DISTINCT o.Order_ID) AS Return_Rate_Percentage
FROM Orders o
LEFT JOIN Returns r ON o.Order_ID = r.Order_ID
where r.Region is not null
GROUP BY r.Region;

--7. Find the top 3 customers with the highest total purchase amount
SELECT TOP(3) Customer_ID, Customer_Name, SUM(Sales) AS Total_Spend
FROM Orders
GROUP BY Customer_ID, Customer_Name
ORDER BY Total_Spend DESC;

--8. Find the manager responsible for the region with the highest sales.
SELECT TOP(1) rm.Manager_Name, rm.Region, SUM(o.Sales) AS Total_Sales
FROM Orders o
JOIN Regional_Managers rm ON o.Region = rm.Region
GROUP BY rm.Manager_Name, rm.Region
ORDER BY Total_Sales DESC
;

--9. Find which products have been returned the most.
SELECT TOP(5) r.Product_Name, COUNT(r.Order_ID) AS Return_Count
FROM Returns r
GROUP BY r.Product_Name
ORDER BY Return_Count DESC
;

--10. Find the top 5 most profitable product categories.
SELECT TOP(5) Category, ROUND(SUM(Profit),2) AS Total_Profit
FROM Orders
GROUP BY Category
ORDER BY Total_Profit DESC
;

--11. Rank products within each region based on total sales.
SELECT Region, Product_Name, SUM(Sales) AS Total_Sales,
       RANK() OVER (PARTITION BY Region ORDER BY SUM(Sales) DESC) AS Sales_Rank
FROM Orders
GROUP BY Region, Product_Name;

--12. Find the sales trend over years
SELECT YEAR(Order_Date) AS Year, ROUND(SUM(Sales),2) AS Total_Sales
FROM Orders
GROUP BY YEAR(Order_Date)
ORDER BY Year;

--13. Find customers who spent more than the overall average order value.
SELECT Customer_ID, Customer_Name, SUM(Sales) AS Total_Spend
FROM Orders
GROUP BY Customer_ID, Customer_Name
HAVING SUM(Sales) > (SELECT AVG(Sales) FROM Orders);

--14. Find the manager who handled the highest number of returned orders.
SELECT TOP(1) rm.Manager_Name, rm.Region, COUNT(r.Order_ID) AS Returned_Orders
FROM Returns r
JOIN Regional_Managers rm ON r.Region = rm.Region
GROUP BY rm.Manager_Name, rm.Region
ORDER BY Returned_Orders DESC
;

--15.Top 5 products with highest sales in each region.
WITH ProductSales AS (
    SELECT Region, Product_Name, SUM(Sales) AS TotalSales,
           ROW_NUMBER() OVER(PARTITION BY Region ORDER BY SUM(Sales) DESC) AS rn
    FROM Orders
    GROUP BY Region, Product_Name
)
SELECT Region, Product_Name, TotalSales
FROM ProductSales
WHERE rn <= 5;

--16. Products with return count above average.
SELECT o.Product_Name, COUNT(r.Order_ID) AS ReturnCount
FROM Orders o
JOIN Returns r ON o.Order_ID = r.Order_ID
GROUP BY o.Product_Name
HAVING COUNT(r.Order_ID) > (
    SELECT AVG(ReturnsPerProduct)
    FROM (
        SELECT COUNT(r2.Order_ID) AS ReturnsPerProduct
        FROM Orders o2
        JOIN Returns r2 ON o2.Order_ID = r2.Order_ID
        GROUP BY o2.Product_Name
    ) sub
);


--17. Rank products within each category by profit.
WITH CategoryRank AS (
    SELECT Category, Product_Name, SUM(Profit) AS TotalProfit,
           RANK() OVER(PARTITION BY Category ORDER BY SUM(Profit) DESC) AS rnk
    FROM Orders
    GROUP BY Category, Product_Name
)
SELECT *
FROM CategoryRank
ORDER BY Category, rnk;

--18. Show orders where sales are above average sales.
SELECT Order_ID, Product_Name, Sales
FROM Orders
WHERE Sales > (SELECT AVG(Sales) FROM Orders);

--19.Find all orders handled by each manager along with total sales.
SELECT rm.Manager_Name, ROUND(SUM(o.Sales),2) AS TotalSales
FROM Orders o
JOIN Regional_Managers rm
  ON o.Region = rm.Region
GROUP BY rm.Manager_Name 
ORDER BY TotalSales;

--20. Find all orders that were returned and also had negative profit.
SELECT o.Order_ID, o.Product_Name, o.Profit
FROM Orders o
JOIN Returns r ON o.Order_ID = r.Order_ID
WHERE o.Profit < 0
ORDER BY Profit;











