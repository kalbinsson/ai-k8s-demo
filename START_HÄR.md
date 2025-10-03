# 🚀 AI Kubernetes Demo - Snabbstart

## 🎯 Välkommen!

En komplett, produktionsklar demo som visar hur man deployar en AI-modell (LLM) i Kubernetes med GPU-acceleration.
Jag använder en instans i Google Cloud, 1 x n1-standard-4 (4 vCPUs, 15 GB Memory) med 1 x NVIDIA T4, Image: Debian 11, Python 3.10. With CUDA 12.4 preinstalled

## 📦 Vad Ingår?

### 1. **LLM Server** 
- TinyLlama-1.1B-Chat från Hugging Face
- Körs med vLLM för optimal GPU-prestanda
- OpenAI-kompatibelt API
- Endast 2GB GPU-minne krävs

### 2. **Modern Web-UI**
- Snygg chat-gränssnitt med gradient-design
- Realtids kommunikation med LLM
- Responsivt och mobilvänligt
- Visar anslutningsstatus

### 3. **Komplett Kubernetes Setup**
- Namespaces, Deployments, Services
- GPU-resurshantering
- Service discovery och networking
- Production-ready konfiguration

### 4. **Automatiska Scripts**
- `deploy.sh` - Installerar allt med ett kommando
- `test.sh` - Verifierar att allt fungerar
- `cleanup.sh` - Städar upp när du är klar

### 5. **Omfattande Dokumentation**
- README.md - Fullständig guide
- CHEATSHEET.md - Snabbreferens
- ARCHITECTURE.md - Visuell arkitektur
- FILE_STRUCTURE.md - Filöversikt

## 🏁 Snabbstart (5 minuter)

```bash
# 1. Navigera till projektet
cd ai-k8s-demo

# 2. Kör installationen
./deploy.sh

# 3. Vänta 3-5 minuter (laddar ner modell första gången)

# 4. Öppna webbläsaren på den URL som visas
http://<DIN-NODE-IP>:30080

# 5. Börja chatta med din AI! 🎉
```

## 🎬 Demo-Flöde (15 minuter)

### Del 1: Introduktion (2 min)
- Förklara vad du ska visa
- Nämn teknologierna: Kubernetes, GPU, Hugging Face

### Del 2: Live Chat Demo (5 min)
- Öppna web-UI:t
- Ställ olika frågor till LLM:en
- Visa hur snabb den är med GPU

### Del 3: Under Huven (5 min)
```bash
# Visa pods
kubectl get pods -n ai-demo -o wide

# Visa GPU-användning
nvidia-smi

# Visa realtidsloggar
kubectl logs -f -l app=llm-server -n ai-demo

# Testa API direkt
kubectl port-forward -n ai-demo svc/llm-service 8000:8000
curl http://localhost:8000/v1/models
```

### Del 4: Kubernetes Magi (3 min)
```bash
# Skala frontend
kubectl scale deployment chat-frontend -n ai-demo --replicas=3

# Visa resurser
kubectl describe pod -l app=llm-server -n ai-demo
```

## 💡 Användbara Kommandon

```bash
# Status
kubectl get all -n ai-demo

# Loggar (realtid)
kubectl logs -f -l app=llm-server -n ai-demo

# GPU-info
nvidia-smi -l 1

# Beskriva pod
kubectl describe pod -l app=llm-server -n ai-demo

# Port-forward för API-test
kubectl port-forward -n ai-demo svc/llm-service 8000:8000
```

## 🎯 Modellval

| Modell | GPU-minne | Kvalitet | Fil |
|--------|-----------|----------|-----|
| TinyLlama-1.1B | ~2GB | ⭐⭐⭐ | 01-llm-deployment.yaml (Standard) |
| Phi-2 | ~3-4GB | ⭐⭐⭐⭐ | 01-llm-deployment-small.yaml |

## 🌟 Tips för en Bra Demo

1. **Förberedelse**:
   - Kör `./test.sh` innan demon
   - Ha nvidia-smi öppet i separat fönster

2. **Imponerande Frågor till LLM**:
   - "Förklara Kubernetes för en 10-åring"
   - "Skriv en Python-funktion för att sortera en lista"
   - "Vad är skillnaden mellan Docker och Kubernetes?"

## 📊 Systemkrav

### Minimum
- NVIDIA GPU med 6GB VRAM
- 8GB system-RAM
- 25GB ledigt diskutrymme
- Kubernetes 1.24+

## 🎓 Vad Demon Visar

1. GPU-workloads i Kubernetes
2. AI-modell deployment
3. Service Discovery och Networking
4. Resursisolering och allokering
5. Skalbarhet

## 📚 Dokumentation

- **README.md** - Fullständig guide
- **CHEATSHEET.md** - Snabba kommandon
- **ARCHITECTURE.md** - Systembeskrivning
- **FILE_STRUCTURE.md** - Filöversikt

## 🎉 Lycka Till!

**Checklista innan demon:**
- ✅ `./deploy.sh` har körts framgångsrikt
- ✅ `./test.sh` visar gröna checkmarks
- ✅ Web-UI:t fungerar
- ✅ Du har testat några frågor

**Nu är det bara att köra! 🚀🤖**
