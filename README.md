# StartTech Application

A full-stack task management application built with a React and TypeScript frontend and a Go REST API backend. The project includes Docker packaging, Kubernetes deployment manifests, and GitHub Actions workflows for automated testing, security scanning, and AWS deployment.

**Application repository:** https://github.com/Chumzine/starttech-application
**Infrastructure repository:** https://github.com/Chumzine/starttech-infra

## Architecture

The application is designed to run on AWS using the infrastructure defined in the companion repository.

```text
                         Users
                           |
                           v
                    Amazon CloudFront
                      /          \
                     /            \
              Frontend assets    /api/*
                   |                |
                   v                v
              Private S3       Application
                bucket        Load Balancer
                                   |
                                   v
                             Amazon EKS
                             Kubernetes
                                   |
                                   v
                             Go REST API
                              /       \
                             v         v
                         MongoDB    Redis
                                  (optional)
```

- **Frontend:** React, TypeScript, Vite and Tailwind CSS.
- **Backend:** Go, Gin, MongoDB and JWT-based authentication.
- **Caching:** Redis, configurable and disabled by default.
- **Containerisation:** Docker.
- **Orchestration:** Kubernetes on Amazon EKS.
- **Container registry:** Amazon ECR.
- **Frontend hosting:** Private Amazon S3 bucket served through CloudFront.
- **Automation:** GitHub Actions with AWS OpenID Connect (OIDC).

The AWS infrastructure must be provisioned from the `starttech-infra` repository before the cloud deployment workflows can complete successfully.

## Repository Structure

```text
starttech-application/
├── .github/
│   └── workflows/
│       ├── frontend-ci-cd.yml
│       └── backend-ci-cd.yml
├── backend/
│   ├── cmd/
│   │   └── api/
│   │       └── main.go
│   ├── docs/                 # Swagger API documentation
│   ├── internal/
│   │   ├── auth/
│   │   ├── cache/
│   │   ├── config/
│   │   ├── database/
│   │   ├── handlers/
│   │   ├── logger/
│   │   ├── middleware/
│   │   ├── models/
│   │   ├── routes/
│   │   └── utils/
│   ├── .env.example
│   ├── Dockerfile
│   ├── Makefile
│   ├── go.mod
│   └── go.sum
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── assets/
│   │   ├── components/
│   │   ├── context/
│   │   ├── hooks/
│   │   ├── lib/
│   │   ├── routes/
│   │   └── types/
│   ├── .env.example
│   ├── package.json
│   └── vite.config.ts
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   └── secret.yaml.example
├── scripts/
│   ├── deploy-backend.sh
│   ├── deploy-frontend.sh
│   ├── health-check.sh
│   └── rollback.sh
└── README.md
```

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | React 19, TypeScript |
| Build tool | Vite |
| Styling | Tailwind CSS 4 |
| Routing | TanStack Router |
| Server state | TanStack Query |
| HTTP client | Axios |
| Forms and validation | React Hook Form, Zod |
| Backend | Go 1.25.1, Gin |
| Database | MongoDB |
| Authentication | JWT |
| Optional cache | Redis |
| API documentation | Swagger |
| Containerisation | Docker |
| Orchestration | Kubernetes |
| CI/CD | GitHub Actions |
| AWS services | EKS, ECR, S3, CloudFront, ALB |

## Application Features

The backend exposes endpoints for:

- User registration and authentication.
- Login, logout and username availability checks.
- Creating, retrieving, updating and deleting tasks.
- Retrieving and updating the authenticated user's profile.
- Changing passwords and deleting user accounts.
- Health checks and API documentation.

Protected task and user routes require authentication.

## Prerequisites

Install the following tools for local development:

- Go 1.25.1 or a compatible version.
- Node.js 22 or later.
- npm.
- Git.
- MongoDB, either locally or through a hosted MongoDB service.
- Docker, when running container-based or integration tests.

For cloud deployment, an AWS account and the infrastructure provisioned by the companion repository are also required.

## Local Development

### 1. Clone the repository

```bash
git clone https://github.com/Chumzine/starttech-application.git
cd starttech-application
```

### 2. Configure the backend

```bash
cd backend
cp .env.example .env
```

Edit `backend/.env` and provide the required application settings.

At minimum, configure:

```env
PORT=8080
MONGO_URI=your_mongodb_connection_string
DB_NAME=much_todo_db
JWT_SECRET_KEY=replace_with_a_strong_random_secret
JWT_EXPIRATION_HOURS=72

ALLOWED_ORIGINS=http://localhost:5173
COOKIE_DOMAINS=localhost
SECURE_COOKIE=false

ENABLE_CACHE=false
LOG_LEVEL=INFO
LOG_FORMAT=json
```

Use your actual MongoDB connection string and a strong, unique JWT secret. Do not use example credentials in a real deployment.

Install Go dependencies and start the API:

```bash
go mod download
go run ./cmd/api
```

The backend listens on port `8080` by default.

### 3. Configure the frontend

Open a second terminal:

```bash
cd frontend
cp .env.example .env
```

For local development without a reverse proxy, set the API base URL in `frontend/.env`:

```env
VITE_API_BASE_URL=http://localhost:8080/api/v1
```

Install dependencies and start the development server:

```bash
npm ci
npm run dev
```

Open the local Vite URL displayed in the terminal, normally:

```text
http://localhost:5173
```

Ensure the backend's `ALLOWED_ORIGINS` includes the frontend origin.

### 4. Run tests and quality checks

Backend unit tests:

```bash
cd backend
go test ./...
```

Backend integration tests (requires Docker Desktop or another working Docker environment; Testcontainers starts MongoDB and Redis containers):

```bash
INTEGRATION=true go test -tags=integration ./...
```

Frontend lint:

```bash
cd frontend
npm run lint
```

Frontend production build:

```bash
npm run build
```

Frontend dependency audit:

```bash
npm audit
```

## Backend API

The backend exposes a health endpoint:

```text
GET /health
```

Versioned application endpoints use the `/api/v1` prefix.

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/api/v1/auth/register` | Register a user |
| POST | `/api/v1/auth/login` | Authenticate a user |
| POST | `/api/v1/auth/logout` | Log out |
| GET | `/api/v1/auth/username-check/:username` | Check username availability |
| POST | `/api/v1/tasks` | Create a task |
| GET | `/api/v1/tasks` | List tasks |
| GET | `/api/v1/tasks/:id` | Retrieve a task |
| PUT | `/api/v1/tasks/:id` | Update a task |
| DELETE | `/api/v1/tasks/:id` | Delete a task |
| GET | `/api/v1/users/me` | Retrieve current user |
| PUT | `/api/v1/users/me` | Update current user |
| PUT | `/api/v1/users/me/password` | Change password |
| DELETE | `/api/v1/users/me` | Delete current user |

Interactive API documentation is available at:

```text
http://localhost:8080/swagger/index.html
```

## Configuration Reference

The backend reads configuration from environment variables or a local `.env` file.

| Variable | Purpose |
|---|---|
| `PORT` | HTTP server port; defaults to `8080` |
| `MONGO_URI` | MongoDB connection string |
| `DB_NAME` | MongoDB database name |
| `JWT_SECRET_KEY` | Secret used to sign authentication tokens |
| `JWT_EXPIRATION_HOURS` | JWT lifetime in hours |
| `ALLOWED_ORIGINS` | Comma-separated allowed frontend origins |
| `COOKIE_DOMAINS` | Comma-separated cookie domains |
| `SECURE_COOKIE` | Enables secure cookies over HTTPS |
| `ENABLE_CACHE` | Enables or disables Redis caching |
| `REDIS_HOST` | Redis address, including port, when caching is enabled |
| `REDIS_ADDR` | Legacy Redis address configuration |
| `REDIS_PASSWORD` | Redis authentication password |
| `LOG_LEVEL` | Logging verbosity |
| `LOG_FORMAT` | `json` or `text` logging format |
| `REDIS_TLS_ENABLED` | Enables TLS for Redis connections when set to `true` |

Redis caching is disabled by default. When enabled, configure a reachable Redis endpoint. The `REDIS_HOST` value should include the port, for example `redis.example.internal:6379`.

## Docker

The backend Dockerfile uses a multi-stage build:

1. Builds the Go API binary using the Go Alpine image.
2. Copies the compiled binary and CA certificates into a smaller Alpine runtime image.
3. Exposes port `8080`.

Build the backend image from the repository root:

```bash
docker build -t starttech-backend-api:local ./backend
```

Run it with the required environment variables supplied securely:

```bash
docker run --rm -p 8080:8080 \
  -e PORT=8080 \
  -e MONGO_URI="your_mongodb_connection_string" \
  -e DB_NAME="much_todo_db" \
  -e JWT_SECRET_KEY="your_strong_secret" \
  starttech-backend-api:local
```

## Kubernetes Deployment

Kubernetes manifests are stored in `k8s/`.

| Manifest | Purpose |
|---|---|
| No namespace manifest | The backend deployment uses the existing `default` namespace. |
| `deployment.yaml` | Runs two backend replicas |
| `service.yaml` | Exposes the API through NodePort `30080` |
| `configmap.yaml` | Supplies non-sensitive backend configuration |
| `secret.yaml.example` | Template for sensitive backend configuration |

The backend Deployment uses a rolling update strategy:

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1
    maxUnavailable: 0
```

It also defines readiness and liveness probes using `/health`, resource requests and limits, and environment variables supplied through Kubernetes ConfigMaps and Secrets.

The service maps NodePort `30080` to container port `8080`. The infrastructure repository configures the Application Load Balancer to forward traffic to this NodePort.

Do not commit populated Kubernetes Secrets. The example file is a template only.

## CI/CD Pipelines

GitHub Actions workflows are stored in `.github/workflows/`.

### Frontend CI/CD

Workflow: `frontend-ci-cd.yml`

The frontend workflow:

1. Installs dependencies using `npm ci`.
2. Audits dependencies using `npm audit`.
3. Runs ESLint.
4. Builds the production frontend.
5. Authenticates to AWS through GitHub OIDC.
6. Syncs the build output to the private S3 bucket.
7. Invalidates the CloudFront distribution cache.

The deployment steps run only on the `main` branch after deployment has been enabled and the required AWS resources and repository variables have been configured.

### Backend CI/CD

Workflow: `backend-ci-cd.yml`

The backend workflow:

1. Checks out the repository.
2. Sets up Go 1.25.1.
3. Runs `go test ./...`.
4. Builds the backend Docker image.
5. Scans the image for HIGH and CRITICAL vulnerabilities using Trivy.
6. Pushes the image to Amazon ECR.
7. Configures Kubernetes access to the EKS cluster.
8. Applies the Kubernetes ConfigMap, Secret, Service and Deployment.
9. Updates the image reference in `k8s/deployment.yaml` to use the SHA-tagged ECR image.
10. Applies the updated manifest and waits for the Deployment rollout to complete.

Backend deployment is gated by the GitHub repository variable `ENABLE_DEPLOYMENT` being set to `true`.

### GitHub Actions Configuration

Configure the following in the application repository under **Settings → Secrets and variables → Actions**.

**Repository secrets**

| Secret | Purpose |
|---|---|
| `AWS_ROLE_TO_ASSUME` | IAM role ARN assumed through GitHub OIDC |
| `MONGO_URI` | MongoDB connection string |
| `JWT_SECRET_KEY` | Strong JWT signing secret |

**Repository variables**

| Variable | Purpose |
|---|---|
| `ENABLE_DEPLOYMENT` | Enables or disables deployment jobs |
| `FRONTEND_BUCKET_NAME` | S3 bucket used for frontend assets |
| `CLOUDFRONT_DISTRIBUTION_ID` | CloudFront distribution to invalidate |

The AWS IAM role must trust the application's GitHub OIDC identity and have the permissions required for the relevant deployment operations. The EKS cluster must also authorize the deployment role for Kubernetes access.

Do not store AWS access keys in GitHub Actions secrets. Use OIDC authentication.

## Deployment Configuration

The application deployment depends on the AWS infrastructure provisioned in the companion `starttech-infra` repository.

For initial setup or redeployment, ensure the following prerequisites are met:

1. Provision the required AWS infrastructure using the `starttech-infra` repository.
2. Confirm that the EKS cluster, managed node group, ECR repository, frontend S3 bucket, ALB and CloudFront distribution are available.
3. Configure the required EKS access for the GitHub Actions IAM role.
4. Configure the required GitHub repository secrets and variables.
5. Provide a reachable MongoDB service and configure a valid `MONGO_URI`.
6. Configure a strong `JWT_SECRET_KEY`.
7. Verify that the backend image can be built, scanned and pushed to ECR.
8. Set the `ENABLE_DEPLOYMENT` repository variable to `true` when backend deployment is ready to proceed.

The infrastructure repository does not provision MongoDB. A reachable MongoDB instance must therefore be supplied separately.

These prerequisites must be satisfied before the corresponding deployment workflows are run.

## Deployment and Operations Scripts

The `scripts/` directory contains helper scripts:

| Script | Purpose |
|---|---|
| `deploy-backend.sh` | Builds and pushes the backend image to ECR |
| `deploy-frontend.sh` | Builds the frontend, syncs it to S3 and invalidates CloudFront |
| `health-check.sh` | Checks a configured backend health URL |
| `rollback.sh` | Rolls back the Kubernetes backend Deployment |

These scripts require the relevant AWS credentials, environment variables and/or Kubernetes access. The deployment script should only be run after the corresponding AWS infrastructure has been provisioned. It assumes that the `default` Kubernetes namespace and the `backend-secrets` Kubernetes Secret have already been created. These prerequisites must be in place before running the script.

## Security

- Keep `.env` files and application secrets out of version control.
- Use strong, unique JWT signing secrets.
- Use HTTPS and secure cookies in production.
- Keep the frontend S3 bucket private and serve it through CloudFront.
- Use GitHub OIDC rather than long-lived AWS credentials in CI/CD.
- Store production credentials in GitHub Actions secrets or an appropriate secret-management service.
- Do not commit populated Kubernetes Secret manifests.
- Review IAM policies and network access before enabling deployment.

## Related Repository

The Terraform infrastructure, networking, EKS, ECR, S3, ElastiCache, ALB and CloudFront resources are defined separately:

[StartTech Infrastructure Repository](https://github.com/Chumzine/starttech-infra)

## Project Status

The StartTech application has been successfully deployed to AWS using GitHub Actions.

The backend is containerised and deployed to Amazon EKS, with images stored in Amazon ECR. The frontend is built and hosted in a private Amazon S3 bucket and delivered through Amazon CloudFront.

The following deployment milestones have been completed:

- Backend CI/CD workflow executed successfully.
- Frontend CI/CD workflow executed successfully.
- Backend authentication tested successfully.
- Frontend accessible through the CloudFront distribution.
- MongoDB connectivity verified through successful authentication.

Initial application testing is complete. Further functional testing of task-management operations remains ongoing.

The application uses the AWS infrastructure provisioned in the companion `starttech-infra` repository.