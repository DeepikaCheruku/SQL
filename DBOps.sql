USE `salesdb`;

SELECT * FROM orders;
SELECT * FROM customers;
SELECT * FROM employees;
SELECT * FROM products;

SELECT
o.orderid,
c.firstname,
c.lastname,
p.product,
o.sales,
p.price,
e.firstname AS salesemployee 
FROM orders AS o
LEFT JOIN customers AS c
ON o.customerid = c.customerid
LEFT JOIN products AS p
ON o.productid = p.productid
LEFT JOIN employees AS e
ON o.salespersonid = e.employeeid;

SELECT 
customerid AS id,
firstname AS name 
FROM customers

UNION 

SELECT
employeeid,
firstname
FROM employees
ORDER BY id;

SELECT 
 employeeid,
 firstname,
 lastname
FROM employees

UNION ALL

SELECT 
customerid,
firstname,
lastname
FROM customers;

/*SELECT 
 employeeid,
 firstname,
 lastname
FROM employees

EXCEPT //INTERSECT

SELECT 
customerid,
firstname,
lastname
FROM customers;
*/

SELECT 
'orders' AS orders,
orderid,
productid,
customerid,
salespersonid,
orderdate,
shipdate,
orderstatus,
shipaddress,
billaddress,
quantity,
sales,
creationtime
FROM orders
UNION 
SELECT 
'orderArchive' AS sourcetable,
orderid,
productid,
customerid,
salespersonid,
orderdate,
shipdate,
orderstatus,
shipaddress,
billaddress,
quantity,
sales,
creationtime
FROM orders_archive;
-- ORDER BY orderid;

-- FUNCTIONS --
SELECT
firstname,
lastname,
CONCAT(firstname, " ",lastname) AS name,
LOWER(firstname) AS low_name,
UPPER(firstname) AS up_name
FROM customers;

-- DATE FUNCTIONS --
SELECT
orderid,
creationtime,
YEAR(creationtime) year,
MONTH(creationtime) month,
DAY(creationtime) day,
HOUR(creationtime) hour,
QUARTER(creationtime) quarter,
WEEK(creationtime) week,
/*DATEPART(year, creationtime)
DATEPART(month, creationtime)
DATEPART(day, creationtime)
DATEPART(hour , creationtime)
DATEPART(quater, creationtime)
DATEPART(week, creationtime) 
GETDATE() Today 
DATETRUNC(minute, creationtime)*/
DATE_FORMAT(creationtime, '%b') AS month_string,
DATE_FORMAT(creationtime, '%d') AS day_string,
DATE_FORMAT(creationtime, '%y') AS year_string
from orders;

SELECT DATE_FORMAT(NOW(), '%Y-%m-%d') AS today; 
SELECT DATE_FORMAT(NOW(), '%Y-%b-%d') AS today; -- string month

SELECT
date_sub( creationtime, interval 2 day) AS creation -- subtract 2 daya
from orders;

/* used to group years with different time stamps
SELECT
DATETRUNC(month, creationtime) creation,
COUNT(*)
FROM orders
GROUP BY DATETRUNC(month, creationtime);
*/
 
-- EOMONTH() - changes the date to end day of the month

 
 --  how many orders were placed each year?
 SELECT
 -- YEAR(orderdate),
 DATE_FORMAT(orderdate, '%b') AS orderDate, -- %b is specifically for month
 COUNT(*) AS nooforders
 FROM orders
 GROUP BY  DATE_FORMAT(orderdate, '%b');
 
 -- show all orders that were placed during the month of february
 SELECT * FROM orders
WHERE MONTH(orderdate) = 2; 

SELECT 
orderid,
creationtime,
DATE_FORMAT(creationtime, '%m') AS dd,
DAYNAME(creationtime) AS day_name
FROM orders;


-- show creation using the following format:
-- day wed jan Q1 2025 12:34:56 PM
SELECT
orderid,
creationtime,
CONCAT(
'Day  ' ,
DAYNAME(creationtime), '   ' , 
MONTHNAME(creationtime), '  Q' , 
QUARTER(creationtime), '   ' , 
YEAR(creationtime), '  ' , 
TIME_FORMAT(creationtime, '%r')
) AS name
FROM orders;


SELECT
 CONCAT(
 DATE_FORMAT(orderdate, '%b'),' ',
 YEAR(orderdate))
 AS orderDate,
 COUNT(*) AS nooforders
 FROM orders
 GROUP BY   CONCAT(
 DATE_FORMAT(orderdate, '%b'),' ',
 YEAR(orderdate));

SELECT
creationtime,
CAST(creationtime AS DATE) AS datetime_with_cast,
CONVERT(creationtime, DATE) AS datetime_to_date_convert,
DATE_FORMAT(creationtime, '%W, %M, %d, %Y') AS formatted_date,
CONVERT(creationtime, TIME) AS datetime_to_time_convert,
CONVERT(creationtime, CHAR) AS datetime_to_char_convert
FROM orders;

SELECT
CONVERT(salary, CHAR) AS int_to_char
FROM employees;

DESCRIBE employees;

SELECT
CAST('123' AS CHAR) AS string_to_char;

SELECT 
orderid,
orderdate,
DATE_ADD(orderdate, INTERVAL 2 MONTH) AS twoYearsLater,
DATE_ADD(orderdate, INTERVAL 2 DAY) AS twoDayssLater,
DATE_SUB(orderdate, INTERVAL 2 DAY) AS twoDaysBefore
FROM orders;

SELECT 
orderid,
orderdate,
DATE_ADD(DATE_ADD(DATE_ADD(orderdate, INTERVAL 2 YEAR),
					INTERVAL 2 MONTH),
                    INTERVAL 2 DAY) AS modifiedDate
FROM orders;

SELECT
employeeid,
datediff(CURDATE(), birthdate) AS days_lived,
TIMESTAMPDIFF(YEAR, birthdate, CURDATE()) AS age
FROM employees;

-- TIME GAP ANALYSIS
-- Find the no.of days between each order and the previous order
SELECT
orderid,
orderdate AS currentOrderDate,
LAG(orderdate) OVER (ORDER BY orderdate) AS PreviousOrderDate,
DATEDIFF(orderdate, LAG(orderdate) OVER (ORDER BY orderdate)) AS noodays
FROM orders;

SELECT
orderdate,
ISDATE(orderdate),
CASE WHEN ISDATE(orderdate) = 1 THEN CAST(orderdate AS DATE)
END newOrderDate
FROM 
(
SELECT '2025-08-20' AS orderdate UNION
SELECT '2025-09-11' UNION
SELECT '2026-10-25' UNION
SELECT '2026-08'
)t;

SELECT
    orderdate,
    STR_TO_DATE(orderdate, '%Y-%m-%d') AS newOrderDate
FROM
(
    SELECT '2025-08-20' AS orderdate
    UNION
    SELECT '2025-09-11'
    UNION
    SELECT '2026-10-25'
    UNION
    SELECT '2026-08'
) t;


-- NULL functions
SELECT
shipaddress,
billaddress,
ISNULL(shipaddress) IsNull,
IFNULL(shipaddress, billaddress) IfNull,
COALESCE(shipaddress, billaddress, 'unknown') coalesce
FROM orders;

-- Find the average scores of the customers
SELECT
 customerid,
 score,
-- COALESCE(score, 0),
AVG(score) OVER () avgscores,
ROUND(AVG(coalesce(score,0)) OVER ()) AS avgscores2
FROM customers;

-- Display th efull name of the customers in a single field
-- by merging their first and last names
-- and add 10 bonus points to each customers score
SELECT 
customerid,
firstname, lastname,
score,
CONCAT(COALESCE(firstname, ''), " ",  COALESCE(lastname, '')) AS name,
(COALESCE(score, 0) + 10) AS NewScore
FROM customers;

-- using NULLIF we can change the undesired values to nulls
SELECT
orderid,
sales,
quantity,ROUND(sales / NULLIF(quantity, 0)) AS price,
ROUND(sales / NULLIF(quantity, 0)) IS NULL AS isnull
FROM orders;

SELECT * FROM customers
WHERE score IS NULL;

SELECT *, LENGTH(lastname) FROM customers;

SELECT * FROM customers AS c
LEFT JOIN orders  AS r
ON c.customerid=r.customerid
WHERE r.customerid IS NULL;

-- CASE STATEMENT

/* create report showing total slaes for each of the following categories:
   High, Medium, Low
   sort the categories from highest to lowest*/

SELECT
category,
SUM(sales) AS totalsales
FROM 
(SELECT 
orderid,
sales,
CASE
     WHEN sales > 50 THEN 'High'
     WHEN sales > 20 THEN 'Medium'
     ELSE 'Low'
END category  
FROM orders
)t
GROUP BY category
ORDER BY totalsales DESC;

-- Retrive employee details with gender displayed as full text
SELECT 
employeeid, firstname, lastname, gender,
CASE 
     WHEN gender = 'M' THEN 'Male'
     WHEN gender = 'F' THEN 'Female'
     ELSE 'Not Available'
END AS Gender  
FROM employees;

-- find the avg scores of customers and treat nulls as 0 along with customerid and lasttname
SELECT
customerid,
lastname,
score,
CASE
    WHEN score IS NULL THEN 0
    ELSE score
END scoreClean,
ROUND(AVG(
CASE
    WHEN score IS NULL THEN 0
    ELSE score
END 
) OVER()) AS AvgScore   
FROM customers;


-- count how many times each customer has made an order with sales > 30
SELECT
customerid,
SUM(CASE 
    WHEN sales > 30 THEN 1
    ELSE 0
END) totalOrders,
COUNT(*) AS totalorders   
FROM orders
GROUP BY customerid;

-- Aggregate functions and window functions
SELECT 
customerid,
COUNT(*) AS totalNoOfOrders,
SUM(sales) AS SalesSum,
AVG(sales) AS SalesAvg,
MIN(sales) AS SalesMin,
MAX(sales) AS SalesMAx
FROM orders
GROUP BY customerid;

-- total sales for each product
SELECT
orderid,
orderdate,
productid,
SUM(sales) OVER(PARTITION BY productid) TotalSalesByProduct
FROM orders;

SELECT
productid,
SUM(sales) OVER() TotalSales
FROM orders;

-- rank each order based on their sales from highest to lowest
SELECT 
orderid,
productid,
orderdate,
sales,
RANK() OVER( ORDER BY sales DESC) rank1
-- RANK() OVER(PARTITION BY productid ORDER BY sales DESC) rank1
FROM orders;

SELECT *
FROM orders;

SELECT
orderid,
orderdate,
orderstatus,
sales,
SUM(sales) OVER(PARTITION BY orderstatus ORDER BY orderdate 
ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING) TotalSales,
SUM(sales) OVER(PARTITION BY orderstatus ORDER BY orderdate 
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) TotalSalesf,
SUM(sales) OVER(PARTITION BY orderstatus ORDER BY orderdate 
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) TotSalesf,
SUM(sales) OVER() SALES
FROM orders;

-- rank customers based on their total sales
SELECT
customerid,
SUM(sales) as totalsales,
RANK() OVER(ORDER BY SUM(sales) DESC) ranks
FROM orders
GROUP BY customerid;






