# laa-spring-boot-microservice-template
[![Ministry of Justice Repository Compliance Badge](https://github-community.service.justice.gov.uk/repository-standards/api/laa-spring-boot-microservice-template/badge)](https://github-community.service.justice.gov.uk/repository-standards/laa-spring-boot-microservice-template)

### ⚠️ WORK IN PROGRESS ⚠️
This template is still under development and features may be added or subject to change.

## Useful links
- [LAA Java Community Technical Guidance](https://ministryofjustice.github.io/laa-java-community-technical-guidance/)

## Overview

Template GitHub repository used for Spring Boot Java microservice projects.

The project uses the `laa-spring-boot-gradle-plugin` Gradle plugin which provides
sensible defaults for the following plugins:

- [Checkstyle](https://docs.gradle.org/current/userguide/checkstyle_plugin.html)
- [Dependency Management](https://plugins.gradle.org/plugin/io.spring.dependency-management)
- [Jacoco](https://docs.gradle.org/current/userguide/jacoco_plugin.html)
- [Java](https://docs.gradle.org/current/userguide/java_plugin.html)
- [Maven Publish](https://docs.gradle.org/current/userguide/publishing_maven.html)
- [Spring Boot](https://plugins.gradle.org/plugin/org.springframework.boot)
- [Test Logger](https://github.com/radarsh/gradle-test-logger-plugin)
- [Versions](https://github.com/ben-manes/gradle-versions-plugin)

The plugin is provided by [laa-spring-boot-common](https://github.com/ministryofjustice/laa-spring-boot-common)
and is publicly available from Maven Central. The common repository contains more information about its usage.

### Project Structure
Includes the following subprojects:

- `spring-boot-microservice-api` - example OpenAPI specification used for generating API stub interfaces and documentation.
- `spring-boot-microservice-service` - example REST API service with CRUD operations interfacing a JPA repository with an in-memory database.

## Initialising Your Service from This Template

This repository ships with `initialise-service.py` — a Python 3 script that renames every
placeholder value across all source files, renames subproject directories, restructures package
names, and cleans up the README in one guided run. Optionally it can also switch the database
from H2 to PostgreSQL (RDS-ready).

The script is a thin launcher; its implementation lives in `.initialise-service-tools/template_tools/`.
Fragment files used by the PostgreSQL option are in `.initialise-service-fragments/`.

### Prerequisites

- **Python 3.9 or later** (no third-party packages required — all imports are from the standard library).
- Run the script from the **root of the repository**.

### Running the Script

```bash
# Fully interactive — the script will prompt you for every value
python3 initialise-service.py

# Pass the service name up-front to skip the first prompt
python3 initialise-service.py laa-my-new-service

# Preview every change without touching any files
python3 initialise-service.py laa-my-new-service --dry-run

# Override individual values directly (skips those prompts)
python3 initialise-service.py laa-my-new-service \
    --package-suffix my.new.service \
    --class-prefix MyNewService
```

### What the Script Prompts You For

| # | Prompt | Behaviour | Example |
|---|--------|-----------|---------|
| 1 | **New service name** *(required)* | Lowercase kebab-case. Drives all other defaults. | `laa-crime-applications` |
| 2 | **Java package suffix** | Defaults to a dot-notation form of the service name. Override if needed. | `crime.applications` |
| 3 | **Application class prefix** | Defaults to PascalCase form of the service name. | `CrimeApplications` |
| 4 | **Application version** | Defaults to `1.0.0` (kept as-is in `gradle.properties`). | `1.0.0` |
| 5 | **Server port** | Defaults to `8081`. Updates `application.yml`, `Dockerfile`, `docker-compose.yml`, Helm service, network-policy and probe ports in `helm/values/dev.yml` and `helm/values/preview.yml`, and README example URLs. | `8080` |
| 6 | **Management (actuator) port** | Defaults to `8181`. | `9090` |
| 7 | **Delete script and fragments when done?** | Defaults to `no`. If `yes`, removes `initialise-service.py`, `.initialise-service-tools/`, and `.initialise-service-fragments/` after a successful run. | `y` / `n` |
| 8 | **Use PostgreSQL instead of H2?** | Defaults to `no`. If `yes`, applies the PostgreSQL configuration step — see below. | `y` / `n` |

Before any changes are applied, the script displays a **confirmation summary** showing every value
it is about to use. You must explicitly confirm before it writes anything.

### What Gets Changed

The script performs the following operations **in order**:

1. **File content replacements** — walks every non-binary, non-generated file in the repository
   and replaces the template placeholders with your values. The replacements are applied
   most-specific-first to avoid partial collisions:
   - `laa-spring-boot-microservice-template` → your root project name
   - `laa-spring-boot-microservice` → `laa-{your-service}`
   - `spring-boot-microservice` → your service name (module paths, Gradle paths)
   - `uk.gov.justice.laa.springboot.microservice` → your Java package
   - `uk.gov.laa.springboot.microservice` → your Gradle/Dependabot package group
   - `SpringBootMicroservice` → your class prefix (class names, Jacoco exclusions)
   - `LAA Spring Boot Microservice` → your display name (`application.yml`, `info.app.*`)

2. **Java source file renames** — renames `SpringBootMicroserviceApplication.java` and
   `SpringBootMicroserviceApplicationTests.java` to match your class prefix.

3. **Java package directory renames** — moves the `uk/gov/justice/laa/springboot/microservice`
   directory tree under every `src/.../java` root to your new package path.

4. **Subproject directory renames** — renames `spring-boot-microservice-api` and
   `spring-boot-microservice-service` to `{your-service}-api` and `{your-service}-service`.

5. **Port number updates** *(only if you changed the defaults)* — targeted replacements in
   `application.yml`, `Dockerfile`, `docker-compose.yml`, and `README.md`.

6. **README cleanup** — removes the ⚠️ WORK IN PROGRESS banner and replaces the
   *Setup Instructions* section with a TODO placeholder for you to fill in.

7. **PostgreSQL configuration** *(only if selected at prompt 8)* — replaces H2 with PostgreSQL +
   Flyway in `build.gradle` and `application.yml`, adds a `postgres` service to `docker-compose.yml`,
   writes Flyway migrations, and adds `TestcontainersConfig.java` for integration tests.

### Files and Directories That Are Never Modified

The following are intentionally skipped:

| Skipped | Reason |
|---------|--------|
| `.git/`, `.gradle/`, `build/`, `bin/`, `generated/` | Generated / VCS internals |
| `.initialise-service-tools/`, `.initialise-service-fragments/` | Script implementation and fragment files — not part of your service |
| `gradlew`, `gradlew.bat`, `gradle-wrapper.jar` | Gradle wrapper — must not be altered |
| `initialise-service.py` | The script itself |
| `*.class`, `*.jar`, `*.exe`, binary assets | Binary files that cannot be text-replaced |

Any new source files you add in the future will be processed automatically — no changes to the
script are needed.

### After Running the Script

The script prints a checklist of remaining manual steps:

1. `git diff` — review every change before committing.
2. Rewrite the TODO section in `README.md` to describe your service.
3. Replace `open-api-specification.yml` with your own API design.
4. Set `sentry.dsn` and `sentry.environment` in `application.yml`.
5. Set your team as code owner in `.github/CODEOWNERS`.
6. Delete the example `Item*` classes, `schema.sql` / `data.sql` (H2) or Flyway migrations (PostgreSQL) if not needed.

If you chose PostgreSQL, two additional steps apply:

7. Run `helm dependency update .helm/{service-name}` and configure the image registry and repository in each values file.
8. Docker must be running locally for integration tests (Testcontainers starts a real PostgreSQL container).

---

## Setup Instructions
Once you've created your repository using this template, perform the following steps:

### Update README
Edit this `README.md` file to document your project accurately. Take the time to create a clear, engaging, and informative`README.md` file. Include information such as what your project does, how to install and run it, how to contribute, and any other pertinent details.

### Update Repository Description
Change the description that appears at the top of your repository's main page to provide an overview of your project.

### Grant Team Permissions
Assign permissions to the appropriate Ministry of Justice teams. Ensure at least one team is granted Admin permissions. Whenever possible, assign permissions to teams rather than individual users.

### Add Branch Protection rules
Ensure branch protection is set up on the `main` branch.

### Update CODEOWNERS
(Optional) Modify the `CODEOWNERS` file to specify the teams or users authorized to approve pull requests.

### Configure Dependabot
The template includes `.github/dependabot.yml` with weekly updates configured for Gradle and GitHub Actions.

After creating your repository from this template:

- Review the contents of `.github/dependabot.yml` and make the following changes if needed:
  - Change `uk.gov.laa.springboot.microservice.*` package references to `uk.gov.laa.{application-package-name}.*`.
  - Review schedule settings (`day`, `time`, `timezone`, and `cooldown`) and update if needed.
  - Update `labels` to match your repository conventions.
- Configure `CODEOWNERS` and enable required code owner review in repository branch protection/rulesets so Dependabot PRs route to the correct team.
- See `Required GitHub repository settings after template creation` for repository-level security toggles.

### Required GitHub repository settings after template creation

- Enable Dependabot security updates (`Settings` -> `Security` -> `Code security and analysis`).
- (Optional) Enable auto-merge for low-risk dependency PRs (`Settings` -> `General` -> `Pull Requests` -> `Allow auto-merge`).

### Add Repository To Snyk
Ensure that your repository has been added to the [Legal Aid Agency Snyk](https://app.snyk.io/org/legal-aid-agency) organisation.

Also add `SNYK_CLIENT_ID` and `SNYK_CLIENT_SECRET` as repository secrets (Snyk OAuth service account credentials).

### Update Project Files
<details>

<summary>Click here for more details on which files to update.</summary>

#### 1. Rename subproject directories
Ensure to rename `spring-boot-microservice-api` and `spring-boot-microservice-service` directories to your application name:
`{application-name}-api` and `{application-name}-service`.

Update `settings.gradle` as follows:
```
rootProject.name = '{repository-name}'

include '{application-name}-api'
include '{application-name}-service'
```

Update `build.gradle` in the project root directory as follows:
```
subprojects {
    group = 'uk.gov.justice.laa.{application-name}'
}
```

#### 2. Update api subproject
Update the following files found in the `{application-name}-api` directory:

- `open-api-specification.yml` - replace the contents of this file with the API specification for your application.
- `build.gradle` - replace all references to `spring-boot-microservice-api` with `{service-name}-api`.

#### 3. Update service subproject

Rename the package name/directory - `uk.gov.justice.laa.springboot.microservice` to `uk.gov.justice.laa.{application-package-name}`
under `src/integrationTest/java`, `src/main/java`, `src/test/java`.

Update the following properties in `src/main/resources/application.yml` with your application details:
`spring.application.name`, `info.app.name`, `info.app.description`

#### 4. Update Dockerfile
Rename the `laa-spring-boot-microservice` directory to `laa-{application-name}` and the
`spring-boot-microservice-service` module to `{application-name}-service`. The Dockerfile builds the JAR itself in a
JDK build stage, so the JAR version doesn't need to match.

#### 5. Update GitHub workflows and helm values
The workflows in `.github/workflows` and the helm values in `helm/values` use `laa-spring-boot-microservice`
as the app name and `laa-spring-boot-microservice-dev` as the Cloud Platform namespace.
Change all occurrences of these to your application name and namespace, and change
`spring-boot-microservice-service` to `{application-name}-service`.

</details>

## CI/CD

`.github/workflows/cicd.yml` runs on pull requests, on pushes to `main` and on manual dispatch:

| Job | Workflow | Runs on |
|---|---|---|
| Secrets scan, Snyk app/Docker scans and Snyk report | `cicd.yml` | all |
| Version | `compute-snapshot-version.yml` and the `compute-version` action from [laa-reusable-github-actions](https://github.com/ministryofjustice/laa-reusable-github-actions/blob/main/docs/README-compute-version.md) | all |
| Unit and integration tests | `build-test.yml` | all |
| Build the image and push it to ECR | `build-image.yml` | all, except fork and Dependabot pull requests |
| Deploy a per-pull-request preview into the dev namespace | `deploy-preview.yml` | pull requests |
| Create the `v{version}` tag and GitHub release | `cicd.yml` | pushes to `main` |
| Deploy to dev | `deploy-environment.yml` | pushes to `main` |

`cleanup-preview.yml` uninstalls the preview when its pull request closes.

### Image versions

Images are tagged with a semantic version, never a commit SHA. The version comes from the last `v*` tag and the
[Conventional Commits](https://www.conventionalcommits.org/) since that tag: `feat:` bumps the minor version, `!` or `BREAKING CHANGE:` bumps the major version, and anything else bumps the patch version.

| Trigger | Image tag | Example |
|---|---|---|
| Push to `main` | Release version, also created as a `v` tag and GitHub release | `1.4.0` |
| Pull request or manual dispatch | Snapshot version, using the short SHA of the pull request head | `1.4.0-a1b2c3d-SNAPSHOT` |

If the repository has no `v*` tag, versions are computed from `v0.0.0`. To start from a different version, push a tag first,
for example `git tag v1.0.0 && git push origin v1.0.0`.

### Required configuration

Take these values from your namespace in
[cloud-platform-environments](https://github.com/ministryofjustice/cloud-platform-environments):

| Name | Type | Description |
|---|---|---|
| `DEV_ECR_REGION` | Repository variable | ECR region |
| `DEV_ECR_REPOSITORY` | Repository variable | ECR repository name |
| `DEV_ECR_ROLE_TO_ASSUME` | Repository secret | IAM role GitHub Actions assumes to push to ECR |
| `KUBE_CERT`, `KUBE_CLUSTER`, `KUBE_NAMESPACE`, `KUBE_TOKEN` | `dev` environment secrets | Cloud Platform credentials for `cd-serviceaccount` |
| `SNYK_CLIENT_ID`, `SNYK_CLIENT_SECRET` | Repository secrets | Snyk OAuth service account credentials |
| `GH_PACKAGES_TOKEN` | Repository and Dependabot secret (optional) | `read:packages` token for private GitHub Packages |

#### Private GitHub Packages (optional)

The template only uses Maven Central, so it needs no build credentials. If your service depends on packages published
to private GitHub Packages, add a `GH_PACKAGES_TOKEN` repository secret (the same name the CCMS common workflows use): a
personal access token with `read:packages` only, authorised for MOJ SSO. Where the package owner can grant your repository access under *Manage Actions access*, prefer
that over a personal access token.

The token is already wired in, and does nothing when unset. It's exposed only to the steps that resolve Gradle
dependencies, as `GITHUB_TOKEN` (read by the LAA Gradle plugin):

- the Gradle steps in `build-test.yml`
- `docker build`, as a BuildKit secret mount that is never stored in an image layer
- the Snyk steps that scan Gradle dependencies

For Dependabot, add a Dependabot secret with the same name and uncomment the `registries` blocks in
`.github/dependabot.yml`, with one registry per package repository. To build the image locally, run
`GITHUB_TOKEN=<token> docker build --secret id=gradle_packages_token,env=GITHUB_TOKEN .`

### Database scripts
The *.sql scripts in  `src/main/resources` have been included to provide an example database for demonstration purposes only and should be removed for your application.

## Build And Run Application

### Build application
`./gradlew clean build`

### Run integration tests
`./gradlew integrationTest`

### Run application
`./gradlew bootRun`

### Run application via Docker
`docker compose up`

### Debug application running via Docker

#### Configuration

* Go to Run > Edit Configurations
* Click + (Add New Configuration)
* Select Remote JVM Debug
* Configure:
* Name: Docker Debug
* Debugger mode: Attach to remote JVM
* Host: localhost
* Port: 5005
* Use module classpath: Select (laa-spring-boot-microservice-template)

#### Debugging
* run `docker compose up`
* run > Debug 'Docker Debug'

#### Local Development Logging

When running with the `local` profile, structured logging is disabled, for console output:
```bash
./gradlew bootRun --args='--spring.profiles.active=local'
```

### Logging Configuration

This application uses **ECS (Elastic Common Schema) structured logging** for production environments and console logging for local development.

#### Structured Logging (Default/Production)

By default, the application outputs logs in ECS JSON format with distributed tracing support:
```json
{
  "@timestamp": "2026-03-06T16:25:18.992904Z",
  "ecs": {
    "version": "8.11"
  },
  "log": {
    "level": "INFO",
    "logger": "uk.gov.justice.laa.springboot.microservice.controller.ItemController"
  },
  "message": "Getting all items",
  "process": {
    "pid": 49402,
    "thread": {
      "name": "http-nio-8080-exec-2"
    }
  },
  "service": {
    "environment": "local",
    "name": "laa-spring-boot-microservice",
    "node": {
      "name": "unknown"
    },
    "version": "1.0.0"
  },
  "spanId": "fe4586c5fd5f7021",
  "traceId": "69aaffee8d19869cfe4586c5fd5f7021"
}
```
#### logback-spring.xml Conflicts

Adding `logback-spring.xml` will:
- Override the profile-based logging configuration in `application.yml`

## Application Endpoints

### API Documentation

#### Swagger UI
- http://localhost:8081/swagger-ui/index.html

#### API docs (JSON)
- http://localhost:8081/v3/api-docs

### Actuator Endpoints
The following actuator endpoints have been configured:
- http://localhost:8081/actuator
- http://localhost:8081/actuator/health

## Application Configuration

### Sentry
In order to integrate with Sentry, the following properties need to be configured in the `application.yml`:

```
sentry:
  dsn: <configure sentry dsn url here>
  environment: <configure environment name here>
```

## Libraries Used
- [Spring Boot Actuator](https://docs.spring.io/spring-boot/reference/actuator/index.html) - used to provide various endpoints to help monitor the application, such as view application health and information.
- [Spring Boot Web](https://docs.spring.io/spring-boot/reference/web/index.html) - used to provide features for building the REST API implementation.
- [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/jpa.html) - used to simplify database access and interaction, by providing an abstraction over persistence technologies, to help reduce boilerplate code.
- [Springdoc OpenAPI](https://springdoc.org/) - used to generate OpenAPI documentation. It automatically generates Swagger UI, JSON documentation based on your Spring REST APIs.
- used to capture application exception events at runtime, which can be monitored via the Sentry UI.
- [Lombok](https://projectlombok.org/) - used to help to reduce boilerplate Java code by automatically generating common
  methods like getters, setters, constructors etc. at compile-time using annotations.
- [MapStruct](https://mapstruct.org/) - used for object mapping, specifically for converting between different Java object types, such as Data Transfer Objects (DTOs)
  and Entity objects. It generates mapping code at compile code.
- [H2](https://www.h2database.com/html/main.html) - used to provide an in-memory example database for local development and testing. Replaced by PostgreSQL + Flyway when the PostgreSQL option is selected during initialisation.
- [Sentry for Java SDK](https://docs.sentry.io/platforms/java/) - used to capture application exception events at runtime, which can be monitored via the Sentry UI.

## ⚠️ Temporary Dependency Overrides

The following declarations intentionally override dependency versions managed by the
`laa-spring-boot-gradle-plugin` from `laa-spring-boot-common` (and its imported Spring Boot dependency management).
They are **temporary** and should be removed when `laa-spring-boot-common` supplies the required versions.
The root `build.gradle` applies these overrides to both modules. The baseline below is Spring Boot `4.1.2`,
supplied by `laa-spring-boot-gradle-plugin` `3.1.4`.
Add any future dependency override to this table in the same change that introduces it to the Gradle build.

| Spring Boot BOM property     | Version managed by `laa-spring-boot-common` | Override used by this service | Affected dependency family | Date Added |
|------------------------------|---------------------------------------------|-------------------------------|----------------------------|------------|
| `jackson-2-bom.version`      | `2.21.7`                                    | `2.21.8`                      | Jackson 2                  | 2026-07-22 |
| `jackson-bom.version`        | `3.1.7`                                     | `3.1.8`                       | Jackson 3                  | 2026-07-22 |

The previous Logback, Micrometer, Spring Data, Spring Framework and Tomcat overrides were removed because the
updated BOM supplies newer versions (`1.5.38`, `1.17.2`, `2026.0.2`, `7.0.10` and `11.0.27`, respectively).
Retain this table as a placeholder when the remaining overrides can be removed.

### JAXB runtime exclusion

The JPA starter excludes Hibernate's transitive `org.glassfish.jaxb:jaxb-runtime`, removing the unpatched
`jaxb-core` XXE reported in
[SNYK-JAVA-ORGGLASSFISHJAXB-20883142](https://security.snyk.io/vuln/SNYK-JAVA-ORGGLASSFISHJAXB-20883142).
Hibernate XML mapping processing is disabled with `spring.jpa.properties.hibernate.xml_mapping_enabled=false`.
The example entities use annotations; Hibernate XML mappings and JAXB-based XML persistence are not supported
while this exclusion is present. If a service needs those capabilities, restore the runtime only after a patched
JAXB release is available and reassess the XML configuration.

Other dependencies with explicit versions in the Gradle build are direct dependency declarations, not overrides of
versions managed by `laa-spring-boot-common`.
