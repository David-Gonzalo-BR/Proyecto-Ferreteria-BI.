/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 07 - Análisis
   Responsable: Portugal Goycochea Esperanza Jasmine
   Promedio, mínimo, máximo y desviación por consulta y configuración (repeticiones 1 a 10).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
;WITH S AS (
    SELECT Consulta, Configuracion, COUNT(*) AS Repeticiones,
           AVG(CAST(Duracion_ms AS DECIMAL(18,2))) AS Promedio_ms, MIN(Duracion_ms) AS Minimo_ms, MAX(Duracion_ms) AS Maximo_ms,
           CAST(STDEV(Duracion_ms) AS DECIMAL(18,2)) AS Desv_ms
    FROM exp.BI04_Tiempos WHERE Repeticion > 0 GROUP BY Consulta, Configuracion)
SELECT s.*, CAST(s.Promedio_ms / NULLIF(c1.Promedio_ms, 0) AS DECIMAL(10,2)) AS Relacion_vs_C1
FROM S s JOIN S c1 ON c1.Consulta = s.Consulta AND c1.Configuracion = 'C1'
ORDER BY s.Consulta, s.Configuracion;

INSERT INTO exp.Metricas (Experimento, Paso, Configuracion, Metrica, Valor, Unidad)
SELECT 'EXP-BI-04', 'Analisis', Configuracion, N'Promedio ' + Consulta, AVG(CAST(Duracion_ms AS DECIMAL(18,2))), 'ms'
FROM exp.BI04_Tiempos WHERE Repeticion > 0 GROUP BY Configuracion, Consulta;
GO
