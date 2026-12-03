# FormFlow Starter

A beginner-friendly three-tier application for the Cloud & DevOps capstone.

## Components
- Frontend: HTML/CSS/JavaScript served by Nginx, reverse-proxying `/api/` to the backend.
- Backend: Flask API (Python).
- Database: PostgreSQL with a persistent named Docker volume.

## Quick start (Windows PowerShell + Docker Desktop)
1. Install and start Docker Desktop.
2. Open PowerShell in this project folder.
3. Run `Copy-Item .env.example .env`.
4. Open `.env` and replace the sample `DB_PASSWORD` with a strong unique password.
5. Run `docker compose up -d --build`.
6. Open http://localhost in a browser.
7. Run `docker compose ps` to see the three containers.
8. Run `docker compose logs backend` to troubleshoot backend errors.
9. Run `docker compose down` to stop containers (data volume is retained).

If port 80 is already in use, change `80:80` to `8080:80` for local development, then browse to http://localhost:8080. For the final capstone VM deployment, restore port 80.

## API
- `GET /api/health` checks the backend and database.
- `GET /api/version` returns the configured application version.
- `GET /api/submissions` lists up to 50 recent submissions.
- `POST /api/submissions` accepts JSON `{ "name": "...", "email": "...", "message": "..." }`.

## Important security notes
This is a **demo application**, not a production-ready customer data service. The submissions list is public and there is no authentication. Use **fictional test data only**, never real customer/driver records. Do not commit `.env` or secrets. Before exposing a real service to the public, add authentication/authorization, HTTPS, rate limiting, and a proper migration strategy.

## Next capstone stages
After verifying the app locally, add immutable Docker Hub image tags, a deployment Compose file using those images, a GitHub Actions CI/CD workflow, a Linux VM, and a tested rollback procedure. This starter does not yet implement the full CI/CD requirement.
