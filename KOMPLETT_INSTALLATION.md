# 🚀 AI Kubernetes Demo - Komplett Installationsguide (251002)

## 📋 Din Setup
- **Machine:** n1-standard-4 (4 vCPUs, 15 GB Memory), 1 x NVIDIA T4 (GCP)
- **OS:** Debian 11 ✅
- **Python:** 3.10 (används ej - containers har egen Python)
- **CUDA:** 12.4 ✅ Perfekt!
- **GPU:** 6GB+ VRAM krävs (Tesla T4 = 15GB ✅)

---

## 🎯 Vad Du Ska Installera

Du behöver installera 5 saker i denna ordning:

1. **containerd** - Container runtime (Kubernetes använder denna)
2. **NVIDIA Container Toolkit** - GPU-stöd i containers
3. **Docker** - För att bygga frontend-imagen (eller podman/buildah)
4. **Kubernetes 1.34** - Orchestration (kubeadm, kubelet, kubectl) - **SENASTE STABLE**
5. **Pod Network** - Cilium (för pod-kommunikation) - **MODERN eBPF-BASERAD CNI**

**Total tid:** ~30-40 minuter

---

## 📖 STEG-FÖR-STEG INSTALLATION

### 🔍 Steg 0: Verifiera NVIDIA Driver

```bash
nvidia-smi
```

**Förväntat resultat:** Visar din GPU och CUDA 12.4

Om detta INTE fungerar:
```bash
sudo apt update
sudo apt install -y nvidia-driver firmware-misc-nonfree
sudo reboot
```

**Optional: Fix potentiella apt repository problem (preventivt)**

Om du får fel om "bullseye-backports Release file" senare, kör detta nu:
```bash
# Kommentera ut backports repositories (om de finns)
sudo sed -i 's/^deb.*bullseye-backports.*/#&/' /etc/apt/sources.list 2>/dev/null || true
sudo find /etc/apt/sources.list.d/ -type f -name "*.list" -exec sed -i 's/^deb.*bullseye-backports.*/#&/' {} \; 2>/dev/null || true
sudo apt update
```

Detta är helt säkert och hindrar eventuella repository-problem under installationen.

---

### 📦 Steg 1: Installera containerd

```bash
# Installera beroenden
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release

# Lägg till Docker repo (för containerd)
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installera containerd
sudo apt-get update
sudo apt-get install -y containerd.io

# Skapa config
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml > /dev/null

# Aktivera systemd cgroup (VIKTIGT!)
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

# Starta containerd
sudo systemctl restart containerd
sudo systemctl enable containerd
sudo systemctl status containerd
```

**Verifiera:**
```bash
sudo ctr version
```

---

### 🎮 Steg 2: Installera NVIDIA Container Toolkit

```bash
# Lägg till NVIDIA repo
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
  sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

# Installera
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# ⚠️ KRITISK FIX: Konfigurera för containerd MED --set-as-default
# Detta är nyckeln till att GPU fungerar i Kubernetes!
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default

# Starta om containerd
sudo systemctl restart containerd
```

**Testa GPU i containerd:**
```bash
sudo ctr image pull docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04
sudo ctr run --rm --gpus 0 docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 test-gpu nvidia-smi
```

**Förväntat resultat:** Du ser din GPU! ✅

**Verifiera att containerd har nvidia som default runtime:**
```bash
sudo cat /etc/containerd/config.toml | grep default_runtime_name
# Ska visa: default_runtime_name = "nvidia"
```

---

### 🐳 Steg 3: Installera Docker

```bash
# Installera Docker (för att bygga images)
sudo apt-get install -y docker-ce docker-ce-cli docker-buildx-plugin

# Lägg till din user i docker-gruppen
sudo usermod -aG docker $USER

# Konfigurera för NVIDIA också
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

# VIKTIGT: Logga ut och in igen för att aktivera docker-grupp
echo "⚠️  LOGGA UT OCH IN IGEN nu för att aktivera docker-grupp!"
```

**Efter utloggning, testa:**
```bash
docker --version
docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi
```

**Förväntat resultat:** Docker fungerar och kan använda GPU! ✅

---

### ☸️ Steg 4: Installera Kubernetes 1.34 (Senaste Stable)

```bash
# Stäng av swap (Kubernetes krav)
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

# Lägg till Kubernetes 1.34 repo
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.34/deb/Release.key | \
  sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.34/deb/ /' | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list

# Installera Kubernetes
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl

# Verifiera version
kubeadm version
kubectl version --client

# Load kernel modules
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

# Sysctl parametrar
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sudo sysctl --system

# Initiera Kubernetes cluster
sudo kubeadm init --pod-network-cidr=10.244.0.0/16

# Konfigurera kubectl
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Exportera config
export KUBECONFIG=$HOME/.kube/config
echo 'export KUBECONFIG=$HOME/.kube/config' >> ~/.bashrc
```

**Verifiera:**
```bash
kubectl version
kubectl get nodes
```

**Förväntat resultat:** 
- kubectl visar version 1.34.x ✅
- Node visas som "NotReady" (ännu) - det är OK!

---

### 🌐 Steg 5: Installera Pod Network (Cilium)

```bash
# Installera Cilium CLI
CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
CLI_ARCH=amd64
if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
sha256sum --check cilium-linux-${CLI_ARCH}.tar.gz.sha256sum
sudo tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/local/bin
rm cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}

# Verifiera installation
cilium version --client

# Installera Cilium i Kubernetes
cilium install --version 1.15.1

# Tillåt pods på control-plane node (single-node setup)
kubectl taint nodes --all node-role.kubernetes.io/control-plane-

# Vänta tills Cilium är redo
cilium status --wait
```

**Verifiera:**
```bash
# Kontrollera node status
kubectl get nodes

# Kontrollera Cilium status
cilium status

# Optional: Kör connectivity test (tar 2-3 minuter)
# cilium connectivity test --test-namespace=cilium-test
```

**Förväntat resultat:** 
- Node är "Ready" ✅
- Cilium status visar "OK" ✅

---

### 🎮 Steg 6: Installera NVIDIA Device Plugin för Kubernetes

```bash
# Installera NVIDIA device plugin för Kubernetes
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/k8s-device-plugin/v0.14.5/nvidia-device-plugin.yml

# Vänta på pod att starta (viktigt!)
echo "Waiting for NVIDIA device plugin to start..."
sleep 30

# Verifiera att plugin körs
kubectl get pods -n kube-system -l name=nvidia-device-plugin-ds

# Kolla logs (ska INTE visa errors)
kubectl logs -n kube-system -l name=nvidia-device-plugin-ds --tail=20

# Verifiera GPU tillgänglig
kubectl get nodes -o yaml | grep nvidia.com/gpu
```

**Förväntat resultat:**
```yaml
nvidia.com/gpu: "1"
nvidia.com/gpu: "1"
```

**Om GPU INTE syns**, kolla logs:
```bash
# Kolla device plugin logs för errors
kubectl logs -n kube-system -l name=nvidia-device-plugin-ds

# Om du ser "could not load NVML library", kör:
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default
sudo systemctl restart containerd
sudo systemctl restart kubelet
kubectl delete pod -n kube-system -l name=nvidia-device-plugin-ds
# Vänta 30 sekunder och kolla igen
sleep 30
kubectl get nodes -o yaml | grep nvidia.com/gpu
```

---

### 🧪 Steg 7: Testa GPU i Kubernetes

```bash
# Skapa en test pod med GPU
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: gpu-test
spec:
  restartPolicy: Never
  containers:
  - name: cuda-test
    image: nvidia/cuda:12.4.0-base-ubuntu22.04
    command: ["nvidia-smi"]
    resources:
      limits:
        nvidia.com/gpu: 1
EOF

# Vänta på att pod körs
kubectl wait --for=condition=Ready pod/gpu-test --timeout=60s || true
sleep 5

# Kolla logs - du ska se din GPU!
kubectl logs gpu-test

# Cleanup
kubectl delete pod gpu-test
```

**Förväntat resultat:** nvidia-smi output från pod visar din Tesla T4! ✅

---

## 🎉 KLART! Nu är du redo!

Kör demon:

```bash
cd ai-k8s-demo
./deploy.sh
```

Installation tar 3-5 minuter, sedan:

```bash
# Öppna i webbläsare
http://<NODE-IP>:30080

# Få Node IP:
kubectl get nodes -o wide
```

---

## 🔧 Felsökning

### apt repository errors (t.ex. "bullseye-backports Release file")
```bash
# Kommentera ut backports repositories
sudo sed -i 's/^deb.*bullseye-backports.*/#&/' /etc/apt/sources.list
sudo sed -i 's/^deb.*bullseye-backports.*/#&/' /etc/apt/sources.list.d/*.list 2>/dev/null || true
sudo apt update
```

### containerd fungerar inte
```bash
sudo systemctl status containerd
sudo journalctl -xeu containerd
```

### GPU fungerar inte i containerd
```bash
# Kolla config
sudo cat /etc/containerd/config.toml | grep -E "default_runtime_name|nvidia"

# Ska visa:
#   default_runtime_name = "nvidia"
#   [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.nvidia]

# Om fel, kör:
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default
sudo systemctl restart containerd
```

### Kubernetes node är "NotReady"
```bash
# Kolla pods
kubectl get pods --all-namespaces

# Cilium pods måste köra
kubectl get pods -n kube-system -l k8s-app=cilium

# Om Cilium inte körs:
cilium status
```

### GPU inte tillgänglig i Kubernetes
```bash
# Kolla NVIDIA device plugin
kubectl get pods -n kube-system | grep nvidia

# Kolla logs
kubectl logs -n kube-system -l name=nvidia-device-plugin-ds

# Vanligaste felet: "could not load NVML library"
# Lösning:
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default
sudo systemctl restart containerd
sudo systemctl restart kubelet
kubectl delete pod -n kube-system -l name=nvidia-device-plugin-ds
sleep 30
kubectl get nodes -o yaml | grep nvidia.com/gpu
```

### Device plugin visar "Incompatible platform detected"
```bash
# Detta betyder containerd inte har nvidia runtime korrekt konfigurerad
# KRITISK FIX:
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default

# Verifiera config:
sudo cat /etc/containerd/config.toml | grep default_runtime_name
# Måste visa: default_runtime_name = "nvidia"

# Restart services
sudo systemctl restart containerd
sudo systemctl restart kubelet

# Ta bort device plugin pod
kubectl delete pod -n kube-system -l name=nvidia-device-plugin-ds

# Vänta på ny pod
sleep 30

# Verifiera logs - ska INTE visa errors nu
kubectl logs -n kube-system -l name=nvidia-device-plugin-ds --tail=20
```

---

## ✅ Checklista

Efter installation ska detta fungera:

- [ ] `nvidia-smi` visar GPU
- [ ] `sudo ctr version` fungerar
- [ ] `sudo ctr run --rm --gpus 0 docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 test nvidia-smi` visar GPU
- [ ] `docker --version` fungerar
- [ ] `docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi` visar GPU
- [ ] `kubeadm version` visar v1.34.x
- [ ] `kubectl version` visar server v1.34.x
- [ ] `kubectl get nodes` visar node som "Ready"
- [ ] `cilium status` visar "OK"
- [ ] `sudo cat /etc/containerd/config.toml | grep default_runtime_name` visar "nvidia"
- [ ] `kubectl get nodes -o yaml | grep nvidia.com/gpu` visar "1" (två gånger)
- [ ] `kubectl logs -n kube-system -l name=nvidia-device-plugin-ds` visar "Detected NVML platform" (INTE "Incompatible platform")
- [ ] GPU-test pod fungerar

**När alla är checkade är du redo för demon!** 🚀

---

## 📚 Mer Information

**Versioner i denna guide:**
- **containerd:** Senaste från Docker repo
- **Docker:** Senaste från Docker repo  
- **NVIDIA Container Toolkit:** Senaste från NVIDIA repo
- **Kubernetes:** v1.34.x (senaste stable, augusti 2025)
- **Cilium:** v1.15.1 (modern eBPF CNI)
- **NVIDIA Device Plugin:** v0.14.5

**Varför Kubernetes 1.34?**
- Senaste stable release (augusti 2025)
- Dynamic Resource Allocation (DRA) för GPU är nu stable
- Bättre GPU scheduling
- Förbättrad observability (Kubelet & API Server Tracing)
- 12 månaders support

**Varför Cilium istället för Flannel?**
- **eBPF-baserad** → 3-4x snabbare än Flannel
- **Network Policies** → Avancerad säkerhet
- **Observability** → Hubble UI för network visualization
- **Service Mesh** → Kan ersätta Istio/Linkerd
- **Modern** → Industry standard för nya deployments

**KRITISK FIX som fixade GPU-problemet:**
```bash
# Gamla kommandot (fungerade inte):
sudo nvidia-ctk runtime configure --runtime=containerd

# Nya kommandot (fungerar!):
sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default
```

Skillnaden är `--set-as-default` flaggan som sätter nvidia som default runtime i containerd. Utan denna kan device plugin inte hitta NVML library inne i containers.

**Total disk:** ~15GB behövs (images + modell)
**Total RAM:** 8GB+ rekommenderat  
**GPU VRAM:** 6GB+ krävs (Tesla T4 med 15GB är perfekt!)
**Installation tid:** 30-40 minuter
**Demo deployment:** 3-5 minuter

---

## 🚀 Nyheter i Kubernetes 1.34

Några highlights från denna release:

**Stable Features:**
- **Dynamic Resource Allocation (DRA)** - Kraftfull GPU/accelerator hantering
- **Kubelet Tracing** - Production-ready observability
- **API Server Tracing** - Full tracing support
- **PreferSameNode Traffic Distribution** - Optimerad routing

**Performance:**
- Förbättrad Job-hantering (mindre resource contention)
- Bättre pod startup times
- KYAML support (säkrare YAML subset)

---

## 🌐 Cilium Features

**Om du vill aktivera Hubble (Observability UI):**
```bash
# Uppgradera Cilium med Hubble
cilium upgrade --version 1.15.1 \
  --set hubble.relay.enabled=true \
  --set hubble.ui.enabled=true

# Port-forward Hubble UI
cilium hubble ui
# Öppnar http://localhost:12000
```

**Hubble ger dig:**
- Real-time network flow visualization
- Service dependency maps  
- Network policy testing
- DNS monitoring

---

## 📊 Jämförelse: Gamla vs Nya Versionen

| Komponent | Gammal Version | Ny Version | Förbättring |
|-----------|----------------|------------|-------------|
| **Kubernetes** | 1.28 | 1.34 | Senaste stable, DRA för GPU |
| **CNI** | Flannel | Cilium 1.15.1 | 3-4x snabbare, eBPF |
| **containerd config** | Utan --set-as-default | Med --set-as-default | GPU fungerar! |
| **Network Policies** | ❌ Nej | ✅ Avancerade | Bättre säkerhet |
| **Observability** | ❌ Minimal | ✅ Hubble UI | Network visibility |
| **Performance** | ~5Gbps | ~15-20Gbps | 3-4x snabbare |

---

## 🎯 Snabb Troubleshooting Guide

**Problem:** GPU syns inte i Kubernetes  
**Lösning:** Kör `sudo nvidia-ctk runtime configure --runtime=containerd --set-as-default` och restart services

**Problem:** Node är NotReady  
**Lösning:** Kolla `cilium status` och `kubectl get pods -n kube-system`

**Problem:** Device plugin visar "Incompatible platform"  
**Lösning:** containerd saknar nvidia runtime config - se fix ovan

**Problem:** Demo startar inte  
**Lösning:** Vänta 3-5 minuter, AI modellen är 4GB och tar tid att ladda

---

## 💡 Pro Tips

1. **Backup före produktion:** 
   ```bash
   kubectl get all --all-namespaces -o yaml > backup.yaml
   ```

2. **Automatiska updates:**
   ```bash
   # Aktivera auto-upgrade för kritiska säkerhetspatchar
   sudo apt-get install unattended-upgrades
   ```

3. **Monitor GPU usage:**
   ```bash
   watch -n 1 kubectl exec -it <pod-name> -- nvidia-smi
   ```

4. **Persistent storage för AI models:**
   ```bash
   # Använd PersistentVolumes för att inte ladda modeller varje gång
   ```

5. **Multi-GPU support:**
   ```yaml
   resources:
     limits:
       nvidia.com/gpu: 2  # Använd flera GPUs
   ```

---

**Skapad:** Oktober 2025  
**Version:** 2.0 (Uppdaterad med K8s 1.34, Cilium, och kritiska GPU-fixar)  
**Testat på:** Debian 11, Tesla T4, CUDA 12.4

🎉 **Lycka till med din AI Kubernetes cluster!** 🚀
