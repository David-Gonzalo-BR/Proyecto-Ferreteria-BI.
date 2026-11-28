/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 07 - Análisis
   Responsable: Mas Checan Segundo Manuel
   Tiempo de carga mínimo, máximo y promedio, filas por segundo y crecimiento frente a N1.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
;WITH S AS (
    SELECT Escenario, Factor, MAX(Ventas_Origen) AS Ventas, MAX(Filas_Cargadas) AS Filas,
           MIN(Carga_ms) AS Minimo_ms, MAX(Carga_ms) AS Maximo_ms, AVG(CAST(Carga_ms AS DECIMAL(18,2))) AS Promedio_ms,
           MAX(Importe_DataMart) AS Importe
    FROM exp.BI05_Resultados GROUP BY Escenario, Factor)
SELECT s.*, CAST(s.Filas * 1000.0 / NULLIF(s.Promedio_ms, 0) AS DECIMAL(18,2)) AS Filas_por_s,
       CAST(s.Promedio_ms / NULLIF(b.Promedio_ms, 0) AS DECIMAL(10,2)) AS Tiempo_vs_N1, s.Factor AS Volumen_vs_N1
FROM S s CROSS JOIN (SELECT Promedio_ms FROM S WHERE Factor = 1) b
ORDER BY s.Factor;
GO
