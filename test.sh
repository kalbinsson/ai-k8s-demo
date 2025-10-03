#!/bin/bash

echo "================================================"
echo "  AI Kubernetes Demo - Test & Verification"
echo "================================================"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASSED=0
FAILED=0

# Testfunktion
test_component() {
    local name=$1
    local command=$2
    local expected=$3
    
    echo -ne "${BLUE}Testing ${name}...${NC} "
    
    result=$(eval "$command" 2>&1)
    
    if echo "$result" | grep -q "$expected"; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo "  Expected: $expected"
        echo "  Got: $result"
        ((FAILED++))
        return 1
    fi
}

echo -e "${BLUE}1. Kubernetes Cluster Tests${NC}"
echo "----------------------------------------"

test_component "Namespace exists" \
    "kubectl get namespace ai-demo" \
    "ai-demo"

test_component "LLM deployment exists" \
    "kubectl get deployment llm-server -n ai-demo" \
    "llm-server"

test_component "Frontend deployment exists" \
    "kubectl get deployment chat-frontend -n ai-demo" \
    "chat-frontend"

echo ""
echo -e "${BLUE}2. Pod Status Tests${NC}"
echo "----------------------------------------"

test_component "LLM pod is running" \
    "kubectl get pods -n ai-demo -l app=llm-server -o jsonpath='{.items[0].status.phase}'" \
    "Running"

test_component "Frontend pod is running" \
    "kubectl get pods -n ai-demo -l app=chat-frontend -o jsonpath='{.items[0].status.phase}'" \
    "Running"

echo ""
echo -e "${BLUE}3. Service Tests${NC}"
echo "----------------------------------------"

test_component "LLM service exists" \
    "kubectl get service llm-service -n ai-demo" \
    "llm-service"

test_component "Frontend service exists" \
    "kubectl get service chat-frontend-service -n ai-demo" \
    "chat-frontend-service"

echo ""
echo -e "${BLUE}4. GPU Tests${NC}"
echo "----------------------------------------"

test_component "GPU available in cluster" \
    "kubectl get nodes -o json | jq -r '.items[].status.capacity.\"nvidia.com/gpu\"'" \
    "[0-9]"

test_component "LLM pod has GPU allocated" \
    "kubectl get pod -n ai-demo -l app=llm-server -o json | jq -r '.items[0].spec.containers[0].resources.limits.\"nvidia.com/gpu\"'" \
    "1"

echo ""
echo -e "${BLUE}5. API Tests${NC}"
echo "----------------------------------------"

# Port forward för API-tester (i bakgrunden)
kubectl port-forward -n ai-demo svc/llm-service 8000:8000 >/dev/null 2>&1 &
PF_PID=$!
sleep 3

test_component "LLM API responds" \
    "curl -s http://localhost:8000/v1/models | jq -r '.data[0].id'" \
    "mistral"

# Stoppa port forward
kill $PF_PID 2>/dev/null

echo ""
echo "================================================"
echo -e "  ${BLUE}Test Summary${NC}"
echo "================================================"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed! Demo is ready!${NC}"
    echo ""
    NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
    echo -e "${BLUE}Access your demo at:${NC} ${GREEN}http://${NODE_IP}:30080${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed. Check the output above.${NC}"
    echo ""
    echo "Troubleshooting commands:"
    echo "  kubectl get pods -n ai-demo"
    echo "  kubectl logs -l app=llm-server -n ai-demo"
    echo "  kubectl describe pod -l app=llm-server -n ai-demo"
    exit 1
fi
