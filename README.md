# NGINX DevOps Internship Assessment

**Candidate:** Kolawole Moses Akintayo\
**Department:** DevOps\
**Submission Date:** 23 December 2026

[![NGINX DevOps
CI/CD](https://github.com/Kholly-tech/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/Kholly-tech/devops-intern-final/actions/workflows/ci.yml)

------------------------------------------------------------------------

## 1. Project Overview

This project demonstrates an end-to-end DevOps workflow for a
containerised NGINX web application.

It covers source control, Linux automation, Docker image creation,
automated CI/CD using GitHub Actions, container orchestration using
Nomad and Consul, and centralised log aggregation using Promtail, Loki
and Grafana.

The objective is to demonstrate how application source code moves
through automated validation, image building, testing, registry
publishing, deployment and monitoring.

## 2. Architecture

``` mermaid
flowchart LR
    A[Git Repository] --> B[GitHub Actions CI/CD]
    B --> C[GitHub Container Registry]
    C --> D[Nomad]
    D <--> E[Consul Health Checks]
    D --> F[NGINX Container]
    F --> G[Docker JSON Logs]
    G --> H[Promtail]
    H --> I[Loki]
    I --> J[Grafana Explore]
```

### Workflow

1.  Application source code is maintained in GitHub.
2.  GitHub Actions runs linting, image building and container tests.
3.  A successful push to `main` publishes the tested image to GHCR.
4.  Nomad schedules the NGINX container.
5.  Consul monitors application health through HTTP checks.
6.  Promtail collects Docker container logs.
7.  Loki stores and indexes the logs.
8.  Grafana provides an interface for querying and inspecting logs.

## 3. Repository Structure

``` text
devops-intern-final/
├── README.md
├── .gitignore
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
├── scripts/
│   ├── sysinfo.sh
│   └── healthcheck.sh
├── .github/
│   └── workflows/
│       └── ci.yml
├── nomad/
│   └── nginx-app.nomad.hcl
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   ├── grafana-datasources.yaml
│   └── loki_setup.md
└── docs/
    └── screenshots/
```

## 4. Prerequisites

The project was developed and tested on Ubuntu Linux.

  Tool             Tested version
  ---------------- ------------------------------------
  Ubuntu Linux     24.04 environment
  Docker Engine    27.5.1
  Docker Compose   1.29.2
  Git              2.43.0
  GitHub CLI       2.45.0
  ShellCheck       0.9.0
  Consul           2.1.1
  Nomad            Compatible local development agent
  curl             Required
  jq               Required

Docker must be installed and running. Nomad and Consul are needed for
the orchestration section. GitHub CLI is useful for managing the
repository and pull requests.

## 5. Quick Start

Clone the repository:

``` bash
git clone https://github.com/Kholly-tech/devops-intern-final.git
cd devops-intern-final
```

Build the Docker image:

``` bash
docker build --build-arg BUILD_SHA=local -t devops-intern-nginx:local ./app
```

Start the application:

``` bash
docker run -d --name devops-assessment-nginx -p 8081:8080 devops-intern-nginx:local
```

Check the health endpoint:

``` bash
curl -i http://localhost:8081/healthz
```

Expected response:

``` text
HTTP/1.1 200 OK

healthy
```

View the application:

``` bash
curl http://localhost:8081/
```

Remove the application container when finished:

``` bash
docker rm -f devops-assessment-nginx
```

Port 8081 is used on the host to avoid conflicts with existing services.
The application listens on port 8080 inside the container.

------------------------------------------------------------------------

# 6. Assessment Implementation

## Task 1 --- Git and Source Control

The project uses Git for version control and a feature-branch workflow.

**Repository:** https://github.com/Kholly-tech/devops-intern-final\
**Feature branch:** `feature/project-foundation`\
**Final release tag:** `v1.0.0`

Git practices include:

-   Feature branch development.
-   Incremental commits.
-   Conventional commit messages.
-   Remote repository hosted on GitHub.
-   Pull request review before merging into `main`.
-   Version tagging for the final release.

Example commit messages:

``` text
feat: add containerised nginx application
ci: add lint build test and GHCR publishing pipeline
feat: add nomad nginx deployment with consul health checks
docs: complete DevOps assessment documentation
```

## Task 2 --- Linux Automation Scripts

Two Bash scripts were implemented in the `scripts/` directory.

### A. System Information Script

**File:** `scripts/sysinfo.sh`

The script collects and displays:

-   Current logged-in user.
-   Effective user ID.
-   Hostname.
-   Linux kernel version.
-   Current date and time in ISO format.
-   Disk usage.
-   Memory usage.
-   Docker daemon availability.

Run:

``` bash
chmod +x scripts/sysinfo.sh
./scripts/sysinfo.sh
```

Example observed environment:

``` text
Current user: kholly
Effective UID: 1000
Hostname: kolvex-ltd
Kernel release: 6.14.0-27-generic
Docker daemon: RUNNING
```

The script uses strict Bash settings:

``` bash
set -euo pipefail
```

### B. Application Health Check Script

**File:** `scripts/healthcheck.sh`

The health-check script accepts a URL as its first argument. If no URL
is provided, it defaults to `http://localhost:8080`.

Run:

``` bash
./scripts/healthcheck.sh http://localhost:8081/healthz
```

Expected output:

``` text
Checking application health: http://localhost:8081/healthz
SUCCESS: Application is healthy (HTTP 200)
```

The script:

-   Sends an HTTP request using curl.
-   Checks the returned HTTP status code.
-   Returns exit code 0 for HTTP 200.
-   Returns a non-zero exit code when the application is unavailable or
    returns an unexpected status.

### C. Script Validation

Run ShellCheck:

``` bash
shellcheck scripts/sysinfo.sh scripts/healthcheck.sh
```

Validate Bash syntax:

``` bash
bash -n scripts/sysinfo.sh scripts/healthcheck.sh
```

Both scripts passed local ShellCheck and Bash syntax validation.

## Task 3 --- Docker Containerisation

The application is containerised using NGINX.

**Files:**

-   `app/Dockerfile`
-   `app/nginx.conf`
-   `app/index.html`

The Docker image uses the pinned base image `nginx:1.27-alpine`.

The container includes:

-   Custom NGINX configuration.
-   Application homepage.
-   Port 8080.
-   Non-root execution using the NGINX user.
-   Docker HEALTHCHECK instruction.
-   `/healthz` endpoint.
-   Build identifier supplied through the `BUILD_SHA` build argument.

### Build the image

``` bash
docker build \
  --build-arg BUILD_SHA=local \
  -t devops-intern-nginx:local \
  ./app
```

### Run the container

``` bash
docker run -d \
  --name devops-assessment-nginx \
  -p 8081:8080 \
  devops-intern-nginx:local
```

### Verify application health

``` bash
curl -i http://localhost:8081/healthz
```

### Check container health

``` bash
docker inspect \
  --format='{{.State.Health.Status}}' \
  devops-assessment-nginx
```

Expected result:

``` text
healthy
```

### Verify non-root execution

``` bash
docker exec devops-assessment-nginx id
```

Observed result:

``` text
uid=101(nginx) gid=101(nginx)
```

### Check image size

``` bash
docker image inspect devops-intern-nginx:local \
  --format='{{.Size}}'
```

The tested image was approximately 48.2 MB, meeting the assessment
requirement of less than 60 MB.

## Task 4 --- GitHub Actions CI/CD Pipeline

**Workflow file:** `.github/workflows/ci.yml`

The project uses GitHub Actions to automate validation, building,
testing and publishing.

### Pipeline stages

**1. Lint**

-   Runs ShellCheck against the Bash scripts.
-   Runs Hadolint against the Dockerfile.

**2. Build**

-   Builds the NGINX Docker image.
-   Supplies the Git commit SHA as the build identifier.
-   Saves the built image as a workflow artifact.

**3. Test**

-   Downloads the image built by the previous stage.
-   Starts the NGINX container.
-   Waits for application readiness.
-   Runs the health-check script.
-   Verifies the build identifier.
-   Inspects the container health status.

**4. Publish**

-   Runs only for pushes to `main`.
-   Authenticates to GitHub Container Registry using `GITHUB_TOKEN`.
-   Publishes the tested image with two tags: the Git commit SHA and
    `latest`.

**Registry:** `ghcr.io/kholly-tech/devops-intern-final`

The workflow uses restricted GitHub Actions permissions. Package-write
permission is granted only to the publishing job.

The pipeline was successfully executed on the feature branch, with
publishing correctly skipped because the branch was not `main`.

## Task 5 --- Nomad and Consul Orchestration

**Nomad job specification:** `nomad/nginx-app.nomad.hcl`

The application is deployed using a Nomad service job.

### Deployment configuration

  Setting             Value
  ------------------- ------------
  Job type            service
  Task group count    1
  Task driver         Docker
  Container port      8080
  CPU allocation      100 MHz
  Memory allocation   64 MB
  Health check        HTTP
  Health endpoint     `/healthz`
  Check interval      10 seconds
  Check timeout       2 seconds

### Deployment features

-   Parameterised Docker image tag.
-   Dynamic HTTP port allocation.
-   Consul service registration.
-   HTTP health monitoring.
-   Restart policy.
-   Rescheduling policy.
-   Deployment rollback using `auto_revert`.

### Prepare a local image

For local testing, build and tag the image with the name expected by the
Nomad job:

``` bash
docker build \
  --build-arg BUILD_SHA=local \
  -t devops-intern-nginx:local \
  ./app

docker tag devops-intern-nginx:local \
  ghcr.io/kholly-tech/devops-intern-final:local
```

### Start local development agents

Start Consul in a separate terminal if it is not already running:

``` bash
consul agent -dev -client=127.0.0.1
```

Start Nomad in another terminal:

``` bash
nomad agent -dev -bind=127.0.0.1
```

### Validate, plan and deploy

``` bash
nomad job validate \
  -var="image_tag=local" \
  nomad/nginx-app.nomad.hcl

nomad job plan \
  -var="image_tag=local" \
  nomad/nginx-app.nomad.hcl

nomad job run \
  -var="image_tag=local" \
  nomad/nginx-app.nomad.hcl
```

### Check deployment status

``` bash
nomad job status nginx-app
```

Inspect an allocation:

``` bash
nomad alloc status <allocation-id>
```

### Verify Consul health

``` bash
curl -s \
  "http://127.0.0.1:8500/v1/health/service/nginx-app?passing=true" \
  | jq
```

The local deployment was verified with one healthy allocation and a
passing NGINX HTTP health check.

## Task 6 --- Log Aggregation and Monitoring

The monitoring stack uses:

-   Promtail 3.5.0.
-   Loki 3.5.0.
-   Grafana 11.5.2.

Configuration files are located in `monitoring/`.

### Start monitoring services

From the project root:

``` bash
docker-compose -f monitoring/docker-compose.yaml up -d
```

### Check service status

``` bash
docker-compose -f monitoring/docker-compose.yaml ps
```

### Check Loki readiness

``` bash
curl -fsS http://localhost:3100/ready
```

### Check Grafana health

``` bash
curl -fsS http://localhost:3000/api/health
```

### Promtail log collection

Promtail reads Docker JSON log files from:

`/var/lib/docker/containers/*/*.log`

It forwards the collected logs to Loki at:

`http://loki:3100/loki/api/v1/push`

The configured labels include:

  Label         Description
  ------------- ---------------------------
  `job`         Docker log collection job
  `container`   NGINX application
  `service`     Docker logging source

The `container` label is configured as a static `nginx` value for this
assessment.

### Generate a test log

The following request intentionally accesses a nonexistent page to
generate an NGINX 404 access log:

``` bash
curl -i http://127.0.0.1:24984/final-verification
```

The HTTP 404 response is expected.

### Query Loki

``` bash
curl -G -s \
  'http://localhost:3100/loki/api/v1/query_range' \
  --data-urlencode 'query={job="docker",container="nginx"} |= "final-verification"' \
  --data-urlencode 'limit=10' \
  | jq
```

The test successfully returned the NGINX access log from Loki, including
the requested path and HTTP 404 status.

### Grafana

Open http://localhost:3000.

Default local credentials:

-   Username: `admin`
-   Password: `admin`

The password can be overridden using `GRAFANA_ADMIN_PASSWORD`.

In Grafana:

1.  Open Explore.
2.  Select the Loki datasource.
3.  Enter the following LogQL query.

``` logql
{job="docker", container="nginx"} |= "final-verification"
```

4.  Run the query to inspect the NGINX access log.

Change the default Grafana password before exposing the service outside
a local development environment.

More setup information is available in `monitoring/loki_setup.md`.

------------------------------------------------------------------------

## 7. Troubleshooting and Lessons Learned

The following issues were encountered and addressed during
implementation.

### 1. Host port conflict

Port 8080 was already occupied by an existing local service.

**Resolution:** The NGINX application was mapped to host port 8081 while
retaining port 8080 inside the container.

### 2. Nomad service shutdown warning

Nomad validation initially reported that the service task did not define
a shutdown delay.

**Resolution:** Added the following setting to the task:

``` hcl
shutdown_delay = "5s"
```

The job subsequently validated and deployed successfully.

### 3. Consul health-check command

An attempted Consul CLI health-check command was not supported by the
installed command syntax.

**Resolution:** Used the Consul HTTP API to inspect service health:

``` bash
curl -s \
  "http://127.0.0.1:8500/v1/health/service/nginx-app?passing=true" \
  | jq
```

### 4. Loki readiness during startup

Loki initially returned HTTP 503 while starting.

**Resolution:** Waited for the service to finish initialising and
retried the readiness endpoint until it returned `ready`.

### 5. Historical log timestamp warnings

Promtail reported that some historical Docker log entries were older
than Loki's accepted time window.

**Resolution:** Generated fresh NGINX requests and verified that the new
logs were successfully ingested and searchable.

### 6. Docker Compose command compatibility

The local environment used Docker Compose 1.29.2.

**Resolution:** Used the legacy `docker-compose` command rather than
assuming the newer `docker compose` plugin was installed.

## 8. Known Limitations

-   Nomad and Consul were tested using local development agents, not a
    production cluster.
-   The local Nomad deployment uses a locally tagged Docker image.
    Remote deployment requires a published image and appropriate GHCR
    permissions.
-   Promtail is included because it is required by this assessment.
    Grafana Alloy is worth considering for new deployments.
-   Monitoring currently collects local Docker JSON logs.
-   The `container` label is static and identifies the NGINX application
    rather than a unique container instance.
-   Grafana uses local persistent volumes.
-   Default Grafana credentials must be changed before external
    exposure.

## 9. Evidence and Screenshots

Screenshots should be stored in:

`docs/screenshots/`

Recommended evidence includes:

-   Successful GitHub Actions workflow.
-   Docker image size and healthy container status.
-   Nomad deployment showing one healthy allocation.
-   Consul HTTP health check showing passing status.
-   Grafana Explore displaying the NGINX 404 access log.

## 10. Final Submission

**Project:** NGINX DevOps Internship Assessment\
**Candidate:** Kolawole Moses Akintayo\
**GitHub Repository:**
https://github.com/Kholly-tech/devops-intern-final\
**Release Tag:** `v1.0.0`

The project demonstrates the integration of Linux automation,
containerisation, CI/CD, orchestration, service health monitoring and
centralised logging in one DevOps workflow.
