# Quick Start - Hostinger + n8n 1.117.0

Guía rápida para configurar el workflow de análisis de voleibol en Hostinger con n8n.

## ✅ Pre-requisitos

- Cuenta en Hostinger con n8n instalado (v1.117.0)
- API Key de Google Gemini ([obtener aquí](https://makersuite.google.com/app/apikey))
- API Key de OpenAI ([obtener aquí](https://platform.openai.com/api-keys))

## 📦 Paso 1: Subir Archivos a Hostinger

### Opción A: Por FTP

1. Conectar vía FTP a tu Hostinger
2. Subir la carpeta completa `netxtrus-sports/` a tu servidor
3. Ubicación recomendada: `/home/tu-usuario/n8n-data/`

### Opción B: Por Git (Recomendado)

```bash
# Conectar por SSH a Hostinger
ssh usuario@tu-servidor.hostinger.com

# Navegar al directorio de n8n
cd /home/tu-usuario/n8n-data/

# Clonar el repositorio
git clone https://github.com/Pedro-IA-Netxtrust/netxtrus-sports.git

# Entrar al directorio
cd netxtrus-sports
```

## 🔑 Paso 2: Configurar Credenciales en n8n

### 2.1 Gemini API Key

1. Ir a n8n: `https://tu-dominio.hostinger.com:5678`
2. Click en tu usuario (esquina superior derecha)
3. **Settings** → **Credentials**
4. Click **Add Credential**
5. Buscar "HTTP Header Auth" o "Generic Credential Type"
6. Configurar:
   - **Name**: `Gemini API Key`
   - **Header Name**: `x-goog-api-key`
   - **Header Value**: `TU_API_KEY_DE_GEMINI`
7. **Save**

### 2.2 OpenAI API Key

1. **Add Credential** nuevamente
2. Buscar "OpenAI API"
3. Configurar:
   - **Name**: `OpenAI API`
   - **API Key**: `TU_API_KEY_DE_OPENAI`
4. **Save**

## 📥 Paso 3: Importar Workflow

### Opción Simple (Recomendada para empezar)

1. En n8n, ir a **Workflows**
2. Click **Add Workflow** → **Import from File**
3. Seleccionar: `workflows/volleyball-simple-workflow.json`
4. El workflow se importará con estos nodos:
   - Webhook
   - Process Input
   - Prepare Prompts
   - Gemini Analysis
   - Prepare Detailed Analysis
   - OpenAI Detailed Analysis
   - Merge Results
   - Respond to Webhook

### Opción Completa (Avanzada)

Si necesitas el workflow completo con todas las funcionalidades:
- Importar: `workflows/volleyball-analysis-workflow.json`

## 🔧 Paso 4: Configurar Credenciales en el Workflow

1. Abrir el workflow importado
2. Click en el nodo **"Gemini Analysis"**
3. En "Authentication" → seleccionar tu credential "Gemini API Key"
4. Click en el nodo **"OpenAI Detailed Analysis"**
5. En "Credential to connect with" → seleccionar "OpenAI API"
6. **Save** el workflow

## ✨ Paso 5: Activar el Workflow

1. En la parte superior del workflow, cambiar el toggle a **Active**
2. El webhook estará disponible en:
   ```
   https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball
   ```

## 🧪 Paso 6: Probar el Workflow

### Test desde la Terminal

```bash
curl -X POST https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d @examples/input-example.json
```

### Test desde Python

```python
import requests
import json

url = "https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball"

data = {
    "video_url": "https://example.com/partido.mp4",
    "config": {
        "fps": 2,
        "max_frames": 50,
        "detail_level": "basico"
    }
}

response = requests.post(url, json=data)
print(json.dumps(response.json(), indent=2))
```

### Test desde Postman

1. Method: **POST**
2. URL: `https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball`
3. Headers:
   - `Content-Type`: `application/json`
4. Body (raw JSON):
```json
{
  "video_url": "https://www.youtube.com/watch?v=VIDEO_ID",
  "config": {
    "fps": 2,
    "max_frames": 50,
    "detail_level": "basico"
  }
}
```

## 🎯 Configuración Recomendada para Producción

### En Hostinger, configurar variables de entorno:

```bash
# Editar archivo .env en el directorio de n8n
nano /home/tu-usuario/n8n-data/.env

# Agregar:
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=tu_password_seguro
```

### Reiniciar n8n:

```bash
pm2 restart n8n
# O si usas systemctl:
sudo systemctl restart n8n
```

## 📊 Monitoreo

### Ver logs de n8n en Hostinger:

```bash
# Si usa PM2:
pm2 logs n8n

# Si usa systemctl:
journalctl -u n8n -f
```

### Ver execuciones en n8n:

1. Ir a **Executions** en el menú izquierdo
2. Ver historial de ejecuciones
3. Click en cualquiera para ver detalles

## 💰 Costos Estimados

Con configuración básica (`max_frames: 50`):
- **Gemini**: ~$0.50 - $1 por análisis
- **OpenAI**: ~$2 - $3 por análisis
- **Total**: ~$2.50 - $4 por partido

Para reducir costos:
```json
{
  "config": {
    "fps": 1,
    "max_frames": 30,
    "detail_level": "basico"
  }
}
```

## 🔒 Seguridad en Hostinger

### 1. Proteger el Webhook (Recomendado)

Editar el nodo "Webhook" y agregar authentication:

```javascript
// En el nodo Webhook, agregar Header Auth
const authHeader = $request.headers.authorization;
const expectedToken = "Bearer TU_TOKEN_SECRETO";

if (authHeader !== expectedToken) {
  throw new Error("Unauthorized");
}
```

### 2. Limitar IPs (Opcional)

En Hostinger Panel:
1. **Security** → **IP Blocker**
2. Permitir solo IPs conocidas

### 3. Rate Limiting

Agregar un nodo al principio que controle requests:

```javascript
// Código en nodo Function
const redis = $workflow.getStaticData('redis');
const ip = $request.headers['x-forwarded-for'];
const key = `rate_limit_${ip}`;
const limit = 10; // 10 requests por hora

// Verificar rate limit
if (redis[key] >= limit) {
  throw new Error("Rate limit exceeded");
}

redis[key] = (redis[key] || 0) + 1;
setTimeout(() => { redis[key] = 0; }, 3600000); // Reset cada hora
```

## 🐛 Troubleshooting

### Error: "Could not connect to Gemini API"

**Solución:**
1. Verificar que la API key sea correcta
2. Verificar que Hostinger permita conexiones salientes
3. Probar la API key directamente:
```bash
curl "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-pro:generateContent?key=TU_API_KEY" \
  -H 'Content-Type: application/json' \
  -d '{"contents":[{"parts":[{"text":"test"}]}]}'
```

### Error: "OpenAI API rate limit"

**Solución:**
- Esperar 1 minuto entre requests
- Upgrade tu plan de OpenAI
- Reducir `max_frames`

### Workflow no responde

**Solución:**
1. Verificar que el workflow esté **Active**
2. Ver logs: `pm2 logs n8n`
3. Reiniciar n8n: `pm2 restart n8n`

### Webhook no recibe requests

**Solución:**
1. Verificar firewall de Hostinger
2. Verificar que el puerto 5678 esté abierto
3. Usar la URL correcta (con HTTPS si tienes SSL)

## 📚 Recursos Adicionales

- **Documentación completa**: Ver `README.md`
- **API Reference**: Ver `docs/API.md`
- **Ejemplos**: Ver `docs/EXAMPLES.md`
- **Soporte Hostinger**: https://support.hostinger.com

## 🆘 Soporte

Si tienes problemas:

1. Revisar logs de ejecución en n8n
2. Verificar credenciales de API
3. Probar con el JSON de ejemplo: `examples/input-example.json`
4. Abrir issue en GitHub: https://github.com/Pedro-IA-Netxtrust/netxtrus-sports/issues

---

## 🎉 ¡Listo!

Tu sistema de análisis de voleibol está configurado. Prueba con:

```bash
curl -X POST https://tu-dominio.hostinger.com:5678/webhook/analyze-volleyball \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "URL_DE_TU_VIDEO",
    "config": {
      "fps": 2,
      "max_frames": 50
    }
  }'
```

**Siguiente paso**: Integrar con tu aplicación o dashboard de visualización.
