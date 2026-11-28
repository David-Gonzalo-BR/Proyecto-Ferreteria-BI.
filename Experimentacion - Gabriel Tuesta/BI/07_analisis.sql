/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 07 - Análisis
   Responsable: Gabriel Tuesta Angel Fabian
   Estadísticos de las tres corridas.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT COUNT(*) AS Corridas,
       MAX(Filas_Fact) - MIN(Filas_Fact) AS Variacion_filas,
       MAX(Importe_DataMart) - MIN(Importe_DataMart) AS Variacion_importe,
       AVG(CAST(Duracion_ms AS DECIMAL(18,2))) AS Duracion_promedio_ms,
       MIN(Duracion_ms) AS Duracion_min_ms, MAX(Duracion_ms) AS Duracion_max_ms,
       CAST(STDEV(Duracion_ms) AS DECIMAL(18,2)) AS Desv_ms,
       CAST(AVG(Filas_Fact * 1000.0 / NULLIF(Duracion_ms, 0)) AS DECIMAL(18,2)) AS Filas_por_s
FROM exp.BI01_Corridas;
GO
