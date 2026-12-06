/*
===============================================================================
Stored Procedure: bronze.load_bronze
===============================================================================
Purpose:
    Loads raw data from the source CSV files into the Bronze layer tables of
    the DataWarehouse database (first stage of the Medallion architecture).

What it does:
    1. Truncates each Bronze table so the load is a full refresh (no duplicates
       if the procedure is run more than once).
    2. Bulk inserts data from the CSV files into the tables, skipping the
       header row (FIRSTROW = 2) and using a comma as the field separator.
    3. Loads data from two source systems:
         - CRM: cust_info, prd_info, sales_details
         - ERP: CUST_AZ12, LOC_A101, PX_CAT_G1V2
    4. Prints the load duration (in seconds) for the CRM tables.
    5. Catches any error during loading and prints the error message and
       error number.

Parameters:
    None. This procedure does not accept parameters or return any values.

Usage:
    EXEC bronze.load_bronze;

Notes:
    - File paths are hardcoded to the local D: drive and must exist on the
      SQL Server machine.
    - No transformations are applied here; data is loaded as-is.
===============================================================================
*/

use DataWarehouse;

-- bulk insert 
CREATE   OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
	declare @start_time DATETIME, @end_time DATETIME;
	BEGIN TRY
		PRINT 'Loading Bronze Layer'

		set @start_time = GETDATE();
		TRUNCATE TABLE bronze.crm_cust_info

		BULK INSERT bronze.crm_cust_info
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_crm\cust_info.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				)

		--bulk insert bronze.crm_cust_info from 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_crm'
		TRUNCATE TABLE bronze.crm_prd_info

		BULK INSERT bronze.crm_prd_info
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_crm\prd_info.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				)

		TRUNCATE TABLE bronze.crm_sales_details

		BULK INSERT bronze.crm_sales_details
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_crm\sales_details.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				)

				
		set @end_time = GETDATE();
		print '>> Load duration ' + CAST(dateDiff(second,@start_time,@end_time) as nvarchar) +' seconds';
		-- erp dta is remaining 
		TRUNCATE TABLE bronze.erp_cust_az12

		BULK INSERT bronze.erp_cust_az12
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_erp\CUST_AZ12.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				)

		TRUNCATE TABLE bronze.erp_loc_a101

		BULK INSERT bronze.erp_loc_a101
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_erp\LOC_A101.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				)

		TRUNCATE TABLE [bronze].[erp_px_cat_g1v2]

		BULK INSERT bronze.[erp_px_cat_g1v2]
		FROM 'D:\learning-database-warehouse\sql-data-warehouse-project\01_datasets\source_erp\PX_CAT_G1V2.csv' WITH (
				FIRSTROW = 2
				,FIELDTERMINATOR = ','
				,TABLOCK
				);
	END TRY

	BEGIN CATCH
	print '====='
	print  'error occured during loading bronze layer'
	print 'error message'+ error_message();
	print 'error number'+ cast(error_number() as nvarchar);
	print '====='
	  
	END CATCH
END
