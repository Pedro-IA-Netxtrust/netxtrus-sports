# 🚀 Inicio Rápido - Análisis de Voleibol con n8n

## ✅ Lo que tienes ahora

✔ Workflow completo de análisis de voleibol con IA
✔ Compatible con n8n 1.117.0
✔ Listo para Hostinger
✔ Integración con Gemini + OpenAI
✔ Ejemplos y tests incluidos

---

## 🎯 PASOS PARA EMPEZAR (5 minutos)

### 1️⃣ Sube el Proyecto a Hostinger

**Por SSH (recomendado):**
```bash
ssh usuario@tu-servidor.hostinger.com
cd /home/tu-usuario/n8n-data/
git clone https://github.com/Pedro-IA-Netxtrust/netxtrus-sports.git
```

**O por FTP:** Sube toda la carpeta `netxtrus-sports/`

---

### 2️⃣ Configurar Credenciales en n8n

#### A. Gemini API Key

1. Ve a n8n: `https://tu-dominio:5678`
2. Usuario → **Settings** → **Credentials**
3. **Add Credential** → Busca "HTTP Header Auth"
4. Configurar:
   - **Name**: `Gemini API Key`
   - **Header Name**: `x-goog-api-key`
   - **Header Value**: `TU_API_KEY_GEMINI`
5. **Save**

📌 **Obtener API Key Gemini**: https://makersuite.google.com/app/apikey

#### B. OpenAI API Key

1. **Add Credential** → Busca "OpenAI API"
2. Configurar:
   - **Name**: `OpenAI API`
   - **API Key**: `TU_API_KEY_OPENAI`
3. **Save**

📌 **Obtener API Key OpenAI**: https://platform.openai.com/api-keys

---

### 3️⃣ Importar Workflow

1. En n8n: **Workflows** → **Add Workflow**
2. Click **Import from File**
3. Seleccionar: `workflows/volleyball-simple-workflow.json`
4. El workflow se importa con 8 nodos

---

### 4️⃣ Conectar Credenciales al Workflow

1. Abrir el workflow importado
2. Click en nodo **"Gemini Analysis"**
   - En "Authentication" → seleccionar `Gemini API Key`
3. Click en nodo **"OpenAI Detailed Analysis"**
   - En "Credential" → seleccionar `OpenAI API`
4. **Save** el workflow (Ctrl+S)

---

### 5️⃣ Activar y Probar

1. Toggle superior → **Active** (ON)
2. Copiar la URL del webhook:
   ```
   https://tu-dominio:5678/webhook/analyze-volleyball
   ```

#### Test Rápido:

```bash
curl -X POST https://tu-dominio:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/video.mp4",
    "config": {
      "fps": 1,
      "max_frames": 50,
      "detail_level": "basico"
    }
  }'
```

---

## 📁 Archivos Importantes

| Archivo | Descripción |
|---------|-------------|
| `workflows/volleyball-simple-workflow.json` | **Workflow principal** (8 nodos) |
| `QUICKSTART-HOSTINGER.md` | Guía detallada completa |
| `examples/input-example.json` | Ejemplo de entrada |
| `examples/output-example.json` | Ejemplo de salida |
| `examples/curl-test.sh` | Script de pruebas automáticas |
| `README.md` | Documentación completa |

---

## 🧪 Testing sin Gastar Créditos

### Opción 1: Usar datos mock

```bash
curl -X POST https://tu-dominio:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d @examples/test-mock-data.json
```

### Opción 2: Análisis básico económico

```json
{
  "video_url": "https://tu-video.mp4",
  "config": {
    "fps": 1,
    "max_frames": 30,
    "detail_level": "basico"
  }
}
```

**Costo**: ~$1-2
**Tiempo**: ~20 segundos

---

## 💰 Costos por Tipo de Análisis

| Tipo | Frames | Tiempo | Costo |
|------|--------|--------|-------|
| **Prueba** | 30 | 20s | $1-2 |
| **Básico** | 50 | 30s | $2-3 |
| **Intermedio** | 100 | 1min | $5-6 |
| **Completo** | 200 | 2min | $8-10 |
| **Microscopico** | 1000 | 10min | $12-15 |

---

## 🎨 Estructura del JSON de Salida

```json
{
  "analisis_completo": {
    "metadata_partido": { ... },
    "equipos": {
      "equipo_local": { "color": "#0033FF", ... },
      "equipo_visitante": { "color": "#FF0000", ... }
    },
    "jugadores": [
      {
        "jugador_id": "local_10",
        "numero_camiseta": "10",
        "posicion_estimada": { "primaria": "punta_receptor" }
      }
    ],
    "rallies": [
      {
        "rally_id": "rally_001",
        "secuencia_eventos": [
          { "tipo_accion": "saque", "calidad": "+", ... },
          { "tipo_accion": "recepcion", "calidad": "!", ... },
          { "tipo_accion": "ataque", "calidad": "++", ... }
        ]
      }
    ],
    "estadisticas_individuales": {
      "local_10": {
        "saques": { "total": 15, "aces": 2, "efectividad": 33.3 },
        "ataques": { "kills": 12, "efectividad": 42.8 },
        "rating_general": 8.5
      }
    }
  },
  "resumen_ejecutivo": {
    "total_rallies_analizados": 140,
    "score_final": "25-23",
    "top_performers": [...]
  }
}
```

Ver ejemplo completo: `examples/output-example.json`

---

## 🔑 Sistema de Calificación

Cada acción tiene una calificación:

| Calificación | Significado |
|--------------|-------------|
| `#` | 🌟 Excelente - Ejecución perfecta |
| `++` | ⭐ Muy bueno - Alto nivel |
| `+` | ✅ Bueno - Correcto |
| `!` | ⚠️ Regular - Aceptable |
| `-` | ❌ Malo - Deficiente |
| `--` | ⛔ Error - Punto rival |

---

## 📊 Qué Analiza el Sistema

### ✅ Por Rally:
- Saque (tipo, zona, efecto, velocidad)
- Recepción (calidad A/B/C, técnica)
- Colocación (tempo, precisión, decisión)
- Ataque (potencia, dirección, vs bloqueo)
- Bloqueo (timing, penetración, efectividad)
- Defensa (técnica, dificultad)

### ✅ Estadísticas:
- **Por Jugador**: saques, ataques, recepciones, bloqueos, rating
- **Por Equipo**: efectividad, puntos, errores, transiciones
- **Avanzado**: patrones tácticos, rotaciones, heat maps

---

## 🛠️ Workflow Simplificado (8 Nodos)

```
┌──────────┐
│ Webhook  │ ← Recibe video URL
└────┬─────┘
     │
┌────▼──────────┐
│ Process Input │ ← Configura parámetros
└────┬──────────┘
     │
┌────▼────────────┐
│ Prepare Prompts │ ← Crea prompts de análisis
└────┬────────────┘
     │
┌────▼──────────────┐
│ Gemini Analysis   │ ← Análisis inicial (equipos, jugadores)
└────┬──────────────┘
     │
┌────▼───────────────────┐
│ Prepare Detailed       │ ← Prepara análisis detallado
└────┬───────────────────┘
     │
┌────▼───────────────────┐
│ OpenAI Analysis        │ ← Análisis microscópico (rallies, stats)
└────┬───────────────────┘
     │
┌────▼────────────┐
│ Merge Results   │ ← Combina resultados
└────┬────────────┘
     │
┌────▼─────────┐
│ Respond JSON │ ← Devuelve análisis completo
└──────────────┘
```

---

## 🔒 Seguridad (Opcional pero Recomendado)

### Agregar Autenticación:

1. Editar `.env` en servidor:
```env
WEBHOOK_AUTH_TOKEN=tu_token_super_secreto
```

2. Modificar requests para incluir header:
```bash
curl -X POST https://tu-dominio:5678/webhook/analyze-volleyball \
  -H "Authorization: Bearer tu_token_super_secreto" \
  -H "Content-Type: application/json" \
  -d '...'
```

---

## 🐛 Solución de Problemas

### ❌ Error: "Could not connect to Gemini"
- ✅ Verificar API key en credenciales
- ✅ Verificar que Hostinger permita conexiones salientes

### ❌ Error: "Workflow not responding"
- ✅ Verificar que esté **Active** (toggle ON)
- ✅ Ver logs: `pm2 logs n8n`

### ❌ Error: "Invalid JSON"
- ✅ Validar con: `python -m json.tool input.json`
- ✅ Usar ejemplo: `examples/input-example.json`

---

## 📚 Documentación Completa

| Documento | Para qué sirve |
|-----------|----------------|
| **QUICKSTART-HOSTINGER.md** | Guía paso a paso Hostinger |
| **README.md** | Documentación completa del proyecto |
| **docs/API.md** | Referencia completa de API |
| **docs/EXAMPLES.md** | 12 ejemplos (Python, Node, bash) |
| **examples/README.md** | Guía de testing y ejemplos |

---

## 🎯 Próximos Pasos

1. ✅ **Configurar credenciales** (Gemini + OpenAI)
2. ✅ **Importar workflow** simple
3. ✅ **Probar** con datos de ejemplo
4. 📊 **Integrar** con tu aplicación
5. 🎨 **Crear dashboard** de visualización
6. 🚀 **Producción**: rate limiting, cache, monitoring

---

## 💡 Tips Importantes

1. **Empezar pequeño**: Usa `max_frames: 30-50` para pruebas
2. **Subir gradualmente**: basico → intermedio → microscopico
3. **Usar mock data**: Para testing sin consumir créditos
4. **Guardar respuestas**: Para análisis posterior
5. **Monitorear costos**: Ver execuciones en n8n

---

## 🆘 Necesitas Ayuda?

1. 📖 Ver `QUICKSTART-HOSTINGER.md` (guía detallada)
2. 🔍 Revisar `examples/README.md` (testing)
3. 📝 Consultar `docs/API.md` (referencia API)
4. 🐛 Abrir issue: https://github.com/Pedro-IA-Netxtrust/netxtrus-sports/issues

---

## ✨ ¡Listo para Empezar!

```bash
# 1. Test rápido (gratis con mock)
curl -X POST https://tu-dominio:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d @examples/test-mock-data.json

# 2. Análisis real básico ($2-3)
curl -X POST https://tu-dominio:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://tu-video.mp4",
    "config": {
      "fps": 1,
      "max_frames": 50,
      "detail_level": "basico"
    }
  }'
```

---

**¡Todo listo!** 🎉
Tu sistema de análisis de voleibol con IA está configurado y listo para usar.

**Creado con** [Claude Code](https://claude.com/claude-code) 🤖
