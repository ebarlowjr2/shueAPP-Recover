module.exports = {
  apps: [{
    name: 'shueapp-backend',
    script: './dist/index.js',
    instances: 1,
    exec_mode: 'fork',
    env: {
      NODE_ENV: process.env.NODE_ENV || 'production',
      PORT: process.env.PORT || 3001,
      HOST: process.env.HOST || '0.0.0.0',
      DATABASE_URL: process.env.DATABASE_URL,
      JWT_SECRET: process.env.JWT_SECRET,
      JWT_ISSUER: process.env.JWT_ISSUER || 'shueapp-api',
      JWT_AUDIENCE: process.env.JWT_AUDIENCE || 'shueapp-users',
      JWT_EXPIRES_IN: process.env.JWT_EXPIRES_IN || '15m',
      JWT_REFRESH_EXPIRES_IN: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
      RATE_LIMIT_MAX: process.env.RATE_LIMIT_MAX || 100,
      RATE_LIMIT_WINDOW: process.env.RATE_LIMIT_WINDOW || 900000,
      AUTH_RATE_LIMIT_MAX: process.env.AUTH_RATE_LIMIT_MAX || 5,
      AUTH_RATE_LIMIT_WINDOW: process.env.AUTH_RATE_LIMIT_WINDOW || 900000
    },
    log_file: '/var/log/pm2/shueapp-backend.log',
    out_file: '/var/log/pm2/shueapp-backend-out.log',
    error_file: '/var/log/pm2/shueapp-backend-error.log',
    merge_logs: true,
    time: true,
    restart_delay: 5000,
    max_restarts: 10,
    min_uptime: '10s',
    max_memory_restart: '1G',
    watch: false,
    ignore_watch: ['node_modules', 'logs', 'public/uploads'],
    autorestart: true,
    cron_restart: '0 2 * * *'
  }]
};
