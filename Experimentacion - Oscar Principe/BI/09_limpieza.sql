/* =====================================================================
   EXP-BI-03 - Calidad e integridad del Data Mart
   Paso 09 - Limpieza
   Responsable: Príncipe Altamirano Oscar Sebastian
   El experimento solo lee el Data Mart; se confirma el estado final N1.
   ===================================================================== */

/* ---------- Verificación final del estado N1 ---------- */
USE Ferreteria_Experimentos;
GO
EXEC exp.usp_Verificar_Estado;   -- esperado: 18,111 filas en ambos lados y Diferencia = 0.00
GO
