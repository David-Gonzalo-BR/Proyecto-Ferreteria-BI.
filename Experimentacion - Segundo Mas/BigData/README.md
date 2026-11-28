# EXP-BD-05 – Rendimiento e idempotencia de la transformación y persistencia

**Integrante:** Mas Checan Segundo Manuel  
**Responsabilidad:** Indicadores y visualizaciones BI  
**Solución:** Big Data

| Aspecto | Detalle |
|---|---|
| Código | EXP-BD-05 |
| Nombre | Rendimiento e idempotencia de la transformación y persistencia |
| Objetivo | Comprobar la eficiencia y consistencia del procesamiento repetido en Databricks |
| Hipótesis | H3 y H5 |
| Herramienta | PySpark y Delta Lake |
| Escenario | N1 |
| Procedimiento | Ejecutar tres veces la transformación y persistencia sobre tablas de prueba independientes (workspace.exp_bd05) |
| Métricas | Tiempo de transformación, duplicados e importes |
| Resultado esperado | Transformación inferior a 60 segundos en N1 y ausencia de duplicados o diferencias monetarias |

## Archivos del experimento

| Paso | Archivo | Qué hace |
|---|---|---|
| 00 | [`00_utilidades.ipynb`](00_utilidades.ipynb) | Funciones comunes (lectura de CSV, registro de métricas y entorno) |
| 01 | [`01_preparar.ipynb`](01_preparar.ipynb) | Registra el entorno, crea las copias o tablas de prueba y la línea base |
| 02 | [`02_ejecucion.ipynb`](02_ejecucion.ipynb) | Ejecuta el experimento y registra cada medición |
| 03 | [`03_analisis_evidencias.ipynb`](03_analisis_evidencias.ipynb) | Análisis, veredicto CUMPLE / NO CUMPLE y tablas para capturar |
| 04 | [`04_limpieza.ipynb`](04_limpieza.ipynb) | Elimina las tablas de prueba y conserva los resultados |

## Procedimiento

1. Haber ejecutado el notebook principal `BigData_Ferreteria_Databricks` con **Run all** (crea `workspace.ferreteria_simple`).
2. En Databricks: **Workspace → Create → Folder** con el nombre del experimento.
3. Entrar a la carpeta → **⋮ → Import** → subir los 5 archivos `.ipynb` de esta carpeta.
4. Abrir los notebooks **en orden (01 → 04)**, conectarlos a **Serverless** y pulsar **Run all**. `00_utilidades` no se ejecuta solo: lo cargan los demás.
5. Capturar los resultados de `03_analisis_evidencias`.

## Registro experimental (Tabla 50 del informe)

| Campo | Información |
|---|---|
| Fecha | Por completar |
| Dataset | N1 |
| Configuración | Por completar (hardware, software y versión del código: v1.0) |
| Repeticiones | Por completar |
| Resultado obtenido | Por completar con la tabla de `03_analisis_evidencias` |
| Interpretación | Por completar: contrastar con el resultado esperado y la hipótesis |
| Evidencia | `EXP-BD-05_evidencia_01.png`, `EXP-BD-05_evidencia_02.png`, … (guardar en esta carpeta) |
| Estado | CUMPLE / NO CUMPLE |
