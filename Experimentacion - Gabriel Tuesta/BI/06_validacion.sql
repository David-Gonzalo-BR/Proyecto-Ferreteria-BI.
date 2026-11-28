/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 06 - Validación
   Responsable: Gabriel Tuesta Angel Fabian
   Criterio: 3 corridas EXITOSO con 18,111 filas, 0 duplicados y diferencia 0.00.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @ok BIT = CASE WHEN (SELECT COUNT(*) FROM exp.BI01_Corridas) = 3
                        AND (SELECT MIN(Filas_Fact) FROM exp.BI01_Corridas) = 18111
                        AND (SELECT MAX(Filas_Fact) FROM exp.BI01_Corridas) = 18111
                        AND (SELECT MAX(Claves_Duplicadas) FROM exp.BI01_Corridas) = 0
                        AND (SELECT MAX(ABS(Diferencia)) FROM exp.BI01_Corridas) = 0
                        AND NOT EXISTS (SELECT 1 FROM exp.BI01_Corridas WHERE Estado_ETL <> 'EXITOSO')
                       THEN 1 ELSE 0 END;
EXEC exp.usp_Registrar 'EXP-BI-01', 'Validacion', N'Cumple criterio', @ok, '1=si';
SELECT Corrida, Estado_ETL, Filas_Fact, Claves_Duplicadas, Diferencia,
       CASE WHEN Filas_Fact = 18111 AND Claves_Duplicadas = 0 AND Diferencia = 0 THEN 'Conforme' ELSE 'Revisar' END AS Estado
FROM exp.BI01_Corridas ORDER BY Corrida;
SELECT CASE WHEN @ok = 1 THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_EXP_BI_01;
GO
