---
title: NepalAdvocate Legal AI
emoji: ⚖️
colorFrom: blue
colorTo: green
sdk: docker
app_port: 7860
pinned: false
---

# NepalAdvocate Legal AI Engine

24/7 FastAPI + Nepal Legal RAG + Local GGUF LLM (`Qwen2.5-1.5B-Instruct-Q4_K_M`) service for the NepalAdvocate platform.

## Endpoints
- `GET /` & `GET /api/health`
- `POST /api/v1/query`
- `POST /api/v1/query/stream`
- `DELETE /api/v1/sessions/{conversation_id}`
