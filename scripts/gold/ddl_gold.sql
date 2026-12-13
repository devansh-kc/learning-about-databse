/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

-- =============================================================================
-- Create Dimension: gold.dim_customers
-- =============================================================================

IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO

create view gold.dim_customers as 
SELECT ROW_NUMBER() OVER (ORDER BY crm_cust_info.cst_id) AS customer_key,
       crm_cust_info.cst_id AS customer_id,
       crm_cust_info.cst_key AS customer_number,
       crm_cust_info.cst_create_date AS create_date,
       crm_cust_info.cst_firstname AS first_name,
       crm_cust_info.cst_lastname AS last_name,
       CASE WHEN crm_cust_info.cst_gndr != 'n/a' THEN crm_cust_info.cst_gndr ELSE erp_cust.gen END AS gender,
       erp_cust.bdate AS birth_date,
       crm_cust_info.cst_marital_status AS maritial_staus,
       la.cntry AS countryff
FROM   silver.crm_cust_info AS crm_cust_info
       LEFT OUTER JOIN
       silver.erp_cust_az12 AS erp_cust
       ON erp_cust.cid = crm_cust_info.cst_key
       LEFT OUTER JOIN
       silver.erp_loc_a101 AS la
       ON crm_cust_info.cst_key = la.cid;
       



-- =============================================================================
-- Create Dimension: gold.dim_products
-- =============================================================================
IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products;
GO

  
create view gold.fact_sales as 

select
sd.sls_ord_num as order_number,
pr.product_key, 
cu.customer_key ,
sd.sls_order_dt as order_date,
sd.sls_ship_dt as shipping_date,
sd.sls_due_dt,
sd.sls_sales as sales_amount,
sd.sls_quantity as quantity,
sd.sls_price as price
from silver.crm_sales_details sd

left join gold.dim_products pr  on sd.sls_prd_key = pr.product_number
left join gold.dim_customers cu on sd.sls_cust_id = cu.customer_id


-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================
IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO

create view gold.dim_products as 
select 
ROW_NUMBER() over (order by pn.prd_start_dt, pn.prd_key) as product_key,
pn.prd_id as product_id, 
pn.prd_key as product_number,
pn.prd_nm as product_name,
pn.cat_id as category_id,
pc.cat as category_name,
pc.subcat as sub_category,

pc.maintenance,
pn.prd_cost as product_cost,
pn.prd_line as product_line ,
pn.prd_start_dt as start_date

from silver.crm_prd_info pn
left join silver.erp_px_cat_g1v2 pc
on pn.cat_id = pc.id
where prd_end_dt is null


