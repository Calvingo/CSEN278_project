# AWS deployment and operations

Fieldwork is live at **[https://18.191.217.122](https://18.191.217.122)**. It runs directly on Amazon Linux 2023 using Ruby/Puma and Caddy. Docker is not used by this deployment.

These commands are for the maintainer of the existing EC2 instance. Instructors can review the hosted app using the [README sample logins](../README.md#sample-logins), or clone the repository and run seeds locally. They do not need AWS or SSH access for either workflow.

## Running deployment

| Component | Location or configuration |
| --- | --- |
| Application checkout | `/home/ec2-user/CSEN278_project` |
| Rails service | `fieldwork.service`, running as `ec2-user` |
| Rails listener | `127.0.0.1:3000` |
| HTTPS proxy | `caddy.service` |
| Caddy configuration | `/etc/caddy/Caddyfile` |
| SQLite database | `/home/ec2-user/fieldwork-data/production.sqlite3` |
| Environment file | `/home/ec2-user/.config/fieldwork/production.env`, permissions `600` |
| Health endpoint | [https://18.191.217.122/up](https://18.191.217.122/up) |

The environment file sets `RAILS_ENV=production`, `DATABASE_PATH`, `SECRET_KEY_BASE`, `SEED_ADMIN_PASSWORD`, and `SEED_DEMO_PASSWORD`. It is outside Git and contains the application's private secret key. The shared classroom account passwords are listed in the README.

Both systemd services are enabled to start on boot and continue after the SSH terminal closes. The Rails service uses this start command:

```text
/usr/bin/ruby3.4-bundle exec puma -e production -C config/puma.rb -b tcp://127.0.0.1:3000
```

## Seed data on EC2

Run these commands as `ec2-user` in the EC2 terminal:

```sh
cd /home/ec2-user/CSEN278_project
set -a
source /home/ec2-user/.config/fieldwork/production.env
set +a
ruby3.4-bundle exec rails db:seed
```

The namespaced Bundler command uses Amazon Linux's Ruby 3.4 installation. It executes the same Rails task as `rails db:seed` without depending on a globally available `rails` executable. See [Ruby in Amazon Linux 2023](https://docs.aws.amazon.com/linux/al2023/ug/ruby.html).

On a fresh database, use `ruby3.4-bundle exec rails db:prepare` first. Initial seeding creates 3 users, 3 categories, 8 products, and 2 orders. Seeding an existing database preserves existing users, passwords, inventory, carts, and orders. Counts may be higher after the application has been used.

The admin and both customer accounts were verified with the README passwords on December 1, 2026. Changing `SEED_ADMIN_PASSWORD` or `SEED_DEMO_PASSWORD` affects newly seeded accounts; it does not update an existing user's password. Existing passwords require an explicit account update through Rails.

## HTTPS and networking

The EC2 security group allows inbound TCP 80 and 443 for the website. Restrict SSH port 22 to authorized administration addresses. Rails port 3000 is bound to localhost and does not need a public inbound rule.

Caddy uses the public IP address directly, with an explicitly selected Let's Encrypt issuer and its `shortlived` certificate profile:

```caddyfile
{
    default_sni 18.191.217.122
}

https://18.191.217.122 {
    tls {
        issuer acme {
            dir https://acme-v02.api.letsencrypt.org/directory
            profile shortlived
        }
    }

    encode gzip
    reverse_proxy 127.0.0.1:3000
}
```

`default_sni` selects the public-IP certificate when a client connects without a server name. Caddy manages certificate renewal and redirects HTTP to HTTPS. IP certificates have a short lifetime, so keep Caddy running and preserve its certificate storage under the `caddy` service user's home directory.

If the instance's public IP changes, update the Caddyfile and the published website links. Validate configuration changes before reloading:

```sh
sudo -u caddy /usr/bin/caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo systemctl reload caddy
```

References: [Let's Encrypt IP certificates](https://letsencrypt.org/2026/01/15/6day-and-ip-general-availability), [Caddy TLS issuer configuration](https://caddyserver.com/docs/caddyfile/directives/tls), and [Caddy systemd service](https://caddyserver.com/docs/running#manual-installation).

## Status and logs

```sh
sudo systemctl status fieldwork caddy --no-pager
sudo journalctl -u fieldwork -u caddy -n 60 --no-pager
curl --fail http://127.0.0.1:3000/up
curl --fail https://18.191.217.122/up
```

After changing the environment file, restart Rails so the service loads the new values:

```sh
sudo systemctl restart fieldwork
```

## Back up and update

Before a schema or data change, create a SQLite backup outside the Git checkout:

```sh
backup_file="/home/ec2-user/fieldwork-data/backup-$(date +%Y%m%d-%H%M%S).sqlite3"
(umask 077; sqlite3 /home/ec2-user/fieldwork-data/production.sqlite3 ".backup '$backup_file'")
```

Store backups privately and retain a copy separately from the instance when needed. Do not commit databases or the production environment file.

To update the application:

```sh
cd /home/ec2-user/CSEN278_project
git pull --ff-only
ruby3.4-bundle install --jobs 1
set -a
source /home/ec2-user/.config/fieldwork/production.env
set +a
ruby3.4-bundle exec rails db:migrate assets:precompile
sudo systemctl restart fieldwork
curl --retry 10 --retry-connrefused --retry-delay 2 --fail http://127.0.0.1:3000/up
```

Run each command only after the previous command succeeds. Routine updates do not require reseeding or recreating the database.

## Optional Docker files

The repository retains `Dockerfile`, Compose configuration, and `deploy/Caddyfile` for a possible alternative deployment. They are not used by the current EC2 service and have not been verified as part of this submission. Docker builds are optional in GitHub Actions.

## Verified deployment

On December 1, 2026, external checks confirmed a valid HTTPS certificate, HTTP-to-HTTPS redirection, a successful health check, eight visible products, working public pages/assets, and all three sample logins. The admin could view both seeded orders and open product creation; each customer could view only their own order and received HTTP 403 for product creation.

The full checkout and CRUD browser audit was performed locally; see [requirements and verification](REQUIREMENTS.md) for its scope. Submit the live URL, repository link, and README sample logins through the course submission process.
