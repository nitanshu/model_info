# ModelInfo

ModelInfo provides a web UI and a JSON REST API (v1) for inspecting and performing CRUD on all ActiveRecord models and their associations (including `has_many`, `belongs_to`, `has_one`, `has_and_belongs_to_many`, `polymorphic`, and `:through` associations). It also supports downloading model and association data in CSV, JSON, and XML formats.

## Installation

Add this line to your application's `Gemfile`:

```ruby
gem 'model_info'
```

And then execute:

```bash
bundle install
```

ModelInfo automatically mounts itself at `/model_info` (unless a `model_info` route is already defined in your application).

## Compatibility (Full-Stack vs. API-Only Rails Apps)

* **Full-stack Rails apps (`ActionController::Base`):** Both the Web UI (`/model_info`) and the JSON API (`/model_info/api/v1/...`) work out of the box.
* **API-only Rails apps (`ActionController::API`):** The JSON API (`/model_info/api/v1/...`) works out of the box without CSRF token errors. *(The HTML UI requires standard Rails view/session/asset support.)*

## Web UI Usage

Visit:

```text
http://localhost:3000/model_info
```

From the UI you can:
* Browse all discovered models (abstract classes, internal Rails models, and `HABTM_` join models are automatically excluded).
* Create, view, edit, and delete records.
* Navigate into associated records and perform CRUD on them.
* Export model or association data as CSV, JSON, or XML.

## API v1 Usage

All API endpoints are mounted under `/model_info/api/v1` and accept/return JSON (no CSRF token required).

### Model Endpoints

For any discovered model (for example, `Article` → `articles`):

* `GET /model_info/api/v1/articles` — List all records
* `POST /model_info/api/v1/articles` — Create a record (`201 Created` or `422 Unprocessable Entity`)
* `GET /model_info/api/v1/articles/:id` — Show a record (`200 OK` or `404 Not Found`)
* `PUT /model_info/api/v1/articles/:id` — Update a record (`200 OK` or `422 Unprocessable Entity`)
* `PATCH /model_info/api/v1/articles/:id` — Update a record
* `DELETE /model_info/api/v1/articles/:id` — Delete a record (`204 No Content`)

### Association Endpoints

For any association on a model (for example, `Author` → `books`, or `Book` → `comments`):

* `GET /model_info/api/v1/:model_name/:id/:association_name` — List associated records (or show singular `has_one`/`belongs_to` record)
* `POST /model_info/api/v1/:model_name/:id/:association_name` — Create an associated record
* `GET /model_info/api/v1/:model_name/:id/:association_name/:association_id` — Show an associated record
* `PUT /model_info/api/v1/:model_name/:id/:association_name/:association_id` — Update an associated record
* `PATCH /model_info/api/v1/:model_name/:id/:association_name/:association_id` — Update an associated record
* `DELETE /model_info/api/v1/:model_name/:id/:association_name/:association_id` — Delete an associated record

Example using `curl`:

```bash
curl http://localhost:3000/model_info/api/v1/articles

curl -X POST http://localhost:3000/model_info/api/v1/articles \
  -H "Content-Type: application/json" \
  -d '{"article": {"title": "Hello"}}'
```

## Running Tests

The Minitest suite covers model discovery, UI CRUD, downloads, API v1 CRUD, and `has_many`, `belongs_to`, `has_one`, `has_and_belongs_to_many`, `polymorphic`, and `:through` associations:

```bash
bundle exec rake test
```
