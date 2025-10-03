#!/bin/bash

echo "================================================"
echo "  AI Kubernetes Demo - System Verification"
echo "  Debian 11 + CUDA 12.4"
echo "================================================"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ERRORS=0

# Check 1: NVIDIA Driver
echo -n "Checking NVIDIA Driver... "
if command -v nvidia-smi &> /dev/null; then
    nvidia-smi &> /dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ OK${NC}"
        nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader
    else
        echo -e "${RED}✗ FAIL - nvidia-smi finns men fungerar inte${NC}"
        ((ERRORS++))
    fi
else
    echo -e "${RED}✗ FAIL - NVIDIA driver inte installerad${NC}"
    ((ERRORS++))
fi
echo ""

# Check 2: CUDA Version
echo -n "Checking CUDA... "
if [ -d "/usr/local/cuda" ] || command -v nvcc &> /dev/null; then
    if command -v nvcc &> /dev/null; then
        CUDA_VERSION=$(nvcc --version | grep "release" | awk '{print $5}' | cut -d',' -f1)
        echo -e "${GREEN}✓ OK - Version $CUDA_VERSION${NC}"
    else
        echo -e "${GREEN}✓ OK - CUDA installerad${NC}"
    fi
else
    echo -e "${YELLOW}⚠ CUDA inte hittad i /usr/local/cuda (men kan fungera ändå)${NC}"
fi
echo ""

# Check 3: Docker
echo -n "Checking Docker... "
if command -v docker &> /dev/null; then
    docker --version &> /dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ OK${NC}"
        docker --version
    else
        echo -e "${RED}✗ FAIL - Docker inte tillgänglig${NC}"
        ((ERRORS++))
    fi
else
    echo -e "${RED}✗ FAIL - Docker inte installerad${NC}"
    echo "Installera med: curl -fsSL https://get.docker.com | sh"
    ((ERRORS++))
fi
echo ""

# Check 4: NVIDIA Container Toolkit
echo -n "Checking NVIDIA Container Toolkit... "
if docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi &> /dev/null; then
    echo -e "${GREEN}✓ OK - GPU fungerar i Docker${NC}"
else
    echo -e "${RED}✗ FAIL - nvidia-container-toolkit inte korrekt installerad${NC}"
    echo "Installera nvidia-container-toolkit (se instruktioner nedan)"
    ((ERRORS++))
fi
echo ""

# Check 5: Kubernetes
echo -n "Checking Kubernetes... "
if command -v kubectl &> /dev/null; then
    kubectl version --client &> /dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ OK${NC}"
        kubectl version --client --short 2>/dev/null || kubectl version --client 2>/dev/null | head -1
    else
        echo -e "${RED}✗ FAIL - kubectl fungerar inte${NC}"
        ((ERRORS++))
    fi
else
    echo -e "${RED}✗ FAIL - kubectl inte installerad${NC}"
    ((ERRORS++))
fi
echo ""

# Check 6: Kubernetes Cluster
echo -n "Checking Kubernetes Cluster... "
if kubectl cluster-info &> /dev/null; then
    echo -e "${GREEN}✓ OK - Cluster körs${NC}"
    kubectl get nodes 2>/dev/null | head -2
else
    echo -e "${RED}✗ FAIL - Ingen tillgång till Kubernetes cluster${NC}"
    ((ERRORS++))
fi
echo ""

# Check 7: Disk Space
echo -n "Checking Disk Space... "
AVAILABLE=$(df -BG / | tail -1 | awk '{print $4}' | sed 's/G//')
if [ "$AVAILABLE" -gt 25 ]; then
    echo -e "${GREEN}✓ OK - ${AVAILABLE}GB tillgängligt${NC}"
else
    echo -e "${YELLOW}⚠ WARNING - Bara ${AVAILABLE}GB ledigt (behöver 25GB+)${NC}"
fi
echo ""

# Check 8: Memory
echo -n "Checking System Memory... "
TOTAL_MEM=$(free -g | grep Mem | awk '{print $2}')
if [ "$TOTAL_MEM" -gt 7 ]; then
    echo -e "${GREEN}✓ OK - ${TOTAL_MEM}GB RAM${NC}"
else
    echo -e "${YELLOW}⚠ WARNING - Bara ${TOTAL_MEM}GB RAM (rekommenderar 8GB+)${NC}"
fi
echo ""

# Summary
echo "================================================"
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ Alla kritiska checks OK!${NC}"
    echo ""
    echo "Du är redo att köra:"
    echo "  cd ai-k8s-demo"
    echo "  ./deploy.sh"
else
    echo -e "${RED}✗ $ERRORS kritiska problem hittade${NC}"
    echo ""
    echo "Fix problemen ovan innan du kör demon."
fi
echo "================================================"
echo ""

# Additional info if errors
if [ $ERRORS -gt 0 ]; then
    echo "INSTALLATIONSINSTRUKTIONER:"
    echo ""
    
    if ! command -v docker &> /dev/null; then
        echo "Docker:"
        echo "  curl -fsSL https://get.docker.com | sh"
        echo "  sudo usermod -aG docker \$USER"
        echo "  # Logga ut och in igen"
        echo ""
    fi
    
    if ! docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi &> /dev/null 2>&1; then
        echo "NVIDIA Container Toolkit:"
        echo "  distribution=\$(. /etc/os-release;echo \$ID\$VERSION_ID)"
        echo "  curl -s -L https://nvidia.github.io/libnvidia-container/gpgkey | sudo apt-key add -"
        echo "  curl -s -L https://nvidia.github.io/libnvidia-container/\$distribution/libnvidia-container.list | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list"
        echo "  sudo apt-get update"
        echo "  sudo apt-get install -y nvidia-container-toolkit"
        echo "  sudo systemctl restart docker"
        echo ""
    fi
fi
