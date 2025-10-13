# Docker Webhook Setup

This repository provides a Docker setup for [webhook](https://github.com/adnanh/webhook), a tool to easily create HTTP endpoints (hooks) that execute commands on your server.

## Repository Structure

```
docker-webhook/
├── Dockerfile               # Multi-stage Dockerfile for building webhook
├── docker-compose.yml       # Docker Compose configuration
├── conf/
│   └── hooks.json           # Webhook configuration file
├── scripts/
│   ├── restart-container.sh # Example script to restart containers
│   ├── deploy.sh            # Example deployment script
│   └── ping.sh              # Simple ping script for testing
└── README.md                # This file
```

## Installation

**Important**: This repository should be cloned to `/repos/docker-webhook` to ensure the volume references in [`docker-compose.yml`](docker-compose.yml:7-8) work correctly:

```bash
git clone <repository-url> /repos/docker-webhook
cd /repos/docker-webhook
```

### Environment Variables

Create a `.env` file in the repository root with the following variables if you're using the nginx reverse proxy setup:

```bash
VIRTUAL_HOST=your-domain.com
LETSENCRYPT_HOST=your-domain.com
LETSENCRYPT_EMAIL=your-email@example.com
```

## Quick Start

### Standalone Mode

1. Start the webhook service:
   ```bash
   docker-compose up -d
   ```

2. The webhook service will be available on port 9000.

### With Nginx Reverse Proxy

The setup includes configuration for use with an nginx reverse proxy (using the `proxy_frontend` network):

1. Make sure you have an nginx reverse proxy container running with the `proxy_frontend` network
2. Set the environment variables in your `.env` file
3. Start the webhook service:
   ```bash
   docker-compose up -d
   ```

4. The webhook service will be accessible through your configured domain via the reverse proxy

## Configuration

### Webhook Configuration (`conf/hooks.json`)

The configuration file defines three example hooks:

1. **restart-webhook**: Restarts a Docker container
   - Triggered by a webhook with a valid SHA1 signature using secret "mysecretkey"
   - Executes: `/opt/scripts/restart-container.sh`

2. **deploy-app**: Deploys an application
   - Triggered by GitHub webhooks from main branch with SHA256 signature using secret "deploysecret"
   - Executes: `/opt/scripts/deploy.sh`

3. **simple-ping**: Simple ping test
   - Triggered by URL parameter `action=ping`
   - Executes: `/opt/scripts/ping.sh`

### Example Scripts

All scripts are located in the `scripts/` directory and are mounted to `/opt/scripts` in the container.

- `restart-container.sh`: Example script to restart a Docker container
- `deploy.sh`: Example deployment script with typical deployment workflow
- `ping.sh`: Simple ping script for testing webhook connectivity

## Usage Examples

### Testing the Simple Ping Hook

**Standalone mode:**
```bash
curl http://localhost:9000/hooks/simple-ping?action=ping
```

**With nginx reverse proxy:**
```bash
curl https://your-domain.com/hooks/simple-ping?action=ping
```

### Triggering a Restart Hook with Signature

**Standalone mode:**
```bash
# Generate a signature (example using echo and sha1sum)
PAYLOAD='{"test": "data"}'
SECRET="mysecretkey"
SIGNATURE=$(echo -n "$PAYLOAD" | openssl dgst -sha1 -hmac "$SECRET" | sed 's/^.* //')

# Send the webhook
curl -X POST \
  -H "Content-Type: application/json" \
  -H "X-Hub-Signature: sha1=$SIGNATURE" \
  -d "$PAYLOAD" \
  http://localhost:9000/hooks/restart-webhook
```

**With nginx reverse proxy:**
```bash
# Same signature generation as above
curl -X POST \
  -H "Content-Type: application/json" \
  -H "X-Hub-Signature: sha1=$SIGNATURE" \
  -d "$PAYLOAD" \
  https://your-domain.com/hooks/restart-webhook
```

### GitHub Webhook Setup

1. Go to your GitHub repository settings
2. Add a new webhook pointing to:
   - **Standalone mode**: `http://your-server:9000/hooks/deploy-app`
   - **With nginx reverse proxy**: `https://your-domain.com/hooks/deploy-app`
3. Set the content type to "application/json"
4. Use "deploysecret" as the secret
5. Select "Just the push event"

## Security Considerations

- Change the default secrets in `hooks.json` before using in production
- Restrict which IPs can access your webhook endpoints
- Use HTTPS in production environments
- Validate all inputs in your scripts

## Customization

To add your own hooks:

1. Edit `conf/hooks.json` to add new hook definitions
2. Create corresponding scripts in the `scripts/` directory
3. Make sure your scripts are executable (`chmod +x scripts/your-script.sh`)
4. Reload the webhook service (it supports hot-reload)

## Logs

To view webhook logs:

```bash
docker-compose logs -f
```

To view script execution logs (if any):

```bash
docker-compose exec app tail -f /opt/scripts/webhook.log