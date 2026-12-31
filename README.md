# Secure DevSecOps Project

A hands-on DevSecOps project demonstrating how to build, harden, and automatically scan a Dockerized Node.js application using GitHub Actions and Trivy.

## Project Objective

The goal of this project is to understand how security can be integrated into the software development lifecycle rather than being treated as a final step.

This project focuses on:
- Building a containerized Node.js application.
- Applying Docker security best practices.
- Scanning container images for known vulnerabilities.
- Automating security checks through a CI pipeline.
- Preventing images with HIGH or CRITICAL vulnerability findings from passing the security scan.

## Architecture

Developer → GitHub Repository → GitHub Actions CI Pipeline → Docker Image Build → Trivy Security Scan → Pipeline Pass/Fail

## Technologies Used

| Technology | Purpose |
|---|---|
| Linux / WSL | Development environment |
| Node.js | Application runtime |
| Docker | Containerization |
| Git | Version control |
| GitHub | Source code repository |
| GitHub Actions | CI automation |
| Trivy | Container vulnerability scanning |
| YAML | CI pipeline configuration |

## Security Implementations

### 1. Non-root container execution

Configured the container to run as the non-root `node` user instead of root.

```dockerfile
USER node
```

**Why:** Reduces the potential damage if an attacker compromises the application inside the container.

### 2. Removed unnecessary packages

Removed npm and npx from the final runtime image because the application uses Node.js built-in modules and does not need npm to run.

**Why:** Reduces unnecessary components and potential attack surface.

### 3. Dropped Linux capabilities

Started the container with:

```bash
--cap-drop=ALL
```

**Why:** Removes unnecessary Linux privileges from the container process.

### 4. Read-only filesystem

```bash
--read-only
```

**Why:** Prevents application processes from modifying the container's filesystem.

### 5. Controlled temporary storage

```bash
--tmpfs /tmp:rw,nosuid,noexec,size=64m
```

**Why:** Provides temporary writable storage while restricting execution and certain privilege-related behavior.

### 6. Resource limitations

```bash
--memory=256m
--cpus=0.5
```

**Why:** Limits the resources available to the container and helps reduce resource exhaustion risks.

### 7. Vulnerability scanning with Trivy

Used Trivy to scan the Docker image for known vulnerabilities.

```bash
trivy image --severity HIGH,CRITICAL secure-devsecops:v4
```

The image was updated and unnecessary runtime components were removed to address findings from earlier scans.

The final scan reported no HIGH or CRITICAL findings.

*Note: This does not mean the application is completely vulnerability-free.*

## CI Pipeline with GitHub Actions

Created a GitHub Actions workflow at:

```text
.github/workflows/container-security.yml
```

The workflow automatically runs when code is pushed to the `main` branch or a pull request is created.

### Pipeline stages

1. Checkout the repository.
2. Build the Docker image.
3. Scan the image using Trivy.
4. Fail the pipeline if HIGH or CRITICAL vulnerabilities are detected.

The security scan is configured with:

```yaml
severity: HIGH,CRITICAL
exit-code: '1'
vuln-type: os,library
```

This makes vulnerability scanning an automated security gate in the CI pipeline.

## Run the Project Locally

### Clone the repository

```bash
git clone https://github.com/gaganthe11-lab/secure-devsecops.git
cd secure-devsecops
```

### Build the Docker image

```bash
docker build -t secure-devsecops:v4 .
```

### Run the container

```bash
docker run -d \
  --cap-drop=ALL \
  --read-only \
  --tmpfs /tmp:rw,nosuid,noexec,size=64m \
  --memory=256m \
  --cpus=0.5 \
  -p 8080:3000 \
  --name my-app \
  secure-devsecops:v4
```

### Test the application

```bash
curl http://localhost:8080
```

Expected response:

```text
Hello! Secure DevSecOps Project.
```

### Scan the image

```bash
trivy image --severity HIGH,CRITICAL secure-devsecops:v4
```

## What I Learned

Through this project, I gained practical experience with:

- Containerization and Docker image creation.
- Linux permissions and container privileges.
- Docker security hardening.
- Container vulnerability scanning and remediation.
- Git and GitHub version control.
- CI pipeline automation using GitHub Actions.
- YAML-based pipeline configuration.
- Integrating automated security checks into CI.

## Current Scope and Limitations

This project demonstrates container hardening and automated vulnerability scanning in a CI pipeline.

It does not currently implement:
- Automated application unit or integration testing.
- Dedicated secret scanning.
- Full static application security testing (SAST).
- Automated deployment (CD).

These are potential future improvements.

## Repository

GitHub: https://github.com/gaganthe11-lab/secure-devsecops

---

**Project Status:** Core container-security CI pipeline implemented.

**Focus:** Practical implementation of DevSecOps principles and security automation.
