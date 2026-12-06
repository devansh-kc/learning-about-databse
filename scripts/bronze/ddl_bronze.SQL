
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
