# OPA Learning Application

A hands-on learning project for **Open Policy Agent (OPA)** demonstrating authorization policies, decision-making, and REST API integration.

## Overview

This project implements a simple authorization system using OPA to control access to documents based on user roles and ownership. It demonstrates:
- Basic OPA policy writing in Rego language
- Python integration with OPA via REST API
- Authorization decision-making
- Test-driven policy validation

## Prerequisites

Before running this application, ensure you have:

### Required
- **Docker** (v20.0 or later)
  - Download: https://www.docker.com/products/docker-desktop
  - Verify: `docker --version`
  
- **Python 3.8+**
  - Download: https://www.python.org/downloads/
  - Verify: `python3 --version` (or `python --version` on Windows)

### System Requirements
- **Memory**: 512MB free (OPA + Docker)
- **Disk**: 200MB free (for Docker image)
- **Network**: Port 8181 must be available (OPA API)

## Quick Start

### macOS / Linux
```bash
# Make the script executable (first time only)
chmod +x run.sh

# Run the application
./run.sh
```

### Windows
```bash
# Run the batch file
run.bat
```

### OPA Image Version Configuration

This project reads the OPA image tag from `.env`:

```env
OPA_IMAGE=openpolicyagent/opa:1.18.2
```

- For stable, repeatable behavior, keep a pinned version (for example `1.18.2`).
- To always use the newest release, change it to `openpolicyagent/opa:latest`.

## Quick Checks

Before running tests, you can quickly verify OPA and Docker:

```bash
# 1) Check if OPA is on PATH
which opa

# 2) Check OPA version
opa version

# 3) Check if OPA container is running
docker ps | grep opa
```

### macOS (Homebrew): Check if OPA is installed

```bash
# Shows OPA formula details if installed
brew list --formula | grep open-policy-agent

# Shows install path and version details
brew info open-policy-agent
```

If OPA is not installed via Homebrew:

```bash
brew install open-policy-agent
```

## Manual Setup (Alternative)

If you prefer to set up manually:

### 1. Create Python Virtual Environment
```bash
python3 -m venv .venv
source .venv/bin/activate  # macOS/Linux
# or
.venv\Scripts\activate  # Windows
```

### 2. Install Python Dependencies
```bash
pip install requests
```

### 3. Start OPA Server
```bash
docker run -d \
  --name opa \
  -p 8181:8181 \
  -v $(pwd):/policies \
   openpolicyagent/opa:1.18.2 \
  run --server --addr 0.0.0.0:8181 /policies/authz.rego
```

### 4. Run Tests
```bash
python3 app.py
```

### 5. Cleanup
```bash
docker rm -f opa
```

## Project Structure

```
.
├── app.py              # Python application with authorization test cases
├── authz.rego          # OPA policy rules in Rego language
├── run.sh              # Startup script for macOS/Linux
├── run.bat             # Startup script for Windows
└── README.md           # This file
```

## How It Works

### Policy (`authz.rego`)
The policy defines two authorization rules:

1. **Admin Rule**: Admins can perform any action on any document
2. **Employee Rule**: Employees can only read documents they own

```rego
# Allow if user is an admin
allow if {
    input.user.role == "admin"
}

# Allow read access if user is an employee AND owns the document
allow if {
    input.user.role == "employee"
    input.action == "read"
    input.resource.owner == input.user.name
}
```

### Application (`app.py`)
The Python app:
1. Verifies the OPA policy is loaded
2. Sends authorization queries to OPA via REST API
3. Validates decisions against expected outcomes

## Test Cases

The application runs 4 authorization test scenarios:

| Test | User | Role | Action | Owner | Expected |
|------|------|------|--------|-------|----------|
| Admin Write | Alice | admin | write | Bob | ✅ Allow |
| Employee Read Own | Bob | employee | read | Bob | ✅ Allow |
| Employee Write Own | Bob | employee | write | Bob | ❌ Deny |
| Employee Read Other | Bob | employee | read | Alice | ❌ Deny |

## Common Issues & Solutions

### Issue: "Docker is not installed"
**Solution**: Install Docker Desktop from https://www.docker.com/products/docker-desktop

**Verification**:
```bash
docker --version
docker ps
```

---

### Issue: "Port 8181 is already in use"
**Solution**: Either:
- Stop the conflicting process: `docker rm -f opa`
- Use a different port (requires code changes to `app.py`)

**Check what's using port 8181**:
```bash
# macOS/Linux
lsof -i :8181

# Windows
netstat -ano | findstr :8181
```

---

### Issue: "OPA server failed to start" or "Connection refused"
**Solution**: Check Docker logs:
```bash
docker logs opa
docker ps -a  # See all containers (including stopped ones)
```

**Common causes**:
- Docker daemon not running → Start Docker Desktop
- Invalid Rego syntax → Check `authz.rego` for syntax errors
- Insufficient disk space → Free up space

---

### Issue: "Python module 'requests' not found"
**Solution**: Install dependencies:
```bash
source .venv/bin/activate  # Activate virtual environment first
pip install requests
```

---

### Issue: "Permission denied" on `run.sh`
**Solution**: Make the script executable:
```bash
chmod +x run.sh
./run.sh
```

---

### Issue: "Rego parse error: `if` keyword is required"
**Solution**: The Rego file uses outdated syntax. Ensure `authz.rego` has `if` keywords:
```rego
allow if {           # ← 'if' keyword is required
    ...
}
```

---

### Issue: "400 Bad Request" when uploading policy
**Solution**: The policy is already loaded from the mounted volume. The app gracefully handles this, but if needed, restart OPA:
```bash
docker rm -f opa
# Then run the script again
```

## OPA API Endpoints Used

The application uses these OPA REST API endpoints:

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/v1/policies` | Check if policies are loaded |
| POST | `/v1/data/app/authz/allow` | Query authorization decision |
| GET | `/health` | Check if OPA is healthy |

## Learning Resources

### OPA Documentation
- **Official Docs**: https://www.openpolicyagent.org/docs/
- **Rego Language**: https://www.openpolicyagent.org/docs/latest/policy-language/
- **REST API**: https://www.openpolicyagent.org/docs/latest/rest-api/

### Rego Playground
- **Try Rego online**: https://play.openpolicyagent.org/

### Tutorials
- **OPA Getting Started**: https://www.openpolicyagent.org/docs/latest/#getting-started
- **Policy Writing**: https://www.openpolicyagent.org/docs/latest/policy-writing/

## Next Steps

To extend this project:

1. **Add more rules** to `authz.rego`:
   - Manager approval workflows
   - Time-based access control
   - IP whitelist rules

2. **Integrate with a web framework**:
   - Flask/Django middleware
   - Express.js middleware
   - Go net/http middleware

3. **Add role-based access control (RBAC)**:
   - Fine-grained permissions
   - Dynamic role assignment
   - Permission inheritance

4. **Implement audit logging**:
   - Track policy decisions
   - Log access attempts
   - Create compliance reports

## Troubleshooting Checklist

- [ ] Docker is installed and running
- [ ] Python 3.8+ is installed
- [ ] Port 8181 is available
- [ ] `.venv` folder exists
- [ ] `requests` module is installed
- [ ] `authz.rego` contains `if` keywords
- [ ] OPA container started successfully
- [ ] Can access `http://localhost:8181/health`

## Support

If you encounter issues:

1. **Check logs**:
   ```bash
   docker logs opa
   ```

2. **Verify connectivity**:
   ```bash
   curl http://localhost:8181/health
   ```

3. **Test policy syntax**:
   - Use OPA Playground: https://play.openpolicyagent.org/
   - Copy `authz.rego` content and validate

4. **Restart everything**:
   ```bash
   docker rm -f opa
   rm -rf .venv
   # Then run the script again
   ```

## License

This is an educational project. Feel free to modify and use for learning purposes.

---

**Last Updated**: July 2026  
**OPA Version Tested**: 1.18.2  
**Python Version**: 3.8 - 3.14
