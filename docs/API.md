# API Documentation - Volleyball Analysis System

## Webhook Endpoint

### Analyze Volleyball Match

Inicia el análisis completo de un partido de voleibol.

**Endpoint:** `POST /webhook/analyze-volleyball`

**Content-Type:** `application/json`

#### Request Body

```json
{
  "video_url": "https://example.com/partido.mp4",
  "config": {
    "fps": 2,
    "max_frames": 1000,
    "detail_level": "microscopico",
    "enable_player_tracking": true,
    "enable_statistics": true,
    "enable_advanced_analysis": true
  }
}
```

#### Request Parameters

| Campo | Tipo | Requerido | Default | Descripción |
|-------|------|-----------|---------|-------------|
| `video_url` | string | Sí* | - | URL del video a analizar |
| `video_file` | string | Sí* | - | Path a archivo local |
| `config` | object | No | - | Configuración del análisis |

*Uno de `video_url` o `video_file` es requerido.

#### Configuration Object

| Campo | Tipo | Default | Descripción |
|-------|------|---------|-------------|
| `fps` | number | 2 | Frames por segundo a extraer |
| `max_frames` | number | 1000 | Máximo de frames a procesar |
| `detail_level` | string | "microscopico" | Nivel de detalle: basico/intermedio/microscopico |
| `enable_player_tracking` | boolean | true | Activar tracking de jugadores |
| `enable_statistics` | boolean | true | Calcular estadísticas |
| `enable_advanced_analysis` | boolean | true | Análisis avanzado (patrones, rotaciones) |

#### Response

**Status:** `200 OK`

**Content-Type:** `application/json`

```json
{
  "analisis_completo": {
    "metadata_partido": {
      "duracion_total": "01:15:30",
      "calidad_video": "HD",
      "fps": 30,
      "fecha_grabacion": "2025-10-26"
    },
    "equipos": {
      "equipo_local": {
        "nombre": "Equipo A",
        "color_uniforme_principal": "#0000FF",
        "color_uniforme_secundario": "#FFFFFF"
      },
      "equipo_visitante": {
        "nombre": "Equipo B",
        "color_uniforme_principal": "#FF0000",
        "color_uniforme_secundario": "#000000"
      }
    },
    "jugadores": [
      {
        "jugador_id": "local_5",
        "numero_camiseta": "5",
        "posicion_estimada": {
          "primaria": "central"
        }
      }
    ],
    "rallies": [
      {
        "rally_id": "rally_001",
        "set": 1,
        "secuencia_eventos": [...]
      }
    ],
    "estadisticas_individuales": {...},
    "estadisticas_equipos": {...},
    "metadata_analisis": {
      "version_sistema": "1.0",
      "fecha_analisis": "2025-10-26T12:00:00Z",
      "nivel_detalle": "microscopico",
      "frames_totales_analizados": 1000,
      "eventos_totales_registrados": 450
    }
  },
  "resumen_ejecutivo": {
    "total_rallies_analizados": 150,
    "jugadores_identificados_local": 12,
    "jugadores_identificados_visitante": 12,
    "score_final": "25 - 23",
    "nivel_confianza": "MEDIO",
    "tiempo_procesamiento": "00:30:00"
  }
}
```

#### Error Responses

**400 Bad Request**
```json
{
  "error": "Missing required field: video_url or video_file"
}
```

**413 Payload Too Large**
```json
{
  "error": "Video file exceeds maximum size of 500MB"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to process video",
  "details": "FFmpeg extraction failed"
}
```

**503 Service Unavailable**
```json
{
  "error": "AI service temporarily unavailable",
  "retry_after": 60
}
```

## Data Structures

### Player Object

```json
{
  "jugador_id": "string",
  "equipo": "local|visitante",
  "identificacion": {
    "numero_camiseta": "string|null",
    "nombre_visible": "string|null"
  },
  "caracteristicas_fisicas": {
    "altura_estimada": "bajo|medio|alto",
    "cabello": {
      "color": "string",
      "largo": "string"
    }
  },
  "posicion_estimada": {
    "primaria": "colocador|opuesto|central|punta_receptor|libero|universal",
    "confianza_clasificacion": "alta|media|baja"
  },
  "lateralidad": "diestro|zurdo|ambidiestro|no_determinado"
}
```

### Rally Object

```json
{
  "rally_id": "string",
  "numero_rally": "number",
  "set": "number (1-5)",
  "timestamp": {
    "inicio": "MM:SS.mmm",
    "fin": "MM:SS.mmm",
    "duracion_segundos": "number"
  },
  "contexto_pre_rally": {
    "score_momento": "string (X-Y)",
    "equipo_sacador": "local|visitante",
    "zona_saque": "1-6",
    "rotacion_local": "R1-R6",
    "rotacion_visitante": "R1-R6"
  },
  "secuencia_eventos": [
    {
      "evento_id": "string",
      "jugador_id": "string",
      "tipo_accion": "saque|recepcion|colocacion|ataque|bloqueo|defensa|cobertura",
      "zona_origen": "1-6",
      "zona_destino": "1-6",
      "calidad_ejecucion": {
        "evaluacion": "#|++|+|!|-|--",
        "precision": "1-10",
        "potencia": "1-10"
      }
    }
  ],
  "resultado_rally": {
    "equipo_ganador": "local|visitante",
    "tipo_punto": "kill|ace|bloqueo|error_ataque|error_saque|...",
    "jugador_punto": "string|null",
    "score_actualizado": "string (X-Y)"
  }
}
```

### Event/Action Object

```json
{
  "evento_id": "string",
  "timestamp": "MM:SS.mmm",
  "numero_secuencia": "number",
  "jugador_id": "string",
  "equipo": "local|visitante",
  "tipo_accion": "saque|recepcion|colocacion|ataque|bloqueo|defensa|cobertura",
  "subtipo_especifico": {
    // Variable según tipo de acción
  },
  "zona_origen": "1-6",
  "zona_destino": "1-6",
  "calidad_ejecucion": {
    "evaluacion": "#|++|+|!|-|--",
    "precision": "1-10",
    "potencia": "1-10",
    "timing": "perfecto|bueno|adelantado|atrasado"
  },
  "resultado_inmediato": {
    "tipo": "exito|continuidad|error|punto",
    "descripcion": "string"
  }
}
```

### Statistics Object (Player)

```json
{
  "jugador_id": "string",
  "estadisticas_completas": {
    "saques": {
      "total_intentos": "number",
      "aces": "number",
      "errores": "number",
      "efectividad_porcentaje": "number"
    },
    "recepciones": {
      "total": "number",
      "perfectas_A": "number",
      "positivas_B": "number",
      "regulares_C": "number",
      "errores": "number",
      "efectividad_porcentaje": "number"
    },
    "ataques": {
      "total_intentos": "number",
      "kills": "number",
      "bloqueados": "number",
      "errores": "number",
      "efectividad_porcentaje": "number"
    },
    "puntos_totales": "number",
    "errores_totales": "number",
    "rating_general": "number",
    "mvp_score": "number"
  }
}
```

## Rating System

### Calificación de Acciones

| Símbolo | Significado | Uso |
|---------|-------------|-----|
| `#` | Excelente | Ejecución perfecta, técnicamente impecable |
| `++` | Muy Bueno | Ejecución de alto nivel, muy efectiva |
| `+` | Bueno | Ejecución correcta y efectiva |
| `!` | Regular | Ejecución aceptable con errores menores |
| `-` | Malo | Ejecución deficiente, poco efectiva |
| `--` | Error | Error directo que resulta en punto del rival |

### Calificación por Tipo de Acción

#### Recepción
- `#` (A): Pase perfecto al colocador, permite todas las opciones de ataque
- `+` (B): Pase positivo, permite ataque efectivo
- `!` (C): Pase regular, opciones de ataque limitadas
- `--`: Error - pase directo al rival o fuera de la cancha

#### Ataque
- `#`: Kill (punto directo imposible de defender)
- `++`: Ataque muy efectivo
- `+`: Ataque que genera punto indirecto
- `!`: Ataque defendible
- `--`: Error (out, red, bloqueado sin cobertura)

#### Bloqueo
- `#`: Punto directo (stuff block)
- `++`: Bloqueo con touch que genera punto
- `+`: Bloqueo que ralentiza/desvia el balón
- `!`: Intento de bloqueo sin contacto
- `--`: Error (penetración, red)

## Zones System

Sistema de zonas del voleibol:

```
    NET
┌─────┬─────┬─────┐
│  4  │  3  │  2  │  Delanteros
├─────┼─────┼─────┤
│  5  │  6  │  1  │  Zagueros
└─────┴─────┴─────┘
```

- **Zona 1**: Zaguero derecho (zona de saque)
- **Zona 2**: Delantero derecho (opuesto)
- **Zona 3**: Delantero centro (central)
- **Zona 4**: Delantero izquierdo (punta)
- **Zona 5**: Zaguero izquierdo
- **Zona 6**: Zaguero centro (libero frecuente)

## Webhook Authentication (Optional)

Si `WEBHOOK_AUTH_ENABLED=true`, incluir header de autenticación:

```http
POST /webhook/analyze-volleyball
Authorization: Bearer your_secret_token_here
Content-Type: application/json
```

## Rate Limits

- **Requests por minuto**: 10
- **Concurrent analyses**: 3
- **Max video size**: 500 MB
- **Max frames per analysis**: 10,000

## Cost Estimation

Costos aproximados por análisis:

| Componente | Costo |
|------------|-------|
| Gemini 1.5 Pro (1000 frames) | $2-3 |
| OpenAI GPT-4 Vision (1000 frames) | $10-12 |
| **Total estimado** | **$12-15** |

Basado en:
- Gemini: ~$0.35/1M tokens
- GPT-4 Vision: ~$0.01 por imagen
- Video de 60 min ≈ 7200 frames @ 2 FPS

## Examples

Ver `docs/EXAMPLES.md` para ejemplos completos de uso.
