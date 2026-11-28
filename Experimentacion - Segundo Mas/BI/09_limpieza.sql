/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 09 - Limpieza
   Responsable: Mas Checan Segundo Manuel
   Elimina la base de prueba Ferreteria_Escala. Ferreteria y Ferreteria_DataMart no se modificaron.
   ===================================================================== */
USE master;
GO
IF DB_ID(N'Ferreteria_Escala') IS NOT NULL
BEGIN
    ALTER DATABASE Ferreteria_Escala SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Ferreteria_Escala;
END;
GO
USE Ferreteria_Experimentos;
GO
DROP PROCEDURE IF EXISTS exp.usp_BI05_Nivel;
GO

/* ---------- Verificación final del estado N1 ---------- */
USE Ferreteria_Experimentos;
GO
EXEC exp.usp_Verificar_Estado;   -- esperado: 18,111 filas en ambos lados y Diferencia = 0.00
GO
