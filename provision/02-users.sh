#!/bin/bash
# Creates the low-priv "marcus" account attendees reach via cracked creds.
# CHANGE MARCUS_PASSWORD below before you build the VM if you don't want
# to reuse the exact password from the public writeup.
set -euo pipefail

MARCUS_PASSWORD="${MARCUS_PASSWORD:-funkymonkey}"

if ! id marcus &>/dev/null; then
  useradd -m -s /bin/bash marcus
fi
echo "marcus:${MARCUS_PASSWORD}" | chpasswd

# Allow password SSH auth (disabled by default on the base box).
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart ssh

echo "marcus user ready (password: ${MARCUS_PASSWORD})"
