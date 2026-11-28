/* =====================================================================
   03_Consultas_OLAP_e_Indicadores.sql
   Multiconstrucciones Río Santa S.A.C. - SQL Server 2022
   Consultas analíticas Q1 a Q6 (OLAP) y once indicadores (KPI-01 a KPI-11)
   sobre el Data Mart Ferreteria_DataMart (esquema dm).
   Requisito: haber ejecutado 01_Ferreteria_DataMart_DDL.sql y
              02_ETL_Ferreteria_DataMart.sql.
   Reglas: ingresos = ventas con estado Pagado; egresos = compras registradas;
           ventas válidas = Pagado + Pendiente; periodo oct-2025 a sep-2026.
   ===================================================================== */
USE Ferreteria_DataMart;
GO

/* ---------------------------------------------------------------------
   PARTE A. CONSULTAS OLAP (Q1 a Q6)
   --------------------------------------------------------------------- */

-- Q1. Ingresos referenciales por año y mes (drill-down del tiempo)
SELECT t.[Año], t.Mes, t.Nombre_Mes,
       COUNT(DISTINCT f.ID_Venta) AS Ventas_Pagadas,
       SUM(f.Total)               AS Ingresos_Referenciales
FROM dm.Fact_Ventas f
JOIN dm.Dim_Tiempo t       ON t.Fecha = f.Fecha
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
WHERE e.Estado = 'Pagado'
GROUP BY t.[Año], t.Mes, t.Nombre_Mes
ORDER BY t.[Año], t.Mes;
GO

-- Q2. Ventas válidas por categoría (slice: excluye anuladas)
SELECT p.Nombre_Categoria,
       SUM(f.Total)    AS Ventas_Validas,
       SUM(f.Cantidad) AS Unidades
FROM dm.Fact_Ventas f
JOIN dm.Dim_Producto p     ON p.ID_Producto = f.ID_Producto
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
WHERE e.Estado <> 'Anulado'
GROUP BY p.Nombre_Categoria
ORDER BY Ventas_Validas DESC;
GO

-- Q3. Top 10 productos por unidades vendidas (ventas válidas)
SELECT TOP (10) p.Nombre_Producto,
       SUM(f.Cantidad) AS Unidades_Vendidas,
       SUM(f.Total)    AS Importe
FROM dm.Fact_Ventas f
JOIN dm.Dim_Producto p     ON p.ID_Producto = f.ID_Producto
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
WHERE e.Estado <> 'Anulado'
GROUP BY p.ID_Producto, p.Nombre_Producto
ORDER BY Unidades_Vendidas DESC;
GO

-- Q4. Ventas por estado: operaciones, importe y porcentaje
SELECT e.Estado,
       COUNT(DISTINCT f.ID_Venta) AS Operaciones,
       SUM(f.Total)               AS Importe,
       CAST(100.0 * SUM(f.Total) / SUM(SUM(f.Total)) OVER () AS DECIMAL(5,2)) AS Porcentaje
FROM dm.Fact_Ventas f
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
GROUP BY e.Estado
ORDER BY Importe DESC;
GO

-- Q5. Roll-up: ventas pagadas por año, trimestre y categoría con subtotales
SELECT t.[Año], t.Trimestre, p.Nombre_Categoria,
       SUM(f.Total) AS Ingresos
FROM dm.Fact_Ventas f
JOIN dm.Dim_Tiempo t       ON t.Fecha = f.Fecha
JOIN dm.Dim_Producto p     ON p.ID_Producto = f.ID_Producto
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
WHERE e.Estado = 'Pagado'
GROUP BY ROLLUP (t.[Año], t.Trimestre, p.Nombre_Categoria)
ORDER BY t.[Año], t.Trimestre, Ingresos DESC;
GO

-- Q6. Pivot: ventas válidas por día de la semana y cargo del empleado
SELECT t.Nombre_Dia, emp.Cargo,
       COUNT(DISTINCT f.ID_Venta) AS Operaciones,
       SUM(f.Total)               AS Importe
FROM dm.Fact_Ventas f
JOIN dm.Dim_Tiempo t       ON t.Fecha = f.Fecha
JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
LEFT JOIN dm.Dim_Empleado emp ON emp.ID_Empleado = f.ID_Empleado
WHERE e.Estado <> 'Anulado'
GROUP BY t.Nombre_Dia, emp.Cargo
ORDER BY Importe DESC;
GO

/* ---------------------------------------------------------------------
   PARTE B. INDICADORES (KPI-01 a KPI-11)
   --------------------------------------------------------------------- */

-- KPI-01 a KPI-05: indicadores financieros mensuales
;WITH Ingresos AS (
    SELECT YEAR(f.Fecha) AS Anio, MONTH(f.Fecha) AS Mes, SUM(f.Total) AS Ingresos
    FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
    WHERE e.Estado = 'Pagado'
    GROUP BY YEAR(f.Fecha), MONTH(f.Fecha)
), Egresos AS (
    SELECT YEAR(Fecha) AS Anio, MONTH(Fecha) AS Mes, SUM(Egresos_Referenciales) AS Egresos
    FROM dm.vw_Compras_Resumen
    GROUP BY YEAR(Fecha), MONTH(Fecha)
), Mensual AS (
    SELECT COALESCE(i.Anio, g.Anio) AS Anio, COALESCE(i.Mes, g.Mes) AS Mes,
           COALESCE(i.Ingresos, 0) AS Ingresos, COALESCE(g.Egresos, 0) AS Egresos
    FROM Ingresos i FULL JOIN Egresos g ON g.Anio = i.Anio AND g.Mes = i.Mes
)
SELECT Anio, Mes,
       Ingresos                                   AS [KPI-01 Ingresos],
       Egresos                                    AS [KPI-02 Egresos],
       Ingresos - Egresos                         AS [KPI-03 Balance],
       CASE WHEN Egresos > Ingresos THEN Egresos - Ingresos ELSE 0 END AS [KPI-04 Deficit],
       SUM(Ingresos - Egresos) OVER (ORDER BY Anio, Mes ROWS UNBOUNDED PRECEDING) AS [KPI-05 Saldo_Acumulado]
FROM Mensual
ORDER BY Anio, Mes;
GO

-- KPI-06 a KPI-11: indicadores comerciales y de almacén (totales del periodo)
SELECT
    (SELECT SUM(f.Total) FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
      WHERE e.Estado = 'Pendiente')                                   AS [KPI-06 Ventas_Pendientes],
    (SELECT SUM(f.Total) FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
      WHERE e.Estado = 'Anulado')                                     AS [KPI-07 Ventas_Anuladas],
    (SELECT COUNT(DISTINCT f.ID_Venta) FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
      WHERE e.Estado <> 'Anulado')                                    AS [KPI-08 Num_Ventas_Validas],
    (SELECT SUM(f.Cantidad) FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
      WHERE e.Estado <> 'Anulado')                                    AS [KPI-09 Unidades_Vendidas],
    (SELECT SUM(Stock) FROM dm.Dim_Producto)                          AS [KPI-10 Stock_Disponible],
    (SELECT SUM(f.Total) FROM dm.Fact_Ventas f JOIN dm.Dim_Estado_Venta e ON e.ID_Estado = f.ID_Estado
      WHERE e.Estado <> 'Anulado')                                    AS [KPI-11 Ventas_Validas];
GO

/* Valores esperados (N1):
   KPI-01 1,466,195.89 | KPI-02 914,241.29 | KPI-03 551,954.60 | KPI-04 181,520.97 (oct-2025)
   KPI-05 551,954.60 (sep-2026) | KPI-06 104,679.19 | KPI-07 53,814.19 | KPI-08 5,760
   KPI-09 70,756 | KPI-10 166,182 | KPI-11 1,570,875.08 */
