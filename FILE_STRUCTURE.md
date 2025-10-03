# AI Kubernetes Demo - Filstruktur

```
ai-k8s-demo/
│
├── README.md                      # Huvuddokumentation (START HÄR!)
├── CHEATSHEET.md                  # Snabbreferens för kommandon
├── ARCHITECTURE.md                # Visuell arkitekturdiagram
├── DEBIAN_11_SETUP.md            # Setup-guide för Debian 11
│
├── deploy.sh ⭐                   # Installationsskript (kör detta!)
├── test.sh                        # Verifieringsskript
├── cleanup.sh                     # Avinstallationsskript
├── verify-system.sh               # System-verifieringsskript
│
├── 00-namespace.yaml              # Kubernetes namespace
├── 01-llm-deployment.yaml         # LLM server deployment (Mistral-7B)
├── 01-llm-deployment-small.yaml   # Alternativ för mindre GPU
├── 02-llm-service.yaml            # LLM service
├── 03-frontend-deployment.yaml    # Frontend deployment
├── 04-frontend-service.yaml       # Frontend service (NodePort)
│
└── chat-app/                      # Frontend applikation
    ├── Dockerfile                 # Docker build för frontend
    ├── index.html                 # Chat UI (HTML/CSS/JS)
    └── nginx.conf                 # Nginx konfiguration + API proxy
```

## 📋 Fil-beskrivningar

### Dokumentation
- **README.md**: Komplett guide med installation, användning och felsökning
- **CHEATSHEET.md**: Snabba kommandon och demo-script
- **ARCHITECTURE.md**: Visuell representation av systemet
- **DEBIAN_11_SETUP.md**: Specifik setup-guide för Debian 11 med CUDA 12.4

### Scripts (körbara)
- **deploy.sh**: Automatisk installation av hela demon
- **test.sh**: Verifierar att allt fungerar korrekt
- **cleanup.sh**: Tar bort alla installerade komponenter
- **verify-system.sh**: Verifierar systemkrav innan installation (Debian 11 support)

### Kubernetes Manifests
- **00-namespace.yaml**: Skapar 'ai-demo' namespace
- **01-llm-deployment.yaml**: Deployment för TinyLlama-1.1B (~2GB GPU)
- **01-llm-deployment-small.yaml**: Deployment för Phi-2 (~4GB GPU)
- **02-llm-service.yaml**: Service för att exponera LLM internt
- **03-frontend-deployment.yaml**: Deployment för web-UI
- **04-frontend-service.yaml**: NodePort service för extern åtkomst

### Frontend App
- **chat-app/Dockerfile**: Bygger Nginx container med appen
- **chat-app/index.html**: Modern chat-gränssnitt med Tailwind-liknande styling
- **chat-app/nginx.conf**: Proxar API-anrop till LLM-service

## 🚀 Snabbstart

```bash
# 1. Navigera till katalogen
cd ai-k8s-demo

# 2. Gör skript körbara (redan gjort)
chmod +x *.sh

# 3. Kör installationen
./deploy.sh

# 4. Vänta 5-15 minuter (laddar ner modell)

# 5. Testa installationen
./test.sh

# 6. Öppna webbläsaren
# URL visas i slutet av deploy.sh
```

## 📦 Vad händer vid installation?

1. **NVIDIA Setup**: Installerar GPU device plugin
2. **Docker Build**: Bygger frontend-container lokalt
3. **Namespace**: Skapar isolerat 'ai-demo' namespace
4. **LLM Deploy**: 
   - Startar vLLM container
   - Laddar ner TinyLlama-1.1B (~2GB)
   - Allokerar GPU
   - Exponerar API på port 8000
5. **Frontend Deploy**:
   - Startar Nginx container
   - Exponerar på NodePort 30080
   - Konfigurerar API-proxy
6. **Verification**: Väntar tills allt är redo

## 🎯 Viktiga Portar

| Komponent | Port | Typ | Åtkomst |
|-----------|------|-----|---------|
| Frontend | 30080 | NodePort | Extern via http://\<NODE-IP\>:30080 |
| LLM API | 8000 | ClusterIP | Intern via llm-service:8000 |
| LLM API (forwarded) | 8000 | Port-forward | Lokal via localhost:8000 |

## 🔄 Arbetsflöde

### För Installation:
1. Läs README.md
2. Kör ./deploy.sh
3. Vänta på completion
4. Kör ./test.sh
5. Öppna browser

### För Demo:
1. Följ CHEATSHEET.md
2. Använd kubectl kommandon
3. Visa live chat
4. Demonstrera GPU-användning
5. Testa API direkt

### För Cleanup:
1. Kör ./cleanup.sh
2. Verifiera med kubectl get ns

## 💡 Anpassningar

### Byt LLM-modell:
Editera `01-llm-deployment.yaml`:
```yaml
args:
  - --model
  - <ny-modell-från-huggingface>
```

### Använd mindre GPU:
```bash
kubectl apply -f 01-llm-deployment-small.yaml
```

### Ändra frontend port:
Editera `04-frontend-service.yaml`:
```yaml
nodePort: 30080  # Ändra till valfri port 30000-32767
```

## 📊 Storlekar

| Fil/Komponent | Storlek |
|---------------|---------|
| README.md | ~8 KB |
| index.html | ~10 KB |
| TinyLlama-1.1B Model | ~2 GB (nedladdas) |
| vLLM Image | ~10 GB (nedladdas) |
| Nginx Image | ~50 MB (nedladdas) |
| **Total Setup** | **~12 GB** |

## ⚡ Systemkrav

**Minimum:**
- GPU: 6GB VRAM (GTX 1060, RTX 2060, T4)
- RAM: 8GB system
- Disk: 25GB ledigt

**Rekommenderat:**
- GPU: 8GB+ VRAM (RTX 3070, A10)
- RAM: 16GB system
- Disk: 50GB NVMe SSD

## 🎓 Lärandemål

Efter att ha använt denna demo förstår du:
- ✅ Kubernetes deployments och services
- ✅ GPU-resurshantering i Kubernetes
- ✅ Container networking och proxies
- ✅ LLM deployment och API-integration
- ✅ vLLM och Hugging Face modeller
- ✅ NodePort vs ClusterIP services

---

**Lycka till med demon! 🚀**
