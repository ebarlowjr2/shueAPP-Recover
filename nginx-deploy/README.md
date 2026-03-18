# ShueApp Nginx Configuration

This directory contains Nginx configuration files for the ShueApp project, providing reverse proxy functionality and load balancing between the frontend and backend services.

## Directory Structure

```
nginx/
├── nginx.conf              # Main Nginx configuration
├── conf.d/
│   ├── shueapp.conf        # ShueApp-specific server configuration
│   └── ssl.conf.example    # SSL/HTTPS configuration example
├── docker-compose.nginx.yml # Docker Compose with Nginx
├── logs/                   # Nginx log files (when running)
└── README.md              # This file
```

## Configuration Files

### `nginx.conf`
- Main Nginx configuration with optimized settings
- Includes gzip compression, security settings, and rate limiting
- Configured for production use with performance optimizations

### `conf.d/shueapp.conf`
- Server block configuration for ShueApp
- Routes API calls to backend (port 3001)
- Routes all other traffic to frontend (port 3000)
- Includes WebSocket support for development
- Security headers and caching rules

### `conf.d/ssl.conf.example`
- Example HTTPS/SSL configuration
- Security headers and SSL optimizations
- Rate limiting for authentication endpoints
- Ready for production deployment

## Usage

### Local Development
1. Start your backend and frontend services first
2. Install Nginx locally or use Docker
3. Use the configuration files

### With Docker Compose
```bash
# Start all services including Nginx
docker-compose -f docker-compose.nginx.yml up -d

# View logs
docker-compose -f docker-compose.nginx.yml logs -f nginx

# Stop services
docker-compose -f docker-compose.nginx.yml down
```

### Local Nginx Installation

#### macOS (with Homebrew)
```bash
# Install Nginx
brew install nginx

# Copy configurations
sudo cp nginx.conf /usr/local/etc/nginx/
sudo cp -r conf.d /usr/local/etc/nginx/

# Start Nginx
sudo nginx

# Reload configuration
sudo nginx -s reload

# Stop Nginx
sudo nginx -s stop
```

#### Ubuntu/Debian
```bash
# Install Nginx
sudo apt update && sudo apt install nginx

# Copy configurations
sudo cp nginx.conf /etc/nginx/
sudo cp -r conf.d /etc/nginx/

# Test configuration
sudo nginx -t

# Start/restart Nginx
sudo systemctl restart nginx
sudo systemctl enable nginx
```

## Features

### Performance
- **Gzip Compression**: Reduces bandwidth usage
- **Static Asset Caching**: Long-term caching for assets
- **Connection Optimization**: Keep-alive and optimized buffers

### Security
- **Security Headers**: X-Frame-Options, XSS protection, etc.
- **Rate Limiting**: Protects against DDoS and abuse
- **SSL Ready**: Easy HTTPS setup for production

### Development Support
- **WebSocket Proxying**: Supports Next.js hot reload
- **API Routing**: Clean separation of API and frontend routes
- **Hot Reload Compatible**: Works with development servers

## Routing

| Path | Destination | Purpose |
|------|-------------|---------|
| `/api/*` | Backend (port 3001) | API endpoints |
| `/ws` | Frontend (port 3000) | WebSocket connections |
| `/_next/*` | Frontend (port 3000) | Next.js assets |
| `/health` | Nginx | Health check endpoint |
| `/*` | Frontend (port 3000) | All other routes |

## Configuration Customization

### Backend/Frontend Ports
If your services run on different ports, update the upstream blocks in `conf.d/shueapp.conf`:

```nginx
upstream backend {
    server localhost:YOUR_BACKEND_PORT;
}

upstream frontend {
    server localhost:YOUR_FRONTEND_PORT;
}
```

### Domain Configuration
For production deployment, update the `server_name` directive:

```nginx
server_name your-domain.com www.your-domain.com;
```

### SSL Setup
1. Copy `ssl.conf.example` to `ssl.conf`
2. Update certificate paths
3. Update domain name
4. Enable the configuration

## Monitoring

### Access Logs
- Location: `./logs/access.log`
- Format: Combined log format with forwarded IPs

### Error Logs
- Location: `./logs/error.log`
- Level: Notice and above

### Health Check
- URL: `http://localhost/health`
- Returns: HTTP 200 with "healthy" message

## Troubleshooting

### Common Issues

1. **502 Bad Gateway**: Backend/Frontend not running
   - Check if your services are running on specified ports
   - Verify firewall settings

2. **Permission Denied**: Nginx can't access files
   - Check file permissions
   - Ensure Nginx user has access

3. **Configuration Errors**: Test with `nginx -t`
   - Validates configuration syntax
   - Shows specific error locations

### Log Analysis
```bash
# Real-time access logs
tail -f logs/access.log

# Error logs
tail -f logs/error.log

# Check Nginx status
sudo systemctl status nginx  # Linux
brew services list | grep nginx  # macOS
```