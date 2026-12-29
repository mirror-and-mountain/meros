#!/bin/sh
set -eu

cd "$(dirname "$0")/../.."

if ! mountpoint -q vendor; then
    echo "Run this setup in the MEROS - Local Packages Dev Container with its vendor volume mounted." >&2
    exit 1
fi

packages=$(php .devcontainer/local-packages/composer-manifest.php /workspaces/meros-checkouts)
sudo chown "$(id -u):$(id -g)" vendor
cp composer.lock .composer.devcontainer.lock
# Composer package names contain no whitespace; split the list into arguments.
COMPOSER=.composer.devcontainer.json composer update $packages \
    --with-all-dependencies --minimal-changes --no-interaction --prefer-dist

wp meros:install framework --required-only --surpress-env-error
