# Análisis Completo de Partidos de Voleibol con n8n

Sistema automatizado de análisis de video de partidos de voleibol usando IA (Gemini y OpenAI GPT-4 Vision) a través de n8n.

## Descripción

Este proyecto proporciona un workflow completo de n8n que analiza videos de partidos de voleibol y genera estadísticas microscópicas detalladas de cada acción, jugador y equipo. El sistema utiliza:

- **Gemini 1.5 Pro**: Para análisis inicial de frames, identificación de equipos y jugadores
- **OpenAI GPT-4 Vision**: Para análisis detallado de acciones específicas (rallies, técnicas, calidad)
- **n8n**: Orquestación del flujo de trabajo y procesamiento por lotes

## Características

### Análisis Completo Incluye:

✅ **Fase 1-2**: Información general del partido e identificación de jugadores
- Metadatos del video (duración, calidad, ángulo de cámara)
- Identificación de equipos (colores, uniformes, nombres)
- Tracking de jugadores (números, características físicas, posiciones)

✅ **Fase 3**: Análisis Rally por Rally
- Secuencia completa de eventos en cada rally
- Timestamp preciso de inicio/fin
- Contexto táctico (score, rotaciones, situación)

✅ **Fase 4**: Detalle microscópico por tipo de acción
- Saques (tipo, zona, efecto, velocidad)
- Recepciones (calidad, técnica, pase)
- Colocaciones/Armado (tempo, precisión, decisión)
- Ataques/Remates (potencia, dirección, resultado)
- Bloqueos (timing, penetración, efectividad)
- Defensas (técnica, dificultad, calidad)

✅ **Fase 5-6**: Estadísticas completas
- Estadísticas individuales por jugador
- Estadísticas por equipo
- Análisis de rendimiento por categoría

✅ **Fase 7-8**: Análisis avanzado
- Patrones tácticos identificados
- Análisis de rotaciones
- Heat maps y zonas calientes
- Momentos clave del partido

## Requisitos Previos

### Software Necesario

1. **n8n** (v1.0+)
   ```bash
   npm install -g n8n
   ```

2. **FFmpeg** (para extracción de frames)
   ```bash
   # Ubuntu/Debian
   sudo apt-get install ffmpeg

   # macOS
   brew install ffmpeg

   # Windows
   # Descargar de https://ffmpeg.org/download.html
   ```

3. **Node.js** (v18+)

### APIs Requeridas

1. **Google Gemini API**
   - Crear cuenta en [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Obtener API key
   - Modelo recomendado: `gemini-1.5-pro`

2. **OpenAI API**
   - Crear cuenta en [OpenAI Platform](https://platform.openai.com/)
   - Obtener API key
   - Modelo recomendado: `gpt-4-vision-preview`

## Instalación

### 1. Clonar el Repositorio

```bash
git clone https://github.com/Pedro-IA-Netxtrust/netxtrus-sports.git
cd netxtrus-sports
```

### 2. Configurar Variables de Entorno

Crear archivo `.env` en la raíz del proyecto:

```bash
cp .env.example .env
```

Editar `.env` con tus credenciales:

```env
# Gemini API
GEMINI_API_KEY=tu_api_key_de_gemini_aqui

# OpenAI API
OPENAI_API_KEY=tu_api_key_de_openai_aqui

# n8n Configuration
N8N_HOST=0.0.0.0
N8N_PORT=5678
N8N_PROTOCOL=http

# Configuración de análisis
MAX_FRAMES=1000
FPS_EXTRACTION=2
DETAIL_LEVEL=microscopico
```

### 3. Iniciar n8n

```bash
n8n start
```

Acceder a la interfaz web: `http://localhost:5678`

### 4. Importar el Workflow

1. En n8n, ir a **Workflows** → **Import from File**
2. Seleccionar el archivo: `workflows/volleyball-analysis-workflow.json`
3. Configurar credenciales:
   - **Gemini API**: Agregar API key en las credenciales
   - **OpenAI API**: Agregar API key en las credenciales

### 5. Configurar Nodos de FFmpeg (Opcional)

Para procesamiento real de video, necesitas agregar un nodo de ejecución de comandos:

```bash
# Comando FFmpeg para extracción de frames
ffmpeg -i {{ $json.video_url }} -vf fps={{ $json.config.fps_extraction }} -q:v 2 output_%06d.jpg
```

## Uso

### Método 1: Webhook (Recomendado)

Enviar un POST request al webhook del workflow:

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido.mp4",
    "config": {
      "fps": 2,
      "max_frames": 1000,
      "detail_level": "microscopico"
    }
  }'
```

### Método 2: Archivo Local

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_file": "/path/to/local/partido.mp4",
    "config": {
      "fps": 2,
      "detail_level": "microscopico"
    }
  }'
```

### Parámetros de Configuración

| Parámetro | Tipo | Default | Descripción |
|-----------|------|---------|-------------|
| `fps` | number | 2 | Frames por segundo a extraer |
| `max_frames` | number | 1000 | Máximo de frames a procesar |
| `detail_level` | string | "microscopico" | Nivel de detalle (basico/intermedio/microscopico) |
| `enable_player_tracking` | boolean | true | Activar seguimiento de jugadores |
| `enable_statistics` | boolean | true | Activar cálculo de estadísticas |

## Estructura del Proyecto

```
netxtrus-sports/
├── workflows/
│   └── volleyball-analysis-workflow.json    # Workflow principal de n8n
├── schemas/
│   └── volleyball-analysis-schema.json       # JSON Schema para validación
├── scripts/
│   ├── ffmpeg-extractor.sh                   # Script de extracción de frames
│   └── prompts/
│       ├── gemini-initial-prompt.txt         # Prompt para Gemini
│       └── openai-detailed-prompt.txt        # Prompt para OpenAI
├── docs/
│   ├── API.md                                # Documentación de API
│   ├── ARCHITECTURE.md                       # Arquitectura del sistema
│   └── EXAMPLES.md                           # Ejemplos de uso
├── .env.example                              # Template de variables de entorno
├── package.json                              # Dependencias (si necesarias)
└── README.md                                 # Este archivo
```

## Flujo de Trabajo

### Diagrama del Workflow

```
┌─────────────────┐
│ Webhook Trigger │ (Video URL o archivo)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Initialize      │ (Configuración inicial)
│ Configuration   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Download Video  │ (Descarga si es URL)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Extract Frames  │ (FFmpeg: 2 FPS)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Batch Frames    │ (Lotes de 10 frames)
└────────┬────────┘
         │
         ├──────────────────────┬────────────────────────┐
         ▼                      ▼                        ▼
┌──────────────────┐   ┌──────────────────┐    ┌──────────────────┐
│ Gemini Analysis  │   │ OpenAI Analysis  │    │ ...more batches  │
│ (Initial)        │   │ (Detailed)       │    │                  │
└────────┬─────────┘   └────────┬─────────┘    └────────┬─────────┘
         │                      │                        │
         └──────────────────────┴────────────────────────┘
                                │
                                ▼
                    ┌───────────────────┐
                    │ Aggregate Results │
                    └────────┬──────────┘
                             │
         ┌───────────────────┼───────────────────┐
         ▼                   ▼                   ▼
┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐
│ Process Players │ │ Process Rallies │ │ Calculate Stats │
└────────┬────────┘ └────────┬────────┘ └────────┬────────┘
         │                   │                   │
         └───────────────────┴───────────────────┘
                             │
                             ▼
                 ┌───────────────────────┐
                 │ Merge Final Analysis  │
                 └───────────┬───────────┘
                             │
                 ┌───────────┴───────────┐
                 ▼                       ▼
         ┌───────────────┐       ┌──────────────┐
         │ Return JSON   │       │ Save to File │
         │ Response      │       │ (Optional)   │
         └───────────────┘       └──────────────┘
```

### Fases de Procesamiento

#### 1. **Inicialización** (Nodos 1-3)
- Recepción del video via webhook
- Configuración de parámetros de análisis
- Descarga del video si es necesario

#### 2. **Extracción de Frames** (Nodo 4)
- FFmpeg extrae frames a la tasa configurada (default: 2 FPS)
- Genera metadatos de cada frame (timestamp, número)

#### 3. **Análisis con IA** (Nodos 5-7)
- **Gemini**: Análisis inicial (equipos, jugadores, contexto)
- **OpenAI**: Análisis detallado (acciones, técnicas, calidad)
- Procesamiento paralelo por lotes

#### 4. **Procesamiento de Datos** (Nodos 8-12)
- Identificación y tracking de jugadores
- Extracción de rallies y eventos
- Cálculo de estadísticas individuales
- Cálculo de estadísticas de equipo

#### 5. **Generación de Salida** (Nodos 13-14)
- Merge de todos los componentes
- Validación contra JSON Schema
- Generación de resumen ejecutivo
- Respuesta JSON completa

## Estructura del JSON de Salida

El análisis genera un JSON completo con la siguiente estructura:

```json
{
  "analisis_completo": {
    "metadata_partido": { ... },
    "equipos": { ... },
    "scoreboard": { ... },
    "jugadores": [ ... ],
    "rallies": [ ... ],
    "estadisticas_individuales": { ... },
    "estadisticas_equipos": { ... },
    "rendimiento_categorias": { ... },
    "analisis_avanzado": { ... },
    "metadata_analisis": { ... }
  },
  "resumen_ejecutivo": {
    "total_rallies_analizados": 150,
    "total_eventos_registrados": 450,
    "jugadores_identificados_local": 12,
    "jugadores_identificados_visitante": 12,
    "score_final": "25 - 23",
    "top_performers": [ ... ],
    "nivel_confianza": "MEDIO",
    "tiempo_procesamiento": "00:30:00"
  }
}
```

Ver `schemas/volleyball-analysis-schema.json` para la especificación completa.

## Sistema de Calificación

El análisis utiliza un sistema de calificación uniforme para todas las acciones:

| Símbolo | Significado | Descripción |
|---------|-------------|-------------|
| `#` | Excelente | Ejecución perfecta |
| `++` | Muy Bueno | Ejecución de alto nivel |
| `+` | Bueno | Ejecución correcta |
| `!` | Regular | Ejecución aceptable con errores menores |
| `-` | Malo | Ejecución deficiente |
| `--` | Error | Error directo que termina el rally |

### Aplicación por Tipo de Acción

**Recepción:**
- `#` (A): Pase perfecto al colocador, permite todas las opciones
- `+` (B): Pase positivo, permite ataque efectivo
- `!` (C): Pase regular, opciones limitadas
- `--` (Error): Pase directo al rival o fuera

**Ataque:**
- `#`: Punto directo (kill)
- `+`: Ataque efectivo que genera punto indirecto
- `!`: Ataque defendible
- `--`: Error (out, red, bloqueado)

## Optimización y Rendimiento

### Recomendaciones

1. **Procesamiento por Lotes**
   - Procesar videos en segmentos de 5-10 minutos
   - Usar batch size de 10-20 frames por request

2. **Límites de API**
   - Gemini: ~60 requests/minuto
   - OpenAI: Depende del tier (verificar límites)
   - Implementar rate limiting en n8n

3. **Costos Estimados**
   - Gemini 1.5 Pro: ~$0.35 por 1M tokens
   - GPT-4 Vision: ~$0.01 por imagen
   - Video de 60 min ≈ 7200 frames @ 2 FPS
   - Costo estimado: $15-25 por partido completo

4. **Almacenamiento**
   - Frames extraídos: ~2-5 GB por partido
   - JSON de análisis: ~50-100 MB por partido
   - Considerar limpieza automática de frames temporales

## Troubleshooting

### Problemas Comunes

#### 1. Error en descarga de video
```
Error: Failed to download video
```
**Solución**: Verificar que la URL sea accesible y el formato sea compatible (MP4, AVI, MOV)

#### 2. Error de API Gemini/OpenAI
```
Error: API rate limit exceeded
```
**Solución**:
- Reducir batch size
- Implementar delays entre requests
- Verificar límites de tu plan

#### 3. FFmpeg no encontrado
```
Error: ffmpeg: command not found
```
**Solución**: Instalar FFmpeg siguiendo las instrucciones de instalación

#### 4. Frames no se extraen correctamente
**Solución**:
- Verificar permisos de escritura en directorio temporal
- Aumentar timeout del nodo de FFmpeg
- Verificar formato de video compatible

### Logs y Debugging

Activar logs detallados en n8n:

```bash
export N8N_LOG_LEVEL=debug
n8n start
```

## Extensiones y Mejoras Futuras

### Roadmap

- [ ] Soporte para análisis en tiempo real (streaming)
- [ ] Dashboard interactivo con visualizaciones
- [ ] Exportación a formatos de análisis deportivo (DataVolley, VBStats)
- [ ] Machine Learning para detección automática de jugadores
- [ ] Análisis de biomecánica y técnica avanzada
- [ ] Integración con bases de datos de equipos/torneos
- [ ] API REST independiente
- [ ] App móvil para captura y análisis

## Contribuir

Las contribuciones son bienvenidas! Por favor:

1. Fork el repositorio
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT. Ver archivo `LICENSE` para más detalles.

## Contacto

- **Proyecto**: Netxtrus Sports Analytics
- **GitHub**: [@Pedro-IA-Netxtrust](https://github.com/Pedro-IA-Netxtrust)

## Agradecimientos

- Google Gemini por la API de análisis de video
- OpenAI por GPT-4 Vision
- n8n community por la plataforma de automatización
- FFmpeg por el procesamiento de video

---

**Nota**: Este sistema utiliza IA y puede tener limitaciones en precisión. Se recomienda validación humana para análisis críticos o competitivos.
