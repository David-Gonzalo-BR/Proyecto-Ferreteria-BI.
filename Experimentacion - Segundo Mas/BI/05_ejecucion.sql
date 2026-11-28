/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 05 - Ejecución
   Responsable: Mas Checan Segundo Manuel
   Niveles N2 (59,590 ventas) y N3 (595,900 ventas): generación y 3 cargas por nivel.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DELETE FROM exp.BI05_Resultados WHERE Factor IN (10, 100);
EXEC exp.usp_BI05_Nivel @Factor = 10;
EXEC exp.usp_BI05_Nivel @Factor = 100;
SELECT * FROM exp.BI05_Resultados ORDER BY Factor, Repeticion;
GO
