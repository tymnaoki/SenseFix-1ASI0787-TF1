-- 1. Distritos
INSERT INTO Distrito (nombre_distrito, provincia, departamento) VALUES
('Santiago de Surco', 'Lima', 'Lima'),
('Miraflores', 'Lima', 'Lima'),
('San Isidro', 'Lima', 'Lima'),
('San Vicente de Cañete', 'Cañete', 'Lima');

-- 2. Empresas B2B
INSERT INTO Empresa (razon_social, ruc, rubro, telefono_contacto, correo_corporativo) VALUES
('Minimarket El Ahorro S.A.C.', '20601234561', 'Minimarket', '987654321', 'admin@elahorro.pe'),
('Consorcio Edificio Torre Sur S.A.C.', '20609876542', 'Inmobiliario', '987111222', 'gerencia@torresur.pe'),
('MontFit Healthy Bar E.I.R.L.', '20605554443', 'Restaurante', '987333444', 'contacto@montfit.pe');

-- 3. Planes de Suscripción
INSERT INTO Plan_Suscripcion (nombre_plan, precio_mensual, precio_anual, max_equipos, max_sensores, descripcion) VALUES
('Básico', 149.00, 1490.00, 5, 10, 'Monitoreo esencial para bodegas y comercios pequeños'),
('Profesional', 299.00, 2990.00, 15, 35, 'Alertas prioritarias y despacho de cuadrillas para cadenas y edificios'),
('Empresarial', 599.00, 5990.00, 50, 120, 'Cobertura total multi-sede con reportes analíticos avanzados');

-- 4. Suscripciones
INSERT INTO Suscripcion (id_empresa, id_plan, fecha_inicio, fecha_fin, periodicidad, estado_suscripcion) VALUES
(1, 1, '2026-09-01', '2027-09-01', 'Anual', 'Activa'),
(2, 2, '2026-10-01', '2027-10-01', 'Anual', 'Activa'),
(3, 1, '2026-11-01', '2026-12-01', 'Mensual', 'Activa');

-- 5. Pagos
INSERT INTO Pago (id_suscripcion, fecha_pago, monto, metodo_pago, numero_operacion, estado_pago) VALUES
(1, '2026-09-01 10:15:00', 1490.00, 'Transferencia', 'OP-BCP-998811', 'Aprobado'),
(2, '2026-10-01 14:30:00', 2990.00, 'Tarjeta_Credito', 'OP-VISA-776622', 'Aprobado'),
(3, '2026-11-01 09:05:00', 149.00, 'Yape', 'OP-YAPE-445533', 'Aprobado');

-- 6. Sedes
INSERT INTO Sede (id_empresa, id_distrito, nombre_sede, direccion, responsable_local, telefono_sede) VALUES
(1, 1, 'Sede Surco Principal', 'Av. Caminos del Inca 1420', 'Carlos Mendoza', '014451122'),
(2, 2, 'Torre Residencial Miraflores', 'Av. José Pardo 850', 'José Giomar Silva', '014463344'),
(3, 3, 'Local MontFit San Isidro', 'Calle Las Begonias 415', 'José Montoya', '014475566');

-- 7. Usuarios
INSERT INTO Usuario (id_sede, nombres, apellidos, correo_electronico, clave_hash, rol, telefono) VALUES
(1, 'Carlos', 'Mendoza Ruiz', 'cmendoza@elahorro.pe', 'SHA256_HASH_01', 'Administrador_Empresa', '999111001'),
(2, 'José Giomar', 'Silva Palomino', 'jsilva@torresur.pe', 'SHA256_HASH_02', 'Encargado_Sede', '999111002'),
(3, 'José', 'Montoya Paredes', 'jmontoya@montfit.pe', 'SHA256_HASH_03', 'Administrador_Empresa', '999111003'),
(NULL, 'Daniel Josué', 'Yataco Blas', 'dyataco@sensefix.pe', 'SHA256_HASH_04', 'Coordinador_Tecnico', '999111004');

-- 8. Tipos de Equipo
INSERT INTO Tipo_Equipo (nombre_tipo, descripcion) VALUES
('Congelador', 'Equipo de conservación de productos congelados por debajo de -15 °C'),
('Refrigerador', 'Exhibidor o cámara de refrigeración comercial entre 0 °C y 5 °C'),
('Ascensor', 'Sistema de transporte vertical electromecánico para edificios'),
('Bomba_Agua', 'Equipo hidroneumático de impulsión de agua potable');

-- 9. Equipos
INSERT INTO Equipo (id_sede, id_tipo_equipo, nombre_equipo, marca, modelo, numero_serie, fecha_instalacion, estado_operativo) VALUES
(1, 1, 'Congeladora Carnes 01', 'Coldex', 'CF-420PRO', 'SN-CDX-2025-001', '2025-05-10', 'En_Alerta'),
(2, 3, 'Ascensor Panorámico A', 'Schindler', '3300-XL', 'SN-SCH-2024-088', '2024-03-15', 'Operativo'),
(3, 2, 'Refrigeradora Insumos Proteicos', 'LG Commercial', 'GR-B247', 'SN-LGC-2025-312', '2025-08-20', 'En_Alerta'),
(1, 2, 'Exhibidor Bebidas 02', 'Imbera', 'VR-19', 'SN-IMB-2025-774', '2025-06-01', 'Operativo');

-- 10. Tipos de Variable
INSERT INTO Tipo_Variable (nombre_variable, unidad_medida) VALUES
('Temperatura', '°C'),
('Vibracion', 'mm/s'),
('Corriente', 'A'),
('Voltaje', 'V');

-- 11. Sensores
INSERT INTO Sensor (id_equipo, id_tipo_variable, codigo_sensor, umbral_minimo, umbral_maximo, frecuencia_lectura_min) VALUES
(1, 1, 'SENS-TEMP-001', -22.00, -15.00, 60),
(2, 2, 'SENS-VIB-002', 0.10, 4.50, 1440),
(3, 1, 'SENS-TEMP-003', 1.00, 5.00, 60),
(4, 3, 'SENS-AMP-004', 1.50, 6.00, 60);

-- 12. Alertas
INSERT INTO Alerta (id_sensor, fecha_hora, valor_registrado, nivel_severidad, descripcion, estado_alerta) VALUES
(1, '2026-11-28 08:30:00', -6.40, 'Crítica', 'Temperatura de congeladora superó umbral máximo (-15 °C)', 'Pendiente'),
(3, '2026-11-28 09:15:00', 8.90, 'Crítica', 'Ruptura de cadena de frío en refrigeradora de insumos', 'Atendida'),
(2, '2026-11-27 16:00:00', 4.10, 'Advertencia', 'Vibración cercana al límite superior en motor de ascensor', 'Atendida');

-- 13. Cuadrillas
INSERT INTO Cuadrilla (nombre_cuadrilla, especialidad, telefono_cuadrilla, estado) VALUES
('Cuadrilla Frío Lima Sur', 'Refrigeracion', '988001100', 'Disponible'),
('Cuadrilla Electromecánica Central', 'Electromecanica', '988002200', 'Disponible');

-- 14. Zonas de Cobertura
INSERT INTO Zona_Cobertura (id_cuadrilla, id_distrito, prioridad_zona) VALUES
(1, 1, 'Principal'),
(1, 3, 'Secundaria'),
(2, 2, 'Principal'),
(2, 1, 'Secundaria');

-- 15. Técnicos
INSERT INTO Tecnico (id_cuadrilla, nombres, apellidos, dni, especialidad_individual, telefono, correo) VALUES
(1, 'Harold Stevie', 'Torpoco Bendezu', '72345678', 'Frigorista Industrial Senior', '977112233', 'htorpoco@sensefix.pe'),
(1, 'Luis Alberto', 'Quispe Ramos', '73456789', 'Técnico en Refrigeración', '977223344', 'lquispe@sensefix.pe'),
(2, 'Marco Antonio', 'Rojas Díaz', '74567890', 'Ingeniero Electromecánico', '977334455', 'mrojas@sensefix.pe');

-- 16. Órdenes de Trabajo
INSERT INTO Orden_Trabajo (codigo_orden, id_equipo, id_alerta, id_usuario_solicita, id_cuadrilla, id_tecnico_asignado, fecha_creacion, fecha_programada, prioridad, diagnostico_previo, estado_orden) VALUES
('OT-2026-00001', 3, 2, 3, 1, 1, '2026-11-28 09:20:00', '2026-11-28 11:00:00', 'Emergencia', 'Temperatura 8.9 °C detectada por SENS-TEMP-003', 'Completada'),
('OT-2026-00002', 2, 3, 2, 2, 3, '2026-11-27 16:15:00', '2026-11-27 18:00:00', 'Alta', 'Vibración elevada 4.1 mm/s en cabina principal', 'Completada'),
('OT-2026-00003', 1, 1, 1, 1, 2, '2026-11-28 08:40:00', '2026-11-28 10:30:00', 'Emergencia', 'Descongelamiento abrupto en Congeladora Carnes 01', 'En_Proceso');

-- 17. Historial de Estados de Orden
INSERT INTO Historial_Estado_Orden (id_orden, id_usuario_responsable, estado_anterior, estado_nuevo, fecha_cambio, comentario) VALUES
(1, 4, NULL, 'Pendiente', '2026-11-28 09:20:00', 'Orden creada desde alerta crítica'),
(1, 4, 'Pendiente', 'Asignada', '2026-11-28 09:25:00', 'Asignado técnico Harold Torpoco por cercanía'),
(1, NULL, 'Asignada', 'Completada', '2026-11-28 12:30:00', 'Reparación concluida y verificada');

-- 18. Evidencia Multimedia
INSERT INTO Evidencia_Multimedia (id_orden, tipo_archivo, etapa, url_archivo) VALUES
(1, 'Imagen', 'Antes_Atencion', 'https://storage.sensefix.pe/evidencias/ot001_antes_termostato.jpg'),
(1, 'Imagen', 'Despues_Atencion', 'https://storage.sensefix.pe/evidencias/ot001_despues_reparado.jpg');

-- 19. Mantenimientos
INSERT INTO Mantenimiento (id_orden, id_tecnico, fecha_inicio, fecha_fin, tipo_mantenimiento, descripcion_trabajo, observaciones_tecnicas, tiempo_labor_horas, costo_mano_obra, meses_garantia) VALUES
(1, 1, '2026-11-28 11:05:00', '2026-11-28 12:30:00', 'Correctivo', 'Reemplazo de termostato digital y recarga de gas refrigerante R134a', 'Mantener rejilla posterior despejada a 15 cm', 1.42, 120.00, 6),
(2, 3, '2026-11-27 18:10:00', '2026-11-27 20:10:00', 'Preventivo', 'Ajuste de guías de contrapeso y lubricación de polea tractora', 'Sin desgaste crítico en cables de acero', 2.00, 180.00, 3);

-- 20. Proveedores de Repuestos
INSERT INTO Proveedor_Repuesto (razon_social, ruc, telefono, correo) VALUES
('Frío Industrial Perú S.A.C.', '20512345678', '013324455', 'ventas@frioindustrial.pe'),
('Electromecánica del Sur S.R.L.', '20587654321', '013328899', 'cotizaciones@electrosur.pe');

-- 21. Repuestos
INSERT INTO Repuesto (id_proveedor, codigo_parte, nombre_repuesto, categoria, marca, modelo_compatible, precio_unitario, stock_disponible) VALUES
(1, 'PART-THM-902', 'Termostato Digital Programable', 'Refrigeracion', 'Danfoss', 'Coldex / LG Commercial', 95.00, 20),
(1, 'PART-GAS-134', 'Carga Gas Refrigerante R134a (1kg)', 'Refrigeracion', 'DuPont', 'Universal Refrigeración', 65.00, 35),
(2, 'PART-ROD-6205', 'Rodamiento Sellado Alta Carga', 'Mecanico', 'SKF', 'Schindler 3300', 80.00, 15);

-- 22. Detalle de Mantenimiento
INSERT INTO Detalle_Mantenimiento (id_mantenimiento, id_repuesto, cantidad, precio_cobrado) VALUES
(1, 1, 1, 95.00),
(1, 2, 1, 65.00),
(2, 3, 2, 80.00);
GO