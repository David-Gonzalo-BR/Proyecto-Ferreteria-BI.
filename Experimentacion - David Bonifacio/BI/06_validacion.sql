/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 06 - Validación
   Responsable: Bonifacio Rosales David Gonzalo
   Criterio: los 11 KPI coinciden y el cálculo en el Data Mart es menor a 5 s.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @ok INT = (SELECT COUNT(*) FROM exp.BI02_KPI WHERE DataMart = Origen),
        @ms DECIMAL(18,2) = (SELECT AVG(CAST(DataMart_ms AS DECIMAL(18,2))) FROM exp.BI02_Tiempos WHERE Repeticion > 1);
EXEC exp.usp_Registrar 'EXP-BI-02', 'Validacion', N'KPI coincidentes', @ok, 'KPI';
EXEC exp.usp_Registrar 'EXP-BI-02', 'Validacion', N'Tiempo promedio Data Mart', @ms, 'ms';
SELECT KPI, Origen, DataMart, DataMart - Origen AS Diferencia,
       CASE WHEN DataMart = Origen THEN 'Correcto' ELSE 'Revisar' END AS Estado
FROM exp.BI02_KPI ORDER BY KPI;
SELECT @ok AS KPI_Correctos, (SELECT COUNT(*) FROM exp.BI02_KPI) AS KPI_Evaluados, @ms AS Tiempo_promedio_DataMart_ms,
       CASE WHEN @ok = 11 AND @ms < 5000 THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_EXP_BI_02;
GO
