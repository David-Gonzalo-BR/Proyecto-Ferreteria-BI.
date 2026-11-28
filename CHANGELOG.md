# Historial de cambios

## v1.0 – Versión final (noviembre 2026)

- Solución BI: base Ferreteria anonimizada, Data Mart `dm` con `Fact_Ventas` y 5 dimensiones, procedimiento `dm.usp_Cargar_DataMart` con auditoría, rechazos y reconciliación, consultas OLAP Q1 a Q6 y los once KPI.
- Solución Big Data: notebook de Databricks con ingesta, EDA, limpieza, integración, KPI, conciliación con Power BI, 15 tablas Delta en `workspace.ferreteria_simple` y prueba de rendimiento N1, N2 y N3.
- Diez experimentos individuales (uno BI y uno Big Data por integrante) con scripts y notebooks por pasos.
- Registro de ejecuciones RUN-01 a RUN-06, tabla consolidada, evidencias E-01 a E-16 y procedimiento de replicación.

## Retroalimentación aplicada (sección 5.5)

| Fecha | Observación | Acción o decisión | Evidencia antes y después | Responsables |
|---|---|---|---|---|
| 19/10/2026 | El Data Mart se enfocaba en ventas y bastaba una tabla de hechos | Se conservó `Fact_Ventas`, se retiraron `Fact_Compras` y `Dim_Proveedor` y se incorporó `Dim_Estado_Venta`. Antes: 7 tablas. Después: 6 tablas, 6 PK y 5 FK | E-12-01 · Figura 5.3 | David Bonifacio R. |
| 21/10/2026 | El filtro Top N del gráfico de productos tenía un valor fijo en "Por valor" | Se configuró "Por valor" con la suma de `Subtotal` de `Detalle_Venta` para mostrar los cinco productos con mayor importe | E-12-02 | Oscar Príncipe Altamirano y Ángel Gabriel Tuesta |
| 21/10/2026 | La tabla de indicadores hacía referencia a `Fact_Compras` en el margen por producto | Se corrigió la definición; los indicadores de compras se obtienen con `dbo.Compras` y `dbo.Detalle_Compra` | E-12-03 | Manuel Mas Checan y David Bonifacio Rosales |

## Mejora pendiente

- Dashboard financiero de Databricks: mostrar ingresos y egresos como dos series de barras agrupadas (en la versión capturada se suman en una sola serie mensual). La guía [`GUIA_PASO_A_PASO.md`](PROCESO%20EN%20DATABRICKS%20-%20BIG%20DATA/GUIA_PASO_A_PASO.md) ya indica la configuración correcta.
