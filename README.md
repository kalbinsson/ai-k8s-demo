# 🚀 AI Kubernetes Demo - README

## 📋 Din Setup
- **Machine:** n1-standard-4 (4 vCPUs, 15 GB Memory), 1 x NVIDIA T4 (GCP)
- **OS:** Debian 11
- **Python:** 3.10 (används ej i projektet)
- **CUDA:** 12.4 ✅
- **GPU:** Minimum 6GB VRAM

---

## 🎯 Vad Är Detta?

En komplett demo som kör en AI-modell (TinyLlama-1.1B) i Kubernetes med GPU-acceleration.

**Innehåller:**
- LLM Server (vLLM + TinyLlama-1.1B)
- Modern Web-UI för chat
- Kubernetes deployments med GPU
- Automatiska installations-scripts

**Resultat:** En körande AI-chatbot på http://<NODE-IP>:30080

---

## 📖 BÖRJA HÄR

### Steg 1: Läs Installationsguiden ⭐
```bash
cat KOMPLETT_INSTALLATION.md
```

Denna guide täcker:
1. containerd installation
2. NVIDIA Container Toolkit
3. Docker installation
4. Kubernetes installation
5. GPU-verifiering

**Tid:** 20-30 minuter

---

### Steg 2: Följ Installationen

Följ KOMPLETT_INSTALLATION.md steg-för-steg.

**Viktigt:**
- Logga ut/in efter Docker-installation
- Vänta tills Kubernetes node blir "Ready"
- Verifiera GPU fungerar innan demon

---

### Steg 3: Kör Verifieringsskript (Valfritt)

```bash
./verify-system.sh
```

Kollar att allt är installerat korrekt.

---

### Steg 4: Deploya Demon! 🚀

```bash
./deploy.sh
```

**Väntar:** 3-5 minuter (laddar ner ~10GB)

**Resultat:** http://<NODE-IP>:30080

---

## 📁 ALLA FILER I PAKETET

### 🎯 BÖRJA MED DESSA

| Fil | Beskrivning | När Använda |
|-----|-------------|-------------|
| **README.md** | Denna fil - översikt | LÄS FÖRST |
| **KOMPLETT_INSTALLATION.md** | Master installationsguide | FÖLJ DENNA |
| **verify-system.sh** | System-verifiering | Efter installation |
| **deploy.sh** | Deploya demon | När allt är installerat |

---

### 📚 Dokumentation

| Fil | Beskrivning |
|-----|-------------|
| **FILGUIDE.md** | Komplett lista över alla filer |
| **START_HÄR.md** | Snabbguide och demo-tips |
| **CHEATSHEET.md** | Snabbreferens för kommandon |
| **ARCHITECTURE.md** | System-arkitektur diagram |
| **FILE_STRUCTURE.md** | Projekt-struktur |
| **INDEX.md** | Översikt av projektet |

---

### 🔧 Tekniska Guider

| Fil | Beskrivning | När Använda |
|-----|-------------|-------------|
| **KUBERNETES_DOCKER_FÖRKLARING.md** | Förklarar containerd vs Docker | Om du är nyfiken |
| **DEBIAN_11_CONTAINERD_SETUP.md** | Detaljerad containerd-guide | Extra detaljer |
| **DEBIAN_11_SETUP.md** | Original setup-guide | Alternativ |

---

### 🚀 Kubernetes Filer

| Fil | Beskrivning |
|-----|-------------|
| **00-namespace.yaml** | Skapar 'ai-demo' namespace |
| **01-llm-deployment.yaml** | TinyLlama LLM deployment |
| **01-llm-deployment-small.yaml** | Phi-2 alternativ (större modell) |
| **02-llm-service.yaml** | LLM service (ClusterIP) |
| **03-frontend-deployment.yaml** | Web-UI deployment |
| **04-frontend-service.yaml** | Web-UI service (NodePort 30080) |

---

### 🎨 Frontend Applikation

| Fil/Mapp | Beskrivning |
|----------|-------------|
| **chat-app/** | Frontend källkod |
| **chat-app/Dockerfile** | Docker build för frontend |
| **chat-app/index.html** | Chat-gränssnitt |
| **chat-app/nginx.conf** | Nginx config + API proxy |

---

### 🛠️ Scripts

| Fil | Beskrivning | Användning |
|-----|-------------|-----------|
| **deploy.sh** | Installerar hela demon | `./deploy.sh` |
| **test.sh** | Verifierar deployment | `./test.sh` |
| **cleanup.sh** | Tar bort demon | `./cleanup.sh` |
| **verify-system.sh** | Verifierar system-krav | `./verify-system.sh` |

---

## 🎬 Quick Start (Om Allt Är Installerat)

```bash
# 1. Verifiera
./verify-system.sh

# 2. Deploya
./deploy.sh

# 3. Vänta 3-5 min

# 4. Öppna
# http://<NODE-IP>:30080
```

---

## 📊 Systemkrav

| Komponent | Krav |
|-----------|------|
| **OS** | Debian 11 ✅ |
| **GPU** | 6GB+ VRAM |
| **CUDA** | 12.4 ✅ |
| **RAM** | 8GB+ |
| **Disk** | 25GB ledigt |
| **Container Runtime** | containerd |
| **Build Tool** | Docker |
| **Orchestration** | Kubernetes 1.28+ |

---

## 🎯 Vad Installeras

### Under Installation (KOMPLETT_INSTALLATION.md):
1. containerd (Kubernetes runtime)
2. NVIDIA Container Toolkit (GPU i containers)
3. Docker (för image builds)
4. Kubernetes (kubeadm, kubelet, kubectl)
5. Flannel (pod networking)
6. NVIDIA Device Plugin (GPU i Kubernetes)

**Tid:** 20-30 minuter

### Under Deployment (deploy.sh):
1. NVIDIA Device Plugin (om inte redan installerat)
2. Frontend Docker image (byggs lokalt)
3. Namespace 'ai-demo'
4. LLM Server deployment (laddar TinyLlama ~2GB)
5. LLM Service
6. Frontend deployment
7. Frontend service (NodePort 30080)

**Tid:** 3-5 minuter

---

## 🎪 Demo-Guide

### 1. Förberedelse
```bash
./test.sh  # Verifiera allt fungerar
```

### 2. Live Chat Demo (5 min)
- Öppna http://<NODE-IP>:30080
- Ställ frågor till AI:n
- Visa responstid

### 3. Under Huven (5 min)
```bash
kubectl get pods -n ai-demo
nvidia-smi
kubectl logs -f -l app=llm-server -n ai-demo
```

### 4. API Demo (3 min)
```bash
kubectl port-forward -n ai-demo svc/llm-service 8000:8000
curl http://localhost:8000/v1/models
```

---

## 🆘 Hjälp & Support

### Problem: Installation Misslyckades
1. Kolla KOMPLETT_INSTALLATION.md igen
2. Kör verify-system.sh
3. Kolla felsökningssektionen i KOMPLETT_INSTALLATION.md

### Problem: Deployment Misslyckades
```bash
kubectl get pods -n ai-demo
kubectl describe pod -n ai-demo <pod-name>
kubectl logs -n ai-demo <pod-name>
```

### Problem: GPU Fungerar Inte
```bash
nvidia-smi
kubectl get nodes -o yaml | grep nvidia.com/gpu
kubectl logs -n kube-system -l name=nvidia-device-plugin-ds
```

---

## 🎓 Vad Du Lär Dig

1. GPU-workloads i Kubernetes
2. Container runtimes (containerd vs Docker)
3. AI-modell deployment
4. Service networking i Kubernetes
5. NVIDIA Container Toolkit
6. vLLM och Hugging Face modeller

---

## 📚 Resurser

- **vLLM:** https://docs.vllm.ai/
- **Hugging Face:** https://huggingface.co/TinyLlama
- **Kubernetes:** https://kubernetes.io/docs/
- **containerd:** https://containerd.io/
- **NVIDIA Container Toolkit:** https://docs.nvidia.com/datacenter/cloud-native/

---

## ✅ Checklista

### Installation:
- [ ] Läst KOMPLETT_INSTALLATION.md
- [ ] containerd installerat
- [ ] NVIDIA Container Toolkit installerat
- [ ] Docker installerat
- [ ] Kubernetes installerat
- [ ] GPU fungerar i containerd
- [ ] GPU fungerar i Docker
- [ ] GPU fungerar i Kubernetes
- [ ] verify-system.sh visar grönt

### Deployment:
- [ ] deploy.sh körts utan fel
- [ ] test.sh visar grönt
- [ ] Web-UI fungerar på port 30080
- [ ] Kan chatta med AI:n

---

## 🎉 Lycka Till!

**Ordning:**
1. Läs README.md (denna fil) ✅
2. Följ KOMPLETT_INSTALLATION.md
3. Kör verify-system.sh
4. Kör deploy.sh
5. Njut av din AI i Kubernetes! 🚀

**Frågor?** Se felsökningssektionen i KOMPLETT_INSTALLATION.md

---

*TinyLlama-1.1B • Debian 11 • CUDA 12.4 • Production-Ready*
