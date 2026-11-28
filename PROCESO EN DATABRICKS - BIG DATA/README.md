# Proceso en Databricks – Solución Big Data

Procesamiento por lotes de 6 archivos CSV exportados desde SQL Server, con **Apache Spark (PySpark)** en **Databricks Free Edition** (cómputo serverless). Los resultados se guardan en tablas **Delta** del esquema **`workspace.ferreteria_simple`** y se visualizan en dashboards de Databricks.

👉 Guía clic por clic: [`GUIA_PASO_A_PASO.md`](GUIA_PASO_A_PASO.md) · Documentación técnica (5.3): [`IMPLEMENTACION_BIG_DATA.md`](IMPLEMENTACION_BIG_DATA.md)

## Contenido

| Archivo / carpeta | Contenido |
|---|---|
| `BigData_Ferreteria_Databricks.ipynb` | Notebook completo (ingesta, EDA, limpieza, integración, KPI, conciliación, persistencia y rendimiento) |
| `datasets/` | 6 CSV desidentificados (27,018 registros) – **dataset original** |
| `tablas_delta_resultados/` | Tablas Delta exportadas en CSV – **dataset procesado** |
| `consultas_ferreteria_simple.sql` | Consultas Spark SQL de indicadores, calidad, integración, rendimiento e historial Delta |
| `job_config.json` | Configuración del Job de Databricks (1 reintento, notificación por correo, programación semanal en pausa) |
| `capturas/` | Capturas de cada etapa del notebook y de los dashboards |

## Datos (Tabla 18 del informe)

| Archivo | Filas | Columnas |
|---|---:|---|
| Ventas.csv | 5,959 | ID_Venta, Fecha_Venta, Total, Estado |
| Detalle_Venta.csv | 18,111 | ID_Detalle, ID_Venta, ID_Producto, Cantidad, Precio_Unitario, Subtotal |
| Compras.csv | 264 | ID_Compra, Fecha_Compra, Total |
| Detalle_Compra.csv | 722 | ID_Detalle, ID_Compra, ID_Producto, Cantidad, Subtotal |
| Productos.csv | 1,948 | ID_Producto, Nombre_Producto, ID_Categoria, Precio_Unitario, Stock |
| Categorias.csv | 14 | ID_Categoria, Nombre_Categoria |
| **Total** | **27,018** | |

## Etapas del notebook

| Sección | Etapa (apartado del informe) | Funciones principales |
|---|---|---|
| 1 | Configuración: volumen `workspace.ferreteria_bd.ferreteria` y esquema `workspace.ferreteria_simple` | `CREATE SCHEMA`, `CREATE VOLUME` |
| 2 | Extracción e ingesta (3.5.3.1) | `spark.read.csv` (sep `;`, UTF-8), limpieza de BOM |
| 3 | EDA (3.5.3.2) | `count`, `printSchema`, `describe`, `groupBy`, nulos, claves y nombres repetidos |
| 4 | Limpieza y transformación (3.5.3.3) | `try_cast`, `trim`, `initcap`, `regexp_replace`, `withColumnRenamed`, `na.drop`, reglas de calidad, rechazos, integridad e importes |
| 5 | Integración e indicadores (3.5.3.4) | `join`, `filter`, `trunc`, `groupBy`, `Window` (saldo acumulado), once KPI |
| 6 | Conciliación con Power BI (3.5.5.1) | Diferencia por indicador |
| 7 | Persistencia, particionamiento y distribución (3.5.3.5) | `saveAsTable` en Delta con `overwrite` (15 tablas); `ventas_detalle` con `partitionBy("Estado")`; `DESCRIBE DETAIL`, `repartition` y `spark_partition_id` |
| 8 | Rendimiento N1, N2, N3 (3.5.4.1 y 3.5.5.4) | Replicación con clave `ID + Replica`, 1 calentamiento + 3 mediciones |

## Tablas Delta (Tabla 21 del informe)

`ventas` · `detalle_venta` · `compras` · `detalle_compra` · `productos` · `categorias` · `ventas_detalle` · `rechazos` · `calidad_datos` · `kpi_financiero_mensual` · `ventas_estado` · `ventas_categoria` · `stock_categoria` · `top_productos` · `kpi_resumen` (+ `rendimiento_escalabilidad`).

## Resultados

| Control | Resultado |
|---|---|
| Registros procesados | 27,018 de 27,018 · 0 rechazos |
| Integración | 18,111 líneas · 0 huérfanos |
| Nombres de producto repetidos | 105 nombres en 217 productos (se conservan: ID distintos) |
| Conciliación con Power BI | 11 de 11 KPI con diferencia 0.00 |
| Balance referencial | S/ 551,954.60 · déficit S/ 181,520.97 en octubre 2025 |

| Escenario | Factor | Registros | Mín. (s) | Máx. (s) | Prom. (s) | Validación |
|---|---:|---:|---:|---:|---:|---|
| N1 | 1× | 18,833 | 1.257 | 1.371 | 1.308 | Correcto |
| N2 | 10× | 188,330 | 0.987 | 1.564 | 1.180 | Correcto |
| N3 | 100× | 1,883,300 | 1.041 | 1.083 | 1.060 | Correcto |

## Orquestación (Job)

1. **Jobs & Pipelines → Create → Job** → nombre `Proceso_BigData_Ferreteria`.
2. Tarea `proceso_bigdata`: **Type** Notebook · **Path** `BigData_Ferreteria_Databricks` · **Compute** Serverless.
3. **Retries** 1 · **Notifications** correo del responsable (éxito y fallo).
4. **Run now** → revisar en **Runs**.

`job_config.json` contiene la misma configuración (reemplazar `CORREO_DEL_USUARIO`).

## Seguridad

Los CSV no contienen nombres, documentos, direcciones ni teléfonos. El notebook no contiene contraseñas ni tokens.
