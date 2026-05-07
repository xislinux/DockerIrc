#!/bin/bash
set -e

echo "🚀 Starting IRC Network..."

# Initialize Anope database if it doesn't exist
if [ ! -f /anope/data/anope.db ]; then
    echo "📀 Creating fresh Anope database..."
    cp /anope/conf/services.conf /anope/conf/services.conf.bak
    echo "✓ Anope ready"
fi

# Start Anope services in background
echo "🔧 Starting Anope Services (NickServ, ChanServ, OperServ)..."
/anope/bin/anope --config /anope/conf/services.conf --nofork &
ANOPE_PID=$!

# Wait a moment for Anope to initialize
sleep 3

# Start InspIRCd
echo "💬 Starting InspIRCd server..."
/usr/bin/inspircd --config /ircd/conf/inspircd.conf --nofork &
INSPIRCD_PID=$!

# Handle shutdown signals
trap "echo '🛑 Shutting down...'; kill $ANOPE_PID $INSPIRCD_PID; exit 0" SIGTERM SIGINT

# Keep container alive
wait
