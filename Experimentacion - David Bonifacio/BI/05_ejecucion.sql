/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 05 - Ejecución
   Responsable: Bonifacio Rosales David Gonzalo
   Calcula los KPI 10 veces en origen y Data Mart midiendo el tiempo.
   La primera repetición se descarta en el análisis (caché fría).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SET NOCOUNT ON;
TRUNCATE TABLE exp.BI02_Tiempos;
DECLARE @o TABLE (KPI VARCHAR(40), Valor DECIMAL(18,2));
DECLARE @d TABLE (KPI VARCHAR(40), Valor DECIMAL(18,2));
DECLARE @r INT = 1, @t0 DATETIME2(3), @mo BIGINT, @md BIGINT;
WHILE @r <= 10
BEGIN
    DELETE FROM @o; DELETE FROM @d;
    SET @t0 = SYSDATETIME();
    INSERT INTO @o EXEC exp.usp_BI02_KPI_Origen;
    SET @mo = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
    SET @t0 = SYSDATETIME();
    INSERT INTO @d EXEC exp.usp_BI02_KPI_DataMart;
    SET @md = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
    INSERT INTO exp.BI02_Tiempos VALUES (@r, @mo, @md);
    EXEC exp.usp_Registrar 'EXP-BI-02', 'Ejecucion', N'Tiempo KPI origen',     @mo, 'ms', 'N1', 'C1', @r;
    EXEC exp.usp_Registrar 'EXP-BI-02', 'Ejecucion', N'Tiempo KPI Data Mart',  @md, 'ms', 'N1', 'C2', @r;
    SET @r += 1;
END;
UPDATE k SET DataMart = d.Valor FROM exp.BI02_KPI k JOIN @d d ON d.KPI = k.KPI;
SELECT * FROM exp.BI02_KPI ORDER BY KPI;
SELECT * FROM exp.BI02_Tiempos ORDER BY Repeticion;
GO
