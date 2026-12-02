# Fieldwork — HW6 Option A

Fieldwork is a Ruby on Rails online store for thoughtful desk goods and everyday essentials, built from a fresh Rails application for CSEN 278 Assignment 6. No professor code or previous homework implementation was used. The controllers, models, views, styling, product illustrations, and seed content are original to this project.

**Chosen extension:** Product Categories and Filtering (Feature 3).

**Live AWS website:** [https://18.191.217.122](https://18.191.217.122)

**Source repository:** [Calvingo/CSEN278_project](https://github.com/Calvingo/CSEN278_project)

## For the instructor

- **Review the hosted application:** open the [live website](https://18.191.217.122) and use the [sample logins](#sample-logins) below. The AWS database already contains the sample users, products, categories, and orders.
- **Run the project and verify seed data:** follow [Run locally](#run-locally), then run `bin/rails db:seed` from the repository root. This invokes the application's `db/seeds.rb`; `bundle exec rails db:seed` is equivalent.
- **Review the implementation:** see [Models and associations](#models-and-associations), the [project map](#project-map), and the [requirements checklist](docs/REQUIREMENTS.md).

The hosted demo can be evaluated through the browser. AWS console credentials, SSH access, and Docker are not needed to review it or to run a separate local copy.

## Features

- Responsive storefront, product detail pages, category browsing, name search, and price/name sorting.
- Add to Cart on the individual product detail page; edit quantities, remove items, and empty the cart.
- User signup, login, logout, encrypted cookie sessions, and BCrypt password hashing through `has_secure_password`.
- Guest carts merge into the user's saved cart at login or signup. Logging out does not expose the user's saved cart to the next visitor.
- Checkout requires login. Orders always belong to the authenticated user.
- Customers see only their own order history. Admins see every customer's orders.
- Admin-only full CRUD for **Products** and **Categories**. Server-side authorization protects the write endpoints as well as the UI.
- Stock checks and transactional checkout. Product names and prices are copied into order line items so historical orders stay accurate after catalog edits.
- Validations and visible form errors; parameterized ActiveRecord search; CSRF protection; escaped HTML; login/signup rate limiting.
- Idempotent seeds: three users, three categories, eight products, and two sample orders.

This is a classroom **demo store**. Checkout records an order; it does not collect payment or ship real goods. Shipping is $5, or free on orders of at least $75. No tax is calculated.

## Screenshots

Captured from the local application on December 1, 2026, using the included demo data.

### Storefront

The homepage introduces the store and links to the product catalog and collections.

![Fieldwork storefront with navigation and illustrated homepage](docs/screenshots/01-storefront.jpg)

### Category filtering

The product index filtered to Desk essentials and sorted by price, low to high. This demonstrates the selected Option A extension: Product Categories and Filtering.

![Four products in the Desk essentials category with category and sorting controls](docs/screenshots/02-category-filtering.jpg)

### Product detail and Add to Cart

Each product has its own detail page with price, description, available stock, quantity selection, and Add to Cart.

![Field Notes Journal detail page with quantity selection and Add to Cart button](docs/screenshots/03-product-detail.jpg)

### Shopping cart

The cart supports quantity updates, item removal, and an order summary. This example contains two $18 journals, plus $5 shipping, for a $41 total.

![Shopping cart with quantity controls and a 41 dollar order total](docs/screenshots/04-shopping-cart.jpg)

### Customer order history

Alex's sample account shows its own seeded order, with a link to the order details. Admin accounts can view all customers' orders.

![Alex's customer order history showing the confirmed sample order](docs/screenshots/05-order-history.jpg)

## Run locally

Use **Ruby 3.4.13** (the version pinned in `.ruby-version`), Bundler **2.6.9**, and SQLite. The app uses Rails **8.1.4.1**. No Node.js or JavaScript build is required.

```sh
git clone https://github.com/Calvingo/CSEN278_project.git
cd CSEN278_project
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server -p 3006
```

Open <http://localhost:3006>. `db:prepare` creates/migrates the database and loads seeds on initial creation; `db:seed` may also be run repeatedly without duplicating sample records or resetting existing passwords/inventory. `bin/setup` performs setup and starts the default port 3000 server; use `bin/setup --skip-server` for setup only.

Stop the local server with **Ctrl+C**. To start it again, run `bin/rails server -p 3006` from the application directory.

If the shell reports `rails: command not found`, use `bin/rails` or `bundle exec rails`. These commands use the Rails version installed for this project.

## Seed data

The sample data is defined in [`db/seeds.rb`](db/seeds.rb). After the database has been prepared, run:

```sh
bin/rails db:seed
```

On a fresh database, the seed file creates:

| Resource | Sample data |
| --- | --- |
| Users | 3: one admin and two customers |
| Categories | 3: Desk essentials, Daily rituals, and On the move |
| Products | 8 products with descriptions, prices, stock, and illustrations |
| Orders | 2: Alex's order for two journals and Sam's order for one tote |

Expected output for the initial sample dataset:

```text
Fieldwork seed data ready: 3 users, 3 categories, 8 products, 2 orders.
```

Seeding is repeatable: it preserves existing records, passwords, inventory, and customer carts. Counts can increase as people use the application. Rerunning seeds does not reset an existing account's password or erase orders.

## Sample logins

These shared classroom accounts work on the **live AWS website** and in a **fresh local database** created with the default seed settings. All three AWS logins were verified on December 1, 2026.

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@fieldwork.example` | `AdminDemo!2026` |
| Customer | `alex@fieldwork.example` | `Fieldwork!2026` |
| Customer | `sam@fieldwork.example` | `Fieldwork!2026` |

Alex and Sam each have a sample order. Use them to demonstrate order isolation. The admin sees New product, product edit/delete controls, collection management, and All orders.

Log in at [https://18.191.217.122/login](https://18.191.217.122/login), or at [http://localhost:3006/login](http://localhost:3006/login) when running locally. These are shared demonstration accounts for grading.

Production seeds read `SEED_ADMIN_PASSWORD` and `SEED_DEMO_PASSWORD` from the server environment. The current classroom deployment uses the passwords in the table. The [AWS operations guide](docs/AWS_DEPLOYMENT.md) explains server-side seeding and account maintenance.

## Suggested review

1. Browse the storefront, search for a product by name, filter by category, and change the sort order.
2. Open a product detail page, add an item to the cart, change its quantity, and remove it.
3. Sign in as Alex or Sam to view that customer's seeded order. Complete a checkout using sample contact/address information to create another order; no payment is collected.
4. Log out and sign in as the other customer to verify that order history is separate.
5. Sign in as the admin to view all orders and create, edit, and delete a temporary product and category. Delete the temporary product before its category. Products referenced by carts/orders and categories containing products are protected from deletion.

Signup is also available for testing a new customer account.

## Models and associations

| Model | Purpose and associations |
| --- | --- |
| `User` | Customer/admin account with a password digest; has one cart and many orders |
| `Category` | Product collection; has many products |
| `Product` | Catalog item with price and stock; belongs to a category and has many line items |
| `Cart` | Shopping cart; optionally belongs to a user and has many line items |
| `LineItem` | Product, quantity, and a snapshot of its name/price; belongs to either a cart or an order |
| `Order` | Checkout details and totals; belongs to a user and has many line items |

```mermaid
erDiagram
  USER ||--o| CART : owns
  USER ||--o{ ORDER : places
  CATEGORY ||--o{ PRODUCT : contains
  PRODUCT ||--o{ LINE_ITEM : referenced_by
  CART o|--o{ LINE_ITEM : holds
  ORDER o|--|{ LINE_ITEM : contains
```

A line item belongs to **exactly one** cart or order, enforced by validation and a database check constraint. Checkout moves cart items into an order. `LineItem` stores `product_name`, `unit_price`, and `quantity`; the completed order stores its subtotal and shipping charge. Guest carts have no user and are identified by the signed/encrypted session cookie. Each authenticated user has at most one cart.

`User.admin` is an admin role flag. Signup never permits it. Categories containing products cannot be deleted until the products are reassigned. Products referenced by a cart or order cannot be deleted; admins can edit them or set stock to zero. Unreferenced products and empty categories support normal deletion.

## Project map

- `app/models/`: six domain models plus the Rails base model.
- `app/controllers/`: account/session, catalog, cart, line-item, and order endpoints.
- `app/services/checkout.rb`: atomic order creation and stock changes.
- `app/views/`: server-rendered ERB pages and reusable partials.
- `app/assets/`: responsive CSS and original local SVG illustrations.
- `db/migrate/`, `db/schema.rb`, `db/seeds.rb`: schema, constraints, and demonstration data.
- `test/`: model, request/authorization, and form-flow tests.
- `docs/REQUIREMENTS.md`: every PDF requirement mapped to implementation and verification.
- `docs/AWS_DEPLOYMENT.md`: EC2 deployment, persistence, HTTPS, and submission instructions.

## Checks

```sh
bin/rails test
bin/rails zeitwerk:check
bundle exec brakeman --no-pager -q
RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile
```

Tests cover signup/login/logout, cart merging and isolation, quantities and stock, complete checkout, order privacy, admin CRUD, invalid forms, search/filtering/sorting, HTML escaping, order snapshots, transaction rollback, and Pacific order dates across daylight-saving seasons. A Capybara test follows the actual rendered forms from product selection through signup, checkout, and order history. The application does not require JavaScript, so that flow uses Capybara's Rack driver.

The local audit and December 1 recheck passed **27 tests / 209 assertions** and Rails eager-loading checks. Customer/admin workflows and mobile layouts were also checked in a real browser. See [requirements and verification](docs/REQUIREMENTS.md) for the detailed evidence. Order dates display in Pacific time (PST/PDT); database timestamps remain UTC.

GitHub Actions runs application tests, repeated seed verification, eager-loading checks, Brakeman, and production asset compilation on Ruby 3.4.13. Test data is prepared separately from demonstration seed data. See [Rails checks](https://github.com/Calvingo/CSEN278_project/actions/workflows/ci.yml). Docker builds remain optional through the workflow's manual **build_container** option.

The December 1 AWS check verified the HTTPS certificate, HTTP-to-HTTPS redirect, health endpoint, public pages/assets, all three sample logins, customer order isolation, and admin/customer access to product creation. The complete checkout and CRUD flows are covered by the local browser audit and automated tests.

## Deployment and submission

The live application runs directly on **Amazon Linux 2023 / AWS EC2**, using Ruby, Puma, and Caddy. The `fieldwork` and `caddy` systemd services keep the application running after the SSH terminal closes and start it on boot. Caddy provides HTTPS for the public IP address and forwards requests to Rails on `127.0.0.1:3000`.

SQLite data is stored outside the checkout at `/home/ec2-user/fieldwork-data/production.sqlite3`. Server settings are stored in `/home/ec2-user/.config/fieldwork/production.env`; this file contains the application secret and is not committed. See [AWS deployment and operations](docs/AWS_DEPLOYMENT.md).

Docker is not used by the current deployment. The Docker/Compose files remain an optional deployment alternative and have not been verified as part of this submission.

- GitHub repository: [Calvingo/CSEN278_project](https://github.com/Calvingo/CSEN278_project).
- AWS deployment URL: [https://18.191.217.122](https://18.191.217.122).
- Health check: [https://18.191.217.122/up](https://18.191.217.122/up).
- Submission materials: repository link, this README with screenshots and sample logins, working seeded Rails application, and the AWS deployment link.

## Known limitations

- Classroom checkout only: no payment processor, actual shipping, taxes, email receipts, password reset, or email verification.
- SQLite and in-process rate limiting are intended for a single Rails instance. A multi-instance deployment should use a shared database/cache.
- No user-facing account deletion, order cancellation, inventory reservations, or pagination. Stock is rechecked at checkout.
- Product images are a fixed set of original illustrations selected by admins; arbitrary image uploads are not implemented.
- Demo customer logins are for evaluation; use sample addresses and do not enter real payment information.
