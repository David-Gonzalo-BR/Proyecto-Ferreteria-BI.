# Scripts SQL Server – Solución BI

Ejecutar en **SQL Server Management Studio**, en este orden (abrir con **Archivo → Abrir → Archivo** y pulsar **F5**):

| Orden | Archivo | Qué hace |
|---|---|---|
| 1 | `01_Script_OLTP_Ferreteria.sql` | Crea la base transaccional **Ferreteria** (9 tablas). Clientes y empleados están anonimizados |
| 2 | `02_Script_Creacion_OLAP.sql` | Crea **Ferreteria_DataMart**, el esquema `dm`, las 5 dimensiones y `Fact_Ventas` con 6 PK y 5 FK, y hace la primera carga (se ejecuta **una sola vez**) |
| 3 | `03_Procedimiento_ETL.sql` | Crea `dm.ETL_Auditoria`, `dm.ETL_Rechazos`, la vista `dm.vw_Compras_Resumen` y el procedimiento **`dm.usp_Cargar_DataMart`** (transacción, TRY/CATCH, NOT EXISTS y reconciliación) |
| 4 | `04_Consultas_OLAP_e_Indicadores.sql` | Consultas OLAP Q1 a Q6 y los once KPI con sus valores esperados |
| 5 | `05_Prueba_Resiliencia_ETL.sql` | RUN-06: inyecta 5 registros corruptos, comprueba el RECHAZO del ETL y limpia |

Para actualizar el Data Mart después: `EXEC Ferreteria_DataMart.dm.usp_Cargar_DataMart;`

## Resultados esperados

| Control | Resultado |
|---|---|
| Tablas del modelo | 6 tablas, 6 PK y 5 FK |
| Filas | Dim_Tiempo 730 · Dim_Estado_Venta 3 · Dim_Producto 1,948 · Dim_Cliente 4,386 · Dim_Empleado 9 · Fact_Ventas 18,111 |
| Reconciliación | S/ 1,624,689.27 en origen y destino · diferencia 0.00 |
| Ventas por estado | Pagado 5,401 (S/ 1,466,195.89) · Pendiente 359 (S/ 104,679.19) · Anulado 199 (S/ 53,814.19) |
| Estado del ETL | EXITOSO |
