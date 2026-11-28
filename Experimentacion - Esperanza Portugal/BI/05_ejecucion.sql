/* =====================================================================
   EXP-BI-04 - Comparación del rendimiento OLTP y datamart
   Paso 05 - Ejecución
   Responsable: Portugal Goycochea Esperanza Jasmine
   10 repeticiones de Q1 a Q6 en C1 y C2 desde la misma sesión.
   ===================================================================== */
USE Ferreteria_Experimentos;
GO
DECLARE @r INT = 1;
WHILE @r <= 10
BEGIN
    EXEC exp.usp_BI04_Medir @Repeticion = @r;
    SET @r += 1;
END;
SELECT Configuracion, Consulta, COUNT(*) AS Repeticiones FROM exp.BI04_Tiempos
WHERE Repeticion > 0 GROUP BY Configuracion, Consulta ORDER BY Consulta, Configuracion;
GO
