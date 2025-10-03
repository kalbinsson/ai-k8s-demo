#!/bin/bash
#
# AI Kubernetes Demo - Automatisk Installation
# Installerar: containerd, NVIDIA Container Toolkit, Docker, Kubernetes 1.34, Cilium, GPU Support
#
# Requirements: Debian 11, NVIDIA Driver installerad, root/sudo access
# Usage: sudo ./install-k8s-gpu-stack.sh
#

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
K8S_VERSION="1.34"
CILIUM_VERSION="1.15.1"
DEVICE_PLUGIN_VERSION="v0.14.5"
POD_NETWORK_CIDR="10.244.0.0/16"
LOG_FILE="/tmp/k8s-install-$(date +%Y%m%d-%H%M%S).log"

# Functions
log() {
    echo "$1" | tee -a "$LOG_FILE"
}

print_header() {
    echo -e "\n${CYAN}================================================================${NC}" | tee -a "$LOG_FILE"
    echo -e "${CYAN}$1${NC}" | tee -a "$LOG_FILE"
    echo -e "${CYAN}================================================================${NC}\n" | tee -a "$LOG_FILE"
}

print_step() {
    echo -e "${BLUE}▶ $1${NC}" | tee -a "$LOG_FILE"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}" | tee -a "$LOG_FILE"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}" | tee -a "$LOG_FILE"
}

print_error() {
    echo -e "${RED}✗ $1${NC}" | tee -a "$LOG_FILE"
}

print_info() {
    echo -e "${MAGENTA}ℹ $1${NC}" | tee -a "$LOG_FILE"
}

check_prerequisites() {
    print_header "Step 0: Checking Prerequisites"
    
    # Check if running as root
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root or with sudo"
        exit 1
    fi
    
    # Check OS
    if [[ ! -f /etc/debian_version ]]; then
        print_error "This script is designed for Debian 11"
        exit 1
    fi
    
    print_info "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
    
    # Fix Debian backports repository issue
    print_step "Fixing potential apt repository issues..."
    sed -i 's/^deb.*bullseye-backports.*/#&/' /etc/apt/sources.list 2>/dev/null || true
    find /etc/apt/sources.list.d/ -type f -name "*.list" -exec sed -i 's/^deb.*bullseye-backports.*/#&/' {} \; 2>/dev/null || true
    print_success "APT repositories cleaned"
    
    # Check NVIDIA driver
    print_step "Checking NVIDIA driver..."
    if ! command -v nvidia-smi &> /dev/null; then
        print_error "NVIDIA driver not found. Please install nvidia-driver first:"
        echo "  sudo apt update"
        echo "  sudo apt install -y nvidia-driver firmware-misc-nonfree"
        echo "  sudo reboot"
        exit 1
    fi
    
    nvidia-smi &>> "$LOG_FILE"
    GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -1)
    GPU_MEMORY=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader | head -1)
    print_success "GPU detected: $GPU_NAME ($GPU_MEMORY)"
    
    # Check CUDA version
    CUDA_VERSION=$(nvidia-smi | grep "CUDA Version" | awk '{print $9}')
    print_success "CUDA Version: $CUDA_VERSION"
    
    # Check disk space
    AVAILABLE_SPACE=$(df -BG / | tail -1 | awk '{print $4}' | sed 's/G//')
    if [[ $AVAILABLE_SPACE -lt 20 ]]; then
        print_warning "Low disk space: ${AVAILABLE_SPACE}GB available (20GB+ recommended)"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        print_success "Disk space: ${AVAILABLE_SPACE}GB available"
    fi
    
    print_success "Prerequisites check passed!"
}

install_containerd() {
    print_header "Step 1: Installing containerd"
    
    print_step "Installing dependencies..."
    apt-get update -qq
    apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release &>> "$LOG_FILE"
    
    print_step "Adding Docker repository..."
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/debian/gpg | \
        gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | \
        tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    print_step "Installing containerd..."
    apt-get update -qq
    apt-get install -y containerd.io &>> "$LOG_FILE"
    
    print_step "Configuring containerd..."
    mkdir -p /etc/containerd
    containerd config default | tee /etc/containerd/config.toml > /dev/null
    
    # Enable systemd cgroup
    sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
    
    print_step "Starting containerd..."
    systemctl restart containerd
    systemctl enable containerd &>> "$LOG_FILE"
    
    # Verify
    if systemctl is-active --quiet containerd; then
        CONTAINERD_VERSION=$(ctr version | grep Client | awk '{print $3}')
        print_success "containerd installed and running (version: $CONTAINERD_VERSION)"
    else
        print_error "containerd failed to start"
        exit 1
    fi
}

install_nvidia_container_toolkit() {
    print_header "Step 2: Installing NVIDIA Container Toolkit"
    
    print_step "Adding NVIDIA repository..."
    distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
    curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
        gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
    
    curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
        sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
        tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
    
    print_step "Installing NVIDIA Container Toolkit..."
    apt-get update -qq
    apt-get install -y nvidia-container-toolkit &>> "$LOG_FILE"
    
    print_step "Configuring containerd for NVIDIA (CRITICAL: --set-as-default)..."
    nvidia-ctk runtime configure --runtime=containerd --set-as-default &>> "$LOG_FILE"
    
    # Verify configuration
    if grep -q 'default_runtime_name = "nvidia"' /etc/containerd/config.toml; then
        print_success "containerd configured with nvidia as default runtime"
    else
        print_error "Failed to configure containerd with nvidia runtime"
        exit 1
    fi
    
    print_step "Restarting containerd..."
    systemctl restart containerd
    
    print_step "Testing GPU in containerd..."
    ctr image pull docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 &>> "$LOG_FILE"
    
    if ctr run --rm --gpus 0 docker.io/nvidia/cuda:12.4.0-base-ubuntu22.04 test-gpu nvidia-smi &>> "$LOG_FILE"; then
        print_success "GPU accessible in containerd!"
    else
        print_error "GPU test in containerd failed"
        exit 1
    fi
}

install_docker() {
    print_header "Step 3: Installing Docker"
    
    print_step "Installing Docker..."
    apt-get install -y docker-ce docker-ce-cli docker-buildx-plugin &>> "$LOG_FILE"
    
    print_step "Adding current user to docker group..."
    REAL_USER=${SUDO_USER:-$USER}
    usermod -aG docker "$REAL_USER"
    
    print_step "Configuring Docker for NVIDIA..."
    nvidia-ctk runtime configure --runtime=docker &>> "$LOG_FILE"
    systemctl restart docker
    
    # Verify
    if systemctl is-active --quiet docker; then
        DOCKER_VERSION=$(docker --version | awk '{print $3}' | sed 's/,//')
        print_success "Docker installed and running (version: $DOCKER_VERSION)"
    else
        print_error "Docker failed to start"
        exit 1
    fi
    
    print_warning "User '$REAL_USER' added to docker group"
    print_warning "You need to log out and back in for docker group to take effect"
}

install_kubernetes() {
    print_header "Step 4: Installing Kubernetes $K8S_VERSION"
    
    print_step "Disabling swap..."
    swapoff -a
    sed -i '/ swap / s/^/#/' /etc/fstab
    
    print_step "Adding Kubernetes repository..."
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://pkgs.k8s.io/core:/stable:/v${K8S_VERSION}/deb/Release.key | \
        gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
    
    echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${K8S_VERSION}/deb/ /" | \
        tee /etc/apt/sources.list.d/kubernetes.list
    
    print_step "Installing kubelet, kubeadm, kubectl..."
    apt-get update -qq
    apt-get install -y kubelet kubeadm kubectl &>> "$LOG_FILE"
    apt-mark hold kubelet kubeadm kubectl
    
    KUBEADM_VERSION=$(kubeadm version -o short)
    print_success "Kubernetes tools installed (version: $KUBEADM_VERSION)"
    
    print_step "Loading kernel modules..."
    cat <<EOF | tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF
    
    modprobe overlay
    modprobe br_netfilter
    
    print_step "Configuring sysctl parameters..."
    cat <<EOF | tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
    
    sysctl --system &>> "$LOG_FILE"
    
    print_step "Initializing Kubernetes cluster..."
    print_info "This may take 2-3 minutes..."
    kubeadm init --pod-network-cidr=$POD_NETWORK_CIDR &>> "$LOG_FILE"
    
    print_step "Configuring kubectl..."
    REAL_USER=${SUDO_USER:-$USER}
    REAL_HOME=$(eval echo ~$REAL_USER)
    
    mkdir -p "$REAL_HOME/.kube"
    cp -f /etc/kubernetes/admin.conf "$REAL_HOME/.kube/config"
    chown -R $REAL_USER:$REAL_USER "$REAL_HOME/.kube"
    
    export KUBECONFIG="$REAL_HOME/.kube/config"
    
    # Also set for current shell if running as sudo
    if [[ -n "$SUDO_USER" ]]; then
        echo "export KUBECONFIG=$REAL_HOME/.kube/config" >> "$REAL_HOME/.bashrc"
    fi
    
    print_success "Kubernetes cluster initialized!"
    
    # Verify
    if kubectl get nodes &>> "$LOG_FILE"; then
        print_success "kubectl configured and working"
    else
        print_error "kubectl configuration failed"
        exit 1
    fi
}

install_cilium() {
    print_header "Step 5: Installing Cilium CNI"
    
    print_step "Installing Cilium CLI..."
    CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
    CLI_ARCH=amd64
    if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
    
    cd /tmp
    curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum} &>> "$LOG_FILE"
    sha256sum --check cilium-linux-${CLI_ARCH}.tar.gz.sha256sum &>> "$LOG_FILE"
    tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/local/bin &>> "$LOG_FILE"
    rm -f cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
    
    CILIUM_CLI_VER=$(cilium version --client | grep "cilium-cli" | awk '{print $2}')
    print_success "Cilium CLI installed (version: $CILIUM_CLI_VER)"
    
    print_step "Installing Cilium in Kubernetes..."
    print_info "This may take 2-3 minutes..."
    
    # Set KUBECONFIG for cilium command
    REAL_USER=${SUDO_USER:-$USER}
    REAL_HOME=$(eval echo ~$REAL_USER)
    export KUBECONFIG="$REAL_HOME/.kube/config"
    
    cilium install --version $CILIUM_VERSION &>> "$LOG_FILE"
    
    print_step "Allowing pods on control-plane node..."
    kubectl taint nodes --all node-role.kubernetes.io/control-plane- &>> "$LOG_FILE" || true
    
    print_step "Waiting for Cilium to be ready..."
    if cilium status --wait --wait-duration=5m &>> "$LOG_FILE"; then
        print_success "Cilium installed and ready!"
    else
        print_error "Cilium installation timeout"
        exit 1
    fi
    
    # Verify node is Ready
    sleep 10
    NODE_STATUS=$(kubectl get nodes --no-headers | awk '{print $2}')
    if [[ "$NODE_STATUS" == "Ready" ]]; then
        print_success "Kubernetes node is Ready"
    else
        print_warning "Node status: $NODE_STATUS (may still be initializing)"
    fi
}

install_nvidia_device_plugin() {
    print_header "Step 6: Installing NVIDIA Device Plugin"
    
    print_step "Installing NVIDIA device plugin for Kubernetes..."
    kubectl create -f https://raw.githubusercontent.com/NVIDIA/k8s-device-plugin/${DEVICE_PLUGIN_VERSION}/nvidia-device-plugin.yml &>> "$LOG_FILE"
    
    print_step "Waiting for device plugin to start (30 seconds)..."
    sleep 30
    
    print_step "Checking device plugin status..."
    PLUGIN_STATUS=$(kubectl get pods -n kube-system -l name=nvidia-device-plugin-ds --no-headers | awk '{print $3}')
    
    if [[ "$PLUGIN_STATUS" == "Running" ]]; then
        print_success "NVIDIA device plugin is running"
    else
        print_warning "Device plugin status: $PLUGIN_STATUS (may still be starting)"
    fi
    
    print_step "Checking device plugin logs..."
    POD_NAME=$(kubectl get pods -n kube-system -l name=nvidia-device-plugin-ds -o jsonpath='{.items[0].metadata.name}')
    
    if kubectl logs -n kube-system "$POD_NAME" --tail=20 2>/dev/null | grep -q "Detected NVML platform"; then
        print_success "Device plugin detected NVML platform"
    elif kubectl logs -n kube-system "$POD_NAME" --tail=20 2>/dev/null | grep -q "Incompatible platform"; then
        print_error "Device plugin shows 'Incompatible platform' error"
        print_info "Attempting to fix..."
        
        # Fix: Reconfigure containerd and restart
        nvidia-ctk runtime configure --runtime=containerd --set-as-default &>> "$LOG_FILE"
        systemctl restart containerd
        systemctl restart kubelet
        kubectl delete pod -n kube-system "$POD_NAME" &>> "$LOG_FILE"
        
        print_info "Waiting for new device plugin pod (30 seconds)..."
        sleep 30
        
        NEW_POD_NAME=$(kubectl get pods -n kube-system -l name=nvidia-device-plugin-ds -o jsonpath='{.items[0].metadata.name}')
        if kubectl logs -n kube-system "$NEW_POD_NAME" --tail=20 2>/dev/null | grep -q "Detected NVML platform"; then
            print_success "Device plugin now working after fix!"
        else
            print_error "Device plugin still not working"
        fi
    fi
    
    print_step "Waiting for GPU to be registered (additional 20 seconds)..."
    sleep 20
    
    print_step "Checking GPU availability in Kubernetes..."
    GPU_COUNT=$(kubectl get nodes -o yaml | grep "nvidia.com/gpu" | wc -l)
    
    if [[ $GPU_COUNT -ge 2 ]]; then
        print_success "GPU registered in Kubernetes!"
        kubectl get nodes -o yaml | grep "nvidia.com/gpu"
    else
        print_warning "GPU not yet visible in Kubernetes"
        print_info "This might be a timing issue. Checking logs..."
        kubectl logs -n kube-system -l name=nvidia-device-plugin-ds --tail=30
    fi
}

test_gpu() {
    print_header "Step 7: Testing GPU in Kubernetes"
    
    print_step "Creating GPU test pod..."
    
    cat <<EOF | kubectl apply -f - &>> "$LOG_FILE"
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
    
    print_step "Waiting for pod to complete..."
    sleep 10
    
    kubectl wait --for=condition=Ready pod/gpu-test --timeout=60s &>> "$LOG_FILE" || true
    sleep 5
    
    print_step "Checking GPU test results..."
    if kubectl logs gpu-test 2>/dev/null | grep -q "Tesla\|GeForce\|Quadro\|NVIDIA"; then
        print_success "GPU test passed! Output:"
        echo ""
        kubectl logs gpu-test
        echo ""
    else
        print_warning "GPU test pod may not have completed yet"
        POD_STATUS=$(kubectl get pod gpu-test --no-headers | awk '{print $3}')
        print_info "Pod status: $POD_STATUS"
    fi
    
    # Cleanup
    kubectl delete pod gpu-test &>> "$LOG_FILE" || true
}

final_verification() {
    print_header "Final Verification"
    
    print_step "System Summary:"
    echo ""
    
    # Versions
    print_info "Software Versions:"
    echo "  containerd: $(ctr version | grep Client | awk '{print $3}')"
    echo "  Docker: $(docker --version | awk '{print $3}' | sed 's/,//')"
    echo "  Kubernetes: $(kubectl version --short 2>/dev/null | grep Server | awk '{print $3}')"
    echo "  Cilium: $(cilium version --client 2>/dev/null | grep cilium-cli | awk '{print $2}')"
    echo ""
    
    # Node status
    print_info "Node Status:"
    kubectl get nodes -o wide
    echo ""
    
    # GPU status
    print_info "GPU Status:"
    GPU_CAPACITY=$(kubectl get nodes -o yaml | grep "nvidia.com/gpu" | head -1 | awk '{print $2}' | tr -d '"')
    if [[ -n "$GPU_CAPACITY" ]]; then
        echo "  ✓ GPU available: $GPU_CAPACITY"
        echo "  GPU Name: $GPU_NAME"
        echo "  GPU Memory: $GPU_MEMORY"
    else
        echo "  ✗ GPU not detected in Kubernetes"
        echo "  Check device plugin: kubectl logs -n kube-system -l name=nvidia-device-plugin-ds"
    fi
    echo ""
    
    # System pods
    print_info "System Pods:"
    kubectl get pods -n kube-system | grep -E "NAME|cilium|nvidia"
    echo ""
    
    # Cilium status
    print_info "Cilium Status:"
    cilium status 2>/dev/null | head -20 || echo "  Unable to get Cilium status"
    echo ""
}

print_next_steps() {
    print_header "Installation Complete! 🎉"
    
    print_success "Your AI Kubernetes cluster is ready!"
    echo ""
    
    print_info "What was installed:"
    echo "  ✓ containerd (with NVIDIA runtime)"
    echo "  ✓ NVIDIA Container Toolkit"
    echo "  ✓ Docker"
    echo "  ✓ Kubernetes $K8S_VERSION"
    echo "  ✓ Cilium CNI $CILIUM_VERSION"
    echo "  ✓ NVIDIA Device Plugin"
    echo ""
    
    REAL_USER=${SUDO_USER:-$USER}
    print_warning "IMPORTANT: You need to log out and back in for docker group to take effect!"
    echo "  Current user '$REAL_USER' was added to docker group"
    echo ""
    
    print_info "Next Steps:"
    echo ""
    echo "  1. Log out and back in (for docker group)"
    echo "     exit"
    echo "     ssh back in"
    echo ""
    echo "  2. Verify GPU is available:"
    echo "     kubectl get nodes -o yaml | grep nvidia.com/gpu"
    echo ""
    echo "  3. Test GPU in a pod:"
    echo "     kubectl run gpu-test --restart=Never \\"
    echo "     --image=nvidia/cuda:12.4.0-base-ubuntu22.04 \\"
    echo "     -- nvidia-smi && sleep 5 && kubectl logs gpu-test && kubectl delete pod gpu-test"
    echo ""
    echo "  4. Deploy your AI demo:"
    echo "     cd ~/ai-k8s-demo"
    echo "     ./deploy.sh"
    echo ""
    echo "  5. Access your demo (after deploy):"
    echo "     http://$(hostname -I | awk '{print $1}'):30080"
    echo ""
    
    print_info "Useful Commands:"
    echo "  kubectl get nodes                          # Check node status"
    echo "  kubectl get pods --all-namespaces          # Check all pods"
    echo "  cilium status                              # Check Cilium"
    echo "  kubectl logs -n kube-system -l name=nvidia-device-plugin-ds  # Check GPU plugin"
    echo ""
    
    print_info "Troubleshooting:"
    echo "  If GPU not detected:"
    echo "    kubectl logs -n kube-system -l name=nvidia-device-plugin-ds"
    echo "    kubectl delete pod -n kube-system -l name=nvidia-device-plugin-ds"
    echo ""
    
    print_info "Installation log saved to: $LOG_FILE"
    echo ""
    
    print_success "Happy coding! 🚀"
}

# Main execution
main() {
    print_header "AI Kubernetes GPU Stack - Automated Installation"
    print_info "This will install: containerd, NVIDIA Container Toolkit, Docker, Kubernetes $K8S_VERSION, Cilium, GPU support"
    print_info "Estimated time: 30-40 minutes"
    echo ""
    
    print_warning "This script will make significant changes to your system"
    read -p "Do you want to continue? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Installation cancelled"
        exit 0
    fi
    
    START_TIME=$(date +%s)
    
    # Run all installation steps
    check_prerequisites
    install_containerd
    install_nvidia_container_toolkit
    install_docker
    install_kubernetes
    install_cilium
    install_nvidia_device_plugin
    test_gpu
    final_verification
    
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    MINUTES=$((DURATION / 60))
    SECONDS=$((DURATION % 60))
    
    print_info "Total installation time: ${MINUTES}m ${SECONDS}s"
    
    print_next_steps
}

# Run main
main
