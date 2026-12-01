# syntax=docker/dockerfile:1
# Build stage: the LAA base image is runtime-only, so build the JAR in a JDK image.
# Same Corretto/Alpine line the LAA java:25 base image is built from; Dependabot bumps the digest.
FROM amazoncorretto:25-alpine3.24@sha256:1124f698f69d2185828dbd1a1ebeb9aee21884ac64bed7af3deeafd20b21a9dc AS build

WORKDIR /workspace
COPY . .
# Optional token for private GitHub Packages, mounted only for this step and never stored in a layer
RUN --mount=type=cache,target=/root/.gradle \
    --mount=type=secret,id=gradle_packages_token,env=GITHUB_TOKEN \
    GITHUB_ACTOR=docker-build ./gradlew --no-daemon :spring-boot-microservice-service:bootJar \
    && cp spring-boot-microservice-service/build/libs/*.jar app.jar

# Specify java runtime base image
FROM ghcr.io/ministryofjustice/laa-base-container-images/java:25-corretto-alpine

USER root

# Set up working directory in the container
RUN mkdir -p /opt/laa-spring-boot-microservice/
WORKDIR /opt/laa-spring-boot-microservice/

# Copy the JAR file from the build stage
COPY --from=build /workspace/app.jar app.jar

# Set the default user
USER 1001

# Expose the server.port and management.server.port for the application
EXPOSE 8081 8181

# Run the JAR file
CMD java -jar app.jar