#!/bin/bash

# Script de prueba para el workflow de análisis de voleibol
# Uso: ./curl-test.sh [URL_WEBHOOK]

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# URL del webhook
WEBHOOK_URL="${1:-http://localhost:5678/webhook/analyze-volleyball}"

echo -e "${YELLOW}=== Test de Análisis de Voleibol ===${NC}\n"

# Test 1: Análisis básico
echo -e "${GREEN}Test 1: Análisis básico (50 frames)${NC}"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido-test.mp4",
    "config": {
      "fps": 1,
      "max_frames": 50,
      "detail_level": "basico"
    }
  }' \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -o response-test1.json

echo -e "${YELLOW}Respuesta guardada en: response-test1.json${NC}\n"

# Test 2: Análisis intermedio
echo -e "${GREEN}Test 2: Análisis intermedio (100 frames)${NC}"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido-test.mp4",
    "config": {
      "fps": 2,
      "max_frames": 100,
      "detail_level": "intermedio"
    }
  }' \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -o response-test2.json

echo -e "${YELLOW}Respuesta guardada en: response-test2.json${NC}\n"

# Test 3: Análisis completo
echo -e "${GREEN}Test 3: Análisis completo (200 frames)${NC}"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "video_url": "https://example.com/partido-test.mp4",
    "config": {
      "fps": 2,
      "max_frames": 200,
      "detail_level": "microscopico",
      "enable_player_tracking": true,
      "enable_statistics": true,
      "enable_advanced_analysis": true
    }
  }' \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -o response-test3.json

echo -e "${YELLOW}Respuesta guardada en: response-test3.json${NC}\n"

# Mostrar resumen
echo -e "${GREEN}=== Tests Completados ===${NC}"
echo "Revisar archivos:"
echo "  - response-test1.json (básico)"
echo "  - response-test2.json (intermedio)"
echo "  - response-test3.json (completo)"

# Validar JSON
if command -v jq &> /dev/null; then
    echo -e "\n${YELLOW}Validando JSON...${NC}"
    for file in response-test*.json; do
        if jq empty "$file" 2>/dev/null; then
            echo -e "${GREEN}✓ $file es válido${NC}"
        else
            echo -e "${RED}✗ $file tiene errores${NC}"
        fi
    done
else
    echo -e "\n${YELLOW}Instala 'jq' para validar JSON automáticamente${NC}"
fi
