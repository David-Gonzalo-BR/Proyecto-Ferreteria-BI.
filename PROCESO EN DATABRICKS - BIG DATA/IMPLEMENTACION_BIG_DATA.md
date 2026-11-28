# 5.3 Implementación de la solución Big Data

La solución Big Data se implementó en **Databricks Free Edition** con cómputo **serverless**, utilizando **Apache Spark (PySpark)** como motor de procesamiento, **Unity Catalog** para organizar archivos y tablas, y **Delta Lake** para el almacenamiento. Todo el procesamiento se ejecuta en el notebook `BigData_Ferreteria_Databricks.ipynb`, publicado en la carpeta `PROCESO EN DATABRICKS - BIG DATA` del repositorio https://github.com/David-Gonzalo-BR/Proyecto-Ferreteria-BI (versión v1.0).

**Componentes de la implementación**

| Componente | Implementación | Archivo en el repositorio |
|---|---|---|
| Notebook ejecutable | Ingesta, EDA, limpieza, integración, KPI, conciliación, persistencia, particionamiento y rendimiento | `BigData_Ferreteria_Databricks.ipynb` |
| Datos de entrada | 6 archivos CSV desidentificados (27,018 registros) | `datasets/` |
| Consultas | Spark SQL sobre las tablas Delta | `consultas_ferreteria_simple.sql` |
| Configuración de orquestación | Job de Databricks | `job_config.json` |
| Resultados | Tablas Delta exportadas en CSV | `tablas_delta_resultados/` |
| Evidencias | Capturas de cada etapa | `capturas/` y `Evidencias/E-08`, `E-10`, `E-14` |

## 5.3.1 Ingesta

Los datos se extrajeron de SQL Server mediante consultas T-SQL y se exportaron en seis archivos CSV (separador punto y coma, codificación UTF-8), sin nombres, documentos, direcciones ni teléfonos. Los archivos se cargaron en el volumen de Unity Catalog `/Volumes/workspace/ferreteria_bd/ferreteria/`.

**Comandos de preparación del entorno**

```python
spark.sql("CREATE SCHEMA IF NOT EXISTS workspace.ferreteria_bd")
spark.sql("CREATE VOLUME IF NOT EXISTS workspace.ferreteria_bd.ferreteria")
spark.sql("CREATE SCHEMA IF NOT EXISTS workspace.ferreteria_simple")
```

**Carga de los archivos**: Catalog → workspace → ferreteria_bd → Volumes → ferreteria → *Upload to this volume*.

**Lectura en DataFrames**

```python
ruta = "/Volumes/workspace/ferreteria_bd/ferreteria/"
archivos = ["Ventas", "Detalle_Venta", "Compras", "Detalle_Compra", "Productos", "Categorias"]
datos = {}
for nombre in archivos:
    df = (spark.read.option("header", True).option("sep", ";")
          .option("encoding", "UTF-8").option("inferSchema", False)
          .csv(ruta + nombre + ".csv"))
    datos[nombre] = df.toDF(*[c.replace("\ufeff", "").strip() for c in df.columns])
```

| Archivo | Registros leídos |
|---|---:|
| Ventas.csv | 5,959 |
| Detalle_Venta.csv | 18,111 |
| Compras.csv | 264 |
| Detalle_Compra.csv | 722 |
| Productos.csv | 1,948 |
| Categorias.csv | 14 |
| **Total** | **27,018** |

![](capturas/01_archivos_csv_volumen.png){width=8cm}

*Figura 5.14. Archivos CSV cargados en el volumen de Unity Catalog. Fuente: elaboración propia. Evidencia: E-01.*

![](capturas/04_conteo_registros.png){width=8cm}

*Figura 5.15. Conteo de registros leídos por archivo. Fuente: elaboración propia. Evidencia: E-08.*

## 5.3.2 Almacenamiento

Los DataFrames procesados se almacenan como **tablas Delta** administradas en el esquema `workspace.ferreteria_simple`, mediante `saveAsTable()` y la modalidad `overwrite`, que reemplaza la versión anterior en cada ejecución y evita la acumulación de duplicados (idempotencia). Delta Lake conserva el historial de versiones de cada tabla, lo que permite auditar y recuperar estados anteriores.

```python
for nombre, df in tablas.items():
    escritura = df.write.format("delta").mode("overwrite").option("overwriteSchema", "true")
    if nombre in PARTICIONES:
        escritura = escritura.partitionBy(PARTICIONES[nombre])
    escritura.saveAsTable("workspace.ferreteria_simple." + nombre)
```

| Tipo | Tablas Delta |
|---|---|
| Datos limpios | `ventas`, `detalle_venta`, `compras`, `detalle_compra`, `productos`, `categorias` |
| Integración | `ventas_detalle` |
| Calidad | `rechazos`, `calidad_datos` |
| Indicadores | `kpi_financiero_mensual`, `ventas_estado`, `ventas_categoria`, `stock_categoria`, `top_productos`, `kpi_resumen` |
| Rendimiento | `rendimiento_escalabilidad` |

![](capturas/28_show_tables.png){width=8cm}

*Figura 5.16. Tablas Delta creadas en `workspace.ferreteria_simple`. Fuente: elaboración propia. Evidencia: E-08.*

## 5.3.3 Procesamiento

El procesamiento se realiza por lotes con PySpark sobre DataFrames distribuidos, en cuatro etapas:

| Etapa | Operaciones PySpark | Resultado |
|---|---|---|
| Análisis exploratorio | `count()`, `printSchema()`, `describe()`, `groupBy().agg()`, perfil de nulos, vacíos y claves repetidas | 27,018 registros sin nulos ni claves repetidas; 105 nombres de producto repetidos en 217 productos; importe promedio de venta S/ 272.64 |
| Limpieza y transformación | `try_cast()`, `trim()`, `initcap()`, `regexp_replace()`, `withColumnRenamed()`, `na.drop()`, reglas de calidad con motivo de rechazo | 27,018 registros conservados y 0 rechazos |
| Validación | `join(..., "left_anti")` para integridad referencial y cuadre cabecera-detalle; `assert` | 0 incidencias en las 7 reglas |
| Integración e indicadores | `join()`, `filter()`, `trunc()`, `groupBy()`, `Window` (saldo acumulado), `crossJoin()` | 18,111 líneas integradas sin huérfanos y los once KPI |

**Ejemplo: regla de calidad y cálculo del balance mensual**

```python
detalle_venta, r3 = validar(detalle_venta, "Detalle_Venta", "ID_Detalle", [
    (F.col("Cantidad").isNull() | (F.col("Cantidad") <= 0), "Cantidad inválida"),
    (F.abs(F.round(F.col("Cantidad") * F.col("Precio_Unitario"), 2) - F.col("Subtotal")) > 0.01,
     "Subtotal no coincide")])

ventana = Window.orderBy("Periodo").rowsBetween(Window.unboundedPreceding, Window.currentRow)
df_balance = (df_periodos.join(df_ingresos, "Periodo", "left").join(df_egresos, "Periodo", "left")
              .na.fill(0, subset=["Ingresos", "Egresos"])
              .withColumn("Balance", F.col("Ingresos") - F.col("Egresos"))
              .withColumn("Deficit", F.greatest(F.lit(0), -F.col("Balance")))
              .withColumn("Saldo_Acumulado", F.sum("Balance").over(ventana)))
```

Los ingresos referenciales corresponden a las ventas pagadas y los egresos a las compras registradas; ambos se agrupan por mes de manera independiente antes de unirse, para no duplicar importes. Se obtuvo un balance referencial de S/ 551,954.60 y un déficit de S/ 181,520.97 en octubre de 2025.

![](capturas/13_calidad_antes_despues.png){width=8cm}

*Figura 5.17. Calidad de los datos antes y después del procesamiento. Fuente: elaboración propia. Evidencia: E-02.*

![](capturas/22_balance_deficit_saldo.png){width=15cm}

*Figura 5.18. Balance mensual, déficit y saldo acumulado calculados con PySpark. Fuente: elaboración propia. Evidencia: E-08.*

## 5.3.4 Particionamiento y distribución

Spark divide cada DataFrame en **particiones** que se procesan en paralelo en el cómputo serverless. La tabla de mayor volumen, `ventas_detalle`, se almacena **particionada por `Estado`** (Pagado, Pendiente, Anulado): las consultas que filtran por estado, como el cálculo de ingresos (ventas pagadas), leen solo la partición necesaria (*partition pruning*).

```python
PARTICIONES = {"ventas_detalle": "Estado"}

# Verificación de la partición física
display(spark.sql("DESCRIBE DETAIL workspace.ferreteria_simple.ventas_detalle")
        .select("name", "format", "partitionColumns", "numFiles", "sizeInBytes"))

# Distribución de filas entre particiones de Spark
distribuido = df_ventas_procesadas.repartition(4, "Estado")
display(distribuido.groupBy(F.spark_partition_id().alias("Particion_Spark")).count())
```

Para evaluar la distribución con mayor volumen se replicaron los datos de forma controlada (clave `ID original + Replica`) en tres escenarios:

| Nivel | Volumen | Detalles de venta | Detalles de compra | Total de detalles |
|---|---|---:|---:|---:|
| N1 | 1× | 18,111 | 722 | 18,833 |
| N2 | 10× | 181,110 | 7,220 | 188,330 |
| N3 | 100× | 1,811,100 | 72,200 | 1,883,300 |

```python
def calculo_financiero(factor):
    replicas = spark.range(factor).withColumnRenamed("id", "Replica")
    ing = (dv_pagado.crossJoin(replicas).withColumn("Periodo", F.trunc("Fecha_Venta", "month"))
           .groupBy("Periodo").agg(F.sum("Subtotal").alias("Ingresos")))
    ...
```

| Escenario | Registros | Mín. (s) | Máx. (s) | Prom. (s) | Validación |
|---|---:|---:|---:|---:|---|
| N1 | 18,833 | 1.257 | 1.371 | 1.308 | Correcto |
| N2 | 188,330 | 0.987 | 1.564 | 1.180 | Correcto |
| N3 | 1,883,300 | 1.041 | 1.083 | 1.060 | Correcto |

El tiempo se mantuvo estable aunque el volumen creció 100 veces, porque Spark distribuye el trabajo entre particiones. La reducción observada no demuestra que más volumen mejore el rendimiento: el calentamiento, la caché y las optimizaciones del motor influyen en las mediciones.

![](capturas/34_rendimiento_N1_N2_N3.png){width=15cm}

*Figura 5.19. Rendimiento del cálculo financiero en N1, N2 y N3. Fuente: elaboración propia. Evidencia: E-09.*

## 5.3.5 Consultas

Los resultados se consultan con **Spark SQL** desde una celda `%sql` o el **SQL Editor** de Databricks. El archivo `consultas_ferreteria_simple.sql` reúne las consultas de indicadores, calidad, integración, rendimiento e historial.

```sql
-- Indicadores financieros mensuales
SELECT Periodo, Ingresos, Egresos, Balance, Deficit, Saldo_Acumulado
FROM workspace.ferreteria_simple.kpi_financiero_mensual ORDER BY Periodo;

-- Meses con posible necesidad de financiamiento
SELECT Periodo, Deficit FROM workspace.ferreteria_simple.kpi_financiero_mensual WHERE Deficit > 0;

-- Top 10 productos
SELECT concat(Nombre_Producto, ' (ID: ', ID_Producto, ')') AS Producto, Unidades_Vendidas
FROM workspace.ferreteria_simple.top_productos ORDER BY Unidades_Vendidas DESC;
```

Los once indicadores calculados en Databricks se conciliaron con Power BI y SQL Server con diferencia 0.00.

![](capturas/29_consulta_spark_sql.png){width=15cm}

*Figura 5.20. Consulta de los indicadores financieros mediante Spark SQL. Fuente: elaboración propia. Evidencia: E-08.*

![](capturas/31_conciliacion_kpi.png){width=15cm}

*Figura 5.21. Conciliación de los once KPI entre Power BI y Databricks. Fuente: elaboración propia. Evidencia: E-08.*

## 5.3.6 Orquestación

La ejecución se automatiza con un **Job de Databricks** que corre el notebook completo en cómputo serverless. La configuración se encuentra en `job_config.json`:

```json
{
  "name": "Proceso_BigData_Ferreteria",
  "tasks": [{
    "task_key": "proceso_bigdata",
    "notebook_task": {
      "notebook_path": "/Workspace/Users/CORREO_DEL_USUARIO/BigData_Ferreteria_Databricks",
      "source": "WORKSPACE" },
    "max_retries": 1,
    "min_retry_interval_millis": 60000,
    "timeout_seconds": 3600 }],
  "email_notifications": { "on_success": ["CORREO_DEL_USUARIO"], "on_failure": ["CORREO_DEL_USUARIO"] },
  "schedule": { "quartz_cron_expression": "0 0 6 ? * MON", "timezone_id": "America/Lima", "pause_status": "PAUSED" }
}
```

**Creación del Job**: Jobs & Pipelines → Create → Job → tarea `proceso_bigdata` (Notebook, ruta del notebook, Serverless) → Retries = 1 → Notifications con el correo del responsable → Run now. La programación semanal (lunes 6:00, hora de Lima) queda en pausa y se activa cuando se requiera la actualización periódica.

## 5.3.7 Monitoreo

| Mecanismo | Qué controla | Cómo se consulta |
|---|---|---|
| Ejecuciones del Job | Estado (Succeeded/Failed), duración y salida de cada celda | Jobs & Pipelines → Runs |
| `calidad_datos` | Registros antes y después, rechazos, nulos y claves repetidas | `SELECT * FROM workspace.ferreteria_simple.calidad_datos` |
| `rechazos` | Registros descartados con entidad, motivo e ID de ejecución | `SELECT Entidad, Motivo, COUNT(*) ... GROUP BY Entidad, Motivo` |
| Validaciones con `assert` | Detiene la ejecución si hay rechazos, huérfanos o descuadres | Mensaje "Validación completada correctamente" |
| Conciliación | Diferencia de los once KPI frente a Power BI | Sección 6 del notebook |
| `rendimiento_escalabilidad` | Tiempos y validación por escenario | `SELECT * ... ORDER BY Factor` |
| Historial Delta | Versiones, operación y métricas de cada escritura | `DESCRIBE HISTORY workspace.ferreteria_simple.ventas` |
| Notificaciones | Correo al terminar con éxito o con error | Configuración del Job |

## 5.3.8 Evidencias

| Código | Evidencia | Ubicación en el repositorio |
|---|---|---|
| E-01 | Dataset original (6 CSV) | `PROCESO EN DATABRICKS - BIG DATA/datasets/` |
| E-02 | Perfil de calidad y dataset procesado | `tablas_delta_resultados/`, `Evidencias/E-02_Dataset_procesado_y_calidad/` |
| E-06 | Notebook ejecutable y consultas | `BigData_Ferreteria_Databricks.ipynb`, `consultas_ferreteria_simple.sql` |
| E-08 | Resultados de la solución Big Data | `Evidencias/E-08_Resultados_Big_Data/`, `capturas/` |
| E-09 | Comparación de escenarios N1, N2 y N3 | `Evidencias/E-09_Comparacion_de_escenarios/` |
| E-10 | Logs y visualizaciones | `Evidencias/E-10_Logs_capturas_visualizaciones/` |
| E-14 | Demostración funcional (dashboards) | `Evidencias/E-14_Solucion_Big_Data_demostracion/` |

![](capturas/32_dashboard_financiero.png){width=15cm}

*Figura 5.22. Dashboard financiero en Databricks. Fuente: elaboración propia. Evidencia: E-14.*

![](capturas/33_dashboard_comercial_almacen.png){width=15cm}

*Figura 5.23. Dashboard comercial y de almacén en Databricks. Fuente: elaboración propia. Evidencia: E-14.*

**Reproducción**: importar el notebook en Databricks, conectarlo a Serverless, ejecutar la celda de configuración, subir los 6 CSV al volumen y pulsar **Run all**. La guía paso a paso se encuentra en `GUIA_PASO_A_PASO.md`.
