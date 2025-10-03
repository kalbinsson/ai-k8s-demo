# 🐧 AI Kubernetes Demo - Debian 11 Setup Guide

## ✅ Din Konfiguration

- **OS**: Debian 11
- **Python**: 3.10 (host - används inte)
- **CUDA**: 12.4 ✅ (bra!)
- **GPU**: NVIDIA med 6GB+ VRAM

## 🎯 Kompatibilitet: Utmärkt! ✅

Projektet fungerar perfekt på Debian 11 med CUDA 12.4!

---

## 📋 Vad Behöver Installeras

### 1. NVIDIA Driver ✅ (Troligen redan klart om CUDA 12.4 fungerar)
```bash
# Verifiera:
nvidia-smi
```

Om detta fungerar är du klar med drivers! Annars:
```bash
sudo apt update
sudo apt install nvidia-driver firmware-misc-nonfree
sudo reboot
```

### 2. Docker (Om inte installerat)
```bash
# Installera Docker
curl -fsSL https://get.docker.com | sh

# Lägg till din user i docker-gruppen
sudo usermod -aG docker $USER

# Logga ut och in igen för att aktivera
```

### 3. NVIDIA Container Toolkit (VIKTIGT!)
Detta behövs för att Docker ska kunna använda GPU:n:

```bash
# Lägg till NVIDIA repository
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/libnvidia-container/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

# Installera
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# Konfigurera Docker
sudo nvidia-ctk runtime configure --runtime=docker

# Starta om Docker
sudo systemctl restart docker

# Testa att GPU fungerar i Docker
docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi
```

Om sista kommandot visar din GPU är du klar! ✅

### 4. Kubernetes (Om inte installerat)

#### Installera kubeadm, kubelet, kubectl:
```bash
# Lägg till Kubernetes repository
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl

curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | \
  sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list

sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl
```

#### Initiera Kubernetes cluster:
```bash
# Stäng av swap (krävs för Kubernetes)
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

# Initiera cluster
sudo kubeadm init --pod-network-cidr=10.244.0.0/16

# Konfigurera kubectl
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Installera pod network (Flannel)
kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml

# Tillåt pods på control-plane node (single-node setup)
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
```

### 5. Verifiera Installation

Kör verifieringsskriptet jag skapade:
```bash
chmod +x verify-system.sh
./verify-system.sh
```

---

## 🚀 Kör Demon

När alla checks är gröna:

```bash
cd ai-k8s-demo
./deploy.sh
```

Installation tar 3-5 minuter!

---

## 🔧 Debian 11 Specifika Tips

### vLLM och CUDA 12.4
vLLM-containern (vllm/vllm-openai:latest) stödjer CUDA 12.x perfekt. Den kommer automatiskt att:
- Detektera din CUDA 12.4
- Använda rätt CUDA libraries från containern
- Allokera GPU via nvidia-container-toolkit

### Python 3.10 på Host
Spelar ingen roll! vLLM körs i container med sin egen Python-miljö. Din host Python används aldrig.

### Debian 11 Kernel
Se till att du har en relativt ny kernel för bästa NVIDIA driver support:
```bash
uname -r  # Bör vara 5.10+
```

Om äldre:
```bash
sudo apt install linux-image-amd64
sudo reboot
```

---

## ✅ Quick Verification Commands

Kör dessa för att verifiera att allt fungerar:

```bash
# 1. NVIDIA Driver
nvidia-smi

# 2. Docker
docker --version
docker ps

# 3. GPU i Docker
docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi

# 4. Kubernetes
kubectl version --client
kubectl get nodes
kubectl get pods --all-namespaces

# 5. Disk Space
df -h /
```

---

## 🎯 Förväntade Resultat

### nvidia-smi bör visa:
```
+-----------------------------------------------------------------------------+
| NVIDIA-SMI 535.xx       Driver Version: 535.xx       CUDA Version: 12.4     |
|-------------------------------+----------------------+----------------------+
| GPU  Name        | Memory Usage | GPU-Util  |
| 0    [Your GPU]  |   0MiB / 6144MiB |      0%   |
+-----------------------------------------------------------------------------+
```

### Docker GPU test bör visa:
Samma output som nvidia-smi ovan (men från inuti container)

### kubectl get nodes bör visa:
```
NAME     STATUS   ROLES           AGE   VERSION
debian   Ready    control-plane   10m   v1.28.x
```

---

## 🚨 Common Issues på Debian 11

### Issue: "nvidia-smi fungerar men inte i Docker"
**Fix:** nvidia-container-toolkit inte installerat korrekt
```bash
sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

### Issue: "CUDA version mismatch"
**Svar:** Ingen fara! Container har sin egen CUDA. Din host CUDA 12.4 behövs bara för driver-kompatibilitet.

### Issue: "kubeadm init fails"
**Fix:** Swap måste vara avstängd
```bash
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab
```

### Issue: "Pod får ingen GPU"
**Fix:** NVIDIA device plugin inte installerad (deploy.sh gör detta automatiskt)

---

## 📚 Mer Information

### CUDA 12.4 Kompatibilitet
- ✅ vLLM: Stödjer CUDA 12.x
- ✅ PyTorch: Stödjer CUDA 12.x (i container)
- ✅ NVIDIA Driver: 535+ rekommenderas för CUDA 12.4

### Debian 11 vs Ubuntu
Debian 11 fungerar lika bra som Ubuntu för denna demo:
- Samma kernel-bas
- Samma NVIDIA driver support
- Samma Docker/Kubernetes funktionalitet

---

## 🎉 Sammanfattning

**För Debian 11 + CUDA 12.4:**

1. ✅ NVIDIA Driver: Redan installerad (om CUDA 12.4 fungerar)
2. ✅ CUDA 12.4: Perfekt för vLLM!
3. ✅ Python 3.10: Används inte (containers har egen Python)
4. ⚠️ Installera: Docker + nvidia-container-toolkit + Kubernetes
5. 🚀 Kör: `./deploy.sh`

**Förväntad installation:** 3-5 minuter efter alla prerequisites är klara.

**Total nedladdning:** ~10GB (Docker images + TinyLlama modell)

---

**Du är redo när `./verify-system.sh` visar grönt! 🚀**
