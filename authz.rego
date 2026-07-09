package app.authz

# By default, access is denied
default allow = false

# Rule 1: Allow access if the user is an admin
allow if {
    input.user.role == "admin"
}

# Rule 2: Allow read access if the user is an employee AND they own the document
allow if {
    input.user.role == "employee"
    input.action == "read"
    input.resource.owner == input.user.name
}