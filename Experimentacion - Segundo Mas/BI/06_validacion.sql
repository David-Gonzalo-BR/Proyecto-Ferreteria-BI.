/* =====================================================================
   EXP-BI-05 - Escalabilidad del modelo dimensional
   Paso 06 - Validación
   Responsable: Mas Checan Segundo Manuel
   Criterio: los tres niveles con 18,111 x factor filas cargadas y diferencia 0.00 en cada carga.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @ok BIT = CASE WHEN (SELECT COUNT(DISTINCT Factor) FROM exp.BI05_Resultados) = 3
     AND NOT EXISTS (SELECT 1 FROM exp.BI05_Resultados WHERE Filas_Cargadas <> 18111 * Factor OR Diferencia <> 0)
     THEN 1 ELSE 0 END;
EXEC exp.usp_Registrar 'EXP-BI-05', 'Validacion', N'Cumple criterio', @ok, '1=si';
SELECT Escenario, Repeticion, Ventas_Origen, Filas_Cargadas, 18111 * Factor AS Filas_esperadas, Diferencia,
       CASE WHEN Filas_Cargadas = 18111 * Factor AND Diferencia = 0 THEN 'Conforme' ELSE 'Revisar' END AS Estado
FROM exp.BI05_Resultados ORDER BY Factor, Repeticion;
SELECT CASE WHEN @ok = 1 THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_EXP_BI_05;
GO
