/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 09 - Limpieza
   Responsable: Portugal Goycochea Esperanza Jasmine
   Elimina el procedimiento de medición. Solo hubo lecturas; los resultados se conservan.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DROP PROCEDURE IF EXISTS exp.usp_BI04_Medir;
GO

/* ---------- Verificación final del estado N1 ---------- */
USE Ferreteria_Experimentos;
GO
EXEC exp.usp_Verificar_Estado;   -- esperado: 18,111 filas en ambos lados y Diferencia = 0.00
GO
