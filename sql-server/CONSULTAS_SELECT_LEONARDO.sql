SELECT emp.razon_social, sd.nombre_sede, d.nombre_distrito,
       eq.nombre_equipo, te.nombre_tipo AS categoria_equipo,
       sn.codigo_sensor, tv.nombre_variable,
       a.valor_registrado, tv.unidad_medida, a.nivel_severidad, a.estado_alerta,
       DATEDIFF(MINUTE, a.fecha_hora, GETDATE()) AS minutos_transcurridos
FROM Alerta a
INNER JOIN Sensor sn ON a.id_sensor = sn.id_sensor
INNER JOIN Tipo_Variable tv ON sn.id_tipo_variable = tv.id_tipo_variable
INNER JOIN Equipo eq ON sn.id_equipo = eq.id_equipo
INNER JOIN Tipo_Equipo te ON eq.id_tipo_equipo = te.id_tipo_equipo
INNER JOIN Sede sd ON eq.id_sede = sd.id_sede
INNER JOIN Distrito d ON sd.id_distrito = d.id_distrito
INNER JOIN Empresa emp ON sd.id_empresa = emp.id_empresa
ORDER BY a.fecha_hora ASC;
GO
SELECT emp.razon_social, sd.nombre_sede, d.nombre_distrito,
       COUNT(eq.id_equipo) AS equipos_con_incidencia
FROM Sede sd
INNER JOIN Empresa emp ON sd.id_empresa = emp.id_empresa
INNER JOIN Distrito d ON sd.id_distrito = d.id_distrito
INNER JOIN Equipo eq ON sd.id_sede = eq.id_sede
WHERE eq.estado_operativo IN ('En_Alerta', 'Inoperativo')
GROUP BY emp.razon_social, sd.nombre_sede, d.nombre_distrito
HAVING COUNT(eq.id_equipo) >= 1;
GO
SELECT eq.nombre_equipo, eq.marca, eq.modelo, eq.numero_serie,
       (SELECT COUNT(*) FROM Orden_Trabajo ot WHERE ot.id_equipo = eq.id_equipo) AS total_ordenes,
       (SELECT MAX(m.meses_garantia)
        FROM Orden_Trabajo ot INNER JOIN Mantenimiento m ON ot.id_orden = m.id_orden
        WHERE ot.id_equipo = eq.id_equipo) AS ultima_garantia_meses
FROM Equipo eq;
