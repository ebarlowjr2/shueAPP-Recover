# ShueApp Recovery - EC2 Server Backup

This repository contains all project files recovered from the ShueApp EC2 instance for developer handoff.

## Server Details
- **Instance hostname:** ip-172-31-22-206.us-east-2.compute.internal
- **OS:** Amazon Linux 2023
- **Node.js:** v20.20.1 (via NVM)
- **PM2:** v6.0.14
- **Recovery date:** March 18, 2026

## Repository Structure

```
shueapp-repo/
├── backend/                  # Prisma client + schema + config (from /opt/shueapp/backend/)
│   ├── schema.prisma         # Database schema (1,077 lines, 50+ models)
│   ├── ecosystem.config.js   # PM2 configuration for backend API (port 3001)
│   ├── .env.example          # Environment variables template
│   └── ...                   # Generated Prisma client files
├── frontend/                 # Next.js frontend app (from /home/ec2-user/frontend/frontend/)
│   ├── .next/                # Built production output
│   ├── package.json          # Dependencies manifest
│   └── package-lock.json     # Locked dependencies
├── nginx-config/             # Active Nginx configuration (from /etc/nginx/)
│   ├── nginx.conf            # Main Nginx config
│   ├── shueapp.conf          # ShueApp reverse proxy config
│   └── ssl.conf.example      # SSL configuration template
├── nginx-deploy/             # Nginx deployment files (from /home/ec2-user/nginx-deploy/)
│   ├── docker-compose.nginx.yml
│   ├── nginx.conf
│   ├── conf.d/
│   └── README.md
├── pm2-config/               # PM2 process configuration
│   ├── dump.pm2              # PM2 process state dump
│   └── module_conf.json
├── ec2-user-config/          # EC2 user shell configuration
│   ├── .bashrc
│   └── .bash_profile
└── server-scripts/           # Utility scripts
    └── shueapp-backup.sh     # S3 backup script
```

## Architecture Overview

| Component | Port | Technology | Status at Recovery |
|-----------|------|------------|-------------------|
| Frontend  | 3000 | Next.js (served via PM2) | Running |
| Backend   | 3001 | Node.js + Prisma (PostgreSQL) | NOT running (no dist/ build) |
| Storybook | 6006 | Storybook (served via PM2) | Running |
| Nginx     | 80   | Reverse proxy | Running |

### Nginx Routing
- `/` → Frontend (port 3000)
- `/api/` → Backend (port 3001)
- `/storybook/` → Storybook (port 6006)

### Database
- **PostgreSQL** hosted on Supabase (connection string in .env.example)
- Schema includes: Users, Products, Orders, Auctions, Raffles, Preorders, Inventory, etc.

## Important Notes

1. **Source code is NOT on the server.** Only build outputs were deployed. The actual TypeScript/React source files should be in the `shueAPP_dev1.2` repository.
2. **Backend API was not running** at time of recovery. The `ecosystem.config.js` references `./dist/index.js` which did not exist.
3. **node_modules and .nvm were excluded** from this backup as they can be reinstalled.
4. **The .env file contains sensitive credentials** - see `.env.example` for the template. The actual `.env` is in this repo but should be treated carefully.

## Restoring the App

1. Install Node.js v20.20.1 via NVM
2. Install PM2: `npm install -g pm2`
3. Frontend: `cd frontend && npm install && npm start`
4. Backend: Rebuild from source, then `cd backend && pm2 start ecosystem.config.js`
5. Nginx: Copy `nginx-config/` files to `/etc/nginx/`
6. PM2 restore: `pm2 resurrect` (using the dump.pm2 file)
