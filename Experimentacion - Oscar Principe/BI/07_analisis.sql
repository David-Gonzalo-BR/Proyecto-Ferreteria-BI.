/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 07 - Análisis
   Responsable: Príncipe Altamirano Oscar Sebastian
   Resultados por dimensión de calidad y porcentaje de conformidad.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT Tipo, COUNT(*) AS Controles, SUM(Incidencias) AS Incidencias,
       SUM(CASE WHEN Incidencias = 0 THEN 1 ELSE 0 END) AS Conformes
FROM exp.BI03_Controles GROUP BY Tipo ORDER BY Tipo;

SELECT COUNT(*) AS Controles,
       CAST(SUM(CASE WHEN Incidencias = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Conformidad_pct,
       CAST(100.0 - SUM(Incidencias) * 100.0 / NULLIF((SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas), 0) AS DECIMAL(7,3)) AS Filas_validas_pct
FROM exp.BI03_Controles;
GO
