/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 03 - Preparación
   Responsable: Portugal Goycochea Esperanza Jasmine
   Crea la tabla de tiempos y el procedimiento que ejecuta Q1 a Q6 en el modelo
   transaccional (C1, dbo) y en el modelo estrella (C2, dm) bajo las mismas condiciones.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DROP TABLE IF EXISTS exp.BI04_Tiempos;
CREATE TABLE exp.BI04_Tiempos (
    Configuracion VARCHAR(5), Consulta VARCHAR(30), Repeticion INT,
    Duracion_ms BIGINT, Grupos INT, Suma DECIMAL(18,2));
DELETE FROM exp.Metricas WHERE Experimento = 'EXP-BI-04';
GO
CREATE OR ALTER PROCEDURE exp.usp_BI04_Medir @Repeticion INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @t0 DATETIME2(3), @g INT, @s DECIMAL(18,2);
    -- Q1 ingresos/mes · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT YEAR(Fecha_Venta) a, MONTH(Fecha_Venta) m, SUM(Total) s FROM Ferreteria.dbo.Ventas WHERE Estado = 'Pagado' GROUP BY YEAR(Fecha_Venta), MONTH(Fecha_Venta)) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q1 ingresos/mes', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q1 ingresos/mes · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT t.[Año] a, t.Mes m, SUM(f.Total) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Tiempo t ON t.Fecha = f.Fecha JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado = 'Pagado' GROUP BY t.[Año], t.Mes) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q1 ingresos/mes', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q2 categorias · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT c.Nombre_Categoria k, SUM(d.Subtotal) s FROM Ferreteria.dbo.Detalle_Venta d JOIN Ferreteria.dbo.Ventas v ON v.ID_Venta = d.ID_Venta JOIN Ferreteria.dbo.Productos p ON p.ID_Producto = d.ID_Producto JOIN Ferreteria.dbo.Categorias c ON c.ID_Categoria = p.ID_Categoria WHERE v.Estado <> 'Anulado' GROUP BY c.Nombre_Categoria) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q2 categorias', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q2 categorias · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT p.Nombre_Categoria k, SUM(f.Total) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Producto p ON p.ID_Producto = f.ID_Producto JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado <> 'Anulado' GROUP BY p.Nombre_Categoria) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q2 categorias', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q3 top productos · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT TOP (10) d.ID_Producto k, SUM(d.Cantidad) s FROM Ferreteria.dbo.Detalle_Venta d JOIN Ferreteria.dbo.Ventas v ON v.ID_Venta = d.ID_Venta WHERE v.Estado <> 'Anulado' GROUP BY d.ID_Producto ORDER BY s DESC) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q3 top productos', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q3 top productos · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT TOP (10) f.ID_Producto k, SUM(f.Cantidad) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado <> 'Anulado' GROUP BY f.ID_Producto ORDER BY s DESC) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q3 top productos', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q4 estados · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT Estado k, SUM(Total) s FROM Ferreteria.dbo.Ventas GROUP BY Estado) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q4 estados', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q4 estados · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT e.Estado k, SUM(f.Total) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado GROUP BY e.Estado) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q4 estados', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q5 trimestre/categoria · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT YEAR(v.Fecha_Venta) a, DATEPART(QUARTER, v.Fecha_Venta) t, c.Nombre_Categoria k, SUM(d.Subtotal) s FROM Ferreteria.dbo.Detalle_Venta d JOIN Ferreteria.dbo.Ventas v ON v.ID_Venta = d.ID_Venta JOIN Ferreteria.dbo.Productos p ON p.ID_Producto = d.ID_Producto JOIN Ferreteria.dbo.Categorias c ON c.ID_Categoria = p.ID_Categoria WHERE v.Estado = 'Pagado' GROUP BY YEAR(v.Fecha_Venta), DATEPART(QUARTER, v.Fecha_Venta), c.Nombre_Categoria) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q5 trimestre/categoria', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q5 trimestre/categoria · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT t.[Año] a, t.Trimestre tr, p.Nombre_Categoria k, SUM(f.Total) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Tiempo t ON t.Fecha = f.Fecha JOIN Ferreteria_DataMart.dm.Dim_Producto p ON p.ID_Producto = f.ID_Producto JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado WHERE e.Estado = 'Pagado' GROUP BY t.[Año], t.Trimestre, p.Nombre_Categoria) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q5 trimestre/categoria', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q6 dia/cargo · C1
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT DATEPART(WEEKDAY, v.Fecha_Venta) dia, emp.Cargo k, SUM(v.Total) s FROM Ferreteria.dbo.Ventas v LEFT JOIN Ferreteria.dbo.Empleados emp ON emp.ID_Empleado = v.ID_Empleado WHERE v.Estado <> 'Anulado' GROUP BY DATEPART(WEEKDAY, v.Fecha_Venta), emp.Cargo) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C1', 'Q6 dia/cargo', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
    -- Q6 dia/cargo · C2
    SET @t0 = SYSDATETIME();
    SELECT @g = COUNT(*), @s = SUM(CAST(s AS DECIMAL(18,2))) FROM (SELECT t.Nombre_Dia dia, emp.Cargo k, SUM(f.Total) s FROM Ferreteria_DataMart.dm.Fact_Ventas f JOIN Ferreteria_DataMart.dm.Dim_Tiempo t ON t.Fecha = f.Fecha JOIN Ferreteria_DataMart.dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado LEFT JOIN Ferreteria_DataMart.dm.Dim_Empleado emp ON emp.ID_Empleado = f.ID_Empleado WHERE e.Estado <> 'Anulado' GROUP BY t.Nombre_Dia, emp.Cargo) q;
    INSERT INTO exp.BI04_Tiempos VALUES ('C2', 'Q6 dia/cargo', @Repeticion, DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME()), @g, @s);
END;
GO
SELECT N'Preparación lista' AS Estado;
GO
