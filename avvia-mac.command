#!/bin/bash
# Avvio da sorgente su Mac (serve Python 3.10-3.12 e ffmpeg: brew install python@3.11 ffmpeg)
cd "$(dirname "$0")"
PY=$(command -v python3.11 || command -v python3.12 || command -v python3.10)
if [ -z "$PY" ]; then
  echo "Serve Python 3.11: installalo con  brew install python@3.11  e rilancia questo file."
  read -n 1 -s -r -p "Premi un tasto per chiudere"; exit 1
fi
command -v ffmpeg >/dev/null || command -v /usr/local/bin/ffmpeg >/dev/null || echo "ATTENZIONE: manca ffmpeg (brew install ffmpeg)."
if [ -x .venv/bin/python ] && ! .venv/bin/python -c "import sys; sys.exit(0 if (3,10)<=sys.version_info[:2]<=(3,12) else 1)"; then rm -rf .venv; fi
[ -d .venv ] || "$PY" -m venv .venv
source .venv/bin/activate
if ! python -c "import uvicorn, torch, stable_whisper, demucs_infer, yt_dlp" 2>/dev/null; then
  echo "Installo i componenti necessari: ci vorranno alcuni minuti..."
  pip install -U pip
  if [ "$(uname -m)" = "x86_64" ]; then
    # Mac Intel: PyTorch 2.2.2 è l'ultima versione disponibile
    pip install --only-binary=:all: --no-binary=openai-whisper,stable-ts -r requirements-mac-intel.txt
  else
    pip install torch && pip install -r requirements.txt
  fi || { echo "Installazione non riuscita: controlla la connessione e riprova."; read -n 1 -s -r -p "Premi un tasto per chiudere"; exit 1; }
fi
python run_app.py
