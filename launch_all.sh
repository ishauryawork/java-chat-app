#!/bin/bash
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR" || exit 1

if [ -x "/Library/Java/JavaVirtualMachines/jdk-27.jdk/Contents/Home/bin/java" ]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/jdk-27.jdk/Contents/Home"
    JAVA_BIN="$JAVA_HOME/bin/java"
elif command -v java >/dev/null 2>&1; then
    JAVA_BIN="java"
else
    echo "Error: Java runtime not found."
    exit 1
fi

PORT=5050

# Free port 5050 if previously occupied by a test
PID_ON_PORT=$(lsof -ti :$PORT 2>/dev/null)
if [ -n "$PID_ON_PORT" ]; then
    kill -9 "$PID_ON_PORT" 2>/dev/null || true
    sleep 0.5
fi

mkdir -p "$PROJECT_DIR/logs"

echo "========================================="
echo " Starting Java Chat App (All-in-One)"
echo "========================================="
echo "1. Starting ChatServer in background on port $PORT..."
"$JAVA_BIN" -cp "$PROJECT_DIR/build" server.ChatServer "$PORT" > "$PROJECT_DIR/logs/server_stdout.log" 2>&1 &
SERVER_PID=$!
sleep 1

# Verify server started
if ! kill -0 $SERVER_PID 2>/dev/null; then
    echo "Error: Server failed to start. Check logs/server_stdout.log."
    exit 1
fi

echo "   Server is running (PID: $SERVER_PID)."
echo "2. Opening two GUI Chat windows on your desktop..."

"$JAVA_BIN" -cp "$PROJECT_DIR/build" gui.ChatClientGUI localhost "$PORT" &
sleep 0.8
"$JAVA_BIN" -cp "$PROJECT_DIR/build" gui.ChatClientGUI localhost "$PORT" &

echo ""
echo "Done! Two chat windows have popped up on your screen."
echo "Enter different usernames in each window (e.g. Alice and Bob) to chat."
echo ""
echo "Press Ctrl+C in this terminal to stop the server when you are done."

# Wait for server or trap exit
trap "kill $SERVER_PID 2>/dev/null; echo 'Server stopped.'; exit 0" INT TERM
wait $SERVER_PID
