# NepalAdvocate AI Hosting Guide

NepalAdvocate separates the **Node.js REST API** (hosted on Render) from the **LLM / AI Inference Engine** so the API remains lightweight while GPU inference can run on an external host.

In `nepaladvocate-v2/backend-node/src/config.ts`, the backend connects to two optional AI endpoints:
- `SUJAL_AI_ENGINE_URL` — Primary Python/FastAPI Universal Legal Engine (`POST /api/v1/query`, `POST /api/v1/query/stream`, `GET /api/health`).
- `OLLAMA_URL` — Direct Ollama fallback (`POST /api/chat`).
- **Built-in TypeScript RAG Fallback** — If both `SUJAL_AI_ENGINE_URL` and `OLLAMA_URL` are unreachable or unset, `SujalAiService` automatically falls back to its built-in standalone TypeScript legal corpus synthesis so `/api/ai/query` never hard-fails.

---

## Platform Comparison

| Platform | GPU Support | Free Tier | Persistence / Uptime | Best For |
| :--- | :--- | :--- | :--- | :--- |
| **Google Colab** | Yes (NVIDIA T4 16 GB) | Free (time-limited sessions) | Ephemeral; tunnel URL changes per session | Demos, thesis defense, development, QLoRA fine-tuning |
| **Hugging Face Spaces** | CPU free; ZeroGPU / T4 paid | Free CPU (16 GB RAM) / ZeroGPU on Pro | Persistent URL (`*.hf.space`); sleeps after inactivity | Always-on FastAPI + small quantized models or remote inference |
| **Railway** | CPU/RAM (no native free GPU) | Trial credits only, then usage-based | Persistent URL, auto-deploy from Git | Reliable 24/7 Python/Node microservices if using external LLM APIs |
| **Render** | CPU-only on web services | Free tier (512 MB RAM, spins down after 15m idle) | Persistent URL (`*.onrender.com`) | Hosting the **NepalAdvocate Node.js backend** (`nepaladvocate-v2/backend-node/render.yaml`) |

### Why not run Ollama directly on Render Free Tier?
Render's free web service provides **512 MB RAM and no GPU**. Running `gemma3:4b` or `sujal:latest` requires ~3.5–6 GB RAM/VRAM, which will immediately OOM-kill on Render Free. Hosting the Node.js API on Render and offloading Ollama/FastAPI to Colab (or HF Spaces) solves this cleanly.

---

## Option 1: Google Colab + Cloudflared (Recommended for Free GPU)

1. Open [colab_ai_server.ipynb](colab_ai_server.ipynb) in Google Colab.
2. Set **Runtime -> Change runtime type -> T4 GPU**.
3. Run all cells in order:
   - Installs **Ollama**, **cloudflared**, and **FastAPI/Uvicorn**.
   - Pulls `gemma3:4b` and creates `sujal:latest`.
   - Starts FastAPI on port `8000` (`/api/health`, `/api/v1/query`, `/api/v1/query/stream`).
   - Prints two `https://*.trycloudflare.com` URLs.
4. In the **Render Dashboard -> `nepaladvocate-backend` -> Environment**, set:
   - `SUJAL_AI_ENGINE_URL` = the `:8000` `trycloudflare.com` URL
   - `OLLAMA_URL` = the `:11434` `trycloudflare.com` URL
5. Save changes in Render (triggers a quick restart/redeploy).

> **Caveat**: Colab sessions disconnect after inactivity (~90 min) or 12 hours max, and `trycloudflare.com` generates a new URL each time you restart Cell 4. Update `SUJAL_AI_ENGINE_URL` in Render whenever you start a new Colab session.

---

## Option 2: Hugging Face Spaces (Persistent URL)

1. Create a new **Docker Space** on Hugging Face.
2. Package your Python FastAPI server (`ai_server.py`) + Ollama (or `llama-cpp-python` with a GGUF quantized model) in the Space's `Dockerfile` exposing port `7860` (HF Spaces default).
3. Your Space gets a permanent URL: `https://<username>-<space-name>.hf.space`.
4. Set `SUJAL_AI_ENGINE_URL=https://<username>-<space-name>.hf.space` in Render.

---

## Option 3: Railway (24/7 Managed Hosting)

1. Deploy the Python AI service to Railway from a dedicated directory or Dockerfile.
2. Because Railway does not offer free GPUs, either:
   - Use a small CPU-quantized GGUF model with adequate RAM (paid plan), or
   - Run the RAG/orchestration service on Railway and point it to an external GPU endpoint.
3. Set `SUJAL_AI_ENGINE_URL` in Render to your Railway service's public domain.

---

## Render Backend Verification Checklist

- **Build Command**: `npm install && npm run build`
- **Start Command**: `npm start` (`node dist/server.js`)
- **Health Check Path**: `/api/health`
- **Required Env Vars**: `JWT_SECRET`, `CORS_ORIGIN`, `EMAIL_USER`, `EMAIL_PASS`, `FIREBASE_*`, `ESEWA_*`, and (when using external AI) `SUJAL_AI_ENGINE_URL` / `OLLAMA_URL`.
