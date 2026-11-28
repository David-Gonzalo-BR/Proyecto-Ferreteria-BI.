/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 03 - Preparación
   Responsable: Bonifacio Rosales David Gonzalo
   Crea las tablas de resultados y los procedimientos que calculan
   los once KPI en el origen (dbo) y en el Data Mart (dm).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DROP TABLE IF EXISTS exp.BI02_KPI;
CREATE TABLE exp.BI02_KPI (KPI VARCHAR(40) PRIMARY KEY, Origen DECIMAL(18,2), DataMart DECIMAL(18,2));
DROP TABLE IF EXISTS exp.BI02_Tiempos;
CREATE TABLE exp.BI02_Tiempos (Repeticion INT PRIMARY KEY, Origen_ms BIGINT, DataMart_ms BIGINT);
DELETE FROM exp.Metricas WHERE Experimento = 'EXP-BI-02';
GO

CREATE OR ALTER PROCEDURE exp.usp_BI02_KPI_Origen
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @r TABLE (KPI VARCHAR(40), Valor DECIMAL(18,2));
    INSERT INTO @r VALUES
    ('KPI-01 Ingresos',          (SELECT SUM(Total) FROM Ferreteria.dbo.Ventas WHERE Estado = 'Pagado')),
    ('KPI-02 Egresos',           (SELECT SUM(Total) FROM Ferreteria.dbo.Compras)),
    ('KPI-03 Balance',           (SELECT SUM(Total) FROM Ferreteria.dbo.Ventas WHERE Estado = 'Pagado') - (SELECT SUM(Total) FROM Ferreteria.dbo.Compras)),
    ('KPI-06 Ventas pendientes', (SELECT SUM(Total) FROM Ferreteria.dbo.Ventas WHERE Estado = 'Pendiente')),
    ('KPI-07 Ventas anuladas',   (SELECT SUM(Total) FROM Ferreteria.dbo.Ventas WHERE Estado = 'Anulado')),
    ('KPI-08 N. ventas validas', (SELECT COUNT(*) FROM Ferreteria.dbo.Ventas WHERE Estado <> 'Anulado')),
    ('KPI-09 Unidades vendidas', (SELECT SUM(d.Cantidad) FROM Ferreteria.dbo.Detalle_Venta d
                                  JOIN Ferreteria.dbo.Ventas v ON v.ID_Venta = d.ID_Venta WHERE v.Estado <> 'Anulado')),
    ('KPI-10 Stock disponible',  (SELECT SUM(Stock) FROM Ferreteria.dbo.Productos)),
    ('KPI-11 Ventas validas',    (SELECT SUM(Total) FROM Ferreteria.dbo.Ventas WHERE Estado <> 'Anulado'));
    ;WITH M AS (
        SELECT FORMAT(Fecha_Venta,'yyyy-MM') AS Periodo, SUM(Total) AS Ing, CAST(0 AS DECIMAL(18,2)) AS Egr
        FROM Ferreteria.dbo.Ventas WHERE Estado = 'Pagado' GROUP BY FORMAT(Fecha_Venta,'yyyy-MM')
        UNION ALL
        SELECT FORMAT(Fecha_Compra,'yyyy-MM'), 0, SUM(Total) FROM Ferreteria.dbo.Compras GROUP BY FORMAT(Fecha_Compra,'yyyy-MM')
    ), P AS (SELECT Periodo, SUM(Ing) AS Ing, SUM(Egr) AS Egr FROM M GROUP BY Periodo)
    INSERT INTO @r
    SELECT 'KPI-04 Deficit total', SUM(CASE WHEN Egr > Ing THEN Egr - Ing ELSE 0 END) FROM P
    UNION ALL SELECT 'KPI-05 Saldo final', SUM(Ing - Egr) FROM P;
    SELECT KPI, Valor FROM @r;
END;
GO

CREATE OR ALTER PROCEDURE exp.usp_BI02_KPI_DataMart
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @r TABLE (KPI VARCHAR(40), Valor DECIMAL(18,2));
    INSERT INTO @r VALUES
    ('KPI-01 Ingresos',          (SELECT SUM(f.Total) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado = 'Pagado')),
    ('KPI-02 Egresos',           (SELECT SUM(Egresos_Referenciales) FROM Ferreteria_DataMart.dm.vw_Compras_Resumen)),
    ('KPI-06 Ventas pendientes', (SELECT SUM(f.Total) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado = 'Pendiente')),
    ('KPI-07 Ventas anuladas',   (SELECT SUM(f.Total) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado = 'Anulado')),
    ('KPI-08 N. ventas validas', (SELECT COUNT(DISTINCT f.ID_Venta) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado <> 'Anulado')),
    ('KPI-09 Unidades vendidas', (SELECT SUM(f.Cantidad) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado <> 'Anulado')),
    ('KPI-10 Stock disponible',  (SELECT SUM(Stock) FROM Ferreteria_DataMart.dm.Dim_Producto)),
    ('KPI-11 Ventas validas',    (SELECT SUM(f.Total) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado <> 'Anulado'));
    INSERT INTO @r SELECT 'KPI-03 Balance',
        (SELECT Valor FROM @r WHERE KPI = 'KPI-01 Ingresos') - (SELECT Valor FROM @r WHERE KPI = 'KPI-02 Egresos');
    ;WITH M AS (
        SELECT FORMAT(f.Fecha,'yyyy-MM') AS Periodo, SUM(f.Total) AS Ing, CAST(0 AS DECIMAL(18,2)) AS Egr
        FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
        WHERE e.Estado = 'Pagado' GROUP BY FORMAT(f.Fecha,'yyyy-MM')
        UNION ALL
        SELECT FORMAT(Fecha,'yyyy-MM'), 0, SUM(Egresos_Referenciales) FROM Ferreteria_DataMart.dm.vw_Compras_Resumen GROUP BY FORMAT(Fecha,'yyyy-MM')
    ), P AS (SELECT Periodo, SUM(Ing) AS Ing, SUM(Egr) AS Egr FROM M GROUP BY Periodo)
    INSERT INTO @r
    SELECT 'KPI-04 Deficit total', SUM(CASE WHEN Egr > Ing THEN Egr - Ing ELSE 0 END) FROM P
    UNION ALL SELECT 'KPI-05 Saldo final', SUM(Ing - Egr) FROM P;
    SELECT KPI, Valor FROM @r;
END;
GO
SELECT N'Preparación lista' AS Estado;
GO
