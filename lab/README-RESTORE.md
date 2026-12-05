# HTB MonitorsTwo Local Lab — Restore Guide

## Requirements
- Linux desktop
- Docker Engine
- Docker Compose plugin

## 1. Load the saved Docker images

Open a terminal inside the extracted lab directory:

    cd htb-monitorstwo-lab/lab

Load the images:

    docker load -i backups/monitorstwo-images.tar

## 2. Start MariaDB

    docker compose up -d db

Wait until MariaDB is ready:

    until docker compose exec -T db sh -c \
      'mariadb-admin ping -uroot -p"$MYSQL_ROOT_PASSWORD" --silent' \
      >/dev/null 2>&1; do
      sleep 2
    done

## 3. Restore the database

    docker compose exec -T db sh -c \
      'exec mariadb -uroot -p"$MYSQL_ROOT_PASSWORD"' \
      < backups/monitorstwo-database.sql

## 4. Start Cacti

    docker compose up -d cacti

## 5. Verify

    docker compose ps

Open this address in a browser:

    http://127.0.0.1:8080/cacti/

Log in using the existing Cacti account credentials.

## Important
- Do not run `docker compose down -v` if you want to preserve the database.
- The database backup is restored into the new computer's Docker volume.
- The Cacti image is already saved; no rebuild is required.
- Keep this package private because it contains database credentials and lab data.
