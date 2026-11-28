/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 06 - Validación
   Responsable: Príncipe Altamirano Oscar Sebastian
   Criterio: 0 incidencias en los 12 controles.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @inc BIGINT = (SELECT SUM(Incidencias) FROM exp.BI03_Controles);
EXEC exp.usp_Registrar 'EXP-BI-03', 'Validacion', N'Incidencias totales', @inc, 'registros';
SELECT Codigo, Control, Incidencias, CASE WHEN Incidencias = 0 THEN 'Conforme' ELSE 'Revisar' END AS Estado
FROM exp.BI03_Controles ORDER BY Codigo;
SELECT @inc AS Total_Incidencias, CASE WHEN @inc = 0 AND (SELECT COUNT(*) FROM exp.BI03_Controles) = 12
       THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_EXP_BI_03;
GO
