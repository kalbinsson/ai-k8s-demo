# 🐧 AI Kubernetes Demo - Debian 11 Setup (Containerd)

## ✅ Uppdaterad Guide för Kubernetes 1.24+

Kubernetes 1.24+ använder **containerd** istället för Docker som container runtime.

---

## 📋 Installation Steg-för-Steg

### Steg 1: NVIDIA Driver ✅

```bash
# Verifiera:
nvidia-smi
```

Om detta fungerar och visar din GPU, gå vidare! Annars:
```bash
sudo apt update
sudo apt install -y nvidia-driver firmware-misc-nonfree
sudo reboot
```

---

### Steg 2: Installera containerd (Container Runtime)

```bash
# Installera beroenden
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release

# Lägg till Docker repo (för containerd)
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installera containerd
sudo apt-get update
sudo apt-get install -y containerd.io

# Konfigurera containerd
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml

# Aktivera systemd cgroup driver
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

# Starta om containerd
sudo systemctl restart containerd
sudo systemctl enable containerd
```

---

### Steg 3: NVIDIA Container Toolkit för containerd

```bash
# Lägg till NVIDIA repository
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

# Installera
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# Konfigurera för containerd
sudo nvidia-ctk runtime configure --runtime=containerd

# Starta om containerd
sudo systemctl restart containerd

# Testa GPU med containerd
sudo ctr image pull docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04
sudo ctr run --rm --gpus 0 docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 test-gpu nvidia-smi
```

Om sista kommandot visar din GPU är du klar! ✅

---

### Steg 4: Installera Docker (För att bygga images lokalt)

Även om Kubernetes inte använder Docker behöver vi det för att bygga frontend-image:

```bash
# Installera Docker
sudo apt-get install -y docker-ce docker-ce-cli docker-buildx-plugin

# Lägg till user i docker-gruppen
sudo usermod -aG docker $USER

# Konfigurera Docker för nvidia-container-toolkit också
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

# Logga ut och in igen för att aktivera grupp-medlemskap
```

**OBS:** Kubernetes kommer INTE att använda Docker - den använder containerd. Docker används bara för `docker build` kommandot i deploy-scriptet.

---

### Steg 5: Installera Kubernetes

```bash
# Stäng av swap (Kubernetes krav)
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

# Lägg till Kubernetes repository
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | \
  sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list

# Installera Kubernetes komponenter
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl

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

# Installera pod network (Flannel)
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# Tillåt pods på control-plane node (single-node setup)
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
```

---

### Steg 6: Verifiera Installation

```bash
# Kolla att allt fungerar
kubectl get nodes
kubectl get pods --all-namespaces

# Testa GPU i Kubernetes pod
kubectl run test-gpu --rm -it --restart=Never --image=nvidia/cuda:12.4.0-base-ubuntu22.04 -- nvidia-smi
```

Om du ser din GPU i output är allt klart! ✅

---

## 🚀 Kör Demon

Nu är du redo:

```bash
cd ai-k8s-demo
./deploy.sh
```

---

## 📋 Vad Har Vi Installerat?

1. **NVIDIA Driver** - För GPU-åtkomst ✅
2. **containerd** - Container runtime (för Kubernetes) ✅
3. **NVIDIA Container Toolkit** - GPU i containers ✅
4. **Docker** - För att bygga images (`docker build`) ✅
5. **Kubernetes (kubeadm)** - Orchestration ✅

**Kubernetes använder:** containerd  
**Deploy-script använder:** Docker (för `docker build`)  
**Pods körs med:** containerd + NVIDIA runtime

---

## 🔧 Varför Både containerd OCH Docker?

### containerd
- **Används av:** Kubernetes (kör pods)
- **Varför:** Kubernetes 1.24+ kräver containerd
- **GPU-stöd:** Via nvidia-container-toolkit

### Docker
- **Används av:** deploy.sh (bygger frontend-image)
- **Varför:** `docker build` är enklaste sättet att bygga images
- **OBS:** Kubernetes använder INTE Docker runtime!

Det är helt OK att ha båda! Docker använder containerd under huven ändå.

---

## ✅ Sammanfattning

**Installation Order:**
1. NVIDIA Driver (redan klar om CUDA 12.4 fungerar)
2. containerd (Kubernetes runtime)
3. NVIDIA Container Toolkit (GPU i containers)
4. Docker (för att bygga images)
5. Kubernetes (orchestration)

**Runtime för Kubernetes pods:** containerd (INTE Docker!)  
**Runtime för `docker build`:** Docker

Allt fungerar perfekt tillsammans! 🚀

---

## 🆘 Felsökning

### "kubeadm init" säger containerd inte konfigurerad
```bash
# Kolla containerd config
sudo cat /etc/containerd/config.toml | grep SystemdCgroup
# Bör visa: SystemdCgroup = true

# Om inte:
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl restart containerd
```

### Testa containerd fungerar
```bash
sudo ctr version
sudo ctr images ls
```

### Testa GPU i containerd
```bash
sudo ctr image pull docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04
sudo ctr run --rm --gpus 0 docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 test nvidia-smi
```

---

**Nu är du redo att köra demon! 🎉**
