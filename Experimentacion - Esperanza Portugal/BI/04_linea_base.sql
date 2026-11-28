/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 04 - Línea base
   Responsable: Portugal Goycochea Esperanza Jasmine
   Ejecución de calentamiento (repetición 0, no entra en el análisis).
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
TRUNCATE TABLE exp.BI04_Tiempos;
EXEC exp.usp_BI04_Medir @Repeticion = 0;
SELECT * FROM exp.BI04_Tiempos ORDER BY Consulta, Configuracion;
GO
