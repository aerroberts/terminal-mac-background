#!/bin/bash

# Get the absolute path of this script's directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Clean up old images
rm -f "$SCRIPT_DIR"/*.png

# Files
TEMPLATE_FILE="$SCRIPT_DIR/template.html"
HTML_FILE="$SCRIPT_DIR/index.html"
OUTPUT_IMAGE="$SCRIPT_DIR/terminal_wallpaper_$(date +%Y%m%d%H%M%S).png"

# Get current date
CURRENT_DATE=$(date "+%a %b %d %H:%M:%S %Z %Y")
CURRENT_DATE_SHORT=$(date "+%a %b %d")

# Copy template to index.html and replace placeholders
cp "$TEMPLATE_FILE" "$HTML_FILE"
sed -i '' "s/LAST_LOGIN_DATE/$CURRENT_DATE_SHORT/g" "$HTML_FILE"
sed -i '' "s/CURRENT_DATE/$CURRENT_DATE/g" "$HTML_FILE"

# Generate image using Chrome headless with proper file URL
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    --headless \
    --disable-gpu \
    --disable-software-rasterizer \
    --disable-dev-shm-usage \
    --no-sandbox \
    --hide-scrollbars \
    --force-device-scale-factor=1 \
    --window-size=2880,1800 \
    --screenshot="$OUTPUT_IMAGE" \
    --virtual-time-budget=5000 \
    --run-all-compositor-stages-before-draw \
    --enable-logging=stderr \
    --v=0 \
    "file://${HTML_FILE}" 2>/dev/null

# Wait a moment for the image to be fully written
sleep 1

# Check if the image was created successfully
if [ ! -f "$OUTPUT_IMAGE" ]; then
    echo "Error: Failed to create screenshot"
    exit 1
fi

# Set as wallpaper on all displays
# Note: macOS doesn't support different wallpapers per space, only per display
osascript <<EOF
tell application "System Events"
    set desktopCount to count of desktops
    repeat with desktopNumber from 1 to desktopCount
        tell desktop desktopNumber
            set picture to "$OUTPUT_IMAGE"
        end tell
    end repeat
end tell
EOF