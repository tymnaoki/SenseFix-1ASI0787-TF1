CREATE OR ALTER PROCEDURE usp_RegistrarSuscripcionYPago
    @id_empresa INT, @id_plan INT, @periodicidad VARCHAR(20),
    @metodo_pago VARCHAR(50), @numero_operacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM Empresa WHERE id_empresa = @id_empresa AND estado = 'Activa')
            THROW 50001, 'La empresa no existe o no está Activa.', 1;
        IF EXISTS (SELECT 1 FROM Suscripcion WHERE id_empresa = @id_empresa AND estado_suscripcion IN ('Activa', 'En_Gracia'))
            THROW 50002, 'La empresa ya tiene una suscripción vigente.', 1;

        DECLARE @monto DECIMAL(10,2), @fecha_inicio DATE = CAST(GETDATE() AS DATE), @fecha_fin DATE;
        SELECT @monto = CASE WHEN @periodicidad = 'Anual' THEN precio_anual ELSE precio_mensual END,
               @fecha_fin = CASE WHEN @periodicidad = 'Anual' THEN DATEADD(YEAR, 1, @fecha_inicio) ELSE DATEADD(MONTH, 1, @fecha_inicio) END
        FROM Plan_Suscripcion WHERE id_plan = @id_plan;

        IF @monto IS NULL THROW 50003, 'El plan especificado no existe.', 1;

        INSERT INTO Suscripcion (id_empresa, id_plan, fecha_inicio, fecha_fin, periodicidad, estado_suscripcion)
        VALUES (@id_empresa, @id_plan, @fecha_inicio, @fecha_fin, @periodicidad, 'Activa');

        DECLARE @id_suscripcion INT = SCOPE_IDENTITY();
        INSERT INTO Pago (id_suscripcion, monto, metodo_pago, numero_operacion, estado_pago)
        VALUES (@id_suscripcion, @monto, @metodo_pago, @numero_operacion, 'Aprobado');

        COMMIT TRANSACTION;
        SELECT @id_suscripcion AS id_suscripcion_generada, @monto AS monto_cobrado, @fecha_fin AS vigencia_hasta;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE usp_AgregarRepuestoMantenimiento
    @id_mantenimiento INT, @id_repuesto INT, @cantidad INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @stock INT, @precio DECIMAL(10,2);
        SELECT @stock = stock_disponible, @precio = precio_unitario
        FROM Repuesto WITH (UPDLOCK) WHERE id_repuesto = @id_repuesto;

        IF @stock IS NULL THROW 50020, 'El repuesto no existe en el catálogo.', 1;
        IF @stock < @cantidad THROW 50021, 'Stock insuficiente en almacén.', 1;

        INSERT INTO Detalle_Mantenimiento (id_mantenimiento, id_repuesto, cantidad, precio_cobrado)
        VALUES (@id_mantenimiento, @id_repuesto, @cantidad, @precio);

        UPDATE Repuesto SET stock_disponible = stock_disponible - @cantidad
        WHERE id_repuesto = @id_repuesto;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE usp_GenerarOrdenDesdeAlerta
    @id_alerta INT, @id_usuario_solicita INT, @id_cuadrilla INT, @fecha_programada DATETIME2(0)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @id_equipo INT, @id_empresa INT, @severidad VARCHAR(20), @desc_alerta VARCHAR(255);
        SELECT @id_equipo = e.id_equipo, @id_empresa = s.id_empresa,
               @severidad = a.nivel_severidad, @desc_alerta = a.descripcion
        FROM Alerta a
        INNER JOIN Sensor sn ON a.id_sensor = sn.id_sensor
        INNER JOIN Equipo e ON sn.id_equipo = e.id_equipo
        INNER JOIN Sede s ON e.id_sede = s.id_sede
        WHERE a.id_alerta = @id_alerta AND a.estado_alerta = 'Pendiente';

        IF @id_equipo IS NULL THROW 50010, 'La alerta no existe o ya fue procesada.', 1;

        DECLARE @id_tecnico INT;
        SELECT TOP 1 @id_tecnico = id_tecnico FROM Tecnico
        WHERE id_cuadrilla = @id_cuadrilla AND disponibilidad = 'Disponible' ORDER BY id_tecnico ASC;

        DECLARE @correlativo INT = ISNULL((SELECT MAX(id_orden) FROM Orden_Trabajo), 0) + 1;
        DECLARE @codigo_orden VARCHAR(30) = CONCAT('OT-2026-', RIGHT('00000' + CAST(@correlativo AS VARCHAR(5)), 5));
        DECLARE @prioridad VARCHAR(20) = CASE WHEN @severidad = 'Crítica' THEN 'Emergencia' ELSE 'Alta' END;
        DECLARE @estado_ini VARCHAR(20) = CASE WHEN @id_tecnico IS NOT NULL THEN 'Asignada' ELSE 'Pendiente' END;

        INSERT INTO Orden_Trabajo (codigo_orden, id_equipo, id_alerta, id_usuario_solicita, id_cuadrilla, id_tecnico_asignado, fecha_programada, prioridad, diagnostico_previo, estado_orden)
        VALUES (@codigo_orden, @id_equipo, @id_alerta, @id_usuario_solicita, @id_cuadrilla, @id_tecnico, @fecha_programada, @prioridad, @desc_alerta, @estado_ini);

        UPDATE Alerta SET estado_alerta = 'En_Revision' WHERE id_alerta = @id_alerta;
        UPDATE Equipo SET estado_operativo = 'En_Mantenimiento' WHERE id_equipo = @id_equipo;
        IF @id_tecnico IS NOT NULL UPDATE Tecnico SET disponibilidad = 'Ocupado' WHERE id_tecnico = @id_tecnico;

        COMMIT TRANSACTION;
        SELECT @codigo_orden AS codigo_orden, @estado_ini AS estado_orden, @id_tecnico AS tecnico_asignado;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER TRIGGER trg_AuditoriaEstadoOrden
ON Orden_Trabajo
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(estado_orden)
    BEGIN
        INSERT INTO Historial_Estado_Orden (id_orden, id_usuario_responsable, estado_anterior, estado_nuevo, fecha_cambio, comentario)
        SELECT i.id_orden, i.id_usuario_solicita, d.estado_orden, i.estado_orden, GETDATE(),
               CASE WHEN d.estado_orden IS NULL THEN 'Creación automática de orden'
                    ELSE CONCAT('Transición automática de ', d.estado_orden, ' a ', i.estado_orden) END
        FROM inserted i
        LEFT JOIN deleted d ON i.id_orden = d.id_orden
        WHERE d.estado_orden IS NULL OR d.estado_orden <> i.estado_orden;
    END
END;
GO

CREATE OR ALTER PROCEDURE usp_ReporteSaludOperativaClientes
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @id_emp INT, @razon VARCHAR(150), @alertas_pend INT, @ordenes_abiertas INT, @clasificacion VARCHAR(50);

        DECLARE cur_empresas CURSOR LOCAL FAST_FORWARD FOR
            SELECT id_empresa, razon_social FROM Empresa WHERE estado = 'Activa';

        OPEN cur_empresas;
        FETCH NEXT FROM cur_empresas INTO @id_emp, @razon;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @alertas_pend = COUNT(*)
            FROM Alerta a
            INNER JOIN Sensor sn ON a.id_sensor = sn.id_sensor
            INNER JOIN Equipo eq ON sn.id_equipo = eq.id_equipo
            INNER JOIN Sede sd ON eq.id_sede = sd.id_sede
            WHERE sd.id_empresa = @id_emp AND a.estado_alerta = 'Pendiente';

            SELECT @ordenes_abiertas = COUNT(*)
            FROM Orden_Trabajo ot
            INNER JOIN Equipo eq ON ot.id_equipo = eq.id_equipo
            INNER JOIN Sede sd ON eq.id_sede = sd.id_sede
            WHERE sd.id_empresa = @id_emp AND ot.estado_orden NOT IN ('Completada', 'Cancelada');

            IF @alertas_pend > 0
                SET @clasificacion = 'Riesgo Crítico - Atención Inmediata';
            ELSE IF @ordenes_abiertas > 0
                SET @clasificacion = 'En Seguimiento Técnico';
            ELSE
                SET @clasificacion = 'Operación Estable';

            PRINT CONCAT('Empresa: ', @razon, ' | Alertas Pendientes: ', @alertas_pend,
                         ' | Órdenes Abiertas: ', @ordenes_abiertas, ' | Estado: ', @clasificacion);

            FETCH NEXT FROM cur_empresas INTO @id_emp, @razon;
        END

        CLOSE cur_empresas;
        DEALLOCATE cur_empresas;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_empresas') >= 0
        BEGIN
            CLOSE cur_empresas;
            DEALLOCATE cur_empresas;
        END;
        THROW;
    END CATCH
END;