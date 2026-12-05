#!/bin/bash
# Installs Docker Engine 20.10.5, which is vulnerable to CVE-2021-41091
# (overlay2 "merged" dirs with overly-permissive mode let a local
# unprivileged user traverse into another container's filesystem and,
# combined with a SUID binary, escalate to root on the HOST).
#
# We then HOLD the package so nothing later accidentally patches it.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y ca-certificates curl gnupg lsb-release

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y

# Find the exact apt version string for Docker Engine 20.10.5 on this
# release and pin to it, rather than hardcoding a string that may change.
DOCKER_VER=$(apt-cache madison docker-ce | awk '{print $3}' | grep -m1 '20\.10\.5')

if [ -z "${DOCKER_VER}" ]; then
  echo "!! Could not find docker-ce 20.10.5 in apt-cache madison output:"
  apt-cache madison docker-ce
  echo "!! Edit this script to pin to the closest version < 20.10.9 (still vulnerable to CVE-2021-41091)."
  exit 1
fi

echo "Installing docker-ce=${DOCKER_VER}"
apt-get install -y \
  docker-ce="${DOCKER_VER}" \
  docker-ce-cli="${DOCKER_VER}" \
  containerd.io \
  docker-compose-plugin

# Prevent unattended-upgrades or a stray "apt upgrade" from patching the
# vulnerability out from under you mid-workshop.
apt-mark hold docker-ce docker-ce-cli

systemctl enable docker
systemctl start docker

docker --version
