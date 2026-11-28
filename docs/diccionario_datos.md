# Diccionario de datos

## Data Mart `Ferreteria_DataMart` (esquema `dm`)

### Fact_Ventas · granularidad: una fila por línea de detalle de venta

| Columna | Tipo | Descripción |
|---|---|---|
| ID_Detalle | INT (PK) | Identificador de la línea de detalle |
| ID_Venta | INT | Identificador de la venta (cabecera) |
| Fecha | DATE (FK → Dim_Tiempo) | Fecha de la venta |
| ID_Cliente | INT (FK → Dim_Cliente) | Cliente |
| ID_Empleado | INT (FK → Dim_Empleado) | Empleado que registró la venta |
| ID_Estado | INT (FK → Dim_Estado_Venta) | Estado: Pagado, Pendiente o Anulado |
| ID_Producto | INT (FK → Dim_Producto) | Producto vendido |
| Cantidad | INT | Unidades vendidas |
| Precio_Unitario | DECIMAL(10,2) | Precio de venta por unidad |
| Subtotal | DECIMAL(10,2) | Cantidad × precio unitario |
| Descuento | DECIMAL(10,2) | Descuento (0; no existe en el origen) |
| Total | DECIMAL(10,2) | Subtotal − descuento |

### Dimensiones

| Tabla | Columnas | Filas (N1) |
|---|---|---:|
| Dim_Tiempo | Fecha (PK), Año, Trimestre, Mes, Nombre_Mes, Dia, Nombre_Dia | 730 |
| Dim_Producto | ID_Producto (PK), Nombre_Producto, ID_Categoria, Nombre_Categoria, Precio_Lista, Stock | 1,948 |
| Dim_Cliente | ID_Cliente (PK), Tipo_Documento, Numero_Documento, Nombre, Direccion | 4,386 |
| Dim_Empleado | ID_Empleado (PK), Nombre, DNI, Cargo, Fecha_Ingreso | 9 |
| Dim_Estado_Venta | ID_Estado (PK), Estado | 3 |

### Objetos de soporte

| Objeto | Descripción |
|---|---|
| dm.vw_Compras_Resumen | Egresos referenciales por fecha a partir de `dbo.Compras` |
| dm.ETL_Auditoria | Una fila por ejecución del ETL: estado, filas, importes y duración |
| dm.ETL_Rechazos | Registros rechazados por ejecución con su motivo |
| dm.usp_Cargar_DataMart | Procedimiento que ejecuta el ETL completo |

## Solución Big Data (Databricks, esquema `workspace.ferreteria_simple`)

| Tabla | Columnas principales |
|---|---|
| ventas | ID_Venta (bigint), Fecha_Venta (date), Total (decimal 12,2), Estado |
| detalle_venta | ID_Detalle, ID_Venta, ID_Producto (bigint), Cantidad (int), Precio_Unitario, Subtotal (decimal 12,2) |
| compras | ID_Compra (bigint), Fecha_Compra (date), Total (decimal 12,2) |
| detalle_compra | ID_Detalle, ID_Compra, ID_Producto (bigint), Cantidad (int), Subtotal (decimal 12,2) |
| productos | ID_Producto, Nombre_Producto, ID_Categoria, Precio_Lista, Stock |
| categorias | ID_Categoria, Nombre_Categoria |
| ventas_detalle | ID_Producto, ID_Venta, ID_Detalle, Cantidad, Precio_Unitario, Subtotal, Fecha_Venta, Estado, Nombre_Producto, Nombre_Categoria |
| rechazos | Entidad, Identificador, Motivo, ID_Ejecucion |
| calidad_datos | Tabla, Antes, Despues, Rechazos, Nulos_o_Vacios_Origen, Claves_Repetidas_Origen |
| kpi_financiero_mensual | Periodo, Ingresos, Egresos, Balance, Deficit, Saldo_Acumulado |
| ventas_estado | Estado, Operaciones, Importe_Total |
| ventas_categoria | Nombre_Categoria, Ventas_Validas, Unidades_Vendidas |
| stock_categoria | Nombre_Categoria, Stock_Disponible |
| top_productos | ID_Producto, Nombre_Producto, Unidades_Vendidas |
| kpi_resumen | Ingresos_Referenciales, Egresos_Referenciales, Balance_Referencial, Total_Deficit_Mensual, Saldo_Acumulado_Final, Ventas_Validas, Ventas_Pendientes, Ventas_Anuladas, Numero_Ventas, Unidades_Vendidas, Stock_Disponible |
| rendimiento_escalabilidad | Escenario, Factor, Registros_Procesados, Tiempo_Promedio, Tiempo_Minimo, Tiempo_Maximo, Validacion |
