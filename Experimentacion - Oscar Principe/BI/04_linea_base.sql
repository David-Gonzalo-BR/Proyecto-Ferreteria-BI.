/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 04 - Línea base
   Responsable: Príncipe Altamirano Oscar Sebastian
   Conteo de filas de cada tabla del Data Mart.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
SET NOCOUNT ON;
DECLARE @t TABLE (Tabla NVARCHAR(40), Filas BIGINT);
INSERT INTO @t VALUES
 (N'Fact_Ventas',      (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas)),
 (N'Dim_Tiempo',       (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Dim_Tiempo)),
 (N'Dim_Producto',     (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Dim_Producto)),
 (N'Dim_Cliente',      (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Dim_Cliente)),
 (N'Dim_Empleado',     (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Dim_Empleado)),
 (N'Dim_Estado_Venta', (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Dim_Estado_Venta));
DECLARE @n NVARCHAR(40), @f BIGINT;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT Tabla, Filas FROM @t;
OPEN c; FETCH NEXT FROM c INTO @n, @f;
WHILE @@FETCH_STATUS = 0
BEGIN
    DECLARE @m NVARCHAR(80) = N'Filas ' + @n;
    EXEC exp.usp_Registrar 'EXP-BI-03', 'Linea base', @m, @f, 'filas';
    FETCH NEXT FROM c INTO @n, @f;
END;
CLOSE c; DEALLOCATE c;
SELECT * FROM @t;
GO
