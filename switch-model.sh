#!/bin/bash

# Färger för output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}════════════════════════════════════════${NC}"
echo -e "${BLUE}  Quick Model Switcher för AI Demo${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo ""

echo "Välj modell:"
echo "1) TinyLlama-1.1B (Snabbast, ~3GB GPU)"
echo "2) Microsoft Phi-2 (Bra kvalitet, ~6GB GPU)"
echo "3) IBM Granite-2B (Snabb & bra, ~5GB GPU)"
echo "4) IBM Granite-8B (Bäst kvalitet, ~14GB GPU)"
echo ""
read -p "Välj (1-4): " choice

case $choice in
    1)
        MODEL_NAME="TinyLlama-1.1B"
        YAML_FILE="01-llm-tinyllama.yaml"
        ;;
    2)
        MODEL_NAME="Microsoft Phi-2"
        YAML_FILE="01-llm-phi2.yaml"
        ;;
    3)
        MODEL_NAME="IBM Granite-2B"
        YAML_FILE="01-llm-granite3b.yaml"
        ;;
    4)
        MODEL_NAME="IBM Granite-8B"
        YAML_FILE="01-llm-granite8b.yaml"
        ;;
    *)
        echo -e "${YELLOW}Ogiltigt val!${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${BLUE}Byter till modell: ${GREEN}${MODEL_NAME}${NC}"
echo ""

# Apply the deployment
kubectl apply -f $YAML_FILE

echo ""
echo -e "${YELLOW}Väntar på att nya podden ska starta...${NC}"
kubectl rollout status deployment/llm-server -n ai-demo --timeout=600s

echo ""
echo -e "${GREEN}✓ Modell bytt till ${MODEL_NAME}!${NC}"
echo ""
echo "Verifiera modellen:"
echo "  kubectl logs -n ai-demo -l app=llm-server | grep 'model'"
echo ""
echo "Eller testa direkt:"
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo -e "${GREEN}  http://${NODE_IP}:30080${NC}"
echo ""
