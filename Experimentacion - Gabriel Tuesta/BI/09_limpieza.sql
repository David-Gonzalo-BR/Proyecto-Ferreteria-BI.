/* =====================================================================
   EXP-BI-01 - Idempotencia del proceso ETL
   Paso 09 - Limpieza
   Responsable: Gabriel Tuesta Angel Fabian
   El experimento no modifica el origen; se confirma el estado final N1.
   Los resultados quedan en Ferreteria_Experimentos.
   ===================================================================== */

/* ---------- Verificación final del estado N1 ---------- */
USE Ferreteria_Experimentos;
GO
EXEC exp.usp_Verificar_Estado;   -- esperado: 18,111 filas en ambos lados y Diferencia = 0.00
GO
