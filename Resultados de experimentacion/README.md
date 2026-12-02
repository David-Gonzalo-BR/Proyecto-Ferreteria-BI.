# Experimentación

Cada integrante realiza un experimento de Business Intelligence y uno de Big Data (sección 4.5 del informe).

## Pregunta experimental

¿En qué medida las soluciones BI y Big Data permiten obtener indicadores financieros y comerciales consistentes, mejorar el acceso a la información y procesar volúmenes crecientes de datos para apoyar la evaluación de posibles necesidades de financiamiento?

## Hipótesis

| Código | Hipótesis |
|---|---|
| H1 | Los indicadores de ambas soluciones coinciden con los valores de referencia del origen |
| H2 | La solución BI obtiene tiempos de respuesta inferiores a cinco segundos en N1 |
| H3 | La transformación en Databricks procesa N1 en menos de 60 segundos, sin considerar el inicio del entorno |
| H4 | Ambas soluciones procesan N1, N2 y N3 manteniendo la consistencia de los resultados |
| H5 | La ejecución repetida de los procesos de carga no genera duplicados ni diferencias monetarias |
| H6 | Las reglas de calidad y los mecanismos de recuperación detectan inconsistencias y recuperan un estado válido |

## Escenarios de volumen

| Escenario | Factor | Ventas | Detalles de venta | Detalles de compra | Detalles totales |
|---|---:|---:|---:|---:|---:|
| N1 | 1× | 5,959 | 18,111 | 722 | 18,833 |
| N2 | 10× | 59,590 | 181,110 | 7,220 | 188,330 |
| N3 | 100× | 595,900 | 1,811,100 | 72,200 | 1,883,300 |

Los datos sintéticos se generan por replicación determinista (clave `ID original + réplica`) en bases o esquemas de prueba independientes; nunca se mezclan con los datos originales.

## Configuraciones

| Código | Configuración |
|---|---|
| C1 | Modelo transaccional `Ferreteria.dbo` (SQL Server) |
| C2 | Modelo estrella `Ferreteria_DataMart.dm` (SQL Server) |
| C3 | Databricks Free Edition, cómputo serverless, `workspace.ferreteria_simple` |

## Matriz de experimentos (Tabla 47)

| Código | Integrante | Experimento | Hipótesis | Escenario | Archivos |
|---|---|---|---|---|---|
| EXP-BI-01 | Gabriel Tuesta | Idempotencia del proceso ETL | H5 | N1 | [Carpeta](../Experimentacion%20-%20Gabriel%20Tuesta/BI/) · [Ficha](../Experimentacion%20-%20Gabriel%20Tuesta/BI/README.md) |
| EXP-BD-01 | Gabriel Tuesta | Recuperación de tablas Delta | H6 | N1, copia de prueba | [Carpeta](../Experimentacion%20-%20Gabriel%20Tuesta/BigData/) · [Ficha](../Experimentacion%20-%20Gabriel%20Tuesta/BigData/README.md) |
| EXP-BI-02 | David Bonifacio | Exactitud y rendimiento de indicadores en Power BI | H1 y H2 | N1 | [Carpeta](../Experimentacion%20-%20David%20Bonifacio/BI/) · [Ficha](../Experimentacion%20-%20David%20Bonifacio/BI/README.md) |
| EXP-BD-02 | David Bonifacio | Conciliación de indicadores en Databricks | H1 | N1 | [Carpeta](../Experimentacion%20-%20David%20Bonifacio/BigData/) · [Ficha](../Experimentacion%20-%20David%20Bonifacio/BigData/README.md) |
| EXP-BI-03 | Oscar Príncipe | Validación de calidad e integridad del datamart | H1 y H6 | N1 | [Carpeta](../Experimentacion%20-%20Oscar%20Principe/BI/) · [Ficha](../Experimentacion%20-%20Oscar%20Principe/BI/README.md) |
| EXP-BD-03 | Oscar Príncipe | Detección de inconsistencias mediante PySpark | H6 | N1 | [Carpeta](../Experimentacion%20-%20Oscar%20Principe/BigData/) · [Ficha](../Experimentacion%20-%20Oscar%20Principe/BigData/README.md) |
| EXP-BI-04 | Esperanza Portugal | Comparación del rendimiento OLTP y datamart | H2 | N1, C1 y C2 | [Carpeta](../Experimentacion%20-%20Esperanza%20Portugal/BI/) · [Ficha](../Experimentacion%20-%20Esperanza%20Portugal/BI/README.md) |
| EXP-BD-04 | Esperanza Portugal | Escalabilidad del procesamiento mediante Apache Spark | H3 y H4 | N1, N2 y N3 | [Carpeta](../Experimentacion%20-%20Esperanza%20Portugal/BigData/) · [Ficha](../Experimentacion%20-%20Esperanza%20Portugal/BigData/README.md) |
| EXP-BI-05 | Segundo Mas | Escalabilidad del modelo dimensional | H4 | N1, N2 y N3 | [Carpeta](../Experimentacion%20-%20Segundo%20Mas/BI/) · [Ficha](../Experimentacion%20-%20Segundo%20Mas/BI/README.md) |
| EXP-BD-05 | Segundo Mas | Rendimiento e idempotencia de la transformación y persistencia | H3 y H5 | N1 | [Carpeta](../Experimentacion%20-%20Segundo%20Mas/BigData/) · [Ficha](../Experimentacion%20-%20Segundo%20Mas/BigData/README.md) |

## Cómo se ejecuta cada experimento

- **BI (SQL Server):** scripts `00_utilidades` → `09_limpieza`. Las métricas quedan en la base `Ferreteria_Experimentos` (`exp.Entorno`, `exp.Metricas`).
- **Big Data (Databricks):** notebooks `00_utilidades` → `04_limpieza`. Las métricas quedan en `workspace.experimentos.metricas`.
- Pruebas de rendimiento: 1 ejecución de calentamiento y al menos 3 mediciones; se conservan tiempos individuales, mínimos, máximos y promedios.
- El paso de validación muestra **Resultado = CUMPLE / NO CUMPLE**.

## Archivos de esta carpeta

| Archivo | Contenido |
|---|---|
| [`registro_ejecuciones.md`](registro_ejecuciones.md) | RUN-01 a RUN-06 (6.2) y tabla consolidada (6.3) |
| [`resultados/rendimiento_bigdata_N1_N2_N3.csv`](resultados/rendimiento_bigdata_N1_N2_N3.csv) | Tiempos del cálculo financiero en Databricks (Tabla 24) |
| [`resultados/hoja_seguimiento_metricas.csv`](resultados/hoja_seguimiento_metricas.csv) | Hoja de seguimiento para registrar cada medición |
