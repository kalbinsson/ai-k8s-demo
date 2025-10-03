# 🤔 Kubernetes + Docker: Förklaringen

## Din Fråga: "Stödjer Kubernetes (kubeadm) Docker?"

**Kort svar:** Nej, Kubernetes 1.24+ använder **containerd** som runtime, INTE Docker.

**Men:** Vi installerar ändå Docker också! Låt mig förklara varför...

---

## 📊 Situationen (Kubernetes 1.24+)

```
┌─────────────────────────────────────────────┐
│  DIN MASKIN (Debian 11)                     │
│                                             │
│  ┌──────────────┐      ┌─────────────┐     │
│  │   Docker     │      │ containerd  │     │
│  │   CLI/Build  │      │  (Runtime)  │     │
│  └──────┬───────┘      └──────┬──────┘     │
│         │                     │            │
│         │ Bygger images       │ Kör pods   │
│         ▼                     ▼            │
│  ┌──────────────┐      ┌─────────────┐     │
│  │ Frontend     │      │ Kubernetes  │     │
│  │ Image        │─────▶│   Pods      │     │
│  └──────────────┘      └─────────────┘     │
└─────────────────────────────────────────────┘
```

---

## 🎯 Vad Installeras

### 1. **containerd** (Container Runtime)
- **Vad:** Container runtime
- **Används av:** Kubernetes (kör alla pods)
- **Varför:** Kubernetes 1.24+ kräver containerd
- **Installation:** Steg 2 i guiden

### 2. **Docker** (Build Tool)
- **Vad:** Container build verktyg
- **Används av:** deploy.sh scriptet (`docker build`)
- **Varför:** Bygger frontend-imagen lokalt
- **Installation:** Steg 4 i guiden

### 3. **NVIDIA Container Toolkit**
- **Vad:** GPU-stöd för containers
- **Används av:** Både containerd OCH Docker
- **Varför:** LLM behöver GPU
- **Installation:** Steg 3 i guiden

---

## 💡 Varför Båda?

### Scenario 1: Bara containerd
```bash
# ❌ Deploy-scriptet skulle FAILERA här:
docker build -t chat-frontend:latest .
# Error: docker: command not found
```

### Scenario 2: containerd + Docker ✅
```bash
# ✅ Docker bygger imagen:
docker build -t chat-frontend:latest .

# ✅ Kubernetes (via containerd) kör den:
kubectl apply -f frontend-deployment.yaml
```

---

## 🔄 Arbetsflödet

### När deploy.sh körs:

```bash
# 1. Bygger frontend med Docker
cd chat-app
docker build -t chat-frontend:latest .

# 2. Kubernetes använder containerd för att köra
kubectl apply -f 03-frontend-deployment.yaml

# 3. containerd hittar imagen (Docker och containerd delar image store)
# 4. containerd kör poden med GPU via NVIDIA toolkit
```

**Viktigt:** Docker använder containerd under huven ändå! Så de delar image storage.

---

## ✅ Rekommenderad Setup (Enklast)

Följ denna guide:
**DEBIAN_11_CONTAINERD_SETUP.md**

Installerar:
1. ✅ containerd (för Kubernetes runtime)
2. ✅ Docker (för `docker build`)
3. ✅ NVIDIA Container Toolkit (för båda)
4. ✅ Kubernetes (använder containerd)

**Total tid:** ~15-20 minuter

---

## ❌ Alternativ (EJ rekommenderat)

Försöka tvinga Kubernetes att använda Docker via cri-dockerd adapter:
**DEBIAN_11_DOCKER_RUNTIME_SETUP.md**

**Varför inte:**
- Mer komplext
- Docker runtime är deprecated
- containerd är snabbare
- Framtida Kubernetes kanske inte stödjer

---

## 🎯 Praktiskt Exempel

### Med containerd + Docker (Rekommenderat):

```bash
# Bygg image med Docker
docker build -t myapp:latest .

# Kubernetes kör med containerd
kubectl run myapp --image=myapp:latest

# containerd ser imagen (delad image store)
# Pod startar utan problem ✅
```

### Utan Docker (Funkar inte):

```bash
# ❌ Kan inte bygga
docker build -t myapp:latest .
# Error: command not found

# Du skulle behöva använda containerd direkt:
sudo ctr images import myapp.tar  # Krångligare!
```

---

## 📋 Installations-Checklista

1. ☐ Installera containerd
2. ☐ Konfigurera containerd med SystemdCgroup
3. ☐ Installera NVIDIA Container Toolkit
4. ☐ Konfigurera toolkit för containerd
5. ☐ Installera Docker (för builds)
6. ☐ Konfigurera toolkit för Docker också
7. ☐ Installera Kubernetes
8. ☐ Verifiera att GPU fungerar i containerd

---

## 🚀 Klart!

**Sammanfattning:**
- Kubernetes använder containerd (inte Docker)
- Docker används för att bygga images
- Båda behövs för vår demo
- De fungerar perfekt tillsammans
- Detta är standard-setup 2024+

**Använd:** DEBIAN_11_CONTAINERD_SETUP.md

---

## 🆘 FAQ

**Q: Varför inte bara containerd?**  
A: Vi behöver `docker build` för att bygga frontend-imagen.

**Q: Kan jag skippa Docker?**  
A: Ja, men då måste du bygga imagen på annat sätt (buildah, nerdctl, etc).

**Q: Är det säkert att ha båda?**  
A: Ja! Docker använder containerd under huven ändå. De delar image storage.

**Q: Använder Kubernetes min Docker?**  
A: NEJ! Kubernetes pratar direkt med containerd, inte Docker.

**Q: Varför ändrade Kubernetes?**  
A: containerd är snabbare, enklare, och Docker-wrappern var onödig overhead.

---

**Följ DEBIAN_11_CONTAINERD_SETUP.md så är du klar! 🎉**
