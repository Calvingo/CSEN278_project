# Assignment 6 requirements coverage

Source: the provided course assignment, `278assignmeng6fall2026.pdf` (pages 2–4 and 7–9), kept in the local HW6 folder outside this source repository. Option A is implemented from scratch; none of the instructor demo code is used.

## Local audit — November 30, 2026

All required local Option A behaviors passed. The selected additional feature is **Feature 3: Product Categories and Filtering**; reviews and wishlists are alternative extensions, not additional requirements.

- Automated checks: **27 tests, 209 assertions, 0 failures, 0 errors, 0 skips**; `bin/rails zeitwerk:check` passed.
- Real-browser customer flow: combined product search/category filtering, product detail Add to Cart, quantity updates, invalid signup feedback, successful signup with the guest cart preserved, checkout, correct totals, cleared cart, order detail, logout, fresh login, and persisted order history.
- Real-browser authorization: Alex saw only Alex's seeded order; opening the QA customer's order directly showed 404; a customer opening product creation showed 403; the admin saw all customers' orders.
- Real-browser admin flow: created and edited a temporary category and product, verified their association and updated price, set stock to zero and verified the disabled Sold out button, verified the category deletion guard, then deleted the temporary product and empty category successfully.
- Responsive review at 390px: storefront, collections, product detail, and cart displayed correctly without horizontal overflow. Mobile cart totals included free shipping above $75; removing the last item displayed the empty state. No browser console errors or warnings were captured.
- Correction from this audit: order timestamps now use Pacific time and show PST/PDT. A regression test covers both daylight-saving seasons and the date difference around UTC midnight.
- Browser checks use the running development app; automated tests use an isolated test database. The temporary QA customer/order is removed after verification and its stock change reversed; original sample users and orders are preserved.

Docker and AWS verification are deferred at the user's request. The source repository is [Calvingo/CSEN278_project](https://github.com/Calvingo/CSEN278_project). The AWS deployment link remains a submission task, so this is a local feature audit, not a claim that the entire submission is finished.

## Option A

| PDF requirement | Implementation | Verification |
| --- | --- | --- |
| Online store with Product, Cart, LineItem, Order and admin user | Six domain models; admin role on User | Models, seed data, checkout tests |
| Add to Cart on single product detail page | `products/show`, `LineItemsController#create` | Product-detail and full form-flow tests |
| Regular user signup, login, logout and session persistence | Users/Sessions controllers, `has_secure_password`, encrypted 14-day cookie session | Signup/login/logout tests; cart survives login |
| Checkout order belongs to user | `current_user.orders.new`; client cannot choose user or price | Mass-assignment checkout test |
| Users see only their own order history | Order reads scoped to current user | Cross-user direct URL and index tests |
| Admin may view all orders | `accessible_orders` admin branch | Admin history and show tests |
| At least one additional major feature | **Feature 3: Product Categories and Filtering** | Catalog/filtering tests |
| Admin creates, edits and deletes categories | Categories controller and forms with admin guard | Full category CRUD and forbidden-request tests |
| Every product belongs to a category | Required model association and database foreign key | Model validation and migration |
| Browse products by category | Category index/show pages and catalog category selector | Category browse and filter tests |
| Filter product index | GET form with category, search and allowlisted sort parameters | Search/filter/sort tests |

## General requirements

### Recheck — December 1, 2026

The ten general requirements were checked against the current models, controllers, routes, views, validations, authorization scopes, tests, seeds, and README. No mandatory gap was found in requirements 1–10.

- `bin/rails test`: **27 tests, 209 assertions, 0 failures, 0 errors, 0 skips**.
- `bin/rails zeitwerk:check`: passed.
- Fresh-database check: `bin/rails db:prepare` followed by two separate `bin/rails db:seed` runs, using a temporary SQLite database. Each run retained **3 users, 3 categories, 8 products, and 2 orders**. Product/category and order/user relationships, sample account authentication, and inventory were verified. The temporary database was removed afterward.
- Interface evidence combines the November 30 desktop/mobile browser review with current layout/form review and passing rendered-page tests. This recheck did not start the local server.
- README includes title, description, features, models/associations, setup, sample customer/admin credentials, and known limitations. On December 1, five screenshots were added for the storefront, category filtering, product detail, shopping cart, and customer order history; image files are stored in `docs/screenshots/`.
- Product/category deletion is supported for unreferenced products and empty categories. Records needed by carts/orders or existing products are protected, with explanatory feedback.

| PDF requirement | Implementation | Verification |
| --- | --- | --- |
| Clean interface | Fieldwork storefront, responsive CSS, original product art | Browser visual review; accessible labels and focus styles |
| Rails MVC and routing | Standard Rails directories, RESTful routes, small checkout service | `zeitwerk:check`, request tests |
| Full CRUD for two major resources | Products and Categories | Admin creates, reads, updates and deletes both |
| Authentication/current_user | BCrypt and Rails sessions; private helper exposed to views | Auth and form-flow tests |
| Authorization | Admin-only catalog writes; cart and order ownership scopes | Direct malicious requests return 403/404 |
| Validations and invalid form handling | Presence, length, price, quantity, stock, email and associations; 422 error forms | Model and invalid form tests |
| Search/filter with request parameters and ActiveRecord | Product name query and category filter | Search with normal input and SQL-like input |
| Home/nav/index/show/create/edit pages and related links | Home shop, collections, product detail, bag, auth, checkout, orders and admin forms | Request coverage and real form-flow test |
| `db/seeds.rb` with meaningful sample data | 3 users, 3 categories, 8 products, 2 orders | Seed run and repeated seed run |
| README title, description, features, associations, run/login instructions, limitations | README.md | Documentation review |
| Push to GitHub | Source, README, screenshots, and Rails checks | [Public project repository](https://github.com/Calvingo/CSEN278_project) |
| Deploy to AWS | Dockerfile, Compose, Caddy HTTPS, persistent storage, EC2 guide prepared | Docker/AWS verification deferred; not yet live |

## Final submission checklist

- [x] GitHub repository link published; the public repository is accessible to the instructor.
- [x] README included.
- [x] Working local Rails app with meaningful seed data.
- [ ] Working AWS URL and private production demo credentials provided to the instructor.

Screenshots or a short video are optional in the PDF. Do not claim that deployment is complete until the AWS URL is live and verified.
