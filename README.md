# python-ec2-app

A Python/Django web application deployed to AWS EC2, provisioned with Terraform and configured with Ansible via a GitHub Actions CI/CD pipeline.

## Architecture

```
User → Nginx (port 80) → Gunicorn (port 8000) → Django App
```

- **EC2** (t3.micro, Ubuntu 22.04) in the default VPC (us-east-1)
- **Elastic IP** for a stable public address
- **Nginx** as the reverse proxy (port 80)
- **Gunicorn** as the WSGI server (port 8000, internal)
- **Django 5** with SQLite (local), whitenoise for static files
- **Terraform** provisions infrastructure; **Ansible** configures the server

See `.udap/architecture.d2` for the architecture source of truth.

## Local Development

```bash
# Clone and set up
git clone https://github.com/<your-org>/python-ec2-app.git
cd python-ec2-app

# Create virtual environment
python3.11 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Configure environment
cp .env.example .env
# Edit .env and set SECRET_KEY

# Run migrations and start
python manage.py migrate
python manage.py runserver
```

Visit `http://localhost:8000` — the landing page confirms the app is running.

## Deployment Pipeline

| Stage | What it does |
|-------|-------------|
| `lint` | flake8 over `app/` |
| `test` | Django test suite |
| `provision` | `terraform apply` — EC2, SG, EIP, key pair |
| `configure` | Ansible — installs packages, deploys code, configures nginx + systemd |
| `verify` | Health-check `GET /` with retries |

Deployments trigger on push to `main` via GitHub Actions.

## Configuration

| Variable | Where | Description |
|----------|-------|-------------|
| `SECRET_KEY` | CI Secret | Django secret key (required in production) |
| `ALLOWED_HOSTS` | Set by pipeline | EC2 instance IP (injected automatically) |
| `DEBUG` | `.env` on host | Always `False` in production |

## Operations

### Check app status (on EC2)
```bash
sudo systemctl status python-ec2-app
sudo systemctl status nginx
```

### View logs
```bash
sudo journalctl -u python-ec2-app -f
sudo journalctl -u nginx -f
```

### Restart services
```bash
sudo systemctl restart python-ec2-app
sudo systemctl reload nginx
```

### Run migrations manually
```bash
cd /opt/python-ec2-app
source venv/bin/activate
python manage.py migrate
```

## Destroy

Use the **Destroy** action in the UDAP platform to tear down all AWS resources. The repository and pipeline configuration are preserved.
