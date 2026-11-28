/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 08 - Evidencias
   Responsable: Bonifacio Rosales David Gonzalo
   Consultas para capturar. Además capturar el Analizador de rendimiento de Power BI:
   Optimizar > Analizador de rendimiento > Iniciar grabación > Actualizar objetos visuales.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
-- Evidencia 01: entorno
SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = 'EXP-BI-02' ORDER BY ID;
-- Evidencia 02: KPI origen vs Data Mart
SELECT KPI, Origen, DataMart, DataMart - Origen AS Diferencia FROM exp.BI02_KPI ORDER BY KPI;
-- Evidencia 03: tiempos por repetición
SELECT * FROM exp.BI02_Tiempos ORDER BY Repeticion;
-- Evidencia 04: métricas y veredicto
SELECT Paso, Configuracion, Repeticion, Metrica, Valor, Unidad FROM exp.Metricas WHERE Experimento = 'EXP-BI-02' ORDER BY ID;
GO
