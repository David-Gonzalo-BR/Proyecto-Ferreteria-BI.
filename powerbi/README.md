# Power BI

Archivo del dashboard: **`Dashboard_Ferreteria_BI.pbix`** (Power BI Desktop).

| Dashboard | Contenido |
|---|---|
| 1. Financiero | Tarjetas KPI-01 a KPI-05, ingresos y egresos referenciales, saldo acumulado y tabla financiera mensual |
| 2. Análisis de ventas | Ventas válidas, pendientes y anuladas, ventas por categoría, por empleado (ID) y por estado |
| 3. Almacén y productos | Stock disponible, unidades vendidas por producto, stock por categoría y detalle de productos |

Capturas de cada visual: [`../capturas/visuales_dashboard/`](../capturas/visuales_dashboard/).

## Antes de subir el .pbix

1. Abrir el `.pbix` y conectarlo a la base `Ferreteria_DataMart` cargada con `scripts/01_Script_OLTP_Ferreteria.sql` (datos anonimizados): **Inicio → Transformar datos → Configuración de origen de datos → Cambiar origen** → servidor local → **Aceptar** → **Actualizar**.
2. Revisar que ninguna tabla visual muestre nombres, DNI, direcciones o teléfonos.
3. Guardar como `Dashboard_Ferreteria_BI.pbix` y subirlo a esta carpeta.

## Abrirlo en otra computadora

1. Ejecutar los scripts de [`../scripts/`](../scripts/) en SQL Server.
2. Abrir el `.pbix` → **Transformar datos → Configuración de origen de datos → Cambiar origen** → escribir el nombre del servidor → **Aceptar** → **Actualizar**.
