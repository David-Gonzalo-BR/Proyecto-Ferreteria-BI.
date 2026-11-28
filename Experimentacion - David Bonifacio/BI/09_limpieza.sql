/* =====================================================================
   EXP-BI-02 - Exactitud y rendimiento de los indicadores
   Paso 09 - Limpieza
   Responsable: Bonifacio Rosales David Gonzalo
   Elimina los procedimientos de cálculo; los resultados quedan guardados.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DROP PROCEDURE IF EXISTS exp.usp_BI02_KPI_Origen;
DROP PROCEDURE IF EXISTS exp.usp_BI02_KPI_DataMart;
GO

/* ---------- Verificación final del estado N1 ---------- */
USE Ferreteria_Experimentos;
GO
EXEC exp.usp_Verificar_Estado;   -- esperado: 18,111 filas en ambos lados y Diferencia = 0.00
GO
