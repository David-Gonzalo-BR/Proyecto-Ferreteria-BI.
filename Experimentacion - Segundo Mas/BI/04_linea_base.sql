/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 04 - Línea base
   Responsable: Mas Checan Segundo Manuel
   Nivel N1 (factor 1): generación y 3 cargas del ETL.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
TRUNCATE TABLE exp.BI05_Resultados;
EXEC exp.usp_BI05_Nivel @Factor = 1;
SELECT * FROM exp.BI05_Resultados ORDER BY Factor, Repeticion;
GO
