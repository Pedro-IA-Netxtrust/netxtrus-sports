# Ejemplos de Uso - Volleyball Analysis System

## Ejemplo 1: Análisis Básico desde URL

### Request

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido-semifinal.mp4"
  }'
```

### Response (resumida)

```json
{
  "analisis_completo": {
    "metadata_partido": {
      "duracion_total": "01:15:30",
      "calidad_video": "HD",
      "fps": 30
    },
    "equipos": {
      "equipo_local": {
        "nombre": "Equipo Local",
        "color_uniforme_principal": "#0000FF"
      }
    },
    "jugadores": [...],
    "rallies": [...],
    "estadisticas_individuales": {...}
  },
  "resumen_ejecutivo": {
    "total_rallies_analizados": 125,
    "score_final": "3-1 (25-23, 23-25, 25-20, 25-18)"
  }
}
```

---

## Ejemplo 2: Análisis con Configuración Personalizada

### Request

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido.mp4",
    "config": {
      "fps": 5,
      "max_frames": 2000,
      "detail_level": "microscopico",
      "enable_player_tracking": true,
      "enable_statistics": true,
      "enable_advanced_analysis": true
    }
  }'
```

### Explicación de Parámetros

- `fps: 5` - Extrae 5 frames por segundo (mayor detalle, mayor costo)
- `max_frames: 2000` - Procesa hasta 2000 frames
- `detail_level: "microscopico"` - Nivel máximo de detalle en análisis
- `enable_player_tracking: true` - Activa tracking completo de jugadores
- `enable_statistics: true` - Calcula todas las estadísticas
- `enable_advanced_analysis: true` - Incluye patrones tácticos, heat maps, etc.

---

## Ejemplo 3: Análisis de Archivo Local

### Request

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_file": "/home/user/videos/partido-voleibol.mp4",
    "config": {
      "fps": 2,
      "detail_level": "intermedio"
    }
  }'
```

---

## Ejemplo 4: Usando el Script de FFmpeg

Primero extraer frames manualmente:

```bash
./scripts/ffmpeg-extractor.sh \
  -i partido.mp4 \
  -o /tmp/volleyball-frames \
  -f 3 \
  -m 1500 \
  -q 1
```

Output:
```
✓ Extraction complete!
  Frames extracted: 1500
  Location: /tmp/volleyball-frames

✓ Metadata saved to: /tmp/volleyball-frames/metadata.json

Estimated AI analysis cost: $15.00
```

---

## Ejemplo 5: Análisis Rápido (Bajo Costo)

Para análisis preliminar o demos:

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido.mp4",
    "config": {
      "fps": 1,
      "max_frames": 300,
      "detail_level": "basico",
      "enable_advanced_analysis": false
    }
  }'
```

**Costo estimado**: ~$3-4 (vs $12-15 del análisis completo)

---

## Ejemplo 6: Python Client

```python
import requests
import json

# Configuración
API_URL = "http://localhost:5678/webhook/analyze-volleyball"
VIDEO_URL = "https://example.com/partido.mp4"

# Request
payload = {
    "video_url": VIDEO_URL,
    "config": {
        "fps": 2,
        "max_frames": 1000,
        "detail_level": "microscopico"
    }
}

# Enviar análisis
response = requests.post(API_URL, json=payload)

# Procesar respuesta
if response.status_code == 200:
    analysis = response.json()

    # Acceder a datos
    rallies = analysis["analisis_completo"]["rallies"]
    players = analysis["analisis_completo"]["jugadores"]
    stats = analysis["analisis_completo"]["estadisticas_individuales"]

    print(f"Rallies analizados: {len(rallies)}")
    print(f"Jugadores identificados: {len(players)}")

    # Guardar a archivo
    with open("analisis_partido.json", "w", encoding="utf-8") as f:
        json.dump(analysis, f, indent=2, ensure_ascii=False)

    print("✓ Análisis guardado en analisis_partido.json")
else:
    print(f"Error: {response.status_code}")
    print(response.text)
```

---

## Ejemplo 7: Node.js Client

```javascript
const axios = require('axios');
const fs = require('fs').promises;

const API_URL = 'http://localhost:5678/webhook/analyze-volleyball';

async function analyzeVolleyballMatch(videoUrl) {
  try {
    const response = await axios.post(API_URL, {
      video_url: videoUrl,
      config: {
        fps: 2,
        max_frames: 1000,
        detail_level: 'microscopico'
      }
    });

    const analysis = response.data;

    // Extraer información clave
    const { analisis_completo, resumen_ejecutivo } = analysis;

    console.log('=== RESUMEN DEL PARTIDO ===');
    console.log(`Rallies: ${resumen_ejecutivo.total_rallies_analizados}`);
    console.log(`Score Final: ${resumen_ejecutivo.score_final}`);
    console.log(`Tiempo de procesamiento: ${resumen_ejecutivo.tiempo_procesamiento}`);

    // Guardar resultado
    await fs.writeFile(
      'analisis_partido.json',
      JSON.stringify(analysis, null, 2),
      'utf-8'
    );

    console.log('\n✓ Análisis guardado exitosamente');

    return analysis;
  } catch (error) {
    console.error('Error en análisis:', error.message);
    throw error;
  }
}

// Uso
analyzeVolleyballMatch('https://example.com/partido.mp4');
```

---

## Ejemplo 8: Procesamiento por Lotes

Analizar múltiples videos:

```bash
#!/bin/bash

VIDEOS=(
  "https://example.com/partido1.mp4"
  "https://example.com/partido2.mp4"
  "https://example.com/partido3.mp4"
)

for VIDEO in "${VIDEOS[@]}"; do
  echo "Analizando: $VIDEO"

  curl -X POST http://localhost:5678/webhook/analyze-volleyball \
    -H "Content-Type: application/json" \
    -d "{
      \"video_url\": \"$VIDEO\",
      \"config\": {
        \"fps\": 2,
        \"max_frames\": 1000
      }
    }" > "analisis_$(basename $VIDEO .mp4).json"

  echo "✓ Completado"
  sleep 60  # Esperar entre requests
done
```

---

## Ejemplo 9: Extraer Top Performers

Python script para extraer jugadores destacados:

```python
import json

# Cargar análisis
with open("analisis_partido.json", "r") as f:
    analysis = json.load(f)

stats = analysis["analisis_completo"]["estadisticas_individuales"]

# Calcular MVP score
players_scores = []
for player_id, player_data in stats.items():
    s = player_data["estadisticas_completas"]

    # Fórmula simple de MVP
    mvp_score = (
        s["ataques"]["kills"] * 3 +
        s["saques"]["aces"] * 2 +
        s["bloqueos"]["puntos_directos"] * 2 +
        s["recepciones"]["perfectas_A"] * 1 -
        s["errores_totales"] * 2
    )

    players_scores.append({
        "id": player_id,
        "nombre": player_id,  # O extraer nombre real
        "mvp_score": mvp_score,
        "kills": s["ataques"]["kills"],
        "aces": s["saques"]["aces"],
        "blocks": s["bloqueos"]["puntos_directos"]
    })

# Ordenar por MVP score
top_players = sorted(players_scores, key=lambda x: x["mvp_score"], reverse=True)[:5]

print("=== TOP 5 JUGADORES ===")
for i, player in enumerate(top_players, 1):
    print(f"{i}. {player['nombre']}")
    print(f"   MVP Score: {player['mvp_score']}")
    print(f"   Kills: {player['kills']} | Aces: {player['aces']} | Blocks: {player['blocks']}")
    print()
```

---

## Ejemplo 10: Exportar a CSV

Convertir estadísticas a formato CSV para Excel:

```python
import json
import csv

with open("analisis_partido.json", "r") as f:
    analysis = json.load(f)

stats = analysis["analisis_completo"]["estadisticas_individuales"]

# Preparar datos para CSV
rows = []
for player_id, data in stats.items():
    s = data["estadisticas_completas"]
    row = {
        "Jugador": player_id,
        "Saques Total": s["saques"]["total_intentos"],
        "Aces": s["saques"]["aces"],
        "Errores Saque": s["saques"]["errores"],
        "Efectividad Saque %": s["saques"]["efectividad_porcentaje"],
        "Ataques Total": s["ataques"]["total_intentos"],
        "Kills": s["ataques"]["kills"],
        "Bloqueados": s["ataques"]["bloqueados"],
        "Efectividad Ataque %": s["ataques"]["efectividad_porcentaje"],
        "Recepciones Total": s["recepciones"]["total"],
        "Perfectas (A)": s["recepciones"]["perfectas_A"],
        "Positivas (B)": s["recepciones"]["positivas_B"],
        "Puntos Totales": s["puntos_totales"],
        "Errores Totales": s["errores_totales"]
    }
    rows.append(row)

# Escribir CSV
with open("estadisticas_partido.csv", "w", newline="", encoding="utf-8") as f:
    writer = csv.DictWriter(f, fieldnames=rows[0].keys())
    writer.writeheader()
    writer.writerows(rows)

print("✓ Estadísticas exportadas a estadisticas_partido.csv")
```

---

## Ejemplo 11: Webhook con Autenticación

Si tienes autenticación habilitada:

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer your_secret_token_here" \
  -d '{
    "video_url": "https://example.com/partido.mp4"
  }'
```

---

## Ejemplo 12: Visualizar Heat Map de Ataques

```python
import json
import matplotlib.pyplot as plt
import numpy as np

with open("analisis_partido.json", "r") as f:
    analysis = json.load(f)

# Extraer zonas de ataque exitosas
zones_count = {str(i): 0 for i in range(1, 7)}

for rally in analysis["analisis_completo"]["rallies"]:
    for evento in rally.get("secuencia_eventos", []):
        if evento["tipo_accion"] == "ataque":
            if evento["resultado"]["tipo"] in ["punto_directo", "kill"]:
                zona = evento.get("zona_ataque", "0")
                if zona in zones_count:
                    zones_count[zona] += 1

# Visualizar
zones = list(zones_count.keys())
counts = list(zones_count.values())

plt.figure(figsize=(10, 6))
plt.bar(zones, counts, color='steelblue')
plt.xlabel('Zona de Ataque')
plt.ylabel('Kills')
plt.title('Heat Map: Ataques Exitosos por Zona')
plt.savefig('heatmap_ataques.png')
print("✓ Heat map guardado en heatmap_ataques.png")
```

---

## Troubleshooting Examples

### Error: Video muy grande

```bash
# Reducir calidad antes de enviar
ffmpeg -i partido_original.mp4 -vf scale=1280:720 -c:v libx264 -crf 28 partido_compressed.mp4

# Luego analizar
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{"video_url": "file:///path/to/partido_compressed.mp4"}'
```

### Error: Rate limit excedido

```python
import requests
import time

videos = ["video1.mp4", "video2.mp4", "video3.mp4"]

for video in videos:
    response = requests.post(API_URL, json={"video_url": video})

    if response.status_code == 429:  # Rate limit
        retry_after = int(response.headers.get("Retry-After", 60))
        print(f"Rate limit alcanzado, esperando {retry_after}s...")
        time.sleep(retry_after)
        response = requests.post(API_URL, json={"video_url": video})

    # Procesar respuesta...
    time.sleep(10)  # Delay entre requests
```

---

## Recursos Adicionales

- **Documentación API**: `docs/API.md`
- **Arquitectura**: `docs/ARCHITECTURE.md`
- **JSON Schema**: `schemas/volleyball-analysis-schema.json`
- **Prompts de IA**: `scripts/prompts/`
