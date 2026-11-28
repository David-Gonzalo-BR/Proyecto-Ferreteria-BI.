/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 00 - Utilidades
   Responsable: Portugal Goycochea Esperanza Jasmine
   Crea la base Ferreteria_Experimentos, el esquema exp, las tablas
   exp.Entorno y exp.Metricas y los procedimientos de apoyo.
   Se ejecuta una vez por equipo (si ya existe, no cambia nada).
   ===================================================================== */
USE master;
GO
IF DB_ID(N'Ferreteria_Experimentos') IS NULL CREATE DATABASE Ferreteria_Experimentos;
GO
USE Ferreteria_Experimentos;
GO
IF SCHEMA_ID(N'exp') IS NULL EXEC(N'CREATE SCHEMA exp');
GO
IF OBJECT_ID(N'exp.Entorno', N'U') IS NULL
CREATE TABLE exp.Entorno (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Experimento VARCHAR(12) NOT NULL,
    Responsable NVARCHAR(100) NOT NULL,
    Caracteristica NVARCHAR(60) NOT NULL,
    Valor NVARCHAR(400) NULL,
    Fecha DATETIME2(0) NOT NULL DEFAULT SYSDATETIME());
GO
IF OBJECT_ID(N'exp.Metricas', N'U') IS NULL
CREATE TABLE exp.Metricas (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Experimento VARCHAR(12) NOT NULL,
    Paso VARCHAR(30) NOT NULL,
    Escenario VARCHAR(5) NOT NULL DEFAULT 'N1',
    Configuracion VARCHAR(5) NOT NULL DEFAULT 'C2',
    Repeticion INT NOT NULL DEFAULT 1,
    Metrica NVARCHAR(80) NOT NULL,
    Valor DECIMAL(38,4) NULL,
    Unidad VARCHAR(20) NULL,
    Fecha DATETIME2(0) NOT NULL DEFAULT SYSDATETIME());
GO

-- Registra una métrica del experimento
CREATE OR ALTER PROCEDURE exp.usp_Registrar
    @Experimento VARCHAR(12), @Paso VARCHAR(30), @Metrica NVARCHAR(80), @Valor DECIMAL(38,4),
    @Unidad VARCHAR(20), @Escenario VARCHAR(5) = 'N1', @Configuracion VARCHAR(5) = 'C2', @Repeticion INT = 1
AS
    INSERT INTO exp.Metricas (Experimento, Paso, Escenario, Configuracion, Repeticion, Metrica, Valor, Unidad)
    VALUES (@Experimento, @Paso, @Escenario, @Configuracion, @Repeticion, @Metrica, @Valor, @Unidad);
GO

-- Estado del Data Mart frente al origen (N1 esperado: 18,111 filas y diferencia 0.00)
CREATE OR ALTER PROCEDURE exp.usp_Verificar_Estado
AS
    SELECT (SELECT COUNT_BIG(*) FROM Ferreteria.dbo.Detalle_Venta)       AS Filas_Origen,
           (SELECT COUNT_BIG(*) FROM Ferreteria_DataMart.dm.Fact_Ventas) AS Filas_DataMart,
           (SELECT SUM(Subtotal) FROM Ferreteria.dbo.Detalle_Venta)       AS Importe_Origen,
           (SELECT SUM(Total) FROM Ferreteria_DataMart.dm.Fact_Ventas)    AS Importe_DataMart,
           (SELECT SUM(Total) FROM Ferreteria_DataMart.dm.Fact_Ventas)
         - (SELECT SUM(Subtotal) FROM Ferreteria.dbo.Detalle_Venta)       AS Diferencia;
GO

SELECT N'Utilidades creadas en Ferreteria_Experimentos' AS Estado;
GO
