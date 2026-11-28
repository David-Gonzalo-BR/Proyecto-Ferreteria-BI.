# Proyecto Ferretería BI – Multiconstrucciones Río Santa S.A.C.

**Implementación de una solución de Business Intelligence y Big Data en la ferretería Multiconstrucciones Río Santa S.A.C.**

Proyecto final del curso **Base de Datos Avanzadas y Big Data (NRC 26055)** – Universidad Privada del Norte, Facultad de Ingeniería, Ingeniería de Sistemas Computacionales · Periodo 2026-2 · Huaral.  
Docente: Chavez Bardales Victor Isaac · Versión final: **v1.0**

## 1. Problemática

La ferretería registra sus ventas y compras en una base transaccional (5,959 ventas y 18,111 detalles por S/ 1,624,689.27, y 264 compras), pero no cuenta con información consolidada para analizar ingresos, egresos, balance, déficit y saldo mensual, ni para anticipar posibles necesidades de financiamiento. El proyecto transforma esos datos en información **consistente, accesible y escalable** mediante:

- **Solución BI:** SQL Server 2022, Data Mart en modelo estrella, ETL en T-SQL y dashboards de Power BI.
- **Solución Big Data:** Databricks, Apache Spark (PySpark), tablas Delta y dashboards de Databricks.

## 2. Equipo

| Integrante | Responsabilidad | Experimentos |
|---|---|---|
| Gabriel Tuesta Angel Fabian | Base de datos transaccional y ETL | EXP-BI-01 · EXP-BD-01 |
| Bonifacio Rosales David Gonzalo | Modelo dimensional y Business Intelligence | EXP-BI-02 · EXP-BD-02 |
| Príncipe Altamirano Oscar Sebastian | Proceso ETL y calidad de datos | EXP-BI-03 · EXP-BD-03 |
| Portugal Goycochea Esperanza Jasmine | Experimentación técnica | EXP-BI-04 · EXP-BD-04 |
| Mas Checan Segundo Manuel | Indicadores y visualizaciones BI | EXP-BI-05 · EXP-BD-05 |

## 3. Estructura del repositorio

```
Proyecto-Ferreteria-BI/
├── docs/
│   ├── Informe_Final_Ferreteria_Rio_Santa.docx
│   ├── Procedimiento_Detallado_Replicacion.pdf
│   └── diccionario_datos.md · indicadores.md · entorno_ejecucion.md · declaracion_uso_IA.md
├── scripts/
│   ├── 01_Script_OLTP_Ferreteria.sql          Base transaccional (datos personales anonimizados)
│   ├── 02_Script_Creacion_OLAP.sql            Data Mart: esquema dm, 5 dimensiones y Fact_Ventas
│   ├── 03_Procedimiento_ETL.sql               dm.usp_Cargar_DataMart, auditoría, rechazos y reconciliación
│   ├── 04_Consultas_OLAP_e_Indicadores.sql    Q1 a Q6 y los once KPI
│   └── 05_Prueba_Resiliencia_ETL.sql          RUN-06
├── powerbi/
│   └── Dashboard_Ferreteria_BI.pbix
├── capturas/
│   ├── 01_modelo_estrella_olap.png
│   ├── 02_ejecucion_etl_cuadre.png
│   ├── 03_vista_relaciones_powerbi.png
│   ├── 04_dashboard_interactivo.png
│   └── visuales_dashboard/                    Cada visual de los 3 dashboards
├── PROCESO EN DATABRICKS - BIG DATA/
│   ├── BigData_Ferreteria_Databricks.ipynb    Ingesta, EDA, limpieza, KPI, conciliación, persistencia y N1/N2/N3
│   ├── GUIA_PASO_A_PASO.md                    Guía clic por clic
│   ├── datasets/                              6 CSV (dataset original, 27,018 registros)
│   ├── tablas_delta_resultados/               Tablas Delta en CSV (dataset procesado)
│   ├── consultas_ferreteria_simple.sql · job_config.json
│   └── capturas/                              Cada etapa del notebook y dashboards
├── Experimentación - Gabriel Tuesta/          BI/ (scripts 00 a 09) · BigData/ (notebooks 00 a 04)
├── Experimentación - David Bonifacio/
├── Experimentación - Oscar Príncipe/
├── Experimentación - Esperanza Portugal/
├── Experimentación - Segundo Mas/
├── Resultados de experimentación/             Matriz, registro RUN-01 a RUN-06, resultados y hoja de métricas
├── Evidencias/                                E-01 a E-16
├── CHANGELOG.md · CONTRIBUCIONES.md · LICENSE
└── README.md
```

## 4. Tecnologías

| Solución | Herramientas |
|---|---|
| BI | SQL Server 2022, SSMS, T-SQL, Power BI Desktop (DAX) |
| Big Data | Databricks Free Edition (serverless), Apache Spark, PySpark, Spark SQL, Delta Lake, Unity Catalog, Databricks Jobs y Dashboards |
| Versionamiento | Git y GitHub |

## 5. Arquitectura

![Arquitectura integrada](Evidencias/E-05_Arquitectura_y_esquema/E-05-01_arquitectura_integrada.png)

## 6. Cómo reproducir el proyecto

Procedimiento completo: [`docs/Procedimiento_Detallado_Replicacion.pdf`](docs/Procedimiento_Detallado_Replicacion.pdf)

```bash
git clone --branch v1.0 https://github.com/David-Gonzalo-BR/Proyecto-Ferreteria-BI.git
```

### 6.1 Solución BI

1. Ejecutar en SSMS, en orden: `scripts/01_Script_OLTP_Ferreteria.sql` → `02_Script_Creacion_OLAP.sql` → `03_Procedimiento_ETL.sql` → `04_Consultas_OLAP_e_Indicadores.sql`.
2. Verificar 18,111 filas en `dm.Fact_Ventas` y diferencia **S/ 0.00**.
3. Abrir `powerbi/Dashboard_Ferreteria_BI.pbix`, cambiar el origen al servidor local y pulsar **Actualizar**.

### 6.2 Solución Big Data

Guía clic por clic: [`PROCESO EN DATABRICKS - BIG DATA/GUIA_PASO_A_PASO.md`](PROCESO%20EN%20DATABRICKS%20-%20BIG%20DATA/GUIA_PASO_A_PASO.md)

1. Importar `BigData_Ferreteria_Databricks.ipynb` en Databricks y conectarlo a **Serverless**.
2. Ejecutar la celda de configuración y subir los 6 CSV a `workspace → ferreteria_bd → ferreteria`.
3. Pulsar **Run all** y comprobar la conciliación (11 KPI, diferencia 0.00) y el rendimiento N1, N2 y N3 (**Correcto**).

## 7. Resultados principales (N1)

| Indicador | Valor |
|---|---:|
| Ingresos referenciales | S/ 1,466,195.89 |
| Egresos referenciales | S/ 914,241.29 |
| Balance referencial | S/ 551,954.60 |
| Déficit mensual total (octubre 2025) | S/ 181,520.97 |
| Saldo acumulado final | S/ 551,954.60 |
| Ventas válidas | S/ 1,570,875.08 |
| Ventas pendientes | S/ 104,679.19 |
| Ventas anuladas | S/ 53,814.19 |
| Número de ventas válidas | 5,760 |
| Unidades vendidas | 70,756 |
| Stock disponible | 166,182 |

Los once indicadores coinciden entre SQL Server, Power BI y Databricks (diferencia **S/ 0.00**).

| Escenario Big Data | Registros | Promedio (s) | Validación |
|---|---:|---:|---|
| N1 (1×) | 18,833 | 1.308 | Correcto |
| N2 (10×) | 188,330 | 1.180 | Correcto |
| N3 (100×) | 1,883,300 | 1.060 | Correcto |

## 8. Experimentación

Diez experimentos (uno BI y uno Big Data por integrante). Matriz y registro de ejecuciones: [`Resultados de experimentación/`](Resultados%20de%20experimentaci%C3%B3n/README.md).

## 9. Evidencias

Índice E-01 a E-16: [`Evidencias/`](Evidencias/README.md).

## 10. Seguridad y privacidad

- Clientes y empleados están anonimizados en `scripts/01_Script_OLTP_Ferreteria.sql`; los CSV no contienen datos personales.
- No se publican contraseñas, tokens ni credenciales.
- La Figura 5.10 del informe (clientes y empleados) aparece difuminada en la copia publicada.

## 11. Versiones, contribuciones y uso de IA

- Historial de cambios: [`CHANGELOG.md`](CHANGELOG.md) · Versión final: etiqueta **v1.0**.
- Aportes individuales: [`CONTRIBUCIONES.md`](CONTRIBUCIONES.md).
- Uso responsable de IA: [`docs/declaracion_uso_IA.md`](docs/declaracion_uso_IA.md).
- Licencia: [MIT](LICENSE).
