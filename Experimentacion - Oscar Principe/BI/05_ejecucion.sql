/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 05 - Ejecución
   Responsable: Príncipe Altamirano Oscar Sebastian
   Aplica los 12 controles de calidad sobre el Data Mart.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SET NOCOUNT ON;
TRUNCATE TABLE exp.BI03_Controles;
DECLARE @t0 DATETIME2(3) = SYSDATETIME();
INSERT INTO exp.BI03_Controles VALUES
('C-01', N'Completitud', N'Nulos en claves o medidas de Fact_Ventas',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas
     WHERE ID_Venta IS NULL OR Fecha IS NULL OR ID_Cliente IS NULL OR ID_Estado IS NULL OR ID_Producto IS NULL
        OR Cantidad IS NULL OR Precio_Unitario IS NULL OR Subtotal IS NULL OR Total IS NULL)),
('C-02', N'Unicidad', N'Claves ID_Detalle duplicadas',
    (SELECT COUNT_BIG(*) - COUNT_BIG(DISTINCT ID_Detalle) FROM Ferreteria_DataMart.dm.Fact_Ventas)),
('C-03', N'Integridad', N'Hechos sin fecha en Dim_Tiempo',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas f LEFT JOIN Ferreteria_DataMart.dm.Dim_Tiempo t ON t.Fecha = f.Fecha WHERE t.Fecha IS NULL)),
('C-04', N'Integridad', N'Hechos sin producto en Dim_Producto',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas f LEFT JOIN Ferreteria_DataMart.dm.Dim_Producto p ON p.ID_Producto = f.ID_Producto WHERE p.ID_Producto IS NULL)),
('C-05', N'Integridad', N'Hechos sin cliente en Dim_Cliente',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas f LEFT JOIN Ferreteria_DataMart.dm.Dim_Cliente c ON c.ID_Cliente = f.ID_Cliente WHERE c.ID_Cliente IS NULL)),
('C-06', N'Integridad', N'Hechos con empleado inexistente',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas f LEFT JOIN Ferreteria_DataMart.dm.Dim_Empleado e ON e.ID_Empleado = f.ID_Empleado
     WHERE f.ID_Empleado IS NOT NULL AND e.ID_Empleado IS NULL)),
('C-07', N'Dominio', N'Estados fuera del dominio (Pagado, Pendiente, Anulado)',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
     WHERE e.Estado NOT IN ('Pagado','Pendiente','Anulado'))),
('C-08', N'Dominio', N'Cantidad o precio menor o igual a cero',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas WHERE Cantidad <= 0 OR Precio_Unitario <= 0)),
('C-09', N'Monetario', N'Subtotal distinto de cantidad x precio',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas WHERE CONVERT(DECIMAL(19,2), Cantidad) * Precio_Unitario <> Subtotal)),
('C-10', N'Monetario', N'Total distinto de subtotal menos descuento',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas WHERE Total <> Subtotal - Descuento)),
('C-11', N'Monetario', N'Ventas cuyo total de origen no coincide con la suma del Data Mart',
    (SELECT COUNT_BIG(*) FROM Ferreteria.dbo.Ventas v
     LEFT JOIN (SELECT ID_Venta, SUM(Total) AS Suma FROM Ferreteria_DataMart.dm.Fact_Ventas GROUP BY ID_Venta) f ON f.ID_Venta = v.ID_Venta
     WHERE f.Suma IS NULL OR f.Suma <> v.Total)),
('C-12', N'Periodo', N'Fechas fuera del periodo oct-2025 a sep-2026',
    (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas WHERE Fecha < '20251001' OR Fecha >= '20261001'));
DECLARE @ms BIGINT = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
EXEC exp.usp_Registrar 'EXP-BI-03', 'Ejecucion', N'Duración de los 12 controles', @ms, 'ms';
SELECT * FROM exp.BI03_Controles ORDER BY Codigo;
GO
