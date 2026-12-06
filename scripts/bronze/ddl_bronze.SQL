/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;

Note:
    The BULK INSERT paths point to 'C:\sql\dwh_project\01_datasets\'.
    Change them to the folder where you saved the datasets.
===============================================================================
*/

use DataWarehouse;



if OBJECT_ID ('bronze.crm_cust_info','U') is not null
	drop table  bronze.crm_cust_info;
create table bronze.crm_cust_info(
cst_id int,
cst_key	nvarchar(50),
cst_firstname	nvarchar(100),
cst_lastname	nvarchar(100),
cst_marital_status	nvarchar(50),
cst_gndr nvarchar(50),
cst_create_date DATE 


);

if OBJECT_ID ('bronze.crm_prd_info','U') is not null
	drop table  bronze.crm_prd_info;
create table bronze.crm_prd_info(
prd_id int,
prd_key nvarchar(100),
prd_nm nvarchar(100),
prd_cost int,
prd_line nvarchar(100),
prd_start_dt DateTIME,
prd_end_dt DateTIME

);



if OBJECT_ID ('bronze.crm_sales_details','U') is not null
	drop table  bronze.crm_sales_details;
create table bronze.crm_sales_details(

sls_ord_num int,
sls_prd_key nvarchar(50),
sls_cust_id nvarchar(50),
sls_order_dt int,
sls_ship_dt int,
sls_due_dt int,
sls_sales int,
sls_quantity int,
sls_price int
)


-- crm table
if OBJECT_ID('bronze.erp_loc_a101','U') is not null
drop table bronze.erp_loc_a101
create table bronze.erp_loc_a101(
cid nvarchar(50),
cntry nvarchar(50)
);
if OBJECT_ID('bronze.erp_cust_az12','U') is not null
drop table bronze.erp_cust_az12
create table bronze.erp_cust_az12(
cid nvarchar(50),
bdate DATE,
gen nvarchar(50)
)

if OBJECT_ID('bronze.erp_px_cat_g1v2','U') is not null
drop table bronze.erp_px_cat_g1v2 
create table bronze.erp_px_cat_g1v2 (
id nvarchar(50),
cat nvarchar(50),
subcat nvarchar(50),
maintenance nvarchar(50)
)
