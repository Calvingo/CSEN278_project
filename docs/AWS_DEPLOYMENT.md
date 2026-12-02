# Deploy Fieldwork to AWS EC2

This project is prepared for a **single EC2 server**, with Rails in Docker, SQLite on a persistent Docker volume, and Caddy terminating HTTPS. No AWS resources have been created yet. Choose the AWS account/region, existing server or approved instance budget, and hostname before provisioning.

## Prerequisites

- An EC2 instance running a supported Linux distribution, with Git, Docker Engine, and the Docker Compose plugin installed. A 2 GB RAM instance is a practical starting point for a local image build; the appropriate size depends on the account's budget.
- A public hostname with its DNS A record pointing to the instance's public IP. Keep the IP stable if the instance may restart. An Elastic IP can incur charges.
- Security group inbound rules: TCP 80 and 443 for the storefront; SSH 22 only from your administration IP, or use AWS Systems Manager. Do not publish Rails port 3000 or any database port.
- Access to the GitHub repository on the server. For a private repository, authenticate with an authorized GitHub account or use a read-only deploy key. Never put tokens or private keys into the repository.

References: [AWS Docker setup on EC2](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/create-container-image.html), [EC2 security groups](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-security-groups.html), [Docker Compose plugin](https://docs.docker.com/compose/install/linux/), and [Caddy automatic HTTPS](https://caddyserver.com/docs/automatic-https).

## Deploy

1. Clone the published repository and enter its root (the repository contains the Rails app, not all other homework folders).
2. Copy `.env.example` to `.env` and restrict it with `chmod 600 .env`.
3. Set `STORE_HOST` to the real hostname (without `https://`). Generate `SECRET_KEY_BASE` with `openssl rand -hex 64`. Set distinct `SEED_ADMIN_PASSWORD` and `SEED_DEMO_PASSWORD` values of at least 10 characters. Do not use the public README development passwords.
4. Build and start:

   ```sh
   docker compose up -d --build
   docker compose ps
   docker compose logs --tail=100 web caddy
   ```

5. The entrypoint runs `rails db:prepare`. On the first boot this creates the database and seeds users/products/orders. Caddy starts after Rails is healthy and obtains a certificate for the configured hostname.
6. Open `https://YOUR_HOSTNAME`. Check the storefront, signup/login/logout, cart, checkout, each sample customer's order history, and the admin catalog/order screens. `/up` is the health endpoint.
7. Put the actual HTTPS URL into README and the Camino submission. Supply production demonstration passwords privately. Ensure the instructor can access the repository if it is private.

The application runs as a non-root container user. The `store_data` volume holds `/rails/storage/production.sqlite3`. Do not run `docker compose down -v`, which deletes database and certificate volumes.

## Update and backups

Before a schema or data change, back up the SQLite database. SQLite's `.backup` command produces a consistent backup even with WAL mode:

```sh
docker compose exec web sqlite3 /rails/storage/production.sqlite3 '.backup /rails/storage/backup.sqlite3'
docker compose cp web:/rails/storage/backup.sqlite3 ./fieldwork-backup.sqlite3
```

Store backups privately. Add `*.sqlite3*` to any external sync exclusions; never commit databases.

For an update, pull the reviewed commit and run `docker compose up -d --build`. The entrypoint applies pending migrations. Existing rows are preserved. Rerunning `rails db:seed` does not duplicate users/products/orders or reset credentials.

## Cost and teardown

AWS compute, disk, public IP, and data-transfer charges depend on the selected account and resources. Use an existing course-provided environment when available. Stop or terminate resources after grading according to the course policy, retaining any required backups. Deleting volumes is an explicit destructive action and is not part of routine deployment.

## Current status

Prepared locally. **No live AWS URL yet.** Actual deployment is awaiting the user's AWS environment and target details.
