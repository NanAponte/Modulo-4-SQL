USE Ventas_Tech_DB;
GO
-- CONSULTA 1: Resumen Ejecutivo Mensual
SELECT
	MONTH(fecha_venta) AS Mes,
	COUNT(*) AS Total_Pedidos,
	SUM(cantidad * precio_unitario) AS Total_Facturado,
	AVG(cantidad * precio_unitario) AS Ticket_Promedio
FROM ventas
	GROUP BY MONTH(fecha_venta)
	ORDER BY Mes;
GO
-- CONSULTA 2: Ranking 5 Productos
SELECT TOP 5
	id_producto AS ID_Producto,
	SUM(cantidad) AS Unidades_Vendidas,
	SUM(cantidad * precio_unitario) AS Total_Facturado
FROM ventas
	GROUP BY id_producto
	ORDER BY Total_Facturado DESC;
GO
-- CONSULTA 2: Clientes Recurrentes
SELECT
	id_cliente AS ID_Cliente,
	COUNT(*) AS Cantidad_Pedidos,
	SUM(cantidad * precio_unitario) AS Total_Gastado
FROM ventas
	GROUP BY id_cliente
	HAVING COUNT(*) > 1
	ORDER BY Total_Gastado DESC;
GO
-- CONSULTA 4: Productos vs. promedio de facturación
WITH ventas_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS Total_Facturado
    FROM ventas
    GROUP BY id_producto
),
promedio_productos AS (
    SELECT AVG(Total_Facturado) AS Promedio_Facturacion
    FROM ventas_por_producto
)
SELECT
    vp.id_producto                AS ID_Producto,
    vp.Total_Facturado,
    pp.Promedio_Facturacion,
    CASE
        WHEN vp.Total_Facturado > pp.Promedio_Facturacion THEN 'Por encima'
        WHEN vp.Total_Facturado < pp.Promedio_Facturacion THEN 'Por debajo'
        ELSE 'En promedio'
    END                           AS Performance
FROM ventas_por_producto vp
CROSS JOIN promedio_productos pp
ORDER BY vp.Total_Facturado DESC;
GO

-- Hallazgos
	-- El Producto 1 (Laptop Pro 15) concentra el 55.9% de la facturación total de marzo ($3,600 de $6,444).
	-- El Top 3 de productos (1, 3, 5) genera el 87.8% de la facturación en los 5 primeros, mientras que los últimos 2 (6 y 2) generan apenas el 12.2%.
	-- El Cliente 1 concentra el 41.0% del gasto total ($2,640 de $6,444), y los Top 2 clientes representan el 73.6% de los ingresos.