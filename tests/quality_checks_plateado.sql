/*
===============================================================================
Controles de Calidad
===============================================================================
Propósito del script:
    Este script realiza diversas comprobaciones de calidad para verificar la
    consistencia, precisión y estandarización de los datos en la capa 'Plateada'.
    Incluye comprobaciones de:
    - Claves primarias nulas o duplicadas.
    - Espacios no deseados en campos de texto.
    - Estandarización y consistencia de datos.
    - Rangos y órdenes de fechas inválidos.
    - Consistencia de datos entre campos relacionados.

Notas de uso:
    - Ejecuta estas comprobaciones después de cargar los datos en la capa Plateada.
    - Investiga y resuelve cualquier discrepancia encontrada durante las comprobaciones.
===============================================================================
*/

-- CAPA PLATEADA
SELECT 
cst_id,
COUNT(*) AS Recuento
FROM Plateado.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;
GO
-- Check for unwanted Spaces
-- Expectation: No Result
SELECT 
	cst_firstname
FROM Plateado.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)
GO

-- Data Standardization & Consistency
SELECT DISTINCT cst_gndr -- Columna de generos
FROM Plateado.crm_cust_info
GO
-- Data Standardization & Consistency
SELECT DISTINCT cst_marital_status -- Columna estado civil
FROM Plateado.crm_cust_info

-- Querry para encontrar duplicados Capa Bronce tabla Bronce.crm_prd_info
SELECT 
prd_id,-- Columna a estudiar
COUNT(*) AS Recuento
FROM Bronce.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

GO
-- Check for unwanted Spaces
-- Expectation: No Result
SELECT 
	prd_nm
FROM Bronce.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)
GO

-- Check for NULLS or negative Numbers
-- Expectation: No results
SELECT prd_cost
FROM Bronce.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- Data Standardization & Consistency
SELECT DISTINCT prd_line
FROM Bronce.crm_prd_info;

-- Check for Invalid Date Orders 
SELECT *
FROM Bronce.crm_prd_info
WHERE prd_end_dt < prd_start_dt

-- TIEMPO DE REGISTROS
SELECT 
		prd_id,
		prd_key,
		prd_nm,
		prd_start_dt,
		prd_end_dt,
		LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) -1 AS prd_end_test
FROM Bronce.crm_prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509')

-- Check For Nulls or Duplicates in Primary Key
-- Expectation: No Result

-- CAPA PLATEADA
SELECT 
prd_id,
COUNT(*) AS Recuento
FROM Plateado.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;
GO

-- Check for unwanted Spaces
-- Expectation: No Result
SELECT 
	prd_nm
FROM Plateado.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)
GO

-- Check for NULLS or negative Numbers
-- Expectation: No results
SELECT prd_cost
FROM Plateado.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- Data Standardization & Consistency
SELECT DISTINCT prd_line
FROM Plateado.crm_prd_info;

-- Check for invalid Date Orders
SELECT *
FROM Plateado.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

SELECT *
FROM Plateado.crm_prd_info;


--------------------------------------
--Calidad de Datos capa bronce.crm_sales_details
-- Fechas
SELECT 
	NULLIF(sls_order_dt,0) AS sls_order_dt
FROM Bronce.crm_sales_details
WHERE sls_order_dt <= 0 
OR LEN(sls_order_dt) != 8 
OR sls_order_dt > 20500191
OR sls_order_dt < 190001001;

----------------------------------------------
-- Fechas
SELECT 
	NULLIF(sls_ship_dt,0) AS sls_ship_dt
FROM Bronce.crm_sales_details
WHERE sls_ship_dt <= 0 
OR LEN(sls_ship_dt) != 8 
OR sls_ship_dt > 20500191
OR sls_ship_dt < 190001001;

----------------------------------------------
-- Fechas
SELECT 
	NULLIF(sls_deu_dt,0) AS sls_deu_dt
FROM Bronce.crm_sales_details
WHERE sls_deu_dt <= 0 
OR LEN(sls_deu_dt) != 8 
OR sls_deu_dt > 20500191
OR sls_deu_dt < 190001001;

----------------------------------------------
-- Comprobando consistencias entre las Fechas
-- Check for invalid Date Orders
SELECT *
FROM Bronce.crm_sales_details
WHERE sls_order_dt > sls_ship_dt 
OR sls_order_dt > sls_deu_dt;

-- Check Data Consistency: Between Sales,Quantity, and Price
-- >> Sales = Quantiti * Price
-- >> Values must be NULL,Zero, or Negative

SELECT DISTINCT
	sls_sales AS old_sls_sales,
	sls_quantity,
	sls_price AS old_sls_price,
---- ESTE CASE ES PARA TRANSFORMAR LA VENTAS A UNA NUEVA SIN ERRORES
	CASE WHEN sls_sales IS NULL OR sls_sales <= 0 
	OR sls_sales != sls_quantity * ABS(sls_price)
		THEN sls_quantity * ABS(sls_price)
		ELSE sls_sales
	END AS sls_sales,
-- ESTE CASE ES PARA TRANSFORMAR EL PRECIO A UNO NUEVO SIN ERRORES
	CASE WHEN sls_price IS NULL OR sls_price <= 0
		 THEN sls_sales / NULLIF(sls_quantity,0)
		 ELSE sls_price
	END AS sls_price
	
FROM Bronce.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL 
OR sls_price IS NULL OR sls_sales <= 0 
OR sls_quantity <= 0 
OR sls_price <= 0
ORDER BY sls_sales,sls_price

-- Check for invalid Date Orders
SELECT *
FROM Plateado.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_deu_dt;

---------------------------------------------------------------
SELECT DISTINCT
	sls_sales 
	sls_quantity,
	sls_price

FROM Plateado.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL 
OR sls_price IS NULL OR sls_sales <= 0 
OR sls_quantity <= 0 
OR sls_price <= 0
ORDER BY sls_sales,sls_price;

SELECT *
FROM Plateado.crm_sales_details;
-------------------------------------------
SELECT 
cid,
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
	 ELSE cid
END AS cid,
bdate,
gen
FROM Bronce.erp_cust_az12
WHERE CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
			ELSE cid
	  END NOT IN (SELECT DISTINCT cst_key
				  FROM Plateado.crm_cust_info)
-----------------------------------------------------------
SELECT 
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
	 ELSE cid
END AS cid,
bdate,
gen
FROM Bronce.erp_cust_az12


-- Identify Out-of-Range Dates
SELECT  DISTINCT
bdate
FROM Plateado.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()

-------------------------------------------------------
SELECT 
-- CASE PARA ARREGLAR LOS ID DE CLIENTES
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
	 ELSE cid
END AS cid,
-- CASE PARA ARREGLAR LAS FECHAS DE NACIMIENTO CLIENTE
CASE WHEN bdate > GETDATE() THEN NULL
	 ELSE bdate
END AS bdate,
gen
FROM Bronce.erp_cust_az12

-- Data Standarditazation & Consistency
SELECT DISTINCT gen
FROM Plateado.erp_cust_az12

-------------------------------------------------------
SELECT 
-- CASE PARA ARREGLAR LOS ID DE CLIENTES
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
	 ELSE cid
END AS cid,
-- CASE PARA ARREGLAR LAS FECHAS DE NACIMIENTO CLIENTE
CASE WHEN bdate > GETDATE() THEN NULL
	 ELSE bdate
END AS bdate,
CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
	 WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
	 ELSE 'n/a'
END AS gen
FROM Bronce.erp_cust_az12

---------------------------------------------
SELECT * FROM PLateado.erp_cust_az12

--------------------------------------------
SELECT 
REPLACE(cid, '-', '') AS cid,
CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
	 WHEN TRIM(cntry) IN ('US','USA') THEN 'United States'
	 WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
	 ELSE TRIM(cntry)
END AS cntry,
cntry
FROM Bronce.erp_loc_a101

-- Data Standarditazation & Consistency

SELECT DISTINCT 
cntry AS old_cntry,
CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
	 WHEN TRIM(cntry) IN ('US','USA') THEN 'United States'
	 WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
	 ELSE TRIM(cntry)
END AS cntry
FROM Bronce.erp_loc_a101
ORDER BY cntry

-- Data Standarditazation & Consistency
SELECT DISTINCT cntry
FROM Plateado.erp_loc_a101
ORDER BY cntry

SELECT * FROM plateado.erp_loc_a101

SELECT 
id,
cat,
subcat,
maintenance
FROM Bronce.erp_px_cat_g1v2

-- Check for unwanted Spaces
SELECT * FROM Bronce.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) 
OR maintenance != TRIM(maintenance) 


-- Data Standarditazation & Consistency
SELECT DISTINCT maintenance
FROM Bronce.erp_px_cat_g1v2
