/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 02 - Respaldo
   Responsable: Portugal Goycochea Esperanza Jasmine
   Respaldo COPY_ONLY de Ferreteria y Ferreteria_DataMart antes del experimento.
   ===================================================================== */
USE master;
GO
DECLARE @dir NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(400));
DECLARE @f1 NVARCHAR(500) = @dir + N'\Ferreteria_EXP-BI-04.bak',
        @f2 NVARCHAR(500) = @dir + N'\Ferreteria_DataMart_EXP-BI-04.bak';

BACKUP DATABASE Ferreteria          TO DISK = @f1 WITH COPY_ONLY, INIT, FORMAT, CHECKSUM, NAME = N'Ferreteria antes de EXP-BI-04';
BACKUP DATABASE Ferreteria_DataMart TO DISK = @f2 WITH COPY_ONLY, INIT, FORMAT, CHECKSUM, NAME = N'Ferreteria_DataMart antes de EXP-BI-04';

RESTORE VERIFYONLY FROM DISK = @f1 WITH CHECKSUM;
RESTORE VERIFYONLY FROM DISK = @f2 WITH CHECKSUM;

SELECT TOP (2) database_name AS Base, name AS Respaldo, backup_finish_date AS Fecha,
       CAST(backup_size / 1048576.0 AS DECIMAL(10,2)) AS Tamano_MB, m.physical_device_name AS Archivo
FROM msdb.dbo.backupset b JOIN msdb.dbo.backupmediafamily m ON m.media_set_id = b.media_set_id
ORDER BY backup_finish_date DESC;
GO
