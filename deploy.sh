#!/bin/bash

echo "================================================"
echo "  AI Kubernetes Demo - Installation Script"
echo "================================================"
echo ""

# Färger för output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Steg 1: Installera NVIDIA device plugin
echo -e "${BLUE}Steg 1: Installera NVIDIA GPU Support${NC}"
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/k8s-device-plugin/v0.14.5/nvidia-device-plugin.yml 2>/dev/null || echo "NVIDIA plugin redan installerad"
echo ""

# Vänta lite
sleep 5

# Verifiera GPU
echo -e "${BLUE}Verifierar GPU-tillgänglighet...${NC}"
GPU_COUNT=$(kubectl get nodes -o json | jq -r '.items[].status.capacity."nvidia.com/gpu"' | grep -v null | wc -l)
if [ "$GPU_COUNT" -gt 0 ]; then
    echo -e "${GREEN}✓ GPU detekterad och tillgänglig!${NC}"
else
    echo -e "${YELLOW}⚠ Varning: Ingen GPU detekterad. Kontrollera NVIDIA drivers och device plugin.${NC}"
fi
echo ""

# Steg 2: Bygg och ladda frontend-image
echo -e "${BLUE}Steg 2: Bygger frontend Docker-image${NC}"
cd chat-app
docker build -t chat-frontend:latest .
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Frontend-image byggd!${NC}"
    
    # Ladda image till containerd
    echo "Laddar image till containerd..."
    docker save chat-frontend:latest | sudo ctr -n k8s.io images import -
    
    echo -e "${GREEN}✓ Image tillgänglig för Kubernetes!${NC}"
else
    echo -e "${YELLOW}⚠ Problem med att bygga image${NC}"
    exit 1
fi
cd ..
echo ""

# Steg 3: Skapa namespace
echo -e "${BLUE}Steg 3: Skapar namespace 'ai-demo'${NC}"
kubectl apply -f 00-namespace.yaml
echo ""

# Steg 4: Deploya LLM-server
echo -e "${BLUE}Steg 4: Deployar LLM-server (IBM Granite-2B)${NC}"
kubectl apply -f 01-llm-granite3b.yaml
kubectl apply -f 02-llm-service.yaml
echo ""

# Steg 5: Deploya frontend  
echo -e "${BLUE}Steg 5: Deployar chat-frontend${NC}"
kubectl apply -f 03-frontend-deployment.yaml
kubectl apply -f 04-frontend-service.yaml
echo ""

# Steg 6: Vänta på att pods ska starta
echo -e "${BLUE}Steg 6: Väntar på att pods ska bli redo...${NC}"
echo "Detta kan ta 5-15 minuter beroende på din internetanslutning och GPU."
echo ""

# Vänta på LLM-server
echo "Väntar på LLM-server..."
kubectl wait --for=condition=ready pod -l app=llm-server -n ai-demo --timeout=600s

# Vänta på frontend
echo "Väntar på frontend..."
kubectl wait --for=condition=ready pod -l app=chat-frontend -n ai-demo --timeout=120s

echo ""
echo -e "${GREEN}================================================"
echo "  ✓ Installation klar!"
echo "================================================${NC}"
echo ""

# Hämta Node IP
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo -e "${BLUE}Din demo är nu tillgänglig på:${NC}"
echo -e "${GREEN}http://${NODE_IP}:30080${NC}"
echo ""

echo -e "${BLUE}Användbara kommandon:${NC}"
echo "  kubectl get pods -n ai-demo              # Se status på pods"
echo "  kubectl logs -f <pod-name> -n ai-demo    # Se loggar"
echo "  kubectl describe pod <pod-name> -n ai-demo  # Detaljerad info"
echo ""

echo -e "${BLUE}För att testa LLM-servern direkt:${NC}"
echo "  kubectl port-forward -n ai-demo svc/llm-service 8000:8000"
echo "  Sedan:"
echo '  curl http://localhost:8000/v1/models'
echo ""

echo -e "${YELLOW}Tips för demon:${NC}"
echo "  1. Visa hur pods körs: kubectl get pods -n ai-demo -o wide"
echo "  2. Visa GPU-användning: kubectl describe pod -n ai-demo <llm-pod>"
echo "  3. Visa realtidsloggar: kubectl logs -f -n ai-demo <llm-pod>"
echo ""