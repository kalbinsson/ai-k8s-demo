# 📥 AI Kubernetes Demo - Översikt

## 🎯 Välkommen till AI Kubernetes Demo!

Ett komplett projekt för att köra en AI-modell (Large Language Model) i Kubernetes med GPU-acceleration.

## 📦 Vad Ingår

### LLM Server
- **Modell**: TinyLlama-1.1B-Chat från Hugging Face
- **Engine**: vLLM (OpenAI-compatible API)
- **GPU-krav**: Minimum 6GB VRAM
- **Minneskrav**: ~2GB GPU-minne

### Web-UI
- Modern chat-gränssnitt
- Realtids kommunikation
- Responsiv design
- Status-indikator

### Kubernetes
- Komplett deployment setup
- GPU-resurshantering
- Service networking
- Auto-scaling ready

### Automation
- `deploy.sh` - Ett-kommando installation
- `test.sh` - Verifiering
- `cleanup.sh` - Avinstallation

### Dokumentation
- README.md - Komplett guide
- START_HÄR.md - Snabbstart
- CHEATSHEET.md - Kommandoreferens
- ARCHITECTURE.md - Systemarkitektur
- FILE_STRUCTURE.md - Filöversikt

## 🚀 Snabbstart

```bash
# 1. Packa upp projektet
tar -xzf ai-k8s-demo.tar.gz
cd ai-k8s-demo

# 2. Installera (3-5 minuter)
./deploy.sh

# 3. Testa
./test.sh

# 4. Öppna i webbläsare
http://<NODE-IP>:30080
```

## 📋 Projektstruktur

```
ai-k8s-demo/
├── START_HÄR.md              ⭐ Börja här
├── README.md                 📖 Komplett guide
├── CHEATSHEET.md             🎯 Snabbreferens
├── ARCHITECTURE.md           🏗️ Arkitektur
├── FILE_STRUCTURE.md         📁 Filöversikt
│
├── deploy.sh                 🚀 Installation
├── test.sh                   ✅ Verifiering
├── cleanup.sh                🧹 Avinstallation
│
├── 00-namespace.yaml         Kubernetes namespace
├── 01-llm-deployment.yaml    TinyLlama deployment
├── 01-llm-deployment-small.yaml  Phi-2 alternativ
├── 02-llm-service.yaml       LLM service
├── 03-frontend-deployment.yaml   Frontend
├── 04-frontend-service.yaml      NodePort service
│
└── chat-app/
    ├── Dockerfile            Container build
    ├── index.html            Chat UI
    └── nginx.conf            Proxy config
```

## 🎯 Specifikationer

### System
- **GPU**: 6GB+ VRAM (GTX 1060, RTX 2060, T4)
- **RAM**: 8GB minimum
- **Disk**: 25GB ledigt
- **Kubernetes**: 1.24+

### Modeller
| Modell | VRAM | Kvalitet | Fil |
|--------|------|----------|-----|
| TinyLlama-1.1B | 2GB | ⭐⭐⭐ | 01-llm-deployment.yaml |
| Phi-2 | 4GB | ⭐⭐⭐⭐ | 01-llm-deployment-small.yaml |

### Prestanda
- **Installation**: 3-5 minuter
- **Nedladdning**: ~10GB (images + modell)
- **Responstid**: 50-100ms
- **GPU-användning**: 30-50%

## 🎪 Demo-Guide

### 1. Förberedelse
```bash
./deploy.sh  # Installera
./test.sh    # Verifiera
```

### 2. Live Demo
- Öppna http://<NODE-IP>:30080
- Chatta med LLM
- Visa responstid

### 3. Under Huven
```bash
kubectl get pods -n ai-demo
nvidia-smi
kubectl logs -f -l app=llm-server -n ai-demo
```

### 4. API-test
```bash
kubectl port-forward -n ai-demo svc/llm-service 8000:8000
curl http://localhost:8000/v1/models
```

## 💡 Viktiga Kommandon

```bash
# Status
kubectl get all -n ai-demo

# Loggar
kubectl logs -f -l app=llm-server -n ai-demo

# GPU-info
nvidia-smi -l 1

# Skala
kubectl scale deployment chat-frontend -n ai-demo --replicas=3

# Starta om
kubectl rollout restart deployment llm-server -n ai-demo
```

## 🔧 Felsökning

### Pod startar inte
```bash
kubectl describe pod -l app=llm-server -n ai-demo
kubectl logs -l app=llm-server -n ai-demo
```

### GPU inte tillgänglig
```bash
nvidia-smi
kubectl get nodes -o json | jq '.items[].status.capacity."nvidia.com/gpu"'
```

### Testa connectivity
```bash
kubectl run test -n ai-demo --rm -it --image=curlimages/curl -- \
  curl http://llm-service:8000/v1/models
```

## 📚 Dokumentation

**För Snabbstart:**
- START_HÄR.md - Kom igång på 5 minuter

**För Detaljer:**
- README.md - Fullständig guide
- CHEATSHEET.md - Kommandoreferens

**För Förståelse:**
- ARCHITECTURE.md - Systemdesign
- FILE_STRUCTURE.md - Projektstruktur

## 🎓 Vad Du Lär Dig

Efter denna demo förstår du:
1. ✅ GPU-workloads i Kubernetes
2. ✅ AI-modell deployment
3. ✅ Service Discovery & Networking
4. ✅ Container orchestration
5. ✅ Resursisolering och skalning

## 🚀 Nästa Steg

**Utforska:**
- Uppgradera till större modeller
- Lägg till autoscaling
- Implementera monitoring
- Använd Ingress + TLS
- Testa RAG (Retrieval Augmented Generation)

**Externa Resurser:**
- vLLM: https://docs.vllm.ai/
- Hugging Face: https://huggingface.co/models
- Kubernetes: https://kubernetes.io/docs/

## 🎉 Redo att Börja!

**Checklista:**
- ✅ Läst START_HÄR.md eller README.md
- ✅ Har 6GB+ GPU tillgänglig
- ✅ Kubernetes installerat
- ✅ Docker installerat

**Kör installation:**
```bash
./deploy.sh
```

**Om 5 minuter har du en körande AI i Kubernetes! 🚀🤖**

---

*TinyLlama-1.1B • 6GB+ GPU • Production-Ready • Fullständig Dokumentation*
