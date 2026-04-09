#!/bin/bash
# ============================================================
# start.sh — launches all remote agents + the orchestrator
# Run from: /Users/gadgetzone/PyCharmMiscProject/Agent_to_Agent
# ============================================================

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV="$PROJECT_DIR/.venv/bin/activate"

if [ ! -f "$VENV" ]; then
  echo "❌  Virtual env not found. Run: python3.12 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt"
  exit 1
fi

source "$VENV"
export PYTHONPATH="$PROJECT_DIR"

echo "🚀  Starting all A2A agents..."

# Start remote agents in background
python -m remote_agents.math_agent &
MATH_PID=$!
echo "   Math agent PID: $MATH_PID"

sleep 1

python -m remote_agents.researcher_agent &
RESEARCHER_PID=$!
echo "   Researcher agent PID: $RESEARCHER_PID"

sleep 1

python -m remote_agents.coder_agent &
CODER_PID=$!
echo "   Coder agent PID: $CODER_PID"

sleep 2

echo ""
echo "✅  All remote agents running."
echo "🌐  Starting orchestrator UI at http://localhost:8000"
echo "    Press Ctrl+C to stop everything."
echo ""

# Trap Ctrl+C and kill all background processes
trap "echo ''; echo 'Stopping all agents...'; kill $MATH_PID $RESEARCHER_PID $CODER_PID 2>/dev/null; exit 0" INT

# Start ADK web UI for the orchestrator (foreground)
adk web "$PROJECT_DIR/root_agent"