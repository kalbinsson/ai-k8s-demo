# AI Kubernetes Demo - Quick Model Switching

Detta setup låter dig snabbt byta mellan olika LLM-modeller under din demo utan att ändra frontend-koden.

## 🎯 Hur det fungerar

**Frontend (index.html):**
- Auto-detekterar vilken modell som körs via `/v1/models` endpoint
- Visar modellnamnet i headern
- Fungerar med ALLA modeller (ingen hårdkodning)

**Backend (YAML-filer):**
- Varje modell har sin egen YAML med optimerade inställningar
- Chat templates är inkluderade för modeller som behöver det
- GPU-inställningar anpassade per modell

## 📁 Filer

```
01-llm-tinyllama.yaml   - TinyLlama 1.1B (~3GB GPU)
01-llm-phi2.yaml        - Microsoft Phi-2 (~6GB GPU)
01-llm-mistral7b.yaml   - Mistral-7B (~14GB GPU)
index.html              - Frontend (generisk, inga ändringar behövs)
switch-model.sh         - Quick switcher script
```

## 🚀 Snabbstart

### 1. Initialt setup

```bash
# Bygg frontend EN gång (behöver inte göras om)
cd chat-app
cp /mnt/user-data/outputs/index.html .
docker build -t chat-frontend:latest .
docker save chat-frontend:latest | sudo ctr -n k8s.io images import -
cd ..

# Deploya frontend
kubectl apply -f 03-frontend-deployment.yaml
kubectl apply -f 04-frontend-service.yaml
```

### 2. Välj och deploya en modell

**Alternativ A: Använd quick switcher (enklast)**
```bash
./switch-model.sh
```

**Alternativ B: Manuellt**
```bash
# Välj en modell:
kubectl apply -f 01-llm-tinyllama.yaml
# eller
kubectl apply -f 01-llm-phi2.yaml
# eller
kubectl apply -f 01-llm-mistral7b.yaml

# Vänta på deployment
kubectl rollout status deployment/llm-server -n ai-demo
```

### 3. Byt modell under demon

```bash
# Kör bara switcher-scriptet igen!
./switch-model.sh

# Eller manuellt:
kubectl apply -f 01-llm-mistral7b.yaml
kubectl rollout status deployment/llm-server -n ai-demo
```

Frontend uppdaterar automatiskt modellnamnet när den nya podden är redo! 🎉

## 📊 Modell-jämförelse

| Modell | GPU RAM | Kvalitet | Hastighet | Max Context |
|--------|---------|----------|-----------|-------------|
| TinyLlama-1.1B | ~3GB | Bra | Snabbast | 2048 tokens |
| Phi-2 | ~6GB | Mycket bra | Snabb | 2048 tokens |
| Mistral-7B | ~14GB | Utmärkt | Medel | 4096 tokens |

## 💡 Demo-tips

1. **Starta med TinyLlama** - Snabb att ladda, imponerar ändå
2. **Visa switch till Phi-2** - "Nu kör vi en större modell..."
3. **Visa GPU-användning**:
   ```bash
   kubectl exec -n ai-demo -it <pod-name> -- nvidia-smi
   ```
4. **Visa logs under loading**:
   ```bash
   kubectl logs -f -n ai-demo -l app=llm-server
   ```

## 🔧 Troubleshooting

**Modellen laddar inte:**
```bash
# Kolla pod status
kubectl get pods -n ai-demo

# Se detaljerade logs
kubectl describe pod -n ai-demo <llm-pod-name>
kubectl logs -n ai-demo <llm-pod-name>
```

**Frontend visar fel modell:**
- Ladda om sidan i browsern (F5)
- Frontend frågar API:et vid varje omladdning

**GPU out of memory:**
- Byt till en mindre modell
- Eller justera `--gpu-memory-utilization` i YAML:en

## 🎪 Demo-workflow

```bash
# 1. Starta med snabb modell
./switch-model.sh
# Välj 1 (TinyLlama)

# Visa frontend och testa
# http://<NODE-IP>:30080

# 2. Under demon - byt till bättre modell
./switch-model.sh
# Välj 3 (Mistral-7B)

# 3. Visa GPU-metrics medan den kör
kubectl exec -n ai-demo -it $(kubectl get pod -n ai-demo -l app=llm-server -o name) -- nvidia-smi

# 4. Visa real-time inference
kubectl logs -f -n ai-demo -l app=llm-server
```

## ✨ Features

- ✅ Ingen kod-ändring i frontend mellan modeller
- ✅ Auto-detekterar modellnamn
- ✅ Chat templates inkluderade
- ✅ Snabb switching (1-5 minuter beroende på modell)
- ✅ Optimerade GPU-inställningar per modell

Enjoy your demo! 🚀
