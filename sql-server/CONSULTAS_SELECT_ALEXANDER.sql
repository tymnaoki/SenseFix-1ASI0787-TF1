WITH CostosRepuestos AS (
    SELECT id_mantenimiento, SUM(subtotal) AS total_repuestos, SUM(cantidad) AS piezas_usadas
    FROM Detalle_Mantenimiento
    GROUP BY id_mantenimiento
)
SELECT emp.razon_social AS empresa, sd.nombre_sede, eq.nombre_equipo, te.nombre_tipo,
       COUNT(m.id_mantenimiento) AS total_intervenciones,
       SUM(m.costo_mano_obra) AS gasto_mano_obra,
       ISNULL(SUM(cr.total_repuestos), 0) AS gasto_repuestos,
       SUM(m.costo_mano_obra) + ISNULL(SUM(cr.total_repuestos), 0) AS costo_total_soles
FROM Equipo eq
INNER JOIN Tipo_Equipo te ON eq.id_tipo_equipo = te.id_tipo_equipo
INNER JOIN Sede sd ON eq.id_sede = sd.id_sede
INNER JOIN Empresa emp ON sd.id_empresa = emp.id_empresa
INNER JOIN Orden_Trabajo ot ON eq.id_equipo = ot.id_equipo
INNER JOIN Mantenimiento m ON ot.id_orden = m.id_orden
LEFT JOIN CostosRepuestos cr ON m.id_mantenimiento = cr.id_mantenimiento
GROUP BY emp.razon_social, sd.nombre_sede, eq.nombre_equipo, te.nombre_tipo
ORDER BY costo_total_soles DESC;
GO

SELECT pr.razon_social AS proveedor, r.codigo_parte, r.nombre_repuesto,
       r.stock_disponible, SUM(dm.cantidad) AS unidades_consumidas, SUM(dm.subtotal) AS ingresos_generados
FROM Repuesto r
INNER JOIN Proveedor_Repuesto pr ON r.id_proveedor = pr.id_proveedor
INNER JOIN Detalle_Mantenimiento dm ON r.id_repuesto = dm.id_repuesto
GROUP BY pr.razon_social, r.codigo_parte, r.nombre_repuesto, r.stock_disponible
HAVING SUM(dm.cantidad) >= (SELECT AVG(cantidad) FROM Detalle_Mantenimiento);
