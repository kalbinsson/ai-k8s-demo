# 🐧 AI Kubernetes Demo - Debian 11 Setup (Docker Runtime)

## ⚠️ Alternativ Setup med Docker som Runtime

Kubernetes 1.24+ stödjer inte Docker direkt, men du kan använda **cri-dockerd** som adapter.

**OBS:** Detta är INTE rekommenderat! Använd containerd-guiden istället för enklare setup.

---

## 📋 Installation med Docker Runtime

### Steg 1: NVIDIA Driver

```bash
nvidia-smi  # Verifiera
```

---

### Steg 2: Installera Docker

```bash
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
```

---

### Steg 3: NVIDIA Container Toolkit för Docker

```bash
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

# Testa
docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi
```

---

### Steg 4: Installera cri-dockerd (Docker CRI Adapter)

```bash
# Hämta senaste release
CRI_DOCKERD_VERSION="0.3.14"
wget https://github.com/Mirantis/cri-dockerd/releases/download/v${CRI_DOCKERD_VERSION}/cri-dockerd_${CRI_DOCKERD_VERSION}.3-0.debian-bullseye_amd64.deb

# Installera
sudo dpkg -i cri-dockerd_${CRI_DOCKERD_VERSION}.3-0.debian-bullseye_amd64.deb

# Starta service
sudo systemctl enable cri-docker.service
sudo systemctl enable cri-docker.socket
sudo systemctl start cri-docker.service
sudo systemctl start cri-docker.socket

# Verifiera
sudo systemctl status cri-docker.socket
```

---

### Steg 5: Installera Kubernetes

```bash
# Stäng av swap
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

# Kubernetes repository
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | \
  sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list

# Installera
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl

# Kernel modules
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

# Sysctl
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sudo sysctl --system

# Initiera med cri-dockerd socket
sudo kubeadm init \
  --pod-network-cidr=10.244.0.0/16 \
  --cri-socket=unix:///var/run/cri-dockerd.sock

# Konfigurera kubectl
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Pod network
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# Tillåt pods på control-plane
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
```

---

## ⚠️ Viktigt för Docker Runtime

När du använder cri-dockerd måste du specificera `--cri-socket` i vissa kommandon:

```bash
# Exempel:
sudo kubeadm reset --cri-socket=unix:///var/run/cri-dockerd.sock
```

---

## ❌ Varför INTE Rekommenderat?

1. Extra komplexitet med cri-dockerd adapter
2. Docker runtime är deprecated av Kubernetes
3. containerd är snabbare och enklare
4. Framtida Kubernetes versioner kanske inte stödjer alls

**Rekommendation:** Använd containerd-guiden istället!

---
