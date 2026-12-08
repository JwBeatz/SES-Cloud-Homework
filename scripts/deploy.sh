
#!/bin/bash

set -euo pipefail

REPO_URL="$1"
COMMIT_SHA="$2"
WEBSITE_PATH="$3"

SOURCE_DIR="/opt/raid-deployment"
WEB_ROOT="/usr/share/nginx/html"

echo "Starting website deployment"
echo "Commit: $COMMIT_SHA"

# Retrieve repository if it does not exist
if [ ! -d "$SOURCE_DIR/.git" ]; then
    git clone --no-checkout "$REPO_URL" "$SOURCE_DIR"
fi

# Retrieve and checkout the exact commit
git -C "$SOURCE_DIR" remote set-url origin "$REPO_URL"
git -C "$SOURCE_DIR" fetch origin "$COMMIT_SHA"
git -C "$SOURCE_DIR" checkout --detach --force "$COMMIT_SHA"

# Validate website before deployment
test -f "$SOURCE_DIR/$WEBSITE_PATH/index.html"

# Deploy website files
rsync -av --delete \
    --exclude='.git/' \
    "$SOURCE_DIR/$WEBSITE_PATH/" \
    "$WEB_ROOT/"

# Configure file permissions
chown -R root:root "$WEB_ROOT"
find "$WEB_ROOT" -type d -exec chmod 755 {} \;
find "$WEB_ROOT" -type f -exec chmod 644 {} \;

restorecon -RF "$WEB_ROOT"

# Validate Nginx
nginx -t

# Ensure Nginx is running
systemctl enable --now nginx

# Record deployed version
echo "$COMMIT_SHA" > "$WEB_ROOT/version.txt"
chmod 644 "$WEB_ROOT/version.txt"
restorecon "$WEB_ROOT/version.txt"

# Verify website availability
curl --fail --silent http://localhost/ > /dev/null

echo "Deployment completed successfully"
echo "Deployed commit: $COMMIT_SHA"
