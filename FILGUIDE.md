# 📁 AI Kubernetes Demo - Komplett Filguide

## 🎯 Alla Filer Förklarade

---

## 📖 STEG 1: LÄS DESSA FÖRST (I ORDNING)

### 1. README.md ⭐
**Vad:** Huvuddokumentation och översikt  
**När:** LÄS FÖRST innan du gör något  
**Innehåll:**
- Översikt av projektet
- Snabbstart-instruktioner
- Lista över alla filer
- Systemkrav
- Demo-guide

---

### 2. KOMPLETT_INSTALLATION.md ⭐⭐⭐
**Vad:** Master installationsguide för Debian 11  
**När:** FÖLJ DENNA steg-för-steg innan deploy  
**Innehåll:**
- Steg 1: NVIDIA Driver verifiering
- Steg 2: containerd installation
- Steg 3: NVIDIA Container Toolkit
- Steg 4: Docker installation
- Steg 5: Kubernetes installation
- Steg 6: Pod Network (Flannel)
- Steg 7: GPU-verifiering
- Felsökning

**Tid:** 20-30 minuter att följa  
**Resultat:** Komplett Kubernetes-miljö med GPU-stöd

---

### 3. FILGUIDE.md
**Vad:** Denna fil - beskriver alla filer  
**När:** Referens när du undrar vad en fil gör  
**Innehåll:** Detaljerad beskrivning av varje fil

---

## 🔧 STEG 2: KÖR DESSA SCRIPTS

### verify-system.sh
**Vad:** System-verifieringsskript  
**När:** Efter KOMPLETT_INSTALLATION.md  
**Kör:** `./verify-system.sh`  
**Kollar:**
- NVIDIA Driver
- CUDA
- Docker
- nvidia-container-toolkit
- Kubernetes
- Diskutrymme (25GB+)
- RAM (8GB+)

**Output:** Gröna checkmarks om allt OK ✅

---

### deploy.sh
**Vad:** Deployar hela demon  
**När:** När verify-system.sh visar grönt  
**Kör:** `./deploy.sh`  
**Gör:**
1. Installerar NVIDIA device plugin
2. Bygger frontend Docker-image
3. Skapar namespace 'ai-demo'
4. Deployar LLM server (laddar TinyLlama ~2GB)
5. Deployar frontend
6. Väntar tills allt är redo
7. Visar URL för att öppna demon

**Tid:** 3-5 minuter  
**Resultat:** Körande AI på http://<NODE-IP>:30080

---

### test.sh
**Vad:** Verifierar att deployment fungerar  
**När:** Efter deploy.sh  
**Kör:** `./test.sh`  
**Kollar:**
- Namespace finns
- Deployments finns
- Pods körs
- Services finns
- GPU allokerad
- API svarar

**Output:** PASS/FAIL för varje test

---

### cleanup.sh
**Vad:** Tar bort hela demon  
**När:** När du vill städa upp  
**Kör:** `./cleanup.sh`  
**Gör:**
- Tar bort namespace 'ai-demo'
- Tar bort alla pods, services, deployments
- NVIDIA device plugin lämnas kvar (kan återanvändas)

---

## 📚 DOKUMENTATION

### START_HÄR.md
**Vad:** Snabbguide och demo-tips  
**När:** Innan demo eller för snabb-översikt  
**Innehåll:**
- Snabbstart (5 min)
- Demo-flöde (15 min)
- Tips för presentationer
- Systemkrav
- Modellval

---

### CHEATSHEET.md
**Vad:** Snabbreferens för kommandon  
**När:** Under demo eller felsökning  
**Innehåll:**
- Status-kommandon
- Loggar
- GPU-info
- API-testning
- Skalning
- Felsökning
- Demo-script

**Perfekt att ha öppen under demon!**

---

### ARCHITECTURE.md
**Vad:** Visuell arkitekturdiagram  
**När:** För att förstå systemet  
**Innehåll:**
- ASCII-diagram av arkitekturen
- Dataflöde
- Komponenter
- Beskrivning av varje del

---

### FILE_STRUCTURE.md
**Vad:** Projektstruktur-översikt  
**När:** För att förstå filorganisation  
**Innehåll:**
- Filträd
- Beskrivning av varje fil-typ
- Installationsprocess
- Storlekar
- Systemkrav

---

### INDEX.md
**Vad:** Projektöversikt  
**När:** Alternativ till README  
**Innehåll:**
- Vad som ingår
- Snabbstart
- Specifikationer
- Demo-guide
- Kommandon

---

## 🔧 TEKNISKA GUIDER

### KUBERNETES_DOCKER_FÖRKLARING.md
**Vad:** Förklarar containerd vs Docker  
**När:** Om du undrar varför både containerd OCH Docker  
**Innehåll:**
- Kubernetes 1.24+ använder containerd
- Docker används för `docker build`
- Diagram som visar arbetsflödet
- Varför båda behövs
- FAQ

**Viktigt att förstå!**

---

### DEBIAN_11_CONTAINERD_SETUP.md
**Vad:** Detaljerad containerd setup-guide  
**När:** Extra detaljer utöver KOMPLETT_INSTALLATION.md  
**Innehåll:**
- containerd installation
- Konfiguration
- NVIDIA integration
- Verifiering
- Felsökning

---

### DEBIAN_11_SETUP.md
**Vad:** Original setup-guide  
**När:** Alternativ installation  
**Innehåll:**
- Allmän setup för Debian 11
- Driver-installation
- CUDA-info
- Tips och tricks

---

### DEBIAN_11_DOCKER_RUNTIME_SETUP.md
**Vad:** Setup med Docker som runtime (via cri-dockerd)  
**När:** EJ REKOMMENDERAD - använd containerd istället  
**Innehåll:**
- cri-dockerd installation
- Deprecated metod
- Varför inte rekommenderat

---

## ☸️ KUBERNETES MANIFESTS

### 00-namespace.yaml
**Vad:** Kubernetes namespace definition  
**Skapar:** Namespace 'ai-demo'  
**Används av:** deploy.sh  
**Innehåll:**
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: ai-demo
```

---

### 01-llm-deployment.yaml
**Vad:** LLM server deployment  
**Deployar:** vLLM med TinyLlama-1.1B  
**GPU:** Kräver 1x NVIDIA GPU (~2GB VRAM)  
**Innehåll:**
- Container: vllm/vllm-openai:latest
- Modell: TinyLlama/TinyLlama-1.1B-Chat-v1.0
- GPU-allokering: nvidia.com/gpu: 1
- Port: 8000
- GPU-minnesanvändning: 50%

---

### 01-llm-deployment-small.yaml
**Vad:** Alternativ LLM deployment med Phi-2  
**Deployar:** vLLM med Phi-2 (större modell)  
**GPU:** Kräver 1x NVIDIA GPU (~4GB VRAM)  
**När:** Om du vill ha bättre kvalitet och har mer GPU-minne  
**Användning:**
```bash
kubectl apply -f 01-llm-deployment-small.yaml
kubectl rollout restart deployment llm-server -n ai-demo
```

---

### 02-llm-service.yaml
**Vad:** Service för LLM server  
**Typ:** ClusterIP (intern access)  
**Port:** 8000  
**Exponerar:** llm-server pods  
**Används av:** Frontend för API-anrop

---

### 03-frontend-deployment.yaml
**Vad:** Web-UI deployment  
**Deployar:** Nginx med chat-gränssnitt  
**Image:** chat-frontend:latest (byggs lokalt)  
**Innehåll:**
- Container: nginx med custom config
- Port: 80
- Proxar API-anrop till llm-service:8000

---

### 04-frontend-service.yaml
**Vad:** Service för frontend  
**Typ:** NodePort (extern access)  
**Port:** 80 (container) → 30080 (node)  
**URL:** http://<NODE-IP>:30080  
**Används av:** Användare för att komma åt web-UI

---

## 🎨 FRONTEND APPLIKATION

### chat-app/
**Vad:** Frontend källkod  
**Innehåller:**
- Dockerfile
- index.html
- nginx.conf

---

### chat-app/Dockerfile
**Vad:** Docker build-instruktioner  
**Bygger:** Nginx-container med chat-UI  
**Base image:** nginx:alpine  
**Kopierar:**
- index.html → /usr/share/nginx/html/
- nginx.conf → /etc/nginx/conf.d/default.conf

**Används av:** deploy.sh (`docker build`)

---

### chat-app/index.html
**Vad:** Chat-gränssnitt (HTML/CSS/JavaScript)  
**Features:**
- Modern gradient-design
- Realtids chat
- Anslutningsstatus
- Loading-animationer
- Responsiv design
- API-integration med LLM

**Storlek:** ~10KB  
**Språk:** Stödjer svenska!

---

### chat-app/nginx.conf
**Vad:** Nginx konfiguration  
**Gör:**
- Serverar index.html på /
- Proxar /v1/* till llm-service:8000
- Timeout för långsamma LLM-svar (300s)
- Headers för proxy

**Viktigt:** Gör så frontend kan prata med LLM!

---

## 📊 SAMMANFATTNING

### För Installation (Följ i ordning):
1. **README.md** - Läs översikt
2. **KOMPLETT_INSTALLATION.md** - Följ steg-för-steg
3. **verify-system.sh** - Verifiera installation
4. **deploy.sh** - Deploya demon

### För Demo:
1. **START_HÄR.md** - Demo-guide
2. **CHEATSHEET.md** - Kommandon

### För Förståelse:
1. **KUBERNETES_DOCKER_FÖRKLARING.md** - containerd vs Docker
2. **ARCHITECTURE.md** - System-diagram
3. **FILE_STRUCTURE.md** - Projektstruktur

### För Anpassning:
1. **01-llm-deployment.yaml** - Byt modell
2. **01-llm-deployment-small.yaml** - Större modell
3. **chat-app/index.html** - Ändra UI

---

## 🎯 Snabb-Referens

| Vill Du... | Använd Fil |
|------------|------------|
| Komma igång | README.md → KOMPLETT_INSTALLATION.md |
| Verifiera system | verify-system.sh |
| Deploya demon | deploy.sh |
| Kolla att allt fungerar | test.sh |
| Förbereda demo | START_HÄR.md |
| Kommandon under demo | CHEATSHEET.md |
| Förstå arkitekturen | ARCHITECTURE.md |
| Förstå containerd/Docker | KUBERNETES_DOCKER_FÖRKLARING.md |
| Byta modell | 01-llm-deployment.yaml |
| Städa upp | cleanup.sh |

---

**Total antal filer:** ~25  
**Viktiga att läsa:** 2 (README.md + KOMPLETT_INSTALLATION.md)  
**Kritiska att köra:** 2 (verify-system.sh + deploy.sh)  
**Resten:** Referens och fördjupning

---

**Börja med README.md, följ KOMPLETT_INSTALLATION.md, kör deploy.sh! 🚀**
