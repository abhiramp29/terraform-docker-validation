# CI/CD Infrastructure Validation

Terraform creates exactly two containers: an Nginx web server (`web`) and an Alpine test client (`test-client`). Both join `iac-validation-net`. Nginx bind-mounts the local `site/index.html`; `test.sh` checks name-based HTTP communication and response content.

This mirrors a small CI smoke-test setup: a test client validates a deployed service from inside its network, including an expected-negative test.

GitHub Actions runs on pushes, pull requests, or manual dispatch. A GitHub-hosted Ubuntu runner builds the custom Nginx image from the Dockerfile, deploys the Docker resources with Terraform, tests the service, checks for drift, and destroys the resources. Docker and Terraform run on the same ephemeral runner; no local runner, cloud account, or secrets are needed.

## Run

```sh
terraform init
docker build -t iac-validation-web:local .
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
