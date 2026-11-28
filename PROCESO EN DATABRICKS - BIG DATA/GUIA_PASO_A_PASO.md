# 🧒 Guía paso a paso: el proceso Big Data explicado muy fácil

Imagina que la ferretería tiene **cajas llenas de papelitos** con todas sus ventas y compras.
Vamos a llevar esos papelitos a una **fábrica en la nube** llamada **Databricks**.
La fábrica los **lee**, los **revisa**, los **limpia**, hace **las cuentas** y al final nos muestra **dibujos** (dashboards) para que el dueño tome decisiones.

```
 1. Extracción  →  2. Ingesta  →  3. Revisar (EDA)  →  4. Limpiar  →  5. Juntar y contar  →  6. Guardar  →  7. Dibujos
  SQL Server        CSV            conteos, nulos       PySpark         indicadores           Delta           Dashboards
```

---

## 🎒 Antes de empezar, necesitas

1. Una computadora con internet.
2. Los **6 archivos** de la carpeta [`datasets/`](datasets/): `Ventas.csv`, `Detalle_Venta.csv`, `Compras.csv`, `Detalle_Compra.csv`, `Productos.csv`, `Categorias.csv`.
3. El cuaderno [`BigData_Ferreteria_Databricks.ipynb`](BigData_Ferreteria_Databricks.ipynb).

> 📥 **Cómo bajarlos de GitHub:** entra a cada archivo → arriba a la derecha haz clic en **⬇ Download raw file**.

---

## Paso 1 – Entrar a la fábrica (Databricks) 🏭

1. Abre Chrome.
2. Escribe **`https://www.databricks.com/learn/free-edition`** y presiona **Enter**.
3. Haz clic en **Sign up** (primera vez) o **Log in** (si ya tienes cuenta).
4. Entra con tu correo.
5. Ves un **menú a la izquierda**: es el **mapa de la fábrica**.

📸 `capturas/` → no necesitas captura aquí.

---

## Paso 2 – Traer el cuaderno de instrucciones 📓

1. Menú izquierdo → **Workspace**.
2. Haz clic en tu nombre (tu carpeta).
3. Arriba a la derecha, haz clic en **⋮** (o **Create**) → **Import**.
4. Elige **File** y arrastra `BigData_Ferreteria_Databricks.ipynb`.
5. Haz clic en el botón azul **Import**.
6. **Doble clic** sobre el cuaderno para abrirlo.

---

## Paso 3 – Prender la máquina ⚡

1. Arriba a la derecha del cuaderno, haz clic en **Connect**.
2. Elige **Serverless**.
3. Espera el **circulito verde** 🟢.

---

## Paso 4 – Construir la caja de los papelitos 🧱

1. Busca la **primera caja de código** (debajo de "1. Configuración").
2. Pasa el mouse encima y haz clic en el **triangulito ▶** de la izquierda.
3. Espera el **✓**.

Esto crea la **caja** `ferreteria` (dentro de `ferreteria_bd`) y el **cuarto** `ferreteria_simple` donde se guardarán los resultados.

---

## Paso 5 – Meter los papelitos en la caja 📦

1. Menú izquierdo → **Catalog** 📚.
2. Haz clic en **workspace** → **ferreteria_bd** → **Volumes** → **ferreteria**.
3. Arriba a la derecha, haz clic en **Upload to this volume**.
4. Arrastra los **6 archivos CSV** → **Upload**.
5. Revisa que aparezcan los **6** archivos. ✅

📸 Así se ve: [`capturas/01_archivos_csv_volumen.png`](capturas/01_archivos_csv_volumen.png)

---

## Paso 6 – ¡Encender toda la fábrica! 🚀

1. Vuelve al cuaderno (**Workspace** → doble clic en `BigData_Ferreteria_Databricks`).
2. Arriba a la derecha, haz clic en **Run all** (▶▶).
3. Espera tranquilo ☕. Cada caja se pone con **✓** una por una.

¿Qué hace la fábrica?

| Parte | Lo que hace (en palabras fáciles) | Captura |
|---|---|---|
| 2. Ingesta | 📖 **Lee** los 6 papelitos y los cuenta | `02` a `04` |
| 3. EDA | 🔍 **Mira** cómo son: tipos, promedio, estados, vacíos y repetidos | `05` a `09` |
| 4. Limpieza | 🧽 **Limpia**: pone cada dato en su tipo, quita espacios, revisa que todo cuadre. Los malos van a **rechazos** | `10` a `16` |
| 5. Integración | 🧩 **Junta** ventas, detalles, productos y categorías y hace **las cuentas** | `17` a `25` |
| 6. Conciliación | ⚖️ **Compara** sus cuentas con Power BI (deben salir iguales) | `31` |
| 7. Persistencia | 💾 **Guarda** 15 tablas en el cuarto `ferreteria_simple` | `26` a `29` |
| 8. Rendimiento | ⏱️ Prueba con **10 y 100 veces más** papelitos y mide el tiempo | `34` |

---

## Paso 7 – Revisar que todo salió bien ✅

1. En la parte **"Validación completada correctamente"** debe decir eso mismo.
2. En **6. Conciliación**, la columna **Diferencia** debe ser **0.00** en los 11 indicadores y **Estado = Correcto**.
3. En **8. Rendimiento**, la columna **Validacion** debe decir **Correcto** en N1, N2 y N3.

Si algo dice **Revisar** o sale un error ❌ → vuelve al **Paso 5** y revisa que subiste los 6 archivos con su nombre exacto.

📸 [`capturas/31_conciliacion_kpi.png`](capturas/31_conciliacion_kpi.png) · [`capturas/34_rendimiento_N1_N2_N3.png`](capturas/34_rendimiento_N1_N2_N3.png)

---

## Paso 8 – Ver los cuartos por dentro 👀

1. Menú izquierdo → **Catalog** → **workspace** → **ferreteria_simple**.
2. Verás **16 tablas** (por ejemplo `kpi_resumen`).
3. Haz clic en una → pestaña **Sample Data**.

---

## Paso 9 – Hacer los dibujos (dashboards) 📊

1. Menú izquierdo → **Dashboards** → **Create dashboard**.
2. Pestaña **Data** → **Add data source** → **workspace → ferreteria_simple → kpi_financiero_mensual**. Repite con `kpi_resumen`, `ventas_estado`, `ventas_categoria`, `stock_categoria` y `top_productos`.
3. Pestaña **Canvas** → abajo **Add a visualization** → ponla en la hoja.
4. A la derecha elige el tipo y los campos:

| Dibujo | Tipo | Tabla | Campos |
|---|---|---|---|
| Tarjetas | **Counter** | `kpi_resumen` | un indicador por tarjeta |
| Ingresos y egresos | **Bar** (agrupadas) | `kpi_financiero_mensual` | X = `Periodo`, Y = `Ingresos` y `Egresos` |
| Saldo acumulado | **Line** | `kpi_financiero_mensual` | X = `Periodo`, Y = `Saldo_Acumulado` |
| Ventas por estado | **Pie** | `ventas_estado` | `Estado`, `Importe_Total` |
| Top 10 productos | **Bar** | `top_productos` | `Nombre_Producto`, `Unidades_Vendidas` |
| Ventas por categoría | **Bar** | `ventas_categoria` | `Nombre_Categoria`, `Ventas_Validas` |
| Stock por categoría | **Bar** | `stock_categoria` | `Nombre_Categoria`, `Stock_Disponible` |

5. Arriba haz clic en **Publish**.

> 🚫 No uses el asistente de IA: los gráficos los armamos nosotros.

📸 [`capturas/32_dashboard_financiero.png`](capturas/32_dashboard_financiero.png) · [`capturas/33_dashboard_comercial_almacen.png`](capturas/33_dashboard_comercial_almacen.png)

---

## Paso 10 – Poner la fábrica en automático 🤖 (Job)

1. Menú izquierdo → **Jobs & Pipelines** → **Create** → **Job**.
2. Nombre: **`Proceso_BigData_Ferreteria`**.
3. **Task name:** `proceso_bigdata` · **Type:** Notebook · **Path:** `BigData_Ferreteria_Databricks` · **Compute:** Serverless.
4. **Retries:** 1 · **Notifications:** tu correo.
5. **Create task** → **Run now** ▶ → pestaña **Runs** → espera **Succeeded** 🟢.

---

## Paso 11 – Los experimentos 🧪

Cada compañero tiene su carpeta `Experimentación - Nombre/BigData`.

1. **Workspace** → tu carpeta → **Create** → **Folder** → nombre del experimento (por ejemplo `EXP-BD-01`).
2. Entra → **⋮** → **Import** → arrastra los **5 archivos `.ipynb`**.
3. Abre **en orden** y haz clic en **Run all**:

| Orden | Cuaderno | ¿Qué hace? |
|---|---|---|
| 1 | `01_preparar` | Prepara todo y anota cómo empezó |
| 2 | `02_ejecucion` | Hace la prueba |
| 3 | `03_analisis_evidencias` | Dice **CUMPLE** ✅ o **NO CUMPLE** ❌ |
| 4 | `04_limpieza` | Ordena y guarda los juguetes 🧹 |

> `00_utilidades` **no** se abre: los otros lo usan solitos.

---

## 🔒 Reglas de oro

1. **Nunca** pongas contraseñas en el cuaderno.
2. **Nunca** subas datos de personas (nombres, DNI, teléfonos). Los CSV ya vienen sin esos datos.
3. Antes de subir una captura, revisa que no se vea tu correo. Si se ve, tápalo.
