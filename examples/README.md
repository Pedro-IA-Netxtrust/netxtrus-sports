# Ejemplos y Testing

Esta carpeta contiene archivos de ejemplo y scripts para probar el workflow de análisis de voleibol.

## 📁 Archivos Incluidos

### 1. `input-example.json`
Ejemplo de JSON de entrada para el webhook.

**Uso:**
```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d @input-example.json
```

### 2. `output-example.json`
Ejemplo de JSON de salida completo que genera el sistema.

Este archivo muestra la estructura completa de un análisis terminado con:
- Metadata del partido
- Equipos identificados
- Jugadores con características
- Rallies completos con eventos detallados
- Estadísticas individuales y por equipo
- Análisis avanzado (patrones, rotaciones, heat maps)

### 3. `test-mock-data.json`
Datos MOCK para testing sin consumir APIs.

Contiene respuestas simuladas de Gemini y OpenAI para testing gratuito del workflow.

### 4. `curl-test.sh`
Script automatizado de pruebas.

**Uso:**
```bash
# Test en localhost
./curl-test.sh

# Test en producción
./curl-test.sh https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball
```

Ejecuta 3 tests:
1. Análisis básico (50 frames, bajo costo)
2. Análisis intermedio (100 frames)
3. Análisis completo (200 frames, microscopico)

## 🧪 Testing sin Consumir APIs

Para probar el workflow sin gastar créditos de API:

### Opción 1: Usar Mock Data

1. Crear un nodo "Switch" al inicio del workflow
2. Agregar condición: `{{ $json.test_mode }} === true`
3. Si true → cargar `test-mock-data.json`
4. Si false → ejecutar llamadas a APIs

### Opción 2: Workflow de Test

Importar `workflows/volleyball-simple-workflow.json` y modificar:

1. En el nodo "Gemini Analysis", reemplazar el HTTP Request con un nodo "Set" que devuelva:
```json
{
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "{{ $('test-mock-data').json.mock_responses.gemini_response.candidates[0].content.parts[0].text }}"
          }
        ]
      }
    }
  ]
}
```

2. Similar para "OpenAI Detailed Analysis"

## 📊 Validar Respuestas

### Con jq (Linux/Mac):
```bash
# Instalar jq
sudo apt install jq  # Ubuntu/Debian
brew install jq      # macOS

# Validar JSON
jq . output-example.json

# Extraer estadísticas
jq '.analisis_completo.estadisticas_individuales' output-example.json

# Contar rallies
jq '.analisis_completo.rallies | length' output-example.json
```

### Con Python:
```python
import json

# Cargar y validar
with open('output-example.json', 'r') as f:
    data = json.load(f)

# Acceder a datos
rallies = data['analisis_completo']['rallies']
stats = data['analisis_completo']['estadisticas_individuales']

print(f"Total rallies: {len(rallies)}")
print(f"Jugadores: {len(data['analisis_completo']['jugadores'])}")
```

## 🎯 Casos de Uso

### Caso 1: Test Rápido (Gratis con Mock)

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "test_mode": true,
    "video_url": "test"
  }'
```

### Caso 2: Análisis Real Económico ($2-3)

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido.mp4",
    "config": {
      "fps": 1,
      "max_frames": 50,
      "detail_level": "basico"
    }
  }'
```

### Caso 3: Análisis Completo ($12-15)

```bash
curl -X POST http://localhost:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido.mp4",
    "config": {
      "fps": 2,
      "max_frames": 1000,
      "detail_level": "microscopico",
      "enable_player_tracking": true,
      "enable_statistics": true,
      "enable_advanced_analysis": true
    }
  }'
```

## 🔍 Inspeccionar Resultados

### Ver resumen ejecutivo:
```bash
jq '.resumen_ejecutivo' output-example.json
```

Output:
```json
{
  "total_rallies_analizados": 140,
  "jugadores_identificados_local": 12,
  "jugadores_identificados_visitante": 12,
  "score_final": "2-1 (25-23, 22-25, 25-20)",
  "nivel_confianza": "ALTO"
}
```

### Ver top performers:
```bash
jq '.resumen_ejecutivo.top_performers' output-example.json
```

### Ver estadísticas de un jugador específico:
```bash
jq '.analisis_completo.estadisticas_individuales.local_10' output-example.json
```

### Ver rallies del set 1:
```bash
jq '.analisis_completo.rallies[] | select(.set == 1)' output-example.json
```

## 📈 Benchmark de Tiempos

Tiempos aproximados de procesamiento:

| Configuración | Frames | Tiempo | Costo |
|---------------|--------|--------|-------|
| Básico | 50 | ~30s | $2-3 |
| Intermedio | 100 | ~1min | $5-6 |
| Completo | 200 | ~2min | $8-10 |
| Microscopico | 1000 | ~10min | $12-15 |

*Tiempos pueden variar según carga de APIs y velocidad de red*

## 🐛 Debug

### Ver solo estructura sin datos:
```bash
jq 'walk(if type == "array" and length > 3 then .[0:3] + ["..."] else . end)' \
  output-example.json
```

### Validar schema:
```bash
# Instalar ajv-cli
npm install -g ajv-cli

# Validar contra schema
ajv validate \
  -s ../schemas/volleyball-analysis-schema.json \
  -d output-example.json
```

## 💡 Tips

1. **Empezar con test_mode**: Probar el workflow completo sin costos
2. **Usar max_frames bajo**: Para videos de prueba, 50-100 frames es suficiente
3. **Incrementar gradualmente**: Empezar con "basico", luego "intermedio", finalmente "microscopico"
4. **Guardar respuestas**: Todas las respuestas para análisis posterior
5. **Validar siempre**: Usar jq o schema validator para verificar estructura

## 🆘 Problemas Comunes

### Error: "Invalid JSON"
```bash
# Validar sintaxis
python -m json.tool input-example.json
```

### Error: "Video not found"
- Verificar que la URL sea accesible
- Probar con una URL pública
- Usar test_mode para probar sin video real

### Workflow no responde
- Verificar que esté activo en n8n
- Ver logs de ejecución
- Probar con mock data primero

## 📚 Más Información

- **API Completa**: `../docs/API.md`
- **Ejemplos Python/Node**: `../docs/EXAMPLES.md`
- **Setup Hostinger**: `../QUICKSTART-HOSTINGER.md`
