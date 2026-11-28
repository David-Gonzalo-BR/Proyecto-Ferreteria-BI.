-- =====================================================================
-- consultas_ferreteria_simple.sql · Multiconstrucciones Río Santa S.A.C.
-- Consultas Spark SQL sobre las tablas Delta de workspace.ferreteria_simple
-- (Databricks SQL Editor o celda %sql). Requisito: haber ejecutado
-- BigData_Ferreteria_Databricks con Run all.
-- =====================================================================

-- Tablas creadas (15 + rendimiento_escalabilidad)
SHOW TABLES IN workspace.ferreteria_simple;

-- KPI-01 a KPI-05: indicadores financieros mensuales
SELECT Periodo, Ingresos, Egresos, Balance, Deficit, Saldo_Acumulado
FROM workspace.ferreteria_simple.kpi_financiero_mensual
ORDER BY Periodo;

-- Meses con déficit referencial (posible necesidad de financiamiento)
SELECT Periodo, Deficit
FROM workspace.ferreteria_simple.kpi_financiero_mensual
WHERE Deficit > 0;

-- Los once KPI en una fila (tarjetas del dashboard)
SELECT * FROM workspace.ferreteria_simple.kpi_resumen;

-- Ventas por estado (gráfico de anillo)
SELECT Estado, Operaciones, Importe_Total
FROM workspace.ferreteria_simple.ventas_estado
ORDER BY Importe_Total DESC;

-- Ventas válidas y unidades por categoría
SELECT Nombre_Categoria, Ventas_Validas, Unidades_Vendidas,
       ROUND(Ventas_Validas * 100 / SUM(Ventas_Validas) OVER (), 2) AS Participacion
FROM workspace.ferreteria_simple.ventas_categoria
ORDER BY Ventas_Validas DESC;

-- Top 10 productos más vendidos
SELECT concat(Nombre_Producto, ' (ID: ', ID_Producto, ')') AS Producto, Unidades_Vendidas
FROM workspace.ferreteria_simple.top_productos
ORDER BY Unidades_Vendidas DESC;

-- Stock disponible por categoría
SELECT Nombre_Categoria, Stock_Disponible
FROM workspace.ferreteria_simple.stock_categoria
ORDER BY Stock_Disponible DESC;

-- Calidad de datos antes y después, y registros rechazados
SELECT * FROM workspace.ferreteria_simple.calidad_datos;
SELECT Entidad, Motivo, COUNT(*) AS Registros
FROM workspace.ferreteria_simple.rechazos
GROUP BY Entidad, Motivo;

-- Integración: líneas de detalle sin cabecera, producto o categoría (debe ser 0)
SELECT COUNT(*) AS Huerfanos
FROM workspace.ferreteria_simple.ventas_detalle
WHERE Fecha_Venta IS NULL OR Nombre_Producto IS NULL OR Nombre_Categoria IS NULL;

-- Rendimiento N1, N2 y N3
SELECT * FROM workspace.ferreteria_simple.rendimiento_escalabilidad ORDER BY Factor;

-- Historial de versiones Delta (auditoría y recuperación)
DESCRIBE HISTORY workspace.ferreteria_simple.ventas;
