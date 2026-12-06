# Automated Infrastructure Validation (Option 4)

Terraform creates exactly two containers: an Nginx web server (`web`) and an Alpine test client (`test-client`). Both join `iac-validation-net`. Nginx bind-mounts the local `site/index.html`; `test.sh` checks name-based HTTP communication and response content.

This mirrors a small CI smoke-test setup: a test client validates a deployed service from inside its network, including an expected-negative test.

## Run

```sh
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply -auto-approve
./test.sh
./test.sh /intentional-not-found # expected: nonzero exit
terraform plan   # expected: No changes
terraform destroy -auto-approve
```

On Windows, run the scripts from Git Bash. The `evidence/` directory contains command output captured from an actual lifecycle run when available.
