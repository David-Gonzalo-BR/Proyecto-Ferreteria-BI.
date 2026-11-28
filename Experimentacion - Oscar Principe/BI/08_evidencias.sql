/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 08 - Evidencias
   Responsable: Príncipe Altamirano Oscar Sebastian
   Consultas para capturar (EXP-BI-03_evidencia_01.png, 02, ...).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = 'EXP-BI-03' ORDER BY ID;
SELECT Codigo, Tipo, Control, Incidencias FROM exp.BI03_Controles ORDER BY Codigo;
SELECT Paso, Metrica, Valor, Unidad, Fecha FROM exp.Metricas WHERE Experimento = 'EXP-BI-03' ORDER BY ID;
GO
