/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 03 - Preparación
   Responsable: Príncipe Altamirano Oscar Sebastian
   Crea la tabla de controles de calidad.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DROP TABLE IF EXISTS exp.BI03_Controles;
CREATE TABLE exp.BI03_Controles (
    Codigo VARCHAR(10) PRIMARY KEY,
    Tipo NVARCHAR(30),
    Control NVARCHAR(150),
    Incidencias BIGINT);
DELETE FROM exp.Metricas WHERE Experimento = 'EXP-BI-03';
SELECT N'Preparación lista' AS Estado;
GO
