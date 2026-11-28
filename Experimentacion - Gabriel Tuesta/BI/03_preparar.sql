/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 03 - Preparación
   Responsable: Gabriel Tuesta Angel Fabian
   Verifica requisitos y crea la tabla de corridas.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
IF OBJECT_ID(N'Ferreteria_DataMart.dm.usp_Cargar_DataMart', N'P') IS NULL
    THROW 50001, N'Falta dm.usp_Cargar_DataMart: ejecutar 02_ETL_Ferreteria_DataMart.sql', 1;
GO
DROP TABLE IF EXISTS exp.BI01_Corridas;
CREATE TABLE exp.BI01_Corridas (
    Corrida INT PRIMARY KEY,
    ID_Ejecucion_ETL BIGINT,
    Estado_ETL VARCHAR(20),
    Filas_Fact BIGINT,
    Claves_Duplicadas BIGINT,
    Importe_DataMart DECIMAL(18,2),
    Importe_Origen DECIMAL(18,2),
    Diferencia DECIMAL(18,2),
    Duracion_ms BIGINT);
DELETE FROM exp.Metricas WHERE Experimento = 'EXP-BI-01';
SELECT N'Preparación lista' AS Estado;
GO
