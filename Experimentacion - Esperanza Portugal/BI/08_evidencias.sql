/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 08 - Evidencias
   Responsable: Portugal Goycochea Esperanza Jasmine
   Consultas para capturar (EXP-BI-04_evidencia_01.png, 02, ...).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = 'EXP-BI-04' ORDER BY ID;
SELECT Consulta, Configuracion, Repeticion, Duracion_ms, Grupos, Suma FROM exp.BI04_Tiempos ORDER BY Consulta, Configuracion, Repeticion;
SELECT Paso, Configuracion, Metrica, Valor, Unidad FROM exp.Metricas WHERE Experimento = 'EXP-BI-04' ORDER BY ID;
GO
