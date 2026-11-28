/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 08 - Evidencias
   Responsable: Mas Checan Segundo Manuel
   Consultas para capturar (EXP-BI-05_evidencia_01.png, 02, ...).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = 'EXP-BI-05' ORDER BY ID;
SELECT * FROM exp.BI05_Resultados ORDER BY Factor, Repeticion;
SELECT Paso, Escenario, Repeticion, Metrica, Valor, Unidad FROM exp.Metricas WHERE Experimento = 'EXP-BI-05' ORDER BY ID;
GO
