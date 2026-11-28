/* =====================================================================
   05_Prueba_Resiliencia_ETL.sql  (RUN-06 del registro de ejecuciones)
   Objetivo: comprobar que el ETL detecta registros inválidos, no publica
   una carga parcial y conserva intacto el Data Mart anterior.
   Escenario: N1 con 5 registros corruptos insertados de forma controlada.
   El bloque final elimina los registros insertados y vuelve a cargar.
   ===================================================================== */
USE Ferreteria_DataMart;
GO
SET NOCOUNT ON;

-- 1. Estado inicial del Data Mart
IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
SELECT COUNT_BIG(*) AS Filas, SUM(Total) AS Importe INTO #Base FROM dm.Fact_Ventas;
SELECT 'Antes' AS Momento, * FROM #Base;

-- 2. Inyección de 5 errores controlados en el origen
DECLARE @MaxDetalle INT = (SELECT MAX(ID_Detalle) FROM Ferreteria.dbo.Detalle_Venta);
DECLARE @Venta INT = (SELECT MIN(ID_Venta) FROM Ferreteria.dbo.Ventas);
DECLARE @Producto INT = (SELECT MIN(ID_Producto) FROM Ferreteria.dbo.Productos);

INSERT INTO Ferreteria.dbo.Detalle_Venta (ID_Venta, ID_Producto, Cantidad, Precio_Unitario, Subtotal) VALUES
(@Venta, @Producto,  0, 10.00,   0.00),   -- E1 cantidad igual a cero
(@Venta, @Producto, -3, 10.00, -30.00),   -- E2 cantidad negativa
(@Venta, @Producto,  2, -5.00, -10.00),   -- E3 precio negativo
(@Venta, @Producto,  2, 10.00,  99.99),   -- E4 subtotal distinto de cantidad x precio
(@Venta, @Producto,  1, 15.00,  15.00);   -- E5 descuadra el total de la cabecera

-- 3. Ejecución del ETL (se espera Estado = RECHAZADO)
BEGIN TRY
    EXEC dm.usp_Cargar_DataMart;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Error, ERROR_MESSAGE() AS Mensaje_ETL;
END CATCH;

-- 4. Resultados (capturar como evidencia)
SELECT TOP (1) ID_Ejecucion, Estado, Filas_Origen, Detalles_Rechazados, Incidencias, Mensaje
FROM dm.ETL_Auditoria ORDER BY ID_Ejecucion DESC;

SELECT Entidad, ID_Registro, Motivo
FROM dm.ETL_Rechazos
WHERE ID_Ejecucion = (SELECT MAX(ID_Ejecucion) FROM dm.ETL_Auditoria)
ORDER BY Entidad, ID_Registro;

SELECT 'Despues' AS Momento, COUNT_BIG(*) AS Filas, SUM(Total) AS Importe FROM dm.Fact_Ventas;

SELECT CASE WHEN (SELECT TOP (1) Estado FROM dm.ETL_Auditoria ORDER BY ID_Ejecucion DESC) = 'RECHAZADO'
             AND (SELECT COUNT_BIG(*) FROM dm.Fact_Ventas) = (SELECT Filas FROM #Base)
             AND (SELECT SUM(Total) FROM dm.Fact_Ventas) = (SELECT Importe FROM #Base)
            THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_RUN_06;

-- 5. Limpieza: eliminar los registros corruptos y volver a cargar
DELETE FROM Ferreteria.dbo.Detalle_Venta WHERE ID_Detalle > @MaxDetalle;
DECLARE @r INT = (SELECT MAX(ID_Detalle) FROM Ferreteria.dbo.Detalle_Venta);
DBCC CHECKIDENT ('Ferreteria.dbo.Detalle_Venta', RESEED, @r) WITH NO_INFOMSGS;
EXEC dm.usp_Cargar_DataMart;   -- debe terminar EXITOSO con 18,111 filas
GO
