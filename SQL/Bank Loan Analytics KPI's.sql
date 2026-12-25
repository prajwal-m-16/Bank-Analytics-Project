-- 1. Total Clients 
select count(distinct `client id`) as "Total Clients"
from `banking data sql`;


-- 2. Active Clients
select count(distinct `client id`) as "Active Clients"
from `banking data sql`
where `Loan Status` = "Active";


-- 3. New Clients 
with New_Client as (
	select `client id`, min(right(`disbursement date`, 4)) as `First Loan Year`
    from `banking data sql`
    group by `client id` 
)

select `First Loan Year`, count(*) as "New Clients"
from New_Client
group by `First Loan Year`
order by `First Loan Year`;


-- 4. Client Retention Rate
with Client_year as (
	select distinct `client id`, right(`disbursement date`, 4) as `Loan year`
    from `banking data sql`
)

select A.`Loan year` + 1 as Retention_Year, count(A.`Client id`) as Previous_Clients, count(B.`Client id`) as Returnin_Clients,
round(count(B.`Client id`) * 100 / count(A.`Client id`), 2) as Retention_Rate
from Client_year A
left join Client_year B
on A.`client id` = B.`client id`
and B.`loan year` = A.`loan year` + 1
where A.`loan year` < (select max(`loan year`) from Client_year)
group by A.`loan year`
order by Retention_year;


-- 5. Total Loan Amount Disbursed 
select sum(`loan amount`) as "Total Loan Amount Disbursed"
from `banking data sql`;


-- 6. Total Funded Amount
select sum(`funded amount`) as "Total Funded Amount"
from `banking data sql`;


-- 7. Average Loan Size
select round(avg(`loan amount`), 2) as "Average Loan Size"
from `banking data sql`;


-- 8. Loan Growth %
with `Loan Amount` as (
	select right(`disbursement date`, 4) as `Loan Year`,
    sum(`loan amount`) as `Current year loan`,
    lag(sum(`loan amount`)) over(order by right(`disbursement date`, 4)) as `Previous year loan`
    from `banking data sql`
    group by `Loan Year`
)

select *, round((`Current year loan` - `Previous year loan`) * 100 / `Previous year loan`, 2) as `Growth %`
from `Loan Amount`
order by `Loan year`;


-- 9. Total Repayments Collected
select sum(`total pymnt`) as "Total Repayments Collected"
from `banking data sql`;


-- 10. Principle Recovery Rate
select round(sum(`total rec prncp`) / sum(`loan amount`) * 100, 2) as "Principle Recovery Rate"
from `banking data sql`;


-- 11. Interest Income
select round(sum(`total rrec int`), 2) as "Interest Income"
from `banking data sql`;

 
-- 12. Default Rate
select round(sum(`is default loan` = "Y") / count(*) * 100, 2) as "Default Rate"
from `banking data sql`;


-- 13. Delinquent Rate
select round(sum(`is delinquent loan` = "Y") / count(*) * 100, 2) as "Delinquent Rate"
from `banking data sql`;


-- 14. On-Time Repayments %
select round(sum(`repayment behavior` = "On-Time") / count(*) * 100, 2) as "On-Time Repayments %"
from `banking data sql`;


-- 15. Loan distribution by Branch
select `Branch name`, sum(`loan amount`) as `Total Loan Disbursed`
from `banking data sql`
group by `branch name`
order by `Total Loan Disbursed` desc;


-- 16. Branch Performance Category Split
select `branch performance category`, count(distinct `branch name`) as `Total Branches`
from `banking data sql`
group by `branch performance category`;


-- 17. Purpose Category wise loan volume
select `purpose category`, sum(`loan amount`) as `Loan Volume`
from `banking data sql`
group by `purpose category`
order by `Loan Volume` desc;


-- 18. Product Profitability
select `purpose category`, round(sum(`total rrec int`), 2) as `Interest Income`
from `banking data sql`
group by `purpose category`
order by `Interest Income` desc;