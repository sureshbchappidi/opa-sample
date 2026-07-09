import os
import requests

OPA_BASE_URL = "http://localhost:8181"
OPA_URL = f"{OPA_BASE_URL}/v1/data/app/authz/allow"
OPA_POLICY_URL = f"{OPA_BASE_URL}/v1/policies/authz"
POLICY_FILE = os.path.join(os.path.dirname(__file__), "authz.rego")


def load_policy():
    """Verify the policy is loaded in OPA (it's mounted at startup)."""
    try:
        response = requests.get(f"{OPA_BASE_URL}/v1/policies")
        response.raise_for_status()
        policies = response.json()
        if policies.get("result"):
            print("✓ Policy already loaded in OPA.\n")
            return
    except Exception as e:
        print(f"Warning: Could not verify policy: {e}\n")
    
    # If not loaded, try uploading
    try:
        with open(POLICY_FILE, "r") as f:
            policy = f.read()
        response = requests.put(
            OPA_POLICY_URL,
            data=policy,
            headers={"Content-Type": "text/plain"},
        )
        response.raise_for_status()
        print("✓ Policy uploaded successfully.\n")
    except Exception as e:
        print(f"Error loading policy: {e}\n")
        raise


def check_authorization(user_name, user_role, action, doc_owner):
    # Construct the JSON input payload for OPA
    payload = {
        "input": {
            "user": {
                "name": user_name,
                "role": user_role
            },
            "action": action,
            "resource": {
                "owner": doc_owner
            }
        }
    }
    
    # Query OPA for a decision
    response = requests.post(OPA_URL, json=payload).json()
    
    # Extract the boolean decision from OPA's structured response
    is_allowed = response.get("result", False)
    return is_allowed

# --- Main ---

load_policy()

# Case 1: Admin trying to write a document owned by someone else
print(f"Admin Write: {check_authorization('Alice', 'admin', 'write', 'Bob')}") 
# Expected Output: True

# Case 2: Employee trying to read their own document
print(f"Employee Read Own Doc: {check_authorization('Bob', 'employee', 'read', 'Bob')}") 
# Expected Output: True

# Case 3: Employee trying to write to their own document (Not allowed by policy)
print(f"Employee Write Own Doc: {check_authorization('Bob', 'employee', 'write', 'Bob')}") 
# Expected Output: False

# Case 4: Employee trying to read someone else's document (Not allowed by policy)
print(f"Employee Read Stranger's Doc: {check_authorization('Bob', 'employee', 'read', 'Alice')}") 
# Expected Output: False