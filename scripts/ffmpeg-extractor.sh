#!/bin/bash

# ==============================================
# FFmpeg Video Frame Extractor
# Extrae frames de un video de voleibol
# ==============================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
VIDEO_PATH=""
OUTPUT_DIR="/tmp/volleyball-frames"
FPS=2
MAX_FRAMES=1000
QUALITY=2
FORMAT="jpg"
VERBOSE=false

# Help message
show_help() {
    cat << EOF
Usage: $0 [OPTIONS]

Extract frames from volleyball match video for AI analysis.

OPTIONS:
    -i, --input FILE        Input video file path (required)
    -o, --output DIR        Output directory for frames (default: /tmp/volleyball-frames)
    -f, --fps NUMBER        Frames per second to extract (default: 2)
    -m, --max NUMBER        Maximum number of frames (default: 1000)
    -q, --quality NUMBER    JPEG quality 1-31, lower is better (default: 2)
    --format FORMAT         Output format: jpg, png (default: jpg)
    -v, --verbose           Verbose output
    -h, --help              Show this help message

EXAMPLES:
    # Extract 2 frames per second
    $0 -i partido.mp4

    # Extract 5 FPS with high quality to custom directory
    $0 -i partido.mp4 -f 5 -q 1 -o ./frames

    # Extract maximum 500 frames
    $0 -i partido.mp4 -m 500

EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -i|--input)
            VIDEO_PATH="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -f|--fps)
            FPS="$2"
            shift 2
            ;;
        -m|--max)
            MAX_FRAMES="$2"
            shift 2
            ;;
        -q|--quality)
            QUALITY="$2"
            shift 2
            ;;
        --format)
            FORMAT="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Unknown option $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Validate required arguments
if [ -z "$VIDEO_PATH" ]; then
    echo -e "${RED}Error: Input video file is required${NC}"
    show_help
    exit 1
fi

if [ ! -f "$VIDEO_PATH" ]; then
    echo -e "${RED}Error: Video file not found: $VIDEO_PATH${NC}"
    exit 1
fi

# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}Error: ffmpeg is not installed${NC}"
    echo "Please install ffmpeg:"
    echo "  Ubuntu/Debian: sudo apt-get install ffmpeg"
    echo "  macOS: brew install ffmpeg"
    echo "  Windows: Download from https://ffmpeg.org/download.html"
    exit 1
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Get video info
echo -e "${YELLOW}Analyzing video...${NC}"
DURATION=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$VIDEO_PATH")
DURATION_INT=$(printf "%.0f" "$DURATION")
TOTAL_FRAMES_POSSIBLE=$((DURATION_INT * FPS))

if [ "$TOTAL_FRAMES_POSSIBLE" -gt "$MAX_FRAMES" ]; then
    echo -e "${YELLOW}Warning: Video would produce $TOTAL_FRAMES_POSSIBLE frames at ${FPS} FPS${NC}"
    echo -e "${YELLOW}Limiting to $MAX_FRAMES frames as configured${NC}"
    ACTUAL_FPS=$(echo "scale=4; $MAX_FRAMES / $DURATION_INT" | bc)
    FPS_TO_USE=$ACTUAL_FPS
else
    FPS_TO_USE=$FPS
fi

echo -e "${GREEN}Video Information:${NC}"
echo "  Duration: ${DURATION_INT}s ($(date -u -d @${DURATION_INT} +%H:%M:%S))"
echo "  Extraction rate: ${FPS_TO_USE} FPS"
echo "  Estimated frames: $(printf "%.0f" $(echo "$DURATION * $FPS_TO_USE" | bc))"
echo "  Output directory: $OUTPUT_DIR"
echo ""

# Extract frames
echo -e "${YELLOW}Extracting frames...${NC}"

if [ "$VERBOSE" = true ]; then
    FFMPEG_VERBOSE=""
else
    FFMPEG_VERBOSE="-loglevel warning"
fi

ffmpeg $FFMPEG_VERBOSE -i "$VIDEO_PATH" \
    -vf "fps=${FPS_TO_USE}" \
    -q:v "$QUALITY" \
    -frames:v "$MAX_FRAMES" \
    "$OUTPUT_DIR/frame_%06d.$FORMAT"

# Count extracted frames
FRAME_COUNT=$(ls -1 "$OUTPUT_DIR"/frame_*.${FORMAT} 2>/dev/null | wc -l)

echo -e "${GREEN}Extraction complete!${NC}"
echo "  Frames extracted: $FRAME_COUNT"
echo "  Location: $OUTPUT_DIR"
echo ""

# Generate metadata JSON
METADATA_FILE="$OUTPUT_DIR/metadata.json"
echo -e "${YELLOW}Generating metadata...${NC}"

cat > "$METADATA_FILE" << EOF
{
  "video_source": "$VIDEO_PATH",
  "extraction_date": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "video_duration_seconds": $DURATION_INT,
  "fps_extraction": $FPS_TO_USE,
  "frames_extracted": $FRAME_COUNT,
  "frame_format": "$FORMAT",
  "frame_quality": $QUALITY,
  "output_directory": "$OUTPUT_DIR",
  "frames": [
EOF

# Add frame entries
FIRST=true
for i in $(seq 1 $FRAME_COUNT); do
    FRAME_NUM=$(printf "%06d" $i)
    TIMESTAMP=$(echo "scale=3; ($i - 1) / $FPS_TO_USE" | bc)
    MINUTES=$(echo "$TIMESTAMP / 60" | bc)
    SECONDS=$(echo "$TIMESTAMP % 60" | bc)

    if [ "$FIRST" = true ]; then
        FIRST=false
    else
        echo "," >> "$METADATA_FILE"
    fi

    printf '    {\n      "frame_id": "frame_%s",\n      "frame_number": %d,\n      "timestamp_seconds": %.3f,\n      "timestamp": "%02d:%05.2f",\n      "filename": "frame_%s.%s"\n    }' \
        "$FRAME_NUM" "$i" "$TIMESTAMP" "$MINUTES" "$SECONDS" "$FRAME_NUM" "$FORMAT" >> "$METADATA_FILE"
done

cat >> "$METADATA_FILE" << EOF

  ]
}
EOF

echo -e "${GREEN}Metadata saved to: $METADATA_FILE${NC}"
echo ""
echo -e "${GREEN}✓ All done! Ready for AI analysis.${NC}"

# Calculate estimated cost
COST_PER_IMAGE=0.01  # Approximate cost for GPT-4 Vision
ESTIMATED_COST=$(echo "scale=2; $FRAME_COUNT * $COST_PER_IMAGE" | bc)
echo -e "${YELLOW}Estimated AI analysis cost: \$${ESTIMATED_COST} (based on GPT-4 Vision pricing)${NC}"
