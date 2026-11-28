/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 08 - Evidencias
   Responsable: Gabriel Tuesta Angel Fabian
   Consultas para capturar (EXP-BI-01_evidencia_01.png, 02, ...).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
-- Evidencia 01: entorno
SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = 'EXP-BI-01' ORDER BY ID;
-- Evidencia 02: corridas
SELECT * FROM exp.BI01_Corridas ORDER BY Corrida;
-- Evidencia 03: auditoría del ETL de las corridas
SELECT a.ID_Ejecucion, a.Inicio, a.Fin, a.Estado, a.Filas_Origen, a.Filas_Cargadas, a.Importe_Origen, a.Importe_Destino
FROM Ferreteria_DataMart.dm.ETL_Auditoria a JOIN exp.BI01_Corridas c ON c.ID_Ejecucion_ETL = a.ID_Ejecucion
ORDER BY a.ID_Ejecucion;
-- Evidencia 04: métricas registradas y veredicto
SELECT Paso, Repeticion, Metrica, Valor, Unidad, Fecha FROM exp.Metricas WHERE Experimento = 'EXP-BI-01' ORDER BY ID;
GO
