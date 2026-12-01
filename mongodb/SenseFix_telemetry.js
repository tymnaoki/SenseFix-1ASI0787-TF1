// ============================================================================
// SENSEFIX - BASE DE DATOS NO RELACIONAL (MongoDB)
// Base de datos: SenseFixTelemetryDB
// ============================================================================

use SenseFixTelemetryDB;
db.createCollection("lecturas_telemetria", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_sensor", "id_equipo", "codigo_sensor", "variable", "valor", "unidad", "estado_umbral", "timestamp"],
      properties: {
        id_sensor: {
          bsonType: "int",
          minimum: 1,
          description: "Identificador entero referenciado a la tabla Sensor en SQL Server."
        },
        id_equipo: {
          bsonType: "int",
          minimum: 1,
          description: "Identificador entero referenciado a la tabla Equipo en SQL Server."
        },
        codigo_sensor: {
          bsonType: "string",
          description: "Código de serie o MAC único del dispositivo IoT."
        },
        variable: {
          enum: ["Temperatura", "Vibracion", "Corriente", "Voltaje", "Horas_Uso"],
          description: "Magnitud física estandarizada según catálogo Tipo_Variable."
        },
        valor: {
          bsonType: ["double", "int"],
          description: "Valor numérico capturado por el sensor."
        },
        unidad: {
          bsonType: "string",
          description: "Unidad de medida oficial (°C, mm/s, A, V, Horas)."
        },
        estado_umbral: {
          enum: ["Normal", "Advertencia", "Critico"],
          description: "Clasificación visual inmediata para el panel de control (HU-02)."
        },
        timestamp: {
          bsonType: "date",
          description: "Marca temporal UTC exacta de la lectura."
        },
        metadatos_hardware: {
          bsonType: "object",
          properties: {
            bateria_pct: { bsonType: "int", minimum: 0, maximum: 100 },
            senal_rssi: { bsonType: "int" },
            firmware: { bsonType: "string" }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.createCollection("resumen_diario_equipo", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_equipo", "id_empresa", "fecha_resumen", "metricas", "total_alertas"],
      properties: {
        id_equipo: {
          bsonType: "int",
          minimum: 1,
          description: "Identificador del equipo crítico en SQL Server."
        },
        id_empresa: {
          bsonType: "int",
          minimum: 1,
          description: "Identificador multi-tenant de la empresa cliente."
        },
        fecha_resumen: {
          bsonType: "string",
          pattern: "^[0-9]{4}-[0-9]{2}-[0-9]{2}$",
          description: "Fecha consolidada en formato ISO YYYY-MM-DD."
        },
        metricas: {
          bsonType: "object",
          required: ["valor_min", "valor_max", "valor_promedio", "total_lecturas"],
          properties: {
            valor_min: { bsonType: ["double", "int"] },
            valor_max: { bsonType: ["double", "int"] },
            valor_promedio: { bsonType: ["double", "int"] },
            total_lecturas: { bsonType: "int", minimum: 1 }
          }
        },
        ultimas_lecturas: {
          bsonType: "array",
          maxItems: 24,
          description: "Subconjunto acotado con las últimas lecturas horarias del día."
        },
        total_alertas: {
          bsonType: "int",
          minimum: 0
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});


db.lecturas_telemetria.insertMany([
  {
    id_sensor: NumberInt(1),
    id_equipo: NumberInt(1),
    id_sede: NumberInt(1),
    codigo_sensor: "SENS-TEMP-001",
    variable: "Temperatura",
    valor: -18.5,
    unidad: "°C",
    estado_umbral: "Normal",
    timestamp: new Date("2026-11-28T07:00:00Z"),
    contexto_equipo: {
      nombre_equipo: "Congeladora Carnes 01",
      sede: "Sede Surco Principal",
      umbral_minimo: -22.0,
      umbral_maximo: -15.0
    },
    metadatos_hardware: {
      bateria_pct: NumberInt(94),
      senal_rssi: NumberInt(-58),
      firmware: "v2.4.1"
    }
  },
  {
    id_sensor: NumberInt(1),
    id_equipo: NumberInt(1),
    id_sede: NumberInt(1),
    codigo_sensor: "SENS-TEMP-001",
    variable: "Temperatura",
    valor: -15.2,
    unidad: "°C",
    estado_umbral: "Advertencia",
    timestamp: new Date("2026-11-28T08:00:00Z"),
    contexto_equipo: {
      nombre_equipo: "Congeladora Carnes 01",
      sede: "Sede Surco Principal",
      umbral_minimo: -22.0,
      umbral_maximo: -15.0
    },
    metadatos_hardware: {
      bateria_pct: NumberInt(93),
      senal_rssi: NumberInt(-61),
      firmware: "v2.4.1"
    }
  },
  {
    id_sensor: NumberInt(1),
    id_equipo: NumberInt(1),
    id_sede: NumberInt(1),
    codigo_sensor: "SENS-TEMP-001",
    variable: "Temperatura",
    valor: -6.4,
    unidad: "°C",
    estado_umbral: "Critico",
    timestamp: new Date("2026-11-28T08:30:00Z"),
    contexto_equipo: {
      nombre_equipo: "Congeladora Carnes 01",
      sede: "Sede Surco Principal",
      umbral_minimo: -22.0,
      umbral_maximo: -15.0
    },
    metadatos_hardware: {
      bateria_pct: NumberInt(92),
      senal_rssi: NumberInt(-63),
      firmware: "v2.4.1"
    }
  },
  {
    id_sensor: NumberInt(3),
    id_equipo: NumberInt(3),
    id_sede: NumberInt(3),
    codigo_sensor: "SENS-TEMP-003",
    variable: "Temperatura",
    valor: 8.9,
    unidad: "°C",
    estado_umbral: "Critico",
    timestamp: new Date("2026-11-28T09:15:00Z"),
    contexto_equipo: {
      nombre_equipo: "Refrigeradora Insumos Proteicos",
      sede: "Local MontFit San Isidro",
      umbral_minimo: 1.0,
      umbral_maximo: 5.0
    },
    metadatos_hardware: {
      bateria_pct: NumberInt(88),
      senal_rssi: NumberInt(-55),
      firmware: "v2.4.1"
    }
  }
]);

db.resumen_diario_equipo.insertMany([
  {
    id_equipo: NumberInt(1),
    id_empresa: NumberInt(1),
    fecha_resumen: "2026-11-28",
    metricas: {
      valor_min: -18.5,
      valor_max: -6.4,
      valor_promedio: -13.37,
      total_lecturas: NumberInt(3)
    },
    ultimas_lecturas: [
      { hora: "07:00", valor: -18.5, estado: "Normal" },
      { hora: "08:00", valor: -15.2, estado: "Advertencia" },
      { hora: "08:30", valor: -6.4, estado: "Critico" }
    ],
    total_alertas: NumberInt(1)
  },
  {
    id_equipo: NumberInt(3),
    id_empresa: NumberInt(3),
    fecha_resumen: "2026-11-28",
    metricas: {
      valor_min: 3.2,
      valor_max: 8.9,
      valor_promedio: 6.05,
      total_lecturas: NumberInt(2)
    },
    ultimas_lecturas: [
      { hora: "08:00", valor: 3.2, estado: "Normal" },
      { hora: "09:15", valor: 8.9, estado: "Critico" }
    ],
    total_alertas: NumberInt(1)
  }
]);

//CONSULTAS

// === Integrante 1: Goicochea Loza Jonny Gabriel ===
// Consulta NoSQL 1: Filtrar lecturas críticas
db.lecturas_telemetria.find({ estado_umbral: "Critico" }).sort({ timestamp: -1 });

// Consulta NoSQL 2: Alertas acumuladas y promedio diario por empresa
db.resumen_diario_equipo.aggregate([
  { $group: {
      _id: "$id_empresa",
      equipos_monitoreados: { $sum: 1 },
      total_alertas_dia: { $sum: "$total_alertas" },
      promedio_general: { $avg: "$metricas.valor_promedio" }
  }},
  { $sort: { total_alertas_dia: -1 } }
]);

// === Integrante 2: Urbina Robles Diago Leonardo ===
// Consulta NoSQL 3: Historial proyectado del equipo 1
db.lecturas_telemetria.find(
  { id_equipo: 1 },
  { _id: 0, codigo_sensor: 1, variable: 1, valor: 1, unidad: 1, estado_umbral: 1, timestamp: 1 }
).sort({ timestamp: -1 });

// Consulta NoSQL 4: Conteo de lecturas por nivel de umbral
db.lecturas_telemetria.aggregate([
  { $group: { _id: "$estado_umbral", total_lecturas: { $sum: 1 } } },
  { $sort: { total_lecturas: -1 } }
]);

// === Integrante 3: Vilca Yupanque Alexander Manuel ===
// Consulta NoSQL 5: Sensores con batería menor al 90%
db.lecturas_telemetria.find(
  { "metadatos_hardware.bateria_pct": { $lt: 90 } },
  { codigo_sensor: 1, "contexto_equipo.nombre_equipo": 1, "metadatos_hardware.bateria_pct": 1 }
);

// Consulta NoSQL 6: Temperatura mínima, máxima y promedio por sensor
db.lecturas_telemetria.aggregate([
  { $match: { variable: "Temperatura" } },
  { $group: {
      _id: "$codigo_sensor",
      equipo: { $first: "$contexto_equipo.nombre_equipo" },
      temp_minima: { $min: "$valor" },
      temp_maxima: { $max: "$valor" },
      temp_promedio: { $avg: "$valor" }
  }}
]);

// === Integrante 4: Villegas Escobar Jhan Jhon ===
// Consulta NoSQL 7: Lecturas Advertencia o Crítico en sedes 1 y 3
db.lecturas_telemetria.find({
  id_sede: { $in: [1, 3] },
  estado_umbral: { $in: ["Advertencia", "Critico"] }
});

// Consulta NoSQL 8: Desglose de puntos horarios críticos ($unwind)
db.resumen_diario_equipo.aggregate([
  { $unwind: "$ultimas_lecturas" },
  { $match: { "ultimas_lecturas.estado": "Critico" } },
  { $project: {
      _id: 0, id_equipo: 1, fecha_resumen: 1,
      hora_critica: "$ultimas_lecturas.hora",
      valor_critico: "$ultimas_lecturas.valor"
  }}
]);

// === Integrante 5: Takayama Perales Nicolas Naoki ===
// Consulta NoSQL 9: Calidad de señal inalámbrica y firmware
db.lecturas_telemetria.find(
  { "metadatos_hardware.senal_rssi": { $lt: -60 } },
  { _id: 0, codigo_sensor: 1, "contexto_equipo.sede": 1, metadatos_hardware: 1 }
);

// Consulta NoSQL 10: Resumen de paquetes y valor pico por sede
db.lecturas_telemetria.aggregate([
  { $group: {
      _id: "$id_sede",
      sede: { $first: "$contexto_equipo.sede" },
      total_paquetes: { $sum: 1 },
      valor_pico: { $max: "$valor" }
  }},
  { $sort: { _id: 1 } }
]);