create database WalmartSales;
use WalmartSales;

create table sales(
       invoice_id varchar(50) not null primary key,
       branch varchar(10) not null,
       city varchar(50) not null,
       customer_type varchar(50) not null,
       gender varchar(10) not null,
       product_line varchar(100) not null,
       unit_price decimal(10,2) not null,
       quantity int not null,
       vat decimal(6,4) not null,
       total decimal(12,4) not null,
       date datetime not null,
       time time not null,
       payment varchar(15) not null,
       cogs decimal(10,2) not null,
       gross_margin_pct decimal(11,9),
       gross_income decimal(10,4),
       rating decimal(2,1)
);
desc sales;

load data local infile "C:/Users/poorv/Downloads/Walmart Sales Data.csv"
into table sales
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    invoice_id,
    branch,
    city,
    customer_type,
    gender,
    product_line,
    unit_price,
    quantity,
    vat,
    total,
    date,
    @time,
    payment,
    cogs,
    gross_margin_pct,
    gross_income,
    rating
)
SET time = STR_TO_DATE(@time, '%H.%i.%s');

select * from sales;


SELECT invoice_id, time
FROM sales
LIMIT 10;

------------------ Alter Columns ----------------------
--- 1. Time_Of_day

select time,
        case 
            when time between '00:00:00' and '12:00:00' then 'Morning'
            when time between '12:01:00' and '16:00:00' then 'Afternoon'
            else 'Evening'
            end as Time_Of_Day
from sales;

alter table sales 
add column Time_Of_Day varchar(20);

update sales 
set Time_Of_Day = (
                 case 
            when time between '00:00:00' and '12:00:00' then 'Morning'
            when time between '12:01:00' and '16:00:00' then 'Afternoon'
            else 'Evening'
            end
);

select * from sales;

set sql_safe_updates = 0;

drop table sales;


-- 2. Day_Name
select date,
dayname(date) as Day_Name
from sales;

alter table sales 
add column Day_Name
varchar(50);

update sales
set Day_Name = dayname(date);

select * from sales;

-- 3. Month_Name
select date,
       monthname(date) as Month
from sales;

alter table sales
ADD column Month_Name
varchar(50);

update sales
set Month_Name = monthname(date);

select * from sales; 

-- EXPOLRATORY DATA ANALYSIS -- 
-- GENERAL QUERIES
-- How many distinct cities are present in the dataset?
select count(distinct city) as Total_Unique_Cities
from Sales;

-- In which city is each branch situated?
select * from sales;
select distinct city , branch 
from Sales
order by branch ;

-- PRODUCT ANALYSIS
-- How many distinct product lines are there in the dataset?
select count(distinct product_line) as No_of_Product_Line
from Sales;

-- What is the most common payment method?
select payment, count(payment) as count
from Sales
group by payment
order by count desc
limit 1;

-- What is the most selling product line?
SELECT
    product_line,
    SUM(quantity) AS total_quantity
FROM sales
GROUP BY product_line
ORDER BY total_quantity DESC
LIMIT 1;

-- What is the total revenue by month?
select * from sales;
select Month_Name, sum(total) as Total_Revenue
from Sales
group by Month_Name
order by Total_Revenue desc;

-- Which month recorded the highest Cost of Goods Sold (COGS)?
select Month_Name, sum(cogs) as Highest_cogs_Sold
from sales
group by Month_Name
order by Highest_cogs_Sold desc
limit 1;

-- Which city has the highest revenue?
select city, sum(total) as Highest_Revenue
from Sales
group by City
order by Highest_Revenue desc
limit 1;

-- Which product line incurred the highest VAT?
select product_line, sum(vat) as Highest_VAT
from sales
group by product_line
order by Highest_VAT desc
limit 1;

-- Retrieve each product line and add a column product_category, indicating 'Good' or 'Bad,'based on whether its sales are above the average.
ALTER TABLE sales ADD COLUMN product_category VARCHAR(20);
UPDATE sales
SET product_category =
    CASE
        WHEN total >= (
            SELECT avg_total
            FROM (
                SELECT AVG(total) AS avg_total
                FROM sales
            ) AS temp
        )
        THEN 'Good'
        ELSE 'Bad'
    END;
    
    
    
    select * from sales;
    
-- Which branch sold more products than average product sold?
WITH branch_sales AS (
    SELECT
        branch,
        SUM(quantity) AS total_quantity
    FROM sales
    GROUP BY branch
),
avg_sales AS (
    SELECT
        AVG(total_quantity) AS average_quantity
    FROM branch_sales
)
SELECT
    branch,
    total_quantity
FROM branch_sales
WHERE total_quantity > (
    SELECT average_quantity
    FROM avg_sales
);

-- What is the most common product line by gender?
SELECT
    gender,
    product_line,
    COUNT(*) AS total_transactions
FROM sales
GROUP BY gender, product_line
ORDER BY gender, total_transactions DESC
limit 1;

-- What is the average rating of each product line?
select product_line,
	   avg(rating) as average_rating
from Sales
group by product_line;

UPDATE sales
SET Time_Of_Day =
    CASE
        WHEN time < '12:00:00' THEN 'Morning'
        WHEN time < '17:00:00' THEN 'Afternoon'
        ELSE 'Evening'
    END;
    

-- SALES ANALYSIS
-- Number of sales made in each time of the day per weekday
select * from Sales;
select Day_Name,
       Time_Of_Day,
       count(invoice_id) as no_of_sales
from sales 
where day_name not in ('Saturday', 'Sunday')
group by Day_Name, Time_Of_Day 
order by no_of_sales desc;

-- Identify the customer type that generates the highest revenue.
select customer_type,
       round(sum(total),2) as Highest_Revenue
from Sales
group by customer_type
order by Highest_Revenue desc
limit 1;

-- Which city has the largest tax percent/ VAT (Value Added Tax)?
select city,
	   sum(vat) as largest_tax_percent
from Sales
group by city
order by largest_tax_percent desc
limit 1;

-- Which customer type pays the most in VAT?
select customer_type,
       sum(vat) as largest_tax_percent
from Sales
group by customer_type
order by largest_tax_percent desc
limit 1;

-- CUSTOMER ANALYSIS
-- How many unique customer types does the data have?
select count(distinct customer_type) as Customer_Types
from Sales;

-- How many unique payment methods does the data have?
select count(distinct payment) as Payment_Methods
from Sales;

-- Which is the most common customer type?
select customer_type,
       count(customer_type) as common_customers
from Sales
group by Customer_type
order by common_customers desc
limit 1;

-- Which customer type buys the most?
select customer_type,
	   round(sum(total),2) as total_revenue 
from Sales
group by customer_type
order by total_revenue desc
limit 1;

-- What is the gender of most of the customers?
select gender , count(*) as all_gender
from Sales
group by gender
order by all_gender desc
limit 1;

-- What is the gender distribution per branch?
select branch,
       gender,
       count(gender) as Distribution
from Sales
group by branch, gender
order by branch;

-- Which time of the day do customers give most ratings?
SELECT
    Time_Of_Day,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY Time_Of_Day
ORDER BY average_rating DESC;

-- Which time of the day do customers give most ratings per branch?
WITH ranked AS (
    SELECT
        branch,
        Day_Name,
        AVG(rating) AS average_rating,
        RANK() OVER (
            PARTITION BY branch
            ORDER BY AVG(rating) DESC
        ) AS rnk
    FROM sales
    GROUP BY branch, Day_Name
)
SELECT *
FROM ranked
WHERE rnk = 1;

-- Which day of the week has the best avg ratings?
Select * from Sales;
select Day_Name,
       avg(rating) as average_ratings
from Sales
group by Day_Name
order by average_ratings desc
limit 1;

-- Which day of the week has the best average ratings per branch?
select Day_Name,
       branch,
       avg(rating) as Average_Ratings
from Sales
group by Day_Name, branch
order by Average_Ratings desc
limit 1;

-- Advanced Walmart Sales Analysis
-- 1) Which product line contributes the highest percentage of total revenue?
with product_revenue as (
	 select product_line,
            sum(total) as total_revenue
	from sales
    group by product_line
),
overall_revenue as (
    select sum(total) as revenue
    from Sales
)
select p.product_line,
       p.total_revenue,
       round((p.total_revenue/o.revenue)*100 ,2)as revenue_percentage
from product_revenue p 
cross join overall_revenue o 
order by revenue_percentage desc;

-- 2) What is the revenue contribution of each branch?
with branch_revenue as (
select branch,
       sum(total) as total_revenue
from Sales
group by branch
),
overall_revenue as (
       select sum(total) as revenue 
       from Sales
)
select b.branch,
	   b.total_revenue,
       round((b.total_revenue/o.revenue)*100,2) as BranchWise_Revenue_Percentage
from branch_revenue b 
cross join overall_revenue o 
order by Branch;

-- 3) Rank product lines by revenue within each city
with Revenue as (
select city, product_line,
       sum(total) as total_revenue
from Sales
group by city, product_line
)
select city, 
       product_line,
       total_revenue ,
       dense_rank() over(partition by city
                  order by total_revenue desc) as Ranking
from Revenue ;

-- 4) Which customer type has the highest average transaction value?
select customer_type,
       avg(total) as avg_transaction_value
from Sales
group by customer_type
order by avg_transaction_value desc
limit 1;

-- 5) Which gender has the highest total revenue contribution?
with GenderContribution as (
     select gender,
            sum(total) as Total_Revenue
	from Sales
    group by Gender
),
overall_revenue as (
        select sum(total) as revenue
        from Sales
)
select g.gender,
	   g.Total_Revenue,
       round((g.Total_Revenue / o.revenue)*100,2) as Revenue_Percentage
from GenderContribution g 
cross join overall_revenue o ;

-- 6) Which customer type has the highest number of transactions in each city?
select * from sales;
with Transactions as (
select customer_type,
       city,
       count(invoice_id) as no_of_transactions
from sales
group by customer_type, city
),
ranking as (
        select customer_type,
               city,
               no_of_transactions ,
               row_number () over(partition by city 
                                  order by no_of_transactions desc) as rnk
from Transactions
)
select * 
from ranking
where rnk = 1;

-- 7.What is the average quantity purchased per transaction for each product line?
select product_line,
       round(avg(quantity),2) as Average_Quantity
from Sales
group by product_line;

-- Q8. Which product lines have revenue greater than the overall average product-line revenue?
with product_line_revenue as (
     select product_line,
            sum(total) as Total_Revenue
	from Sales
    group by product_line
),
Average_Product_Line as (
       select 
			  avg(total) as Average_Revenue
		from sales
)
select p.product_line,
       p.total_revenue
from product_line_revenue p 
cross join Average_Product_Line a 
where p.total_revenue > a.average_revenue;

-- Q9. What is the revenue difference between weekdays and weekends?
 with Weekday_Revenue as(
 select round(sum(total),2) as Total_Revenue_Of_Weekdays
 from Sales
 where Day_Name not in ('Saturday', 'Sunday') 
 ),
 Weekend_Revenue as (
 select 
 round(sum(total),2) as Total_Revenue_Of_Weekends
 from Sales
 where Day_Name in ('Saturday', 'Sunday')
 )
 select (Total_Revenue_Of_Weekdays - Total_Revenue_Of_Weekends) as Revenue_Difference
 from Weekend_Revenue w 
 cross join Weekday_Revenue;
 
 -- 10) Calculate the cumulative revenue generated over time.
 with Daily_Revenue as (
 select date, 
        sum(total) as Daily_Total
from Sales
group by date
)
select date,
       Daily_Total,
       sum(Daily_Total) over(order by date) as cumulative_revenue
from Daily_Revenue;

-- Q11. Which branch has the highest average gross income per transaction?
select * from sales;
select branch,
       round(avg(gross_income),2) as Average_Gross_Income
from Sales
group by branch
order by Average_Gross_Income desc
limit 1;

-- Q12. Calculate the percentage contribution of each product line to each branch's total revenue.
WITH Branch_Product_Revenue AS (
    SELECT
        branch,
        product_line,
        SUM(total) AS Product_Revenue
    FROM Sales
    GROUP BY branch, product_line
)
SELECT
    branch,
    product_line,
    Product_Revenue,
    ROUND(
        Product_Revenue * 100.0 /
        SUM(Product_Revenue) OVER(PARTITION BY branch),
        2
    ) AS Revenue_Percentage
FROM Branch_Product_Revenue
ORDER BY branch, Revenue_Percentage DESC;

-- Q13. Find the top 2 product lines by gross income in each branch
with Product_Income as (
select branch,  
	   product_line,
       sum(gross_income) as Total_Gross_Income
from Sales
group by branch, product_line
),
Ranked as (
       select branch, 
              product_line,
              Total_Gross_Income,
              dense_rank() over(partition by branch
								order by Total_Gross_Income desc) as rnk
       from Product_Income
)
select branch, 
	   product_line,
       Total_Gross_Income
       from ranked 
       where rnk <=2
       order by branch, rnk;
       
-- Q14. Which date had the highest number of transactions?
select date,
       count(invoice_id) as number_of_transactions
from sales
group by date
order by number_of_transactions desc
limit 1;

-- Q15. Find the payment method with the highest average transaction value for each customer type.
with Average_Transaction as (
     select customer_type,
			payment,
            avg(total) as Average_Transaction_Value
	from Sales
    group by customer_type, payment
),
ranked as (
       select customer_type,
			  payment,
              Average_Transaction_Value,
              row_number() over(partition by customer_type
                                order by Average_Transaction_Value desc) as rnk
		from Average_Transaction
)
select * 
from ranked
where rnk = 1;

select name, salary
from employees e
where salary > ( select avg(salary)
				from employees
                where department = e.department
                );
                
select name, salary, Avg_Salary  
from (select name, salary, avg(salary) as Avg_Salary from employees)
where salary > Avg_Salary;


        
              




