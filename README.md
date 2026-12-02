# Fieldwork — HW6 Option A

Fieldwork is a Ruby on Rails online store for thoughtful desk goods and everyday essentials, built from a fresh Rails application for CSEN 278 Assignment 6. No professor code or previous homework implementation was used. The controllers, models, views, styling, product illustrations, and seed content are original to this project.

**Chosen extension:** Product Categories and Filtering (Feature 3).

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

Use **Ruby 3.4.13** (the version pinned in `.ruby-version`), Bundler, and SQLite. The app uses Rails **8.1.4.1**. No Node.js or JavaScript build is required.

```sh
git clone https://github.com/Calvingo/CSEN278_project.git
cd CSEN278_project
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server -p 3006
```

Open <http://localhost:3006>. `db:prepare` creates/migrates the database and loads seeds on initial creation; `db:seed` may also be run repeatedly without duplicating sample records or resetting existing passwords/inventory. `bin/setup` performs setup and starts the default port 3000 server; use `bin/setup --skip-server` for setup only.

## Sample logins

These are the default **local development** accounts:

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@fieldwork.example` | `AdminDemo!2026` |
| Customer | `alex@fieldwork.example` | `Fieldwork!2026` |
| Customer | `sam@fieldwork.example` | `Fieldwork!2026` |

Alex and Sam each have a sample order. Use them to demonstrate order isolation. The admin sees New product, product edit/delete controls, collection management, and All orders.

For production, seeds require `SEED_ADMIN_PASSWORD` and `SEED_DEMO_PASSWORD`. Set different, private values rather than deploying the public development credentials. Existing account passwords are never reset by rerunning seeds. Provide the instructor the production demonstration credentials privately.

## Models and associations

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

The November 30, 2026 local audit passed **27 tests / 209 assertions** and Rails eager-loading checks. Customer/admin workflows and mobile layouts were also checked in a real browser. See [requirements and verification](docs/REQUIREMENTS.md) for evidence and remaining submission tasks. Order dates display in Pacific time (PST/PDT); database timestamps remain UTC.

GitHub Actions runs these checks on Ruby 3.4.13. Docker builds are deferred by default; they can be enabled later using the workflow's manual **build_container** option. The production image and CI are configured for the patched Ruby version; the development machine originally had Ruby 3.4.5, which should be upgraded before exposing any server beyond localhost. See the [Ruby 3.4.13 security release](https://www.ruby-lang.org/en/news/2026/11/18/ruby-3-4-13-released/).

## Deployment and submission

The production Docker/Compose configuration runs Rails behind Caddy with HTTPS, persists SQLite in a named volume, and keeps secrets in an ignored `.env` file. Follow [AWS deployment](docs/AWS_DEPLOYMENT.md).

- GitHub repository: [Calvingo/CSEN278_project](https://github.com/Calvingo/CSEN278_project).
- AWS deployment URL: pending AWS target/account selection.
- Submission: repository link, this README, working seeded Rails application, and AWS deployment link.

## Known limitations

- Classroom checkout only: no payment processor, actual shipping, taxes, email receipts, password reset, or email verification.
- SQLite and in-process rate limiting are intended for a single Rails instance. A multi-instance deployment should use a shared database/cache.
- No user-facing account deletion, order cancellation, inventory reservations, or pagination. Stock is rechecked at checkout.
- Product images are a fixed set of original illustrations selected by admins; arbitrary image uploads are not implemented.
- Demo customer logins are for evaluation; use sample addresses and do not enter real payment information.
