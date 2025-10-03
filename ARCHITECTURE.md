# AI Kubernetes Demo - Arkitektur

```
┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
┃                    KUBERNETES CLUSTER                          ┃
┃                                                                ┃
┃  ┌─────────────────────────────────────────────────────────┐  ┃
┃  │              Namespace: ai-demo                         │  ┃
┃  │                                                         │  ┃
┃  │  ┌──────────────────┐       ┌──────────────────────┐   │  ┃
┃  │  │  chat-frontend   │       │    llm-server        │   │  ┃
┃  │  │  ─────────────   │       │    ──────────        │   │  ┃
┃  │  │                  │       │                      │   │  ┃
┃  │  │  Nginx + HTML    │◄──────┤  vLLM Engine         │   │  ┃
┃  │  │  Port: 80        │ HTTP  │  Port: 8000          │   │  ┃
┃  │  │                  │       │                      │   │  ┃
┃  │  │  Replicas: 1-N   │       │  ┌──────────────┐    │   │  ┃
┃  │  └────────┬─────────┘       │  │ TinyLlama-1B │    │   │  ┃
┃  │           │                 │  │   ~2 GB      │    │   │  ┃
┃  │  ┌────────▼─────────┐       │  └──────┬───────┘    │   │  ┃
┃  │  │ Service:         │       │         │            │   │  ┃
┃  │  │ chat-frontend-   │       │  ┌──────▼───────┐    │   │  ┃
┃  │  │ service          │       │  │   GPU Memory │    │   │  ┃
┃  │  │ NodePort: 30080  │       │  │   nvidia.com/│    │   │  ┃
┃  │  └──────────────────┘       │  │   gpu: 1     │    │   │  ┃
┃  │                             │  └──────────────┘    │   │  ┃
┃  │                             │                      │   │  ┃
┃  │                             │  Resources:          │   │  ┃
┃  │                             │  - GPU: 1x NVIDIA    │   │  ┃
┃  │                             │  - Memory: ~8GB      │   │  ┃
┃  │                             └──────────┬───────────┘   │  ┃
┃  │                                        │               │  ┃
┃  │                             ┌──────────▼───────────┐   │  ┃
┃  │                             │  Service:            │   │  ┃
┃  │                             │  llm-service         │   │  ┃
┃  │                             │  ClusterIP: 8000     │   │  ┃
┃  │                             └──────────────────────┘   │  ┃
┃  └─────────────────────────────────────────────────────────┘  ┃
┃                                                                ┃
┃  ┌─────────────────────────────────────────────────────────┐  ┃
┃  │         Namespace: kube-system                          │  ┃
┃  │                                                         │  ┃
┃  │  ┌──────────────────────────────────────────────────┐   │  ┃
┃  │  │  nvidia-device-plugin-daemonset                  │   │  ┃
┃  │  │  ─────────────────────────────────────────────   │   │  ┃
┃  │  │                                                  │   │  ┃
┃  │  │  • Exposes GPUs to Kubernetes                    │   │  ┃
┃  │  │  • Runs on all GPU nodes                         │   │  ┃
┃  │  │  • Resource: nvidia.com/gpu                      │   │  ┃
┃  │  └──────────────────────────────────────────────────┘   │  ┃
┃  └─────────────────────────────────────────────────────────┘  ┃
┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

                              ▲
                              │
                    ┌─────────┴──────────┐
                    │   External Access   │
                    │                     │
                    │  http://<NODE-IP>:  │
                    │       30080         │
                    │                     │
                    │  👤 User's Browser  │
                    └─────────────────────┘

═══════════════════════════════════════════════════════════════

DATA FLOW:
──────────

1. User opens browser → http://<NODE-IP>:30080
2. Request hits NodePort → chat-frontend-service
3. Service routes to → chat-frontend Pod (Nginx)
4. Nginx serves → index.html (React/JS app)
5. User sends message → JavaScript fetch() to /v1/chat/completions
6. Nginx proxies → llm-service:8000
7. vLLM processes → using GPU (Mistral-7B model)
8. Response returns → through service chain
9. Browser displays → AI response

═══════════════════════════════════════════════════════════════

COMPONENTS:
──────────

Frontend (chat-frontend):
  • Technology: Nginx + HTML/CSS/JavaScript
  • Purpose: User interface for chatting with AI
  • Scalable: Can run multiple replicas
  • Resource: Minimal (CPU/RAM only)

Backend (llm-server):
  • Technology: vLLM (OpenAI-compatible API)
  • Model: TinyLlama-1.1B-Chat-v1.0 (1.1B parameters)
  • Purpose: Runs AI inference
  • Resource: 1x NVIDIA GPU + ~8GB RAM
  • Note: Single replica (GPU-bound)

GPU Plugin:
  • Technology: NVIDIA Device Plugin DaemonSet
  • Purpose: Makes GPUs available to Kubernetes
  • Runs: On all GPU-enabled nodes
  • Manages: GPU allocation and monitoring

═══════════════════════════════════════════════════════════════
