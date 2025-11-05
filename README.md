# CI Demo – Jenkins Pipeline (Spring Boot + Maven + Docker + optional SonarQube)

## Quick Start (Local)
```bash
mvn -B clean verify
mvn -B -DskipTests package
# Docker
docker build -t ci-demo:latest .
docker run -d --name ci-demo -p 8080:8080 ci-demo:latest
curl -fsS http://localhost:8080/api/hello
# OR local
./deploy-local.sh
```

## Jenkins
- Job type: **Pipeline (from SCM)**
- Stages: Checkout → Build & Test → (Sonar) → Package → Deploy → Smoke Test
- Params: `RUN_SONAR` (bool), `DEPLOY_TARGET` (docker/local)

## SonarQube (optional)
- Configure Jenkins **SonarQube servers** as `MySonar`.
- Run with `RUN_SONAR=true`.

## Notes
- Requires Java 17, Maven 3.
- Docker optional (for containerized deploy).
