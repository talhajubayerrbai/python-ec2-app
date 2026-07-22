# python-ec2-app — Build Notes

## Status
- [x] Meta approved
- [x] Design approved (arch + pipeline)
- [x] Plan approved
- [x] Scaffold applied (python/django)
- [x] Terraform IaC written (infra/)
- [x] Ansible playbook written (ansible/)
- [x] README written
- [ ] validate_project
- [ ] create_repo_and_push
- [ ] SECRET_KEY secret set
- [ ] deploy

## Key Decisions
- **OS**: Ubuntu 22.04 (ubuntu AMI, SSH_USER=ubuntu) — matches os_registry
- **Python**: 3.11 (available in Ubuntu 22.04 base apt repos)
- **DB**: SQLite (Tier 1 — no managed DB needed for a generic python app)
- **VPC**: Reusing the default VPC found in the probe (172.31.0.0/16)
- **No ALB**: Single instance at Tier 1 — Nginx proxies directly; Elastic IP for stability
- **Static files**: Whitenoise + nginx /static/ location

## Infrastructure
- EC2 t3.micro, Ubuntu 22.04, us-east-1
- Elastic IP output → used by configure and verify stages
- Security group: 22 (SSH), 80 (HTTP) ingress; all egress

## Pipeline Notes
- Verify stage reads terraform output itself (self-sufficient job rule — avoids masked-secret issue)
- configure stage passes SECRET_KEY and ALLOWED_HOSTS as env vars to ansible-playbook
- Ansible templates write .env on the host; no_log=true on that task
- gunicorn binds 127.0.0.1:8000; nginx proxies 80 → 8000

## Known Pitfalls Applied
- apt lock wait in pre_tasks (cloud-init race)
- Python 3.11 from Ubuntu 22.04 base apt (no PPA needed — 3.11 is in jammy repos)
- flake8 scoped to app/ with --exclude=app/migrations
- verify uses --retry 10 --retry-delay 15
- key written via printf+env var (no newline mangling)
