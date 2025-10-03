use retail_db
go

--DATA Cleaning

select * from Retail_sales

SELECT * FROM retail_sales
WHERE 
    sale_date IS NULL OR sale_time IS NULL OR customer_id IS NULL OR 
    gender IS NULL OR age IS NULL OR category IS NULL OR 
    quantity IS NULL OR price_per_unit IS NULL OR cogs IS NULL;

EXEC sp_rename 'retail_sales.quantiy', 'quantity', 'COLUMN';

DELETE FROM Retail_sales
WHERE  sale_date IS NULL OR sale_time IS NULL OR customer_id IS NULL OR 
    gender IS NULL OR age IS NULL OR category IS NULL OR 
    quantity IS NULL OR price_per_unit IS NULL OR cogs IS NULL;


--DATA Exploration

--How many sales we have?
select count(*) from Retail_sales

--How many distinct customers we have?
select COUNT(distinct(customer_id)) as customer_count from Retail_sales

--How many distinct category we have?
select COUNT(distinct(category)) as category_count from Retail_sales

--How many distinct category we have?
select distinct(category) as category_name from Retail_sales


--DATA Analysis , Business key problems
--1 Write a SQL query to retrieve all columns for sales made on '2022-11-05: 
select * from Retail_sales 
where sale_date = '2022-11-05';

--Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-2022:
SELECT 
  *
FROM retail_sales
WHERE 
    category = 'Clothing'
    AND 
	FORMAT(sale_date, 'yyyy-MM') = '2022-11'
    AND
    quantity >= 4

--Or 

SELECT transactions_id, category, sale_date
FROM Retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND sale_date >= '2022-11-01'
  AND sale_date < '2022-12-01';


-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
select category, SUM(total_sale) as Total_sales from Retail_sales
group by category


-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
select AVG(age) avg_age from Retail_sales
			 where category = 'Beauty'


-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
SELECT * FROM retail_sales
WHERE total_sale > 1000

-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.

SELECT 
    category,
    gender,
    COUNT(*) as total_trans
FROM retail_sales
GROUP 
    BY 
    category,
    gender
ORDER BY 1

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year

SELECT 
       year_no,
       month_no,
    avg_sale
FROM 
(    
SELECT 
    YEAR(sale_date) as year_no,
    MONTH (sale_date) as month_no,
    AVG(total_sale) as avg_sale,
    RANK() OVER(PARTITION BY YEAR(sale_date) ORDER BY AVG(total_sale) DESC) as rank
FROM retail_sales
GROUP BY  YEAR(sale_date), MONTH (sale_date)
) as t1
WHERE rank = 1
		

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales 
select customer_id , Total_sales
from 
(select customer_id , SUM(total_sale) as Total_sales, DENSE_RANK() over(order by SUM(total_sale) DESC) as rnk from retail_sales group by customer_id) as t
where rnk < 6

--Or 

SELECT TOP 5
    customer_id,
    SUM(total_sale) as total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC



-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.
select category , COUNT(DISTINCT(customer_id)) as Unique_customer from Retail_sales
group by category;


-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <=12, Afternoon Between 12 & 17, Evening >17)
with hourly_shift 
AS
(select  
	CASE
        WHEN DATEPART(HOUR,sale_time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR,sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END as shift,*
FROM retail_sales )
SELECT 
    shift,
    COUNT(*) as total_orders    
FROM hourly_shift
GROUP BY shift


