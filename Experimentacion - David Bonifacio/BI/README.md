# EXP-BI-02 – Exactitud y rendimiento de indicadores en Power BI

**Integrante:** Bonifacio Rosales David Gonzalo  
**Responsabilidad:** Business Intelligence  
**Solución:** Business Intelligence

| Aspecto | Detalle |
|---|---|
| Código | EXP-BI-02 |
| Nombre | Exactitud y rendimiento de indicadores en Power BI |
| Objetivo | Evaluar la exactitud de las medidas DAX y el tiempo de respuesta de los filtros |
| Hipótesis | H1 y H2 |
| Herramienta | Power BI y SQL Server |
| Escenario | N1 |
| Procedimiento | Comparar los once KPI con las consultas SQL de referencia y medir el rendimiento de las visualizaciones |
| Métricas | Diferencias monetarias, cantidades y tiempo de respuesta |
| Resultado esperado | Once KPI correctos y respuesta inferior a cinco segundos en N1 |

## Archivos del experimento

| Paso | Archivo | Qué hace |
|---|---|---|
| 00 | [`00_utilidades.sql`](00_utilidades.sql) | Crea la base Ferreteria_Experimentos, el esquema exp y los procedimientos de registro (una vez por equipo) |
| 01 | [`01_registro_entorno.sql`](01_registro_entorno.sql) | Registra servidor, versión, CPU, memoria y tamaño de las bases |
| 02 | [`02_respaldo.sql`](02_respaldo.sql) | Respaldo de Ferreteria y Ferreteria_DataMart antes de empezar |
| 03 | [`03_preparar.sql`](03_preparar.sql) | Verifica requisitos y crea las tablas y procedimientos del experimento |
| 04 | [`04_linea_base.sql`](04_linea_base.sql) | Mide el estado inicial o hace la ejecución de calentamiento |
| 05 | [`05_ejecucion.sql`](05_ejecucion.sql) | Ejecuta el experimento y registra cada repetición |
| 06 | [`06_validacion.sql`](06_validacion.sql) | Aplica el criterio de aceptación: CUMPLE / NO CUMPLE |
| 07 | [`07_analisis.sql`](07_analisis.sql) | Promedio, mínimo, máximo, desviación y comparaciones |
| 08 | [`08_evidencias.sql`](08_evidencias.sql) | Consultas para capturar las evidencias |
| 09 | [`09_limpieza.sql`](09_limpieza.sql) | Elimina los objetos de prueba y confirma 18,111 filas y diferencia 0.00 |

## Procedimiento

1. Abrir SSMS conectado a la instancia que tiene `Ferreteria` y `Ferreteria_DataMart` (cargado con `scripts/03_Procedimiento_ETL.sql`).
2. Abrir cada archivo **en orden (00 → 09)** con **Archivo → Abrir → Archivo** y pulsar **F5**.
3. Capturar los resultados de `06_validacion.sql`, `07_analisis.sql` y `08_evidencias.sql`.
4. Terminar siempre con `09_limpieza.sql`.

## Registro experimental (Tabla 50 del informe)

| Campo | Información |
|---|---|
| Fecha | Por completar |
| Dataset | N1 |
| Configuración | Por completar (hardware, software y versión del código: v1.0) |
| Repeticiones | Por completar |
| Resultado obtenido | Por completar con la tabla de `07_analisis.sql` |
| Interpretación | Por completar: contrastar con el resultado esperado y la hipótesis |
| Evidencia | `EXP-BI-02_evidencia_01.png`, `EXP-BI-02_evidencia_02.png`, … (guardar en esta carpeta) |
| Estado | CUMPLE / NO CUMPLE |
