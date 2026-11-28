/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 04 - Línea base
   Responsable: Gabriel Tuesta Angel Fabian
   Estado del Data Mart antes de las corridas.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @f BIGINT = (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas),
        @d DECIMAL(38,4) = (SELECT SUM(Total) FROM Ferreteria_DataMart.dm.Fact_Ventas),
        @o DECIMAL(38,4) = (SELECT SUM(Subtotal) FROM Ferreteria.dbo.Detalle_Venta);
EXEC exp.usp_Registrar 'EXP-BI-01', 'Linea base', N'Filas Fact_Ventas', @f, 'filas';
EXEC exp.usp_Registrar 'EXP-BI-01', 'Linea base', N'Importe Data Mart', @d, 'S/';
EXEC exp.usp_Registrar 'EXP-BI-01', 'Linea base', N'Importe origen', @o, 'S/';
EXEC exp.usp_Verificar_Estado;
GO
