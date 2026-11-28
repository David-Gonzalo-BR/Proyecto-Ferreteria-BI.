/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 03 - Preparación
   Responsable: Mas Checan Segundo Manuel
   Crea la base de prueba INDEPENDIENTE Ferreteria_Escala (origen sintético src y modelo
   estrella dm), el generador determinista de niveles y el ETL de prueba.
   No modifica Ferreteria ni Ferreteria_DataMart.
   ===================================================================== */
USE master;
GO
IF DB_ID(N'Ferreteria_Escala') IS NOT NULL
BEGIN
    ALTER DATABASE Ferreteria_Escala SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Ferreteria_Escala;
END;
CREATE DATABASE Ferreteria_Escala;
ALTER DATABASE Ferreteria_Escala SET RECOVERY SIMPLE;
GO
USE Ferreteria_Escala;
GO
EXEC(N'CREATE SCHEMA src');
EXEC(N'CREATE SCHEMA dm');
GO
-- Origen sintético (misma estructura que dbo.Ventas y dbo.Detalle_Venta)
CREATE TABLE src.Ventas (ID_Venta INT PRIMARY KEY, ID_Cliente INT, ID_Empleado INT, Fecha_Venta DATETIME2(0), Total DECIMAL(10,2), Estado VARCHAR(20));
CREATE TABLE src.Detalle_Venta (ID_Detalle INT PRIMARY KEY, ID_Venta INT, ID_Producto INT, Cantidad INT, Precio_Unitario DECIMAL(10,2), Subtotal DECIMAL(10,2));
-- Dimensiones copiadas del Data Mart
SELECT * INTO dm.Dim_Tiempo       FROM Ferreteria_DataMart.dm.Dim_Tiempo;
SELECT * INTO dm.Dim_Cliente      FROM Ferreteria_DataMart.dm.Dim_Cliente;
SELECT * INTO dm.Dim_Empleado     FROM Ferreteria_DataMart.dm.Dim_Empleado;
SELECT * INTO dm.Dim_Producto     FROM Ferreteria_DataMart.dm.Dim_Producto;
SELECT * INTO dm.Dim_Estado_Venta FROM Ferreteria_DataMart.dm.Dim_Estado_Venta;
ALTER TABLE dm.Dim_Tiempo       ADD CONSTRAINT PK_T PRIMARY KEY (Fecha);
ALTER TABLE dm.Dim_Cliente      ADD CONSTRAINT PK_C PRIMARY KEY (ID_Cliente);
ALTER TABLE dm.Dim_Empleado     ADD CONSTRAINT PK_E PRIMARY KEY (ID_Empleado);
ALTER TABLE dm.Dim_Producto     ADD CONSTRAINT PK_P PRIMARY KEY (ID_Producto);
ALTER TABLE dm.Dim_Estado_Venta ADD CONSTRAINT PK_S PRIMARY KEY (ID_Estado);
CREATE TABLE dm.Fact_Ventas (
    ID_Detalle INT PRIMARY KEY, ID_Venta INT NOT NULL, Fecha DATE NOT NULL REFERENCES dm.Dim_Tiempo(Fecha),
    ID_Cliente INT NOT NULL REFERENCES dm.Dim_Cliente(ID_Cliente), ID_Empleado INT NULL REFERENCES dm.Dim_Empleado(ID_Empleado),
    ID_Estado INT NOT NULL REFERENCES dm.Dim_Estado_Venta(ID_Estado), ID_Producto INT NOT NULL REFERENCES dm.Dim_Producto(ID_Producto),
    Cantidad INT NOT NULL, Precio_Unitario DECIMAL(10,2) NOT NULL, Subtotal DECIMAL(10,2) NOT NULL,
    Descuento DECIMAL(10,2) NOT NULL DEFAULT 0, Total DECIMAL(10,2) NOT NULL);
GO
-- Generador determinista: cada réplica k desplaza los ID en k * 1,000,000
CREATE OR ALTER PROCEDURE dbo.usp_Generar_Nivel @Factor INT
AS
BEGIN
    SET NOCOUNT ON;
    TRUNCATE TABLE src.Detalle_Venta; TRUNCATE TABLE src.Ventas;
    ;WITH k AS (SELECT TOP (@Factor) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n FROM sys.all_objects)
    INSERT INTO src.Ventas
    SELECT v.ID_Venta + k.n * 1000000, v.ID_Cliente, v.ID_Empleado, v.Fecha_Venta, v.Total, v.Estado
    FROM Ferreteria.dbo.Ventas v CROSS JOIN k;
    ;WITH k AS (SELECT TOP (@Factor) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n FROM sys.all_objects)
    INSERT INTO src.Detalle_Venta
    SELECT d.ID_Detalle + k.n * 1000000, d.ID_Venta + k.n * 1000000, d.ID_Producto, d.Cantidad, d.Precio_Unitario, d.Subtotal
    FROM Ferreteria.dbo.Detalle_Venta d CROSS JOIN k;
END;
GO
-- ETL de prueba: carga completa de Fact_Ventas dentro de una transacción
CREATE OR ALTER PROCEDURE dbo.usp_ETL_Nivel
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dm.Fact_Ventas;
        INSERT INTO dm.Fact_Ventas (ID_Detalle, ID_Venta, Fecha, ID_Cliente, ID_Empleado, ID_Estado, ID_Producto, Cantidad, Precio_Unitario, Subtotal, Descuento, Total)
        SELECT d.ID_Detalle, v.ID_Venta, CAST(v.Fecha_Venta AS DATE), v.ID_Cliente, v.ID_Empleado, e.ID_Estado, d.ID_Producto,
               d.Cantidad, d.Precio_Unitario, d.Subtotal, 0, d.Subtotal
        FROM src.Detalle_Venta d
        JOIN src.Ventas v ON v.ID_Venta = d.ID_Venta
        JOIN dm.Dim_Estado_Venta e ON e.Estado = v.Estado;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
USE Ferreteria_Experimentos;
GO
DROP TABLE IF EXISTS exp.BI05_Resultados;
CREATE TABLE exp.BI05_Resultados (
    Escenario VARCHAR(5), Factor INT, Repeticion INT, Ventas_Origen BIGINT, Detalles_Origen BIGINT,
    Filas_Cargadas BIGINT, Importe_Origen DECIMAL(18,2), Importe_DataMart DECIMAL(18,2), Diferencia DECIMAL(18,2),
    Generacion_ms BIGINT, Carga_ms BIGINT);
DELETE FROM exp.Metricas WHERE Experimento = 'EXP-BI-05';
GO
CREATE OR ALTER PROCEDURE exp.usp_BI05_Nivel @Factor INT, @Repeticiones INT = 3
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @esc VARCHAR(5) = CASE @Factor WHEN 1 THEN 'N1' WHEN 10 THEN 'N2' ELSE 'N3' END,
            @t0 DATETIME2(3), @gen BIGINT, @ms BIGINT, @r INT = 1;
    SET @t0 = SYSDATETIME();
    EXEC Ferreteria_Escala.dbo.usp_Generar_Nivel @Factor;
    SET @gen = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
    WHILE @r <= @Repeticiones
    BEGIN
        SET @t0 = SYSDATETIME();
        EXEC Ferreteria_Escala.dbo.usp_ETL_Nivel;
        SET @ms = DATEDIFF_BIG(MILLISECOND, @t0, SYSDATETIME());
        INSERT INTO exp.BI05_Resultados
        SELECT @esc, @Factor, @r,
               (SELECT COUNT_BIG(*) FROM Ferreteria_Escala.src.Ventas),
               (SELECT COUNT_BIG(*) FROM Ferreteria_Escala.src.Detalle_Venta),
               (SELECT COUNT_BIG(*) FROM Ferreteria_Escala.dm.Fact_Ventas),
               (SELECT SUM(Subtotal) FROM Ferreteria_Escala.src.Detalle_Venta),
               (SELECT SUM(Total) FROM Ferreteria_Escala.dm.Fact_Ventas),
               (SELECT SUM(Total) FROM Ferreteria_Escala.dm.Fact_Ventas) - (SELECT SUM(Subtotal) FROM Ferreteria_Escala.src.Detalle_Venta),
               @gen, @ms;
        EXEC exp.usp_Registrar 'EXP-BI-05', 'Ejecucion', N'Tiempo de carga', @ms, 'ms', @esc, 'C2', @r;
        SET @r += 1;
    END;
END;
GO
SELECT N'Preparación lista' AS Estado;
GO
