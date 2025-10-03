# AI Kubernetes Demo - Snabbreferens

## 🚀 Snabbkommandon

### Installation
```bash
chmod +x deploy.sh test.sh cleanup.sh
./deploy.sh          # Installera allt
./test.sh            # Testa installation
```

### Status & Övervakning
```bash
# Visa alla pods
kubectl get pods -n ai-demo -o wide

# Visa realtidsloggar (LLM)
kubectl logs -f -l app=llm-server -n ai-demo

# Visa realtidsloggar (Frontend)
kubectl logs -f -l app=chat-frontend -n ai-demo

# Visa detaljerad pod-info
kubectl describe pod -l app=llm-server -n ai-demo

# Visa GPU-användning (på noden)
nvidia-smi
watch -n 1 nvidia-smi

# Visa events
kubectl get events -n ai-demo --sort-by='.lastTimestamp'
```

### API-testning
```bash
# Port-forward till LLM-API
kubectl port-forward -n ai-demo svc/llm-service 8000:8000

# Lista modeller
curl http://localhost:8000/v1/models

# Skicka prompt
curl http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "TinyLlama/TinyLlama-1.1B-Chat-v1.0",
    "messages": [{"role": "user", "content": "Hej!"}],
    "max_tokens": 100
  }' | jq
```

### Skalning
```bash
# Skala frontend
kubectl scale deployment chat-frontend -n ai-demo --replicas=3

# Se replicas
kubectl get deployment -n ai-demo
```

### Felsökning
```bash
# Om pod crashar
kubectl describe pod <pod-name> -n ai-demo
kubectl logs <pod-name> -n ai-demo --previous

# Testa DNS/networking
kubectl run test -n ai-demo --rm -it --image=busybox -- sh
# nslookup llm-service

# Restart deployment
kubectl rollout restart deployment llm-server -n ai-demo
```

### Avinstallation
```bash
./cleanup.sh
# eller
kubectl delete namespace ai-demo
```

## 📊 Demo-Flöde (15 min)

### 1. Intro (2 min)
"Idag ska jag visa hur vi kan köra en AI-modell i Kubernetes med GPU-acceleration"

### 2. Visa Setup (3 min)
```bash
# Visa att allt körs
kubectl get pods -n ai-demo -o wide
kubectl get nodes -o json | jq '.items[].status.capacity'
```

### 3. Live Chat Demo (5 min)
- Öppna http://<NODE-IP>:30080
- Ställ olika frågor
- Visa responstid

### 4. Under Huven (4 min)
```bash
# GPU-användning
nvidia-smi

# Loggar i realtid
kubectl logs -f -l app=llm-server -n ai-demo

# API-anrop direkt
kubectl port-forward -n ai-demo svc/llm-service 8000:8000
curl http://localhost:8000/v1/models | jq
```

### 5. Avslut (1 min)
- Fördelar med Kubernetes för AI
- Skalbarhet
- Resursisolering

## 🎯 Viktiga URL:er

```bash
# Få Node IP
kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'

# Frontend
http://<NODE-IP>:30080

# LLM API (via port-forward)
http://localhost:8000/v1/models
http://localhost:8000/docs  # Swagger UI
```

## 🔧 Snabba Fixes

### Pod startar inte?
```bash
kubectl describe pod -l app=llm-server -n ai-demo | grep -A 10 Events
```

### GPU inte tillgänglig?
```bash
kubectl get nodes -o json | jq '.items[].status.capacity."nvidia.com/gpu"'
kubectl get pods -n kube-system | grep nvidia
```

### För långsam nedladdning?
Första gången laddar vLLM ner ~15GB. Följ processen:
```bash
kubectl logs -f -l app=llm-server -n ai-demo
```

### Out of Memory?
Använd mindre modell:
```bash
kubectl apply -f 01-llm-deployment-small.yaml
```

## 📝 Modelvalg

| Modell | Parametrar | GPU-minne | Kvalitet |
|--------|-----------|-----------|----------|
| TinyLlama | 1.1B | ~2GB | ⭐⭐⭐ |
| Phi-2 | 2.7B | ~4GB | ⭐⭐⭐⭐ |
| Mistral-7B | 7B | ~16GB | ⭐⭐⭐⭐⭐ |

Byt modell i `01-llm-deployment.yaml`:
```yaml
args:
  - --model
  - <modellnamn från Hugging Face>
```

## 🎤 Demo-Script

**Öppning:**
"Välkomna! Idag ska jag visa hur vi kombinerar tre kraftfulla teknologier: Kubernetes för orkestrering, NVIDIA GPU:er för acceleration, och Hugging Face för AI-modeller."

**Demo:**
"Här ser ni vår web-app som pratar med en Mistral-7B modell. Den körs i en Kubernetes pod med GPU-acceleration."

**Teknisk Deep-dive:**
"Låt mig visa vad som händer bakom kulisserna..."
[Visa kubectl commands]

**Avslutning:**
"Detta är bara början. Med Kubernetes kan vi enkelt skala, uppdatera och hantera AI-workloads i produktion."

## 💡 Pro Tips

1. **För demon**: Ha en backup-bild av en körande pod ifall något går fel
2. **Prestanda**: Första anropet kan ta längre tid (modellen laddar in)
3. **Monitoring**: Öppna nvidia-smi i ett separat fönster under demon
4. **Backup-plan**: Ha curl-kommandon redo om web-UI:t krånglar

## 📱 Quick Access

```bash
# Spara detta som alias för snabb åtkomst
alias kgp='kubectl get pods -n ai-demo'
alias kl='kubectl logs -f -n ai-demo'
alias kd='kubectl describe pod -n ai-demo'
```
