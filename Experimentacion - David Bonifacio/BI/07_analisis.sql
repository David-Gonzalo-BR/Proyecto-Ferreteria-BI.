/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 07 - Análisis
   Responsable: Bonifacio Rosales David Gonzalo
   Comparación de tiempos origen (C1) vs Data Mart (C2), repeticiones 2 a 10.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT 'C1 origen' AS Configuracion, COUNT(*) AS Repeticiones,
       AVG(CAST(Origen_ms AS DECIMAL(18,2))) AS Promedio_ms, MIN(Origen_ms) AS Minimo_ms, MAX(Origen_ms) AS Maximo_ms,
       CAST(STDEV(Origen_ms) AS DECIMAL(18,2)) AS Desv_ms
FROM exp.BI02_Tiempos WHERE Repeticion > 1
UNION ALL
SELECT 'C2 Data Mart', COUNT(*), AVG(CAST(DataMart_ms AS DECIMAL(18,2))), MIN(DataMart_ms), MAX(DataMart_ms),
       CAST(STDEV(DataMart_ms) AS DECIMAL(18,2))
FROM exp.BI02_Tiempos WHERE Repeticion > 1;

SELECT CAST(SUM(CASE WHEN DataMart = Origen THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Exactitud_pct,
       SUM(ABS(DataMart - Origen)) AS Diferencia_absoluta_total
FROM exp.BI02_KPI;
GO
