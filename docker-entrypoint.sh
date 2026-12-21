#!/bin/sh
set -e

DATA_DIR="/var/www/grocy/data"

mkdir -p "$DATA_DIR"
mkdir -p "$DATA_DIR/plugins"
mkdir -p "$DATA_DIR/viewcache"

if [ ! -f "$DATA_DIR/config.php" ]; then
    echo "Creating initial Grocy configuration..."
    cp /var/www/grocy/config-dist.php "$DATA_DIR/config.php"
fi

chown -R grocy:users "$DATA_DIR"

echo "Starting Grocy services..."
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
