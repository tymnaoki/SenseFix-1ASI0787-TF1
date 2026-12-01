SELECT c.nombre_cuadrilla, c.especialidad,
       STRING_AGG(d.nombre_distrito, ', ') AS distritos_cubiertos,
       COUNT(DISTINCT ot.id_orden) AS ordenes_completadas,
       CAST(AVG(CAST(DATEDIFF(MINUTE, ot.fecha_creacion, m.fecha_fin) AS FLOAT) / 60.0) AS DECIMAL(6,2)) AS mttr_horas,
       RANK() OVER (ORDER BY AVG(CAST(DATEDIFF(MINUTE, ot.fecha_creacion, m.fecha_fin) AS FLOAT)) ASC) AS ranking_rapidez
FROM Cuadrilla c
INNER JOIN Zona_Cobertura zc ON c.id_cuadrilla = zc.id_cuadrilla
INNER JOIN Distrito d ON zc.id_distrito = d.id_distrito
INNER JOIN Orden_Trabajo ot ON c.id_cuadrilla = ot.id_cuadrilla AND ot.estado_orden = 'Completada'
INNER JOIN Mantenimiento m ON ot.id_orden = m.id_orden
GROUP BY c.id_cuadrilla, c.nombre_cuadrilla, c.especialidad;
GO

SELECT ot.codigo_orden, eq.nombre_equipo, h.estado_anterior, h.estado_nuevo, h.fecha_cambio,
       COUNT(ev.id_evidencia) AS total_evidencias_adjuntas
FROM Orden_Trabajo ot
INNER JOIN Equipo eq ON ot.id_equipo = eq.id_equipo
INNER JOIN Historial_Estado_Orden h ON ot.id_orden = h.id_orden
LEFT JOIN Evidencia_Multimedia ev ON ot.id_orden = ev.id_orden
GROUP BY ot.codigo_orden, eq.nombre_equipo, h.estado_anterior, h.estado_nuevo, h.fecha_cambio
ORDER BY ot.codigo_orden, h.fecha_cambio ASC;
GO

SELECT c.nombre_cuadrilla, t.nombres + ' ' + t.apellidos AS tecnico, t.especialidad_individual,
       t.disponibilidad, COUNT(ot.id_orden) AS ordenes_historicas
FROM Cuadrilla c
INNER JOIN Tecnico t ON c.id_cuadrilla = t.id_cuadrilla
LEFT JOIN Orden_Trabajo ot ON t.id_tecnico = ot.id_tecnico_asignado
GROUP BY c.nombre_cuadrilla, t.nombres, t.apellidos, t.especialidad_individual, t.disponibilidad
HAVING COUNT(ot.id_orden) >= 0
ORDER BY ordenes_historicas DESC;