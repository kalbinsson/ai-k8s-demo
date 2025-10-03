#!/bin/bash

echo "================================================"
echo "  AI Kubernetes Demo - Avinstallation"
echo "================================================"
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}Tar bort alla resurser i ai-demo namespace...${NC}"

# Ta bort alla resurser
kubectl delete namespace ai-demo

echo ""
echo -e "${GREEN}✓ Avinstallation klar!${NC}"
echo ""
echo "NVIDIA device plugin är kvar (kan användas för andra projekt)."
echo "För att ta bort den också:"
echo "  kubectl delete daemonset -n kube-system nvidia-device-plugin-daemonset"
echo ""
