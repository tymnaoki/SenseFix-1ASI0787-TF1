SELECT emp.razon_social, pl.nombre_plan, sus.periodicidad,
       COUNT(DISTINCT eq.id_equipo) AS equipos_registrados, pl.max_equipos,
       CAST(COUNT(DISTINCT eq.id_equipo) * 100.0 / pl.max_equipos AS DECIMAL(5,2)) AS pct_uso_equipos,
       ISNULL(SUM(pg.monto), 0) AS total_pagado_soles
FROM Empresa emp
INNER JOIN Suscripcion sus ON emp.id_empresa = sus.id_empresa AND sus.estado_suscripcion = 'Activa'
INNER JOIN Plan_Suscripcion pl ON sus.id_plan = pl.id_plan
LEFT JOIN Sede sd ON emp.id_empresa = sd.id_empresa
LEFT JOIN Equipo eq ON sd.id_sede = eq.id_sede
LEFT JOIN Pago pg ON sus.id_suscripcion = pg.id_suscripcion AND pg.estado_pago = 'Aprobado'
GROUP BY emp.razon_social, pl.nombre_plan, sus.periodicidad, pl.max_equipos
ORDER BY pct_uso_equipos DESC;
GO

SELECT emp.razon_social, pl.nombre_plan, SUM(pg.monto) AS facturacion_total
FROM Empresa emp
INNER JOIN Suscripcion sus ON emp.id_empresa = sus.id_empresa
INNER JOIN Plan_Suscripcion pl ON sus.id_plan = pl.id_plan
INNER JOIN Pago pg ON sus.id_suscripcion = pg.id_suscripcion
WHERE pg.estado_pago = 'Aprobado'
GROUP BY emp.razon_social, pl.nombre_plan
HAVING SUM(pg.monto) > (SELECT AVG(monto) FROM Pago WHERE estado_pago = 'Aprobado');
