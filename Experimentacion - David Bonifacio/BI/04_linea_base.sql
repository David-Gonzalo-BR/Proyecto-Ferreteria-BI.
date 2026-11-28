/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 04 - Línea base
   Responsable: Bonifacio Rosales David Gonzalo
   Valores de referencia de los once KPI calculados en la base de origen.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SET NOCOUNT ON;
TRUNCATE TABLE exp.BI02_KPI;
DECLARE @o TABLE (KPI VARCHAR(40), Valor DECIMAL(18,2));
INSERT INTO @o EXEC exp.usp_BI02_KPI_Origen;
INSERT INTO exp.BI02_KPI (KPI, Origen) SELECT KPI, Valor FROM @o;
SELECT KPI, Origen FROM exp.BI02_KPI ORDER BY KPI;
GO
