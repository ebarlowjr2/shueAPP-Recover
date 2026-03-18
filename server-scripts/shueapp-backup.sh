#!/usr/bin/env bash
# ============================================================
# ShueApp S3 Backup Script
# Backs up the entire ShueApp project from this EC2 instance
# to an S3 bucket, including frontend, backend, configs, etc.
# ============================================================

set -euo pipefail

# ======================== CONFIG ============================
S3_BUCKET="${S3_BUCKET:-}"
S3_PREFIX="${S3_PREFIX:-shueapp-backups}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-30}"
LOG_FILE="/var/log/shueapp-backup.log"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
HOSTNAME=$(hostname)
BACKUP_NAME="shueapp-backup_${TIMESTAMP}"
TMP_DIR="/tmp/${BACKUP_NAME}"

# Directories to back up
BACKEND_DIR="/opt/shueapp"
EC2_USER_HOME="/home/ec2-user"
NGINX_CONF_DIR="/etc/nginx"
PM2_DIR="${EC2_USER_HOME}/.pm2"
SYSTEMD_DIR="/etc/systemd/system"

# ======================== FUNCTIONS =========================

log() {
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "$msg"
    echo "$msg" >> "$LOG_FILE" 2>/dev/null || true
}

error_exit() {
    log "ERROR: $1"
    cleanup
    exit 1
}

cleanup() {
    log "Cleaning up temporary files..."
    rm -rf "$TMP_DIR" 2>/dev/null || true
}

check_dependencies() {
    log "Checking dependencies..."

    if ! command -v aws &> /dev/null; then
        error_exit "AWS CLI is not installed. Install with: sudo yum install -y aws-cli"
    fi

    if ! command -v tar &> /dev/null; then
        error_exit "tar is not installed."
    fi

    if [ -z "$S3_BUCKET" ]; then
        error_exit "S3_BUCKET environment variable is not set. Usage: S3_BUCKET=your-bucket-name $0"
    fi

    # Verify AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        error_exit "AWS credentials not configured. Run 'aws configure' or attach an IAM role to this EC2 instance."
    fi

    # Verify S3 bucket exists and is accessible
    if ! aws s3 ls "s3://${S3_BUCKET}" &> /dev/null; then
        log "Bucket s3://${S3_BUCKET} does not exist. Attempting to create it..."
        local region
        region=$(aws configure get region 2>/dev/null || echo "us-east-2")
        if aws s3 mb "s3://${S3_BUCKET}" --region "$region" 2>/dev/null; then
            log "Created bucket s3://${S3_BUCKET} in ${region}"
        else
            error_exit "Cannot access or create S3 bucket: ${S3_BUCKET}"
        fi
    fi

    log "All dependency checks passed."
}

backup_directory() {
    local src="$1"
    local dest_name="$2"
    local desc="$3"

    if [ -d "$src" ]; then
        log "Backing up ${desc}: ${src} -> ${dest_name}/"
        mkdir -p "${TMP_DIR}/${dest_name}"
        # Use rsync for better handling of permissions and symlinks
        if command -v rsync &> /dev/null; then
            rsync -a --quiet "$src/" "${TMP_DIR}/${dest_name}/" 2>/dev/null || \
                cp -rp "$src"/* "${TMP_DIR}/${dest_name}/" 2>/dev/null || \
                log "WARNING: Could not fully copy ${src} (permission issues possible)"
        else
            cp -rp "$src"/* "${TMP_DIR}/${dest_name}/" 2>/dev/null || \
                log "WARNING: Could not fully copy ${src} (permission issues possible)"
        fi
    else
        log "SKIP: ${desc} directory not found: ${src}"
    fi
}

backup_file() {
    local src="$1"
    local dest_name="$2"
    local desc="$3"

    if [ -f "$src" ]; then
        log "Backing up ${desc}: ${src}"
        mkdir -p "$(dirname "${TMP_DIR}/${dest_name}")"
        cp -p "$src" "${TMP_DIR}/${dest_name}" 2>/dev/null || \
            log "WARNING: Could not copy ${src}"
    else
        log "SKIP: ${desc} file not found: ${src}"
    fi
}

collect_system_info() {
    log "Collecting system information..."
    local info_dir="${TMP_DIR}/_system_info"
    mkdir -p "$info_dir"

    # System details
    {
        echo "=== Backup Timestamp ==="
        echo "$TIMESTAMP"
        echo ""
        echo "=== Hostname ==="
        hostname -f 2>/dev/null || hostname
        echo ""
        echo "=== OS Info ==="
        cat /etc/os-release 2>/dev/null || true
        echo ""
        echo "=== Kernel ==="
        uname -a
        echo ""
        echo "=== Disk Usage ==="
        df -h
        echo ""
        echo "=== Memory ==="
        free -h
        echo ""
        echo "=== Node Version ==="
        sudo -u ec2-user bash -c 'source /home/ec2-user/.nvm/nvm.sh 2>/dev/null && node --version' 2>/dev/null || echo "N/A"
        echo ""
        echo "=== NPM Version ==="
        sudo -u ec2-user bash -c 'source /home/ec2-user/.nvm/nvm.sh 2>/dev/null && npm --version' 2>/dev/null || echo "N/A"
        echo ""
        echo "=== PM2 Process List ==="
        sudo -u ec2-user bash -c 'source /home/ec2-user/.nvm/nvm.sh 2>/dev/null && pm2 list' 2>/dev/null || echo "N/A"
        echo ""
        echo "=== Listening Ports ==="
        ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null || true
        echo ""
        echo "=== Running Services ==="
        systemctl list-units --type=service --state=running 2>/dev/null || true
        echo ""
        echo "=== Crontabs ==="
        for user in root ec2-user devin-adm; do
            echo "--- ${user} ---"
            crontab -u "$user" -l 2>/dev/null || echo "(none)"
        done
    } > "${info_dir}/system-info.txt" 2>/dev/null || true

    # Installed packages
    rpm -qa --queryformat '%{NAME}-%{VERSION}\n' 2>/dev/null | sort > "${info_dir}/installed-packages.txt" 2>/dev/null || true
}

perform_backup() {
    log "=== Starting ShueApp Backup: ${BACKUP_NAME} ==="

    # Create temp directory
    mkdir -p "$TMP_DIR"

    # 1. Backend (Prisma client, schema, config, .env)
    backup_directory "$BACKEND_DIR" "opt-shueapp" "ShueApp backend (/opt/shueapp)"

    # 2. Frontend source & deploy
    backup_directory "${EC2_USER_HOME}/frontend" "home-ec2-user/frontend" "Frontend source"
    backup_directory "${EC2_USER_HOME}/frontend-deploy" "home-ec2-user/frontend-deploy" "Frontend deploy"

    # 3. Nginx config
    backup_directory "$NGINX_CONF_DIR" "etc-nginx" "Nginx configuration"
    backup_directory "${EC2_USER_HOME}/nginx-deploy" "home-ec2-user/nginx-deploy" "Nginx deploy scripts"

    # 4. PM2 configuration
    backup_directory "$PM2_DIR" "home-ec2-user/.pm2" "PM2 configuration"

    # 5. NVM / Node setup
    backup_file "${EC2_USER_HOME}/.bashrc" "home-ec2-user/.bashrc" "ec2-user .bashrc"
    backup_file "${EC2_USER_HOME}/.bash_profile" "home-ec2-user/.bash_profile" "ec2-user .bash_profile"

    # 6. Systemd services (custom ones)
    if [ -d "$SYSTEMD_DIR" ]; then
        mkdir -p "${TMP_DIR}/etc-systemd"
        find "$SYSTEMD_DIR" -maxdepth 1 -name "shue*" -o -name "pm2*" -o -name "node*" 2>/dev/null | while read -r f; do
            cp -p "$f" "${TMP_DIR}/etc-systemd/" 2>/dev/null || true
        done
    fi

    # 7. System info snapshot
    collect_system_info

    # 8. Create compressed archive
    log "Creating compressed archive..."
    local archive="/tmp/${BACKUP_NAME}.tar.gz"
    tar -czf "$archive" -C /tmp "$BACKUP_NAME" 2>/dev/null || \
        error_exit "Failed to create archive"

    local archive_size
    archive_size=$(du -sh "$archive" | cut -f1)
    log "Archive created: ${archive} (${archive_size})"

    # 9. Upload to S3
    log "Uploading to s3://${S3_BUCKET}/${S3_PREFIX}/${BACKUP_NAME}.tar.gz ..."
    if aws s3 cp "$archive" "s3://${S3_BUCKET}/${S3_PREFIX}/${BACKUP_NAME}.tar.gz" \
        --storage-class STANDARD_IA \
        --metadata "hostname=${HOSTNAME},timestamp=${TIMESTAMP}"; then
        log "Upload successful!"
    else
        error_exit "Failed to upload archive to S3"
    fi

    # 10. Upload a latest marker for easy reference
    echo "${BACKUP_NAME}" | aws s3 cp - "s3://${S3_BUCKET}/${S3_PREFIX}/LATEST" 2>/dev/null || true

    # 11. Cleanup local archive
    rm -f "$archive"
    cleanup

    log "=== Backup complete: s3://${S3_BUCKET}/${S3_PREFIX}/${BACKUP_NAME}.tar.gz ==="
}

prune_old_backups() {
    if [ "$BACKUP_RETENTION_DAYS" -le 0 ]; then
        log "Backup retention disabled (BACKUP_RETENTION_DAYS=0)"
        return
    fi

    log "Pruning backups older than ${BACKUP_RETENTION_DAYS} days..."

    local cutoff_date
    cutoff_date=$(date -d "${BACKUP_RETENTION_DAYS} days ago" +"%Y-%m-%d" 2>/dev/null || \
                  date -v-${BACKUP_RETENTION_DAYS}d +"%Y-%m-%d" 2>/dev/null || echo "")

    if [ -z "$cutoff_date" ]; then
        log "WARNING: Could not calculate cutoff date. Skipping pruning."
        return
    fi

    local count=0
    aws s3 ls "s3://${S3_BUCKET}/${S3_PREFIX}/" 2>/dev/null | while read -r line; do
        local file_date
        file_date=$(echo "$line" | awk '{print $1}')
        local file_name
        file_name=$(echo "$line" | awk '{print $4}')

        if [ -n "$file_date" ] && [ -n "$file_name" ] && [ "$file_name" != "LATEST" ]; then
            if [[ "$file_date" < "$cutoff_date" ]]; then
                log "Deleting old backup: ${file_name} (from ${file_date})"
                aws s3 rm "s3://${S3_BUCKET}/${S3_PREFIX}/${file_name}" 2>/dev/null || true
                ((count++)) || true
            fi
        fi
    done

    log "Pruning complete. Removed ${count} old backup(s)."
}

show_usage() {
    cat << EOF
ShueApp S3 Backup Script
=========================

Usage:
  S3_BUCKET=your-bucket-name $0 [command]

Commands:
  backup    Run a full backup (default)
  prune     Remove backups older than BACKUP_RETENTION_DAYS
  full      Run backup + prune
  restore   Show restore instructions
  list      List existing backups in S3
  setup     Set up automated daily backups via cron

Environment Variables:
  S3_BUCKET               (required) S3 bucket name
  S3_PREFIX               Prefix/folder in bucket (default: shueapp-backups)
  BACKUP_RETENTION_DAYS   Days to keep backups (default: 30, 0 to disable pruning)

Examples:
  S3_BUCKET=my-backups ./shueapp-backup.sh backup
  S3_BUCKET=my-backups ./shueapp-backup.sh full
  S3_BUCKET=my-backups ./shueapp-backup.sh list
  S3_BUCKET=my-backups ./shueapp-backup.sh setup
EOF
}

list_backups() {
    check_dependencies
    log "Listing backups in s3://${S3_BUCKET}/${S3_PREFIX}/..."
    echo ""
    aws s3 ls "s3://${S3_BUCKET}/${S3_PREFIX}/" --human-readable 2>/dev/null || \
        log "No backups found or bucket not accessible."
    echo ""
    local latest
    latest=$(aws s3 cp "s3://${S3_BUCKET}/${S3_PREFIX}/LATEST" - 2>/dev/null || echo "N/A")
    echo "Latest backup: ${latest}"
}

show_restore() {
    cat << EOF

ShueApp Restore Instructions
==============================

1. List available backups:
   S3_BUCKET=your-bucket ./shueapp-backup.sh list

2. Download a specific backup:
   aws s3 cp s3://your-bucket/shueapp-backups/shueapp-backup_YYYYMMDD_HHMMSS.tar.gz /tmp/

3. Extract the backup:
   cd /tmp && tar -xzf shueapp-backup_YYYYMMDD_HHMMSS.tar.gz

4. Restore files (adjust paths as needed):
   # Backend
   sudo cp -rp /tmp/shueapp-backup_*/opt-shueapp/* /opt/shueapp/

   # Frontend
   sudo -u ec2-user cp -rp /tmp/shueapp-backup_*/home-ec2-user/frontend/* /home/ec2-user/frontend/

   # Frontend deploy
   sudo -u ec2-user cp -rp /tmp/shueapp-backup_*/home-ec2-user/frontend-deploy/* /home/ec2-user/frontend-deploy/

   # Nginx config
   sudo cp -rp /tmp/shueapp-backup_*/etc-nginx/* /etc/nginx/
   sudo systemctl reload nginx

   # Restart PM2 apps
   sudo -u ec2-user bash -c 'source ~/.nvm/nvm.sh && pm2 restart all'

5. Verify the app is working:
   curl http://localhost:3000

EOF
}

setup_cron() {
    if [ -z "$S3_BUCKET" ]; then
        error_exit "S3_BUCKET is required for cron setup"
    fi

    local script_path
    script_path=$(readlink -f "$0")
    local cron_entry="0 3 * * * S3_BUCKET=${S3_BUCKET} S3_PREFIX=${S3_PREFIX} BACKUP_RETENTION_DAYS=${BACKUP_RETENTION_DAYS} ${script_path} full >> /var/log/shueapp-backup-cron.log 2>&1"

    # Check if cron entry already exists
    if crontab -l 2>/dev/null | grep -q "shueapp-backup"; then
        log "Cron job already exists. Current crontab:"
        crontab -l 2>/dev/null | grep "shueapp-backup"
        echo ""
        read -rp "Replace existing cron entry? (y/N): " confirm
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            crontab -l 2>/dev/null | grep -v "shueapp-backup" | crontab -
        else
            log "Keeping existing cron entry."
            return
        fi
    fi

    (crontab -l 2>/dev/null; echo "$cron_entry") | crontab -
    log "Cron job installed! Backups will run daily at 3:00 AM."
    log "Cron entry: ${cron_entry}"
    echo ""
    log "To verify: crontab -l"
    log "To remove: crontab -l | grep -v shueapp-backup | crontab -"
}

# ======================== MAIN ==============================

trap cleanup EXIT

# Ensure log directory exists
sudo mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true
sudo touch "$LOG_FILE" 2>/dev/null || true
sudo chmod 666 "$LOG_FILE" 2>/dev/null || true

COMMAND="${1:-backup}"

case "$COMMAND" in
    backup)
        check_dependencies
        perform_backup
        ;;
    prune)
        check_dependencies
        prune_old_backups
        ;;
    full)
        check_dependencies
        perform_backup
        prune_old_backups
        ;;
    restore)
        show_restore
        ;;
    list)
        list_backups
        ;;
    setup)
        check_dependencies
        setup_cron
        ;;
    help|--help|-h)
        show_usage
        ;;
    *)
        echo "Unknown command: $COMMAND"
        show_usage
        exit 1
        ;;
esac
