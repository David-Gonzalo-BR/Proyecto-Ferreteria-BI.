/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 01 - Registro del entorno
   Responsable: Portugal Goycochea Esperanza Jasmine
   Registra el entorno de ejecución (Tabla 41 del informe).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @Exp VARCHAR(12) = 'EXP-BI-04', @Resp NVARCHAR(100) = N'Portugal Goycochea Esperanza Jasmine';
DELETE FROM exp.Entorno WHERE Experimento = @Exp;

INSERT INTO exp.Entorno (Experimento, Responsable, Caracteristica, Valor)
SELECT @Exp, @Resp, N'Servidor', CAST(SERVERPROPERTY('MachineName') AS NVARCHAR(400))
UNION ALL SELECT @Exp, @Resp, N'Versión SQL Server', CAST(SERVERPROPERTY('ProductVersion') AS NVARCHAR(100)) + N' ' + CAST(SERVERPROPERTY('Edition') AS NVARCHAR(200))
UNION ALL SELECT @Exp, @Resp, N'Nivel de actualización', CAST(SERVERPROPERTY('ProductLevel') AS NVARCHAR(100))
UNION ALL SELECT @Exp, @Resp, N'Sistema operativo', host_distribution + N' ' + host_release FROM sys.dm_os_host_info
UNION ALL SELECT @Exp, @Resp, N'Procesadores lógicos', CAST(cpu_count AS NVARCHAR(20)) FROM sys.dm_os_sys_info
UNION ALL SELECT @Exp, @Resp, N'Memoria física (MB)', CAST(physical_memory_kb / 1024 AS NVARCHAR(20)) FROM sys.dm_os_sys_info
UNION ALL SELECT @Exp, @Resp, N'Memoria máxima SQL (MB)', CAST(value_in_use AS NVARCHAR(20)) FROM sys.configurations WHERE name = 'max server memory (MB)'
UNION ALL SELECT @Exp, @Resp, N'Tamaño Ferreteria (MB)', CAST(SUM(size) * 8 / 1024 AS NVARCHAR(20)) FROM sys.master_files WHERE database_id = DB_ID(N'Ferreteria')
UNION ALL SELECT @Exp, @Resp, N'Tamaño Ferreteria_DataMart (MB)', CAST(SUM(size) * 8 / 1024 AS NVARCHAR(20)) FROM sys.master_files WHERE database_id = DB_ID(N'Ferreteria_DataMart')
UNION ALL SELECT @Exp, @Resp, N'Fecha de ejecución', CONVERT(NVARCHAR(30), SYSDATETIME(), 120);

SELECT Caracteristica, Valor FROM exp.Entorno WHERE Experimento = @Exp ORDER BY ID;
GO
