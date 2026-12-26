#!/bin/bash
# Move to the project root directory regardless of where this script is called from
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR" || exit 1

# Auto-detect Java binary
if [ -x "/Library/Java/JavaVirtualMachines/jdk-27.jdk/Contents/Home/bin/java" ]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/jdk-27.jdk/Contents/Home"
    JAVA_BIN="$JAVA_HOME/bin/java"
elif command -v java >/dev/null 2>&1; then
    JAVA_BIN="java"
elif [ -n "$JAVA_HOME" ] && [ -x "$JAVA_HOME/bin/java" ]; then
    JAVA_BIN="$JAVA_HOME/bin/java"
else
    echo "Error: Java runtime not found. Please install Java or set JAVA_HOME."
    exit 1
fi

PORT="${1:-5050}"
echo "========================================="
echo " Starting Java Chat Server on Port $PORT"
echo " (Project Directory: $PROJECT_DIR)"
echo "========================================="
echo "Press Ctrl+C to stop the server anytime."
echo ""

exec "$JAVA_BIN" -cp "$PROJECT_DIR/build" server.ChatServer "$PORT"
