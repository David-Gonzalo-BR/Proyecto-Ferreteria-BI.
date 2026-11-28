/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 05 - Ejecución
   Responsable: Gabriel Tuesta Angel Fabian
   Ejecuta el ETL tres veces seguidas y registra cada corrida.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SET NOCOUNT ON;
TRUNCATE TABLE exp.BI01_Corridas;
DECLARE @i INT = 1, @t0 DATETIME2(3), @ms BIGINT;
WHILE @i <= 3
BEGIN
    SET @t0 = SYSDATETIME();
    EXEC Ferreteria_DataMart.dm.usp_Cargar_DataMart;
    SET @ms = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
    INSERT INTO exp.BI01_Corridas
    SELECT @i,
           a.ID_Ejecucion, a.Estado,
           (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas),
           (SELECT COUNT_BIG(*) - COUNT_BIG(DISTINCT ID_Detalle) FROM Ferreteria_DataMart.dm.Fact_Ventas),
           (SELECT SUM(Total) FROM Ferreteria_DataMart.dm.Fact_Ventas),
           (SELECT SUM(Subtotal) FROM Ferreteria.dbo.Detalle_Venta),
           (SELECT SUM(Total) FROM Ferreteria_DataMart.dm.Fact_Ventas) - (SELECT SUM(Subtotal) FROM Ferreteria.dbo.Detalle_Venta),
           @ms
    FROM (SELECT TOP (1) ID_Ejecucion, Estado FROM Ferreteria_DataMart.dm.ETL_Auditoria ORDER BY ID_Ejecucion DESC) a;
    EXEC exp.usp_Registrar 'EXP-BI-01', 'Ejecucion', N'Duración ETL', @ms, 'ms', 'N1', 'C2', @i;
    SET @i += 1;
END;
SELECT * FROM exp.BI01_Corridas ORDER BY Corrida;
GO
