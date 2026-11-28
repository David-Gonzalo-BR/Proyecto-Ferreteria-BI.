/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 06 - Validación
   Responsable: Portugal Goycochea Esperanza Jasmine
   Criterio: C2 menor a 5 s en N1 y resultados equivalentes (mismos grupos y misma suma) en C1 y C2.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
;WITH R AS (
    SELECT Consulta,
           MAX(CASE WHEN Configuracion = 'C1' THEN Grupos END) AS Grupos_C1, MAX(CASE WHEN Configuracion = 'C2' THEN Grupos END) AS Grupos_C2,
           MAX(CASE WHEN Configuracion = 'C1' THEN Suma END) AS Suma_C1,     MAX(CASE WHEN Configuracion = 'C2' THEN Suma END) AS Suma_C2,
           MAX(CASE WHEN Configuracion = 'C2' THEN Duracion_ms END) AS C2_max_ms
    FROM exp.BI04_Tiempos WHERE Repeticion > 0 GROUP BY Consulta)
SELECT Consulta, Grupos_C1, Grupos_C2, Suma_C1, Suma_C2, Suma_C2 - Suma_C1 AS Diferencia, C2_max_ms,
       CASE WHEN Grupos_C1 = Grupos_C2 AND Suma_C1 = Suma_C2 AND C2_max_ms < 5000 THEN 'Conforme' ELSE 'Revisar' END AS Estado
INTO #V FROM R;
SELECT * FROM #V ORDER BY Consulta;
DECLARE @ok BIT = CASE WHEN NOT EXISTS (SELECT 1 FROM #V WHERE Estado <> 'Conforme') AND (SELECT COUNT(*) FROM #V) = 6 THEN 1 ELSE 0 END;
EXEC exp.usp_Registrar 'EXP-BI-04', 'Validacion', N'Cumple criterio', @ok, '1=si';
SELECT CASE WHEN @ok = 1 THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS Resultado_EXP_BI_04;
GO
