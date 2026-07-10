# Setup Guide for New Machine

This guide walks you through setting up the OPA Learning Application on a fresh machine.

## Step 1: Verify Prerequisites

Before you begin, ensure your machine has the necessary software installed.

### Check Docker
```bash
docker --version
```

**Expected output**: `Docker version XX.X.X` or similar

**If not installed**:
- macOS: https://docs.docker.com/desktop/install/mac-install/
- Windows: https://docs.docker.com/desktop/install/windows-install/
- Linux: https://docs.docker.com/engine/install/

**After installation**, start Docker:
- macOS/Windows: Open "Docker Desktop" application
- Linux: `sudo systemctl start docker`

---

### Check Python
```bash
python3 --version
```

**Expected output**: `Python 3.8.0` or higher

**If not installed**:
- Download: https://www.python.org/downloads/
- During installation, **check the box** "Add Python to PATH"
- Verify after installation: `python3 --version`

---

## Step 2: Clone the Repository

```bash
git clone <repository-url>
cd "OPA Sample"
```

Or if you received it as a folder, navigate to it:
```bash
cd "/path/to/OPA Sample"
```

---

## Step 2.5: Choose OPA Image Version

The run scripts read OPA image settings from `.env`:

```env
OPA_IMAGE=openpolicyagent/opa:1.18.2
```

- Keep a pinned tag (recommended) for consistent results.
- Use `openpolicyagent/opa:latest` if you want automatic upgrades.

---

## Step 3: Check Available Space

Ensure you have at least **200MB free** for the Docker image:

**macOS/Linux**:
```bash
df -h
```

**Windows (PowerShell)**:
```powershell
Get-Volume
```

---

## Step 4: Run the Application

### Option A: Automated Setup (Recommended)

**macOS/Linux**:
```bash
./run.sh
```

**Windows**:
```bash
run.bat
```

This script will:
1. ✓ Check all prerequisites
2. ✓ Create Python virtual environment
3. ✓ Install dependencies
4. ✓ Start OPA Docker container
5. ✓ Run authorization tests
6. ✓ Display results

---

### Option B: Manual Setup

If the automated script doesn't work, follow these steps:

#### 1. Create Virtual Environment
```bash
# macOS/Linux
python3 -m venv .venv
source .venv/bin/activate

# Windows (Command Prompt)
python -m venv .venv
.venv\Scripts\activate

# Windows (PowerShell)
python -m venv .venv
.venv\Scripts\Activate.ps1
```

#### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

Or manually:
```bash
pip install requests
```

#### 3. Start OPA Server
```bash
docker run -d \
  --name opa \
  -p 8181:8181 \
  -v $(pwd):/policies \
  openpolicyagent/opa:1.18.2 \
  run --server --addr 0.0.0.0:8181 /policies/authz.rego
```

**Windows users** (Command Prompt):
```bash
docker run -d ^
  --name opa ^
  -p 8181:8181 ^
  -v %cd%:/policies ^
  openpolicyagent/opa:1.18.2 ^
  run --server --addr 0.0.0.0:8181 /policies/authz.rego
```

**Windows users** (PowerShell):
```powershell
docker run -d `
  --name opa `
  -p 8181:8181 `
  -v ${pwd}:/policies `
  openpolicyagent/opa:1.18.2 `
  run --server --addr 0.0.0.0:8181 /policies/authz.rego
```

#### 4. Wait for OPA to Start
```bash
sleep 2  # macOS/Linux
timeout /t 2  # Windows
```

#### 5. Verify OPA is Running
```bash
curl http://localhost:8181/health
```

**Expected output**: `{}`

#### 6. Run Tests
```bash
python3 app.py  # macOS/Linux
python app.py   # Windows
```

---

## Step 5: Verify Results

You should see output like:
```
✓ Policy already loaded in OPA.

Admin Write: True
Employee Read Own Doc: True
Employee Write Own Doc: False
Employee Read Stranger's Doc: False
```

If you see this, **you're all set!** ✅

---

## Troubleshooting During Setup

### Problem: "Docker is not installed"
**Solution**: Install Docker Desktop and start it before running the script.

### Problem: "Docker daemon is not running"
**Solution**: 
- macOS/Windows: Open Docker Desktop application
- Linux: `sudo systemctl start docker`

### Problem: "Port 8181 is already in use"
**Solution**:
```bash
# Stop the conflicting OPA container
docker rm -f opa

# Or find what's using port 8181
# macOS/Linux
lsof -i :8181

# Windows (PowerShell)
netstat -ano | findstr :8181
```

### Problem: "Python 3 is not found"
**Solution**: Python may be installed as `python` instead of `python3`:
```bash
python --version
```

If this works, replace `python3` with `python` in all commands.

### Problem: "Permission denied" on run.sh
**Solution**:
```bash
chmod +x run.sh
./run.sh
```

### Problem: "OPA server failed to start"
**Solution**: Check Docker logs:
```bash
docker logs opa
```

Common causes:
- Insufficient memory
- Invalid Rego syntax (check `authz.rego` has `if` keywords)
- Corrupted Docker image → `docker pull openpolicyagent/opa:1.18.2`

### Problem: "requests module not found"
**Solution**: Ensure virtual environment is activated:
```bash
# macOS/Linux
source .venv/bin/activate

# Windows
.venv\Scripts\activate
```

Then install again:
```bash
pip install requests
```

### Problem: Script fails with "not found" errors
**Solution**: Ensure you're in the correct directory:
```bash
cd "/path/to/OPA Sample"
pwd  # Verify location
ls   # Should see app.py, authz.rego, run.sh
```

---

## Cleanup

To stop the OPA server:
```bash
docker rm -f opa
```

To deactivate the Python virtual environment:
```bash
deactivate
```

To remove the virtual environment entirely:
```bash
rm -rf .venv  # macOS/Linux
rmdir /s .venv  # Windows
```

---

## Network Firewall Issues

If you're behind a corporate firewall, you may need to:

### For Docker
- Configure Docker proxy settings in Docker Desktop preferences
- Or use `--build-arg HTTP_PROXY=...` when building

### For Python
```bash
pip install --proxy [user:passwd@]proxy.server:port requests
```

---

## Next Steps

Once setup is complete:

1. **Read the README.md** for project overview and learning resources
2. **Examine authz.rego** to understand the policy rules
3. **Review app.py** to see how it queries OPA
4. **Try modifying the policy** to add new rules
5. **Test with curl** for manual API testing:
   ```bash
   curl -X POST http://localhost:8181/v1/data/app/authz/allow \
     -H "Content-Type: application/json" \
     -d '{
       "input": {
         "user": {"name": "Alice", "role": "admin"},
         "action": "write",
         "resource": {"owner": "Bob"}
       }
     }'
   ```

---

## Getting Help

If you encounter issues not covered here:

1. Check **README.md** for common issues
2. Review Docker logs: `docker logs opa`
3. Test OPA health: `curl http://localhost:8181/health`
4. Verify file structure:
   ```bash
   ls -la
   # Should show: app.py, authz.rego, run.sh, run.bat, README.md, requirements.txt, .gitignore
   ```

5. Check OPA Docs: https://www.openpolicyagent.org/docs/
6. Try the OPA Playground: https://play.openpolicyagent.org/

---

**Estimated Setup Time**: 5-10 minutes  
**Estimated First Run Time**: 30 seconds  
**Last Updated**: July 2026
