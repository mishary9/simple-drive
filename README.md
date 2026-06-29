# Simple Drive

A minimal file-storage API built with Ruby on Rails. Authenticated users can upload and retrieve binary blobs. The storage backend is swappable at configuration time — local disk, database, AWS S3, or FTP — without changing any application code.

---

## What it does

| Endpoint | Auth required | Description |
|---|---|---|
| `POST /api/v1/users` | No | Register a new account |
| `POST /api/v1/auth/login` | No | Log in, receive a JWT token |
| `POST /api/v1/blobs` | Yes | Upload a blob (base64-encoded) |
| `GET /api/v1/blobs/:id` | Yes | Download a blob by its ID |

All responses are JSON. Binary data is transmitted as Base64.

---

## Tech stack

- **Ruby** 4.0.5 · **Rails** 8.1
- **PostgreSQL** 16 — primary database
- **JWT** — stateless authentication (Bearer token)
- **BCrypt** — password hashing via `has_secure_password`
- **Docker Compose** — local Postgres + FTP containers

---

## Quick start

### 1. Prerequisites

- Docker (for the database)
- Ruby 4.0.5 (`rbenv` or `rvm`)
- Bundler

### 2. Clone and install

```bash
git clone <repo-url>
cd simple-drive
bundle install
```

### 3. Configure environment

```bash
cp .env.example .env
```

Open `.env` and fill in the required values:

```bash
# Generate a secure JWT secret
openssl rand -hex 32
```

```env
JWT_SECRET_KEY=<paste output here>
JWT_ALGORITHM=HS256
TOKEN_EXPIRY_HOURS=24

DATABASE_URL=postgres://postgres:password@localhost:5433/simple_drive_development

STORAGE_BACKEND=local          # local | database | aws | ftp
LOCAL_STORAGE_PATH=storage/blobs
```

### 4. Start the database

```bash
docker compose up -d db
```

### 5. Set up the database

```bash
bin/rails db:create db:schema:load
```

### 6. Start the server

```bash
bin/rails server
```

The API is available at `http://localhost:3000`.

---

## API usage

### Register

```bash
curl -X POST http://localhost:3000/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{"user": {"username": "alice", "password": "securepass"}}'
```

### Login

```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"user": {"username": "alice", "password": "securepass"}}'
```

Response:
```json
{ "token": "<jwt>" }
```

Use this token in the `Authorization` header for all subsequent requests.

### Upload a blob

Data must be Base64-encoded before sending.

```bash
# Encode your file
DATA=$(base64 < myfile.txt)

curl -X POST http://localhost:3000/api/v1/blobs \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d "{\"id\": \"myfile.txt\", \"data\": \"$DATA\"}"
```

Response (`201 Created`):
```json
{
  "id": "myfile.txt",
  "data": "<base64>",
  "size": "1024",
  "created_at": "2026-06-29T10:00:00Z"
}
```

### Retrieve a blob

```bash
curl http://localhost:3000/api/v1/blobs/myfile.txt \
  -H "Authorization: Bearer <token>"
```

The `data` field in the response is Base64-encoded. Decode it to get the original file:

```bash
curl ... | jq -r '.data' | base64 --decode > restored.txt
```

---

## Storage backends

Switch backends by setting `STORAGE_BACKEND` in `.env`. No code changes required.

| Value | Stores data in | Requires |
|---|---|---|
| `local` | Local filesystem (`LOCAL_STORAGE_PATH`) | Nothing extra |
| `database` | `blob_data_entries` table in Postgres | Nothing extra |
| `aws` | AWS S3 bucket | `AWS_*` env vars |
| `ftp` | FTP server | `FTP_*` env vars, `docker compose up ftp` |

---

## Running tests

The test suite uses the `database` storage backend so all data stays inside the test DB transaction and is automatically cleaned up between tests.

### 1. Configure the test environment

```bash
cp .env.example .env.test
```

Edit `.env.test` — the key differences from development:

```env
DATABASE_URL=postgres://postgres:password@localhost:5433/simple_drive_test
STORAGE_BACKEND=database
JWT_SECRET_KEY=any-string-works-here-its-just-for-tests
```

### 2. Create the test database

```bash
RAILS_ENV=test bin/rails db:create db:schema:load
```

### 3. Run the suite

```bash
bin/rails test                                          # all tests
bin/rails test test/models/                            # model tests only
bin/rails test test/controllers/                       # controller tests only
bin/rails test test/controllers/blobs_controller_test.rb:36  # single test by line
```

---

## Project structure

```
app/
  controllers/api/v1/
    auth_controller.rb      # POST /auth/login
    users_controller.rb     # POST /users
    blobs_controller.rb     # POST & GET /blobs
  models/
    user.rb                 # has_secure_password, username uniqueness
    blob.rb                 # metadata record (id, key, byte_size, storage_backend)
    blob_data_entry.rb      # binary data rows (database backend only)
  services/
    storage/                # BaseStorage + adapters (local, database, aws, ftp)
    blobs/decode_payload.rb # Base64 → binary, raises on invalid input
    aws/                    # S3 client + presigned URL signer

lib/
  json_web_token.rb         # encode / decode JWT

config/
  initializers/
    app_config.rb           # reads all ENV vars in one place
    storage.rb              # initialises STORAGE_BACKEND constant at boot
```