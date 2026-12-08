# FormFlow — Dockerized Three-Tier Application with CI/CD

![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED)
![Azure](https://img.shields.io/badge/Azure-Cloud_Infrastructure-0078D4)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1)
![Python](https://img.shields.io/badge/Python-Flask-3776AB)

## Project Overview

FormFlow is a containerized three-tier form collection application developed as part of a Cloud and DevOps capstone project.

The project demonstrates how modern applications can be containerized, deployed to cloud infrastructure, versioned, updated and rolled back through a controlled release management process.

The application allows users to submit messages and retrieve previously stored submissions through a web interface.

**Live demonstration:** http://52.188.0.217

**GitHub repository:** https://github.com/suburbvn/Formflow-Project

## Project Objectives

- Implement a functional three-tier application architecture.
- Containerize the frontend and backend independently.
- Orchestrate application services using Docker Compose.
- Publish versioned container images to Docker Hub.
- Deploy the application to a Microsoft Azure Linux virtual machine.
- Implement CI/CD automation using GitHub Actions.
- Maintain traceability between application releases and source code.
- Demonstrate rapid rollback to a previous application version.
- Preserve database records during application updates and rollbacks.
- Protect sensitive credentials through environment variables and GitHub Secrets.

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript |
| Web server | Nginx |
| Backend | Python, Flask, Gunicorn |
| Database | PostgreSQL 16 |
| Database interface | SQLAlchemy |
| Containerization | Docker |
| Orchestration | Docker Compose |
| Container registry | Docker Hub |
| Version control | Git and GitHub |
| CI/CD | GitHub Actions |
| Cloud provider | Microsoft Azure |
| Operating system | Ubuntu 24.04 LTS |
| Cloud authentication | Microsoft Entra ID and OIDC |
| Deployment automation | Bash and SSH |

## System Architecture

FormFlow follows a three-tier architecture consisting of independently containerized presentation, application and data layers.

```mermaid
flowchart TD
    U[User Browser] -->|HTTP Port 80| F

    subgraph AzureVM[Azure Linux Virtual Machine]
        F[Nginx Frontend]
        B[Flask Backend]
        D[PostgreSQL Database]
        V[(Persistent Docker Volume)]

        F -->|API Requests - Port 5000| B
        B -->|Database Queries - Port 5432| D
        D --> V
    end
```

### Presentation Tier

The frontend provides the user interface for submitting and viewing messages. Nginx serves the static application files and forwards API requests to the backend.

### Application Tier

The Flask backend processes requests, validates submitted information, communicates with the database and provides application health and version information.

### Data Tier

PostgreSQL stores application submissions. A named Docker volume preserves database records independently of frontend and backend container replacement.

Only the frontend publishes a port on the virtual machine. The backend and database communicate through the internal Docker network.

## Azure Infrastructure

| Resource | Configuration |
|---|---|
| Resource group | formflow-rg |
| Virtual machine | formflow-vm |
| Region | East US |
| VM size | Standard_D2as_v4 |
| Virtual CPUs | 2 |
| Memory | 8 GB |
| Operating system | Ubuntu 24.04 LTS |
| Virtual network | formflow-vnet-eastus |
| Network security group | formflow-nsg-eastus |
| Application port | TCP 80 |
| Administration | Restricted SSH access |

The East US region was selected after subscription-specific VM availability restrictions prevented deployment in South Africa North.

## Repository Structure

```text
Formflow-Project/
├── .github/
│   └── workflows/
│       └── deploy.yml
├── backend/
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
├── frontend/
│   ├── index.html
│   ├── nginx.conf
│   └── Dockerfile
├── scripts/
│   ├── deploy.sh
│   └── rollback.sh
├── docs/
├── .env.example
├── .gitattributes
├── .gitignore
├── docker-compose.yml
├── docker-compose.prod.yml
└── README.md
```

## Local Installation

### Prerequisites

- Git
- Docker Desktop or Docker Engine
- Docker Compose
- A terminal or PowerShell

### Clone the repository

```bash
git clone https://github.com/suburbvn/Formflow-Project.git
cd Formflow-Project
```

### Configure environment variables

On Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

On Linux:

```bash
cp .env.example .env
```

Edit the `.env` file and configure a suitable database password and application version.

```env
DB_PASSWORD=replace_with_a_secure_password
APP_VERSION=local-dev
```

Use a URL-safe database password compatible with the database connection string.

### Build and start the application

```bash
docker compose up -d --build
```

### Verify running containers

```bash
docker compose ps
```

Open the application at:

http://localhost

### Stop the application

```bash
docker compose down
```

Do not use `docker compose down -v` unless permanent deletion of the local database volume is intended.

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | /api/health | Application and database health |
| GET | /api/version | Current application version |
| GET | /api/submissions | Retrieve recent submissions |
| POST | /api/submissions | Create a new submission |

## Docker Hub Images

The frontend and backend are published independently.

- https://hub.docker.com/r/suburbvn/formflow-frontend
- https://hub.docker.com/r/suburbvn/formflow-backend

Production deployments use explicit version tags rather than the `latest` tag.

## CI/CD Pipeline

GitHub Actions automates the build, publication and deployment of application releases.

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[Manual Release Trigger]
    C --> D[Validate Release]
    D --> E[Build Docker Images]
    E --> F[Push Versioned Images to Docker Hub]
    F --> G[Azure OIDC Authentication]
    G --> H[Temporary SSH Access]
    H --> I[Deploy to Azure VM]
    I --> J[Application Verification]
    J --> K[Remove Temporary SSH Rule]
```

The pipeline supports controlled releases, source commit traceability, duplicate release tag checks and temporary SSH access for deployment.

Production deployment is initiated through the GitHub Actions workflow using an explicit release version.

## Release Management

| Version | Description |
|---|---|
| v1.0.0 | Initial production deployment |
| v1.0.1 | Stable release used as the rollback baseline |
| v1.1.0 | Updated frontend design and improved user interface |

An additional commit-SHA-based release was deployed during the initial CI/CD implementation.

Versioned container images allow previous releases to be retrieved without rebuilding the application.

Release tags must not be overwritten.

## Rollback Procedure

The rollback script restores a specified previous application release using existing versioned container images.

From the production virtual machine:

```bash
cd ~/formflow
bash scripts/rollback.sh v1.0.1
```

To restore the version recorded in the previous-version file:

```bash
bash scripts/rollback.sh
```

### Verify the rollback

```bash
docker compose -f docker-compose.prod.yml ps
curl -fsS http://localhost/api/version
curl -fsS http://localhost/api/health
```

Review the deployment history:

```bash
cat deployment-history.log
```

### Recorded Rollback Test

| Test | Result |
|---|---|
| Version before rollback | v1.1.0 |
| Restored version | v1.0.1 |
| Measured script execution time | 9.771 seconds |
| Previous interface restored | Passed |
| Existing database records retained | Passed |
| Records created during v1.1.0 retained | Passed |
| New submissions after rollback | Passed |

The measured execution time represents the rollback command duration, not independently measured service downtime.

## Database Persistence

The PostgreSQL database uses a named Docker volume mounted at:

```text
/var/lib/postgresql/data
```

During the tested application upgrade and rollback, the database container and persistent volume were retained.

This allowed submissions created before and during the upgrade to remain accessible after the previous application version was restored.

## Security Measures

- Database credentials are stored in environment variables.
- The `.env` file is excluded from Git tracking.
- GitHub Secrets protect deployment credentials.
- Azure OIDC provides federated cloud authentication.
- SSH key authentication is used for server access.
- CI/CD runner SSH access is granted temporarily.
- Backend and database ports are not published externally.
- Production deployments use explicit container image versions.

## Troubleshooting and Incident Management

Challenges encountered during implementation included:

- Azure VM availability restrictions.
- Azure OIDC federated credential mismatch.
- SSH private key authentication failures.
- GitHub Actions YAML configuration errors.

The project incident report documents the symptoms, investigation, corrective actions and lessons learned.

See `docs/INCIDENT-REPORT.md`.

## Known Limitations

- The application runs on a single virtual machine.
- The public demonstration uses HTTP rather than HTTPS.
- The submissions list is publicly accessible.
- Application container replacement may cause brief service interruptions.
- Application rollback assumes database schema compatibility.
- Persistent Docker storage is not a substitute for a separate backup and recovery solution.

Only fictional information should be submitted to the demonstration application.

## Conclusion

FormFlow demonstrates the practical implementation of containerization, cloud infrastructure, CI/CD automation, release management and application rollback.

The project successfully restored an earlier application version in a measured 9.771 seconds while preserving existing database submissions.
