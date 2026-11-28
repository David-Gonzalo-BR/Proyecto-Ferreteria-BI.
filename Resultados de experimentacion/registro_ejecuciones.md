# Registro de ejecuciones (sección 6.2)

| Ejecución | Fecha | Escenario | Script / notebook | Configuración | Estado / log | Evidencia |
|---|---|---|---|---|---|---|
| RUN-01 | 18/09/26 | EXP-01: validación de la solución BI | `scripts/03_Procedimiento_ETL.sql`, `scripts/04_Consultas_OLAP_e_Indicadores.sql` | SQL Server 2022, N1: 5,959 ventas y 18,111 líneas. Q1 a Q6, exactitud (M6) y reconciliación (M7) por S/ 1,624,689.27 | Exitoso. Diferencia de reconciliación 0.00 | E-06, E-10 |
| RUN-02 | 25/09/26 | EXP-02: ETL por niveles de volumen | `Experimentación - Gabriel Tuesta/BI` (EXP-BI-01) | N1, 18,111 líneas, 3 corridas consecutivas | Exitoso. Cobertura 100 %, cero duplicados (NOT EXISTS) | E-08, E-10 |
| RUN-03 | 02/10/26 | EXP-03: transaccional vs. dimensional | `Experimentación - Esperanza Portugal/BI` (EXP-BI-04) | Q1 a Q6 en C1 (dbo) y C2 (dm), 10 repeticiones, primera descartada | Exitoso. C2 promedio 44.23 ms (< 5,000 ms) | E-09, E-10 |
| RUN-04 | 09/10/26 | EXP-04: mayor volumen (sintético) | `Experimentación - Segundo Mas/BI` (EXP-BI-05) | N2: 59,590 ventas; N3: 595,900 ventas, base de prueba independiente | Exitoso. Tiempos estables bajo 5 s | E-09 |
| RUN-05 | 16/10/26 | EXP-05: estabilidad y control de sesgos | Reejecución de RUN-03 y RUN-04 en sesión limpia | Sin aplicaciones secundarias activas | Exitoso. Desviación estándar mínima | E-09 |
| RUN-06 | 23/10/26 | EXP-06: resiliencia y control de excepciones | `scripts/05_Prueba_Resiliencia_ETL.sql` | 5 registros corruptos inyectados y reejecución del ETL | Exitoso. TRY…CATCH con ROLLBACK; Data Mart sin contaminar | E-10 |
| RUN-BD | — | Solución Big Data N1, N2, N3 | `PROCESO EN DATABRICKS - BIG DATA/BigData_Ferreteria_Databricks.ipynb` (sección 8) | Databricks Free Edition, serverless | Correcto en los tres escenarios | E-08, E-09 |

# Tabla consolidada de resultados (sección 6.3)

| Escenario | Solución | Escala / configuración | Latencia | Throughput | Recursos / calidad | Evidencia |
|---|---|---|---|---|---|---|
| EXP-01 | BI | N1: 5,959 ventas y 18,111 líneas. Q1 a Q6 en C1 y C2, 10 repeticiones, primera descartada | C1: mediana promedio 15.40 ms (6.55 a 40.24 ms). C2: 44.23 ms (10.68 a 120.08 ms) | C1: 450,052 a 2,764,616 líneas/s. C2: 150,829 a 1,695,072 líneas/s | Todas las consultas cumplen 5 s | E-07 |
| EXP-02 | Big Data | N1: 18,833 registros | 1.308 s (1.257 a 1.371) | 14,398 registros/s | Validación correcta | E-08 |
| EXP-02 | Big Data | N2: 188,330 registros | 1.180 s (0.987 a 1.564) | 159,602 registros/s | Validación correcta | E-08 |
| EXP-02 | Big Data | N3: 1,883,300 registros | 1.060 s (1.041 a 1.083) | 1,776,698 registros/s | Validación correcta | E-08 |

La reducción del tiempo con más volumen no demuestra un mejor rendimiento: el calentamiento, la caché y las optimizaciones del motor afectan las mediciones. La prueba mide el cálculo financiero, no la ingesta, limpieza y persistencia completas.
