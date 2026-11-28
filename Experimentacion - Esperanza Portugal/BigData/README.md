# EXP-BD-04 – Escalabilidad del procesamiento mediante Apache Spark

**Integrante:** Portugal Goycochea Esperanza Jasmine  
**Responsabilidad:** Experimentación técnica  
**Solución:** Big Data

| Aspecto | Detalle |
|---|---|
| Código | EXP-BD-04 |
| Nombre | Escalabilidad del procesamiento mediante Apache Spark |
| Objetivo | Evaluar el procesamiento ante el incremento del volumen de información |
| Hipótesis | H3 y H4 |
| Herramienta | Databricks y PySpark |
| Escenario | N1, N2 y N3 |
| Procedimiento | Ejecutar el cálculo financiero con volúmenes de 1×, 10× y 100×, realizando tres mediciones por nivel (más una de calentamiento) |
| Métricas | Tiempo mínimo, máximo, promedio y registros procesados |
| Resultado esperado | Procesamiento satisfactorio de los tres escenarios, conservando la consistencia de los importes |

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
| Dataset | N1, N2 y N3 |
| Configuración | Por completar (hardware, software y versión del código: v1.0) |
| Repeticiones | Por completar |
| Resultado obtenido | Por completar con la tabla de `03_analisis_evidencias` |
| Interpretación | Por completar: contrastar con el resultado esperado y la hipótesis |
| Evidencia | `EXP-BD-04_evidencia_01.png`, `EXP-BD-04_evidencia_02.png`, … (guardar en esta carpeta) |
| Estado | CUMPLE / NO CUMPLE |
