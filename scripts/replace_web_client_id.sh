#!/bin/bash
# Bash script to replace Google Client ID placeholder in web/index.html
# Usage: ./scripts/replace_web_client_id.sh "your-client-id.apps.googleusercontent.com"

if [ -z "$1" ]; then
    echo "❌ Error: Client ID is required"
    echo "Usage: ./scripts/replace_web_client_id.sh \"your-client-id.apps.googleusercontent.com\""
    exit 1
fi

CLIENT_ID=$1
INDEX_HTML_PATH="web/index.html"

if [ -f "$INDEX_HTML_PATH" ]; then
    # Use sed for macOS/Linux, or perl for cross-platform
    if command -v sed &> /dev/null; then
        sed -i.bak "s/GOOGLE_CLIENT_ID_PLACEHOLDER/$CLIENT_ID/g" "$INDEX_HTML_PATH"
        rm -f "${INDEX_HTML_PATH}.bak"
    elif command -v perl &> /dev/null; then
        perl -pi -e "s/GOOGLE_CLIENT_ID_PLACEHOLDER/$CLIENT_ID/g" "$INDEX_HTML_PATH"
    else
        echo "❌ Error: sed or perl is required"
        exit 1
    fi
    echo "✅ Successfully replaced Google Client ID in web/index.html"
else
    echo "❌ Error: web/index.html not found"
    exit 1
fi

