CREATE TABLE Empresa (
    id_empresa INT IDENTITY(1,1) CONSTRAINT PK_Empresa PRIMARY KEY,
    razon_social VARCHAR(150) NOT NULL,
    ruc CHAR(11) NOT NULL CONSTRAINT UQ_Empresa_RUC UNIQUE,
    rubro VARCHAR(50) NOT NULL,
    telefono_contacto VARCHAR(20) NOT NULL,
    correo_corporativo VARCHAR(100) NOT NULL,
    fecha_registro DATETIME2(0) NOT NULL CONSTRAINT DF_Empresa_Fecha DEFAULT GETDATE(),
    estado VARCHAR(20) NOT NULL CONSTRAINT DF_Empresa_Estado DEFAULT 'Activa'
        CONSTRAINT CK_Empresa_Estado CHECK (estado IN ('Activa', 'Suspendida', 'Inactiva'))
);

CREATE TABLE Plan_Suscripcion (
    id_plan INT IDENTITY(1,1) CONSTRAINT PK_Plan_Suscripcion PRIMARY KEY,
    nombre_plan VARCHAR(50) NOT NULL CONSTRAINT UQ_Plan_Nombre UNIQUE,
    precio_mensual DECIMAL(10,2) NOT NULL CONSTRAINT CK_Plan_PrecioM CHECK (precio_mensual >= 0),
    precio_anual DECIMAL(10,2) NOT NULL CONSTRAINT CK_Plan_PrecioA CHECK (precio_anual >= 0),
    max_equipos INT NOT NULL CONSTRAINT CK_Plan_Equipos CHECK (max_equipos > 0),
    max_sensores INT NOT NULL CONSTRAINT CK_Plan_Sensores CHECK (max_sensores > 0),
    descripcion VARCHAR(255) NULL
);

CREATE TABLE Suscripcion (
    id_suscripcion INT IDENTITY(1,1) CONSTRAINT PK_Suscripcion PRIMARY KEY,
    id_empresa INT NOT NULL CONSTRAINT FK_Suscripcion_Empresa REFERENCES Empresa(id_empresa),
    id_plan INT NOT NULL CONSTRAINT FK_Suscripcion_Plan REFERENCES Plan_Suscripcion(id_plan),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    periodicidad VARCHAR(20) NOT NULL CONSTRAINT CK_Suscripcion_Periodicidad CHECK (periodicidad IN ('Mensual', 'Anual')),
    estado_suscripcion VARCHAR(20) NOT NULL CONSTRAINT DF_Suscripcion_Estado DEFAULT 'Activa'
        CONSTRAINT CK_Suscripcion_Estado CHECK (estado_suscripcion IN ('Activa', 'Vencida', 'Cancelada', 'En_Gracia')),
    CONSTRAINT CK_Suscripcion_Fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE Pago (
    id_pago INT IDENTITY(1,1) CONSTRAINT PK_Pago PRIMARY KEY,
    id_suscripcion INT NOT NULL CONSTRAINT FK_Pago_Suscripcion REFERENCES Suscripcion(id_suscripcion),
    fecha_pago DATETIME2(0) NOT NULL CONSTRAINT DF_Pago_Fecha DEFAULT GETDATE(),
    monto DECIMAL(10,2) NOT NULL CONSTRAINT CK_Pago_Monto CHECK (monto > 0),
    metodo_pago VARCHAR(50) NOT NULL CONSTRAINT CK_Pago_Metodo CHECK (metodo_pago IN ('Tarjeta_Credito', 'Transferencia', 'Yape', 'Plin')),
    numero_operacion VARCHAR(100) NOT NULL,
    estado_pago VARCHAR(20) NOT NULL CONSTRAINT DF_Pago_Estado DEFAULT 'Aprobado'
        CONSTRAINT CK_Pago_Estado CHECK (estado_pago IN ('Aprobado', 'Pendiente', 'Rechazado'))
);

CREATE TABLE Distrito (
    id_distrito INT IDENTITY(1,1) CONSTRAINT PK_Distrito PRIMARY KEY,
    nombre_distrito VARCHAR(80) NOT NULL,
    provincia VARCHAR(80) NOT NULL,
    departamento VARCHAR(80) NOT NULL CONSTRAINT DF_Distrito_Dep DEFAULT 'Lima'
);

CREATE TABLE Sede (
    id_sede INT IDENTITY(1,1) CONSTRAINT PK_Sede PRIMARY KEY,
    id_empresa INT NOT NULL CONSTRAINT FK_Sede_Empresa REFERENCES Empresa(id_empresa),
    id_distrito INT NOT NULL CONSTRAINT FK_Sede_Distrito REFERENCES Distrito(id_distrito),
    nombre_sede VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    responsable_local VARCHAR(100) NOT NULL,
    telefono_sede VARCHAR(20) NOT NULL
);

CREATE TABLE Usuario (
    id_usuario INT IDENTITY(1,1) CONSTRAINT PK_Usuario PRIMARY KEY,
    id_sede INT NULL CONSTRAINT FK_Usuario_Sede REFERENCES Sede(id_sede),
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL CONSTRAINT UQ_Usuario_Email UNIQUE,
    clave_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(30) NOT NULL CONSTRAINT CK_Usuario_Rol CHECK (rol IN ('Administrador_Empresa', 'Encargado_Sede', 'Coordinador_Tecnico')),
    telefono VARCHAR(20) NULL,
    estado VARCHAR(20) NOT NULL CONSTRAINT DF_Usuario_Estado DEFAULT 'Activo'
        CONSTRAINT CK_Usuario_Estado CHECK (estado IN ('Activo', 'Bloqueado', 'Inactivo'))
);

CREATE TABLE Tipo_Equipo (
    id_tipo_equipo INT IDENTITY(1,1) CONSTRAINT PK_Tipo_Equipo PRIMARY KEY,
    nombre_tipo VARCHAR(60) NOT NULL CONSTRAINT UQ_TipoEquipo_Nombre UNIQUE,
    descripcion VARCHAR(255) NOT NULL
);

CREATE TABLE Equipo (
    id_equipo INT IDENTITY(1,1) CONSTRAINT PK_Equipo PRIMARY KEY,
    id_sede INT NOT NULL CONSTRAINT FK_Equipo_Sede REFERENCES Sede(id_sede),
    id_tipo_equipo INT NOT NULL CONSTRAINT FK_Equipo_TipoEquipo REFERENCES Tipo_Equipo(id_tipo_equipo),
    nombre_equipo VARCHAR(100) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    numero_serie VARCHAR(100) NOT NULL CONSTRAINT UQ_Equipo_Serie UNIQUE,
    fecha_instalacion DATE NOT NULL,
    estado_operativo VARCHAR(20) NOT NULL CONSTRAINT DF_Equipo_Estado DEFAULT 'Operativo'
        CONSTRAINT CK_Equipo_Estado CHECK (estado_operativo IN ('Operativo', 'En_Alerta', 'En_Mantenimiento', 'Inoperativo'))
);

CREATE TABLE Tipo_Variable (
    id_tipo_variable INT IDENTITY(1,1) CONSTRAINT PK_Tipo_Variable PRIMARY KEY,
    nombre_variable VARCHAR(50) NOT NULL CONSTRAINT UQ_TipoVariable_Nombre UNIQUE,
    unidad_medida VARCHAR(15) NOT NULL
);

CREATE TABLE Sensor (
    id_sensor INT IDENTITY(1,1) CONSTRAINT PK_Sensor PRIMARY KEY,
    id_equipo INT NOT NULL CONSTRAINT FK_Sensor_Equipo REFERENCES Equipo(id_equipo),
    id_tipo_variable INT NOT NULL CONSTRAINT FK_Sensor_TipoVariable REFERENCES Tipo_Variable(id_tipo_variable),
    codigo_sensor VARCHAR(50) NOT NULL CONSTRAINT UQ_Sensor_Codigo UNIQUE,
    umbral_minimo DECIMAL(8,2) NOT NULL,
    umbral_maximo DECIMAL(8,2) NOT NULL,
    frecuencia_lectura_min INT NOT NULL CONSTRAINT DF_Sensor_Frecuencia DEFAULT 60,
    estado_sensor VARCHAR(20) NOT NULL CONSTRAINT DF_Sensor_Estado DEFAULT 'Activo'
        CONSTRAINT CK_Sensor_Estado CHECK (estado_sensor IN ('Activo', 'Desconectado', 'Falla_Calibracion')),
    CONSTRAINT CK_Sensor_Umbrales CHECK (umbral_maximo > umbral_minimo)
);

CREATE TABLE Alerta (
    id_alerta INT IDENTITY(1,1) CONSTRAINT PK_Alerta PRIMARY KEY,
    id_sensor INT NOT NULL CONSTRAINT FK_Alerta_Sensor REFERENCES Sensor(id_sensor),
    fecha_hora DATETIME2(0) NOT NULL CONSTRAINT DF_Alerta_Fecha DEFAULT GETDATE(),
    valor_registrado DECIMAL(8,2) NOT NULL,
    nivel_severidad VARCHAR(20) NOT NULL CONSTRAINT CK_Alerta_Severidad CHECK (nivel_severidad IN ('Advertencia', 'Crítica')),
    descripcion VARCHAR(255) NOT NULL,
    estado_alerta VARCHAR(20) NOT NULL CONSTRAINT DF_Alerta_Estado DEFAULT 'Pendiente'
        CONSTRAINT CK_Alerta_Estado CHECK (estado_alerta IN ('Pendiente', 'En_Revision', 'Atendida', 'Descartada'))
);

CREATE TABLE Cuadrilla (
    id_cuadrilla INT IDENTITY(1,1) CONSTRAINT PK_Cuadrilla PRIMARY KEY,
    nombre_cuadrilla VARCHAR(100) NOT NULL,
    especialidad VARCHAR(50) NOT NULL CONSTRAINT CK_Cuadrilla_Esp CHECK (especialidad IN ('Refrigeracion', 'Electromecanica', 'Electricidad')),
    telefono_cuadrilla VARCHAR(20) NOT NULL,
    estado VARCHAR(20) NOT NULL CONSTRAINT DF_Cuadrilla_Estado DEFAULT 'Disponible'
        CONSTRAINT CK_Cuadrilla_Estado CHECK (estado IN ('Disponible', 'En_Servicio', 'Fuera_Turno'))
);

CREATE TABLE Zona_Cobertura (
    id_zona_cobertura INT IDENTITY(1,1) CONSTRAINT PK_Zona_Cobertura PRIMARY KEY,
    id_cuadrilla INT NOT NULL CONSTRAINT FK_Zona_Cuadrilla REFERENCES Cuadrilla(id_cuadrilla),
    id_distrito INT NOT NULL CONSTRAINT FK_Zona_Distrito REFERENCES Distrito(id_distrito),
    prioridad_zona VARCHAR(20) NOT NULL CONSTRAINT DF_Zona_Prioridad DEFAULT 'Principal'
        CONSTRAINT CK_Zona_Prioridad CHECK (prioridad_zona IN ('Principal', 'Secundaria')),
    estado VARCHAR(20) NOT NULL CONSTRAINT DF_Zona_Estado DEFAULT 'Activa'
        CONSTRAINT CK_Zona_Estado CHECK (estado IN ('Activa', 'Inactiva')),
    CONSTRAINT UQ_Zona_Cuadrilla_Distrito UNIQUE (id_cuadrilla, id_distrito)
);

CREATE TABLE Tecnico (
    id_tecnico INT IDENTITY(1,1) CONSTRAINT PK_Tecnico PRIMARY KEY,
    id_cuadrilla INT NOT NULL CONSTRAINT FK_Tecnico_Cuadrilla REFERENCES Cuadrilla(id_cuadrilla),
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    dni CHAR(8) NOT NULL CONSTRAINT UQ_Tecnico_DNI UNIQUE,
    especialidad_individual VARCHAR(50) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    disponibilidad VARCHAR(20) NOT NULL CONSTRAINT DF_Tecnico_Disp DEFAULT 'Disponible'
        CONSTRAINT CK_Tecnico_Disp CHECK (disponibilidad IN ('Disponible', 'En_Ruta', 'Ocupado', 'Vacaciones'))
);

CREATE TABLE Orden_Trabajo (
    id_orden INT IDENTITY(1,1) CONSTRAINT PK_Orden_Trabajo PRIMARY KEY,
    codigo_orden VARCHAR(30) NOT NULL CONSTRAINT UQ_Orden_Codigo UNIQUE,
    id_equipo INT NOT NULL CONSTRAINT FK_Orden_Equipo REFERENCES Equipo(id_equipo),
    id_alerta INT NULL CONSTRAINT FK_Orden_Alerta REFERENCES Alerta(id_alerta),
    id_usuario_solicita INT NOT NULL CONSTRAINT FK_Orden_Usuario REFERENCES Usuario(id_usuario),
    id_cuadrilla INT NOT NULL CONSTRAINT FK_Orden_Cuadrilla REFERENCES Cuadrilla(id_cuadrilla),
    id_tecnico_asignado INT NULL CONSTRAINT FK_Orden_Tecnico REFERENCES Tecnico(id_tecnico),
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Orden_FechaC DEFAULT GETDATE(),
    fecha_programada DATETIME2(0) NOT NULL,
    prioridad VARCHAR(20) NOT NULL CONSTRAINT CK_Orden_Prioridad CHECK (prioridad IN ('Baja', 'Media', 'Alta', 'Emergencia')),
    diagnostico_previo VARCHAR(500) NULL,
    estado_orden VARCHAR(20) NOT NULL CONSTRAINT DF_Orden_Estado DEFAULT 'Pendiente'
        CONSTRAINT CK_Orden_Estado CHECK (estado_orden IN ('Pendiente', 'Asignada', 'En_Camino', 'En_Proceso', 'Completada', 'Cancelada'))
);

CREATE TABLE Historial_Estado_Orden (
    id_historial INT IDENTITY(1,1) CONSTRAINT PK_Historial_Estado_Orden PRIMARY KEY,
    id_orden INT NOT NULL CONSTRAINT FK_Historial_Orden REFERENCES Orden_Trabajo(id_orden),
    id_usuario_responsable INT NULL CONSTRAINT FK_Historial_Usuario REFERENCES Usuario(id_usuario),
    estado_anterior VARCHAR(20) NULL,
    estado_nuevo VARCHAR(20) NOT NULL CONSTRAINT CK_Historial_EstadoNuevo CHECK (estado_nuevo IN ('Pendiente', 'Asignada', 'En_Camino', 'En_Proceso', 'Completada', 'Cancelada')),
    fecha_cambio DATETIME2(0) NOT NULL CONSTRAINT DF_Historial_Fecha DEFAULT GETDATE(),
    comentario VARCHAR(255) NULL
);

CREATE TABLE Evidencia_Multimedia (
    id_evidencia INT IDENTITY(1,1) CONSTRAINT PK_Evidencia_Multimedia PRIMARY KEY,
    id_orden INT NOT NULL CONSTRAINT FK_Evidencia_Orden REFERENCES Orden_Trabajo(id_orden),
    tipo_archivo VARCHAR(20) NOT NULL CONSTRAINT CK_Evidencia_Tipo CHECK (tipo_archivo IN ('Imagen', 'Video')),
    etapa VARCHAR(20) NOT NULL CONSTRAINT CK_Evidencia_Etapa CHECK (etapa IN ('Antes_Atencion', 'Despues_Atencion')),
    url_archivo VARCHAR(300) NOT NULL,
    fecha_subida DATETIME2(0) NOT NULL CONSTRAINT DF_Evidencia_Fecha DEFAULT GETDATE()
);

CREATE TABLE Mantenimiento (
    id_mantenimiento INT IDENTITY(1,1) CONSTRAINT PK_Mantenimiento PRIMARY KEY,
    id_orden INT NOT NULL CONSTRAINT UQ_Mantenimiento_Orden UNIQUE
        CONSTRAINT FK_Mantenimiento_Orden REFERENCES Orden_Trabajo(id_orden),
    id_tecnico INT NOT NULL CONSTRAINT FK_Mantenimiento_Tecnico REFERENCES Tecnico(id_tecnico),
    fecha_inicio DATETIME2(0) NOT NULL,
    fecha_fin DATETIME2(0) NOT NULL,
    tipo_mantenimiento VARCHAR(30) NOT NULL CONSTRAINT CK_Mant_Tipo CHECK (tipo_mantenimiento IN ('Preventivo', 'Correctivo')),
    descripcion_trabajo VARCHAR(500) NOT NULL,
    observaciones_tecnicas VARCHAR(500) NULL,
    tiempo_labor_horas DECIMAL(4,2) NOT NULL CONSTRAINT CK_Mant_Horas CHECK (tiempo_labor_horas > 0),
    costo_mano_obra DECIMAL(10,2) NOT NULL CONSTRAINT CK_Mant_Costo CHECK (costo_mano_obra >= 0),
    meses_garantia INT NOT NULL CONSTRAINT DF_Mant_Garantia DEFAULT 3 CONSTRAINT CK_Mant_Garantia CHECK (meses_garantia >= 0),
    CONSTRAINT CK_Mantenimiento_Fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE Proveedor_Repuesto (
    id_proveedor INT IDENTITY(1,1) CONSTRAINT PK_Proveedor_Repuesto PRIMARY KEY,
    razon_social VARCHAR(150) NOT NULL,
    ruc CHAR(11) NOT NULL CONSTRAINT UQ_Proveedor_RUC UNIQUE,
    telefono VARCHAR(15) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    estado VARCHAR(20) NOT NULL CONSTRAINT DF_Proveedor_Estado DEFAULT 'Activo'
        CONSTRAINT CK_Proveedor_Estado CHECK (estado IN ('Activo', 'Inactivo'))
);

CREATE TABLE Repuesto (
    id_repuesto INT IDENTITY(1,1) CONSTRAINT PK_Repuesto PRIMARY KEY,
    id_proveedor INT NOT NULL CONSTRAINT FK_Repuesto_Proveedor REFERENCES Proveedor_Repuesto(id_proveedor),
    codigo_parte VARCHAR(50) NOT NULL CONSTRAINT UQ_Repuesto_CodigoParte UNIQUE,
    nombre_repuesto VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo_compatible VARCHAR(100) NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL CONSTRAINT CK_Repuesto_Precio CHECK (precio_unitario > 0),
    stock_disponible INT NOT NULL CONSTRAINT DF_Repuesto_Stock DEFAULT 0 CONSTRAINT CK_Repuesto_Stock CHECK (stock_disponible >= 0)
);

CREATE TABLE Detalle_Mantenimiento (
    id_detalle INT IDENTITY(1,1) CONSTRAINT PK_Detalle_Mantenimiento PRIMARY KEY,
    id_mantenimiento INT NOT NULL CONSTRAINT FK_Detalle_Mantenimiento REFERENCES Mantenimiento(id_mantenimiento),
    id_repuesto INT NOT NULL CONSTRAINT FK_Detalle_Repuesto REFERENCES Repuesto(id_repuesto),
    cantidad INT NOT NULL CONSTRAINT CK_Detalle_Cantidad CHECK (cantidad > 0),
    precio_cobrado DECIMAL(10,2) NOT NULL CONSTRAINT CK_Detalle_Precio CHECK (precio_cobrado > 0),
    subtotal AS (CAST(cantidad * precio_cobrado AS DECIMAL(10,2))) PERSISTED,
    CONSTRAINT UQ_Detalle_Mant_Repuesto UNIQUE (id_mantenimiento, id_repuesto)
);