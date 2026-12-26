#!/bin/bash
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR" || exit 1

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

HOST="${1:-localhost}"
PORT="${2:-5050}"

exec "$JAVA_BIN" -cp "$PROJECT_DIR/build" client.ChatClient "$HOST" "$PORT"
