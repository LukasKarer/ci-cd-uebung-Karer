# syntax=docker/dockerfile:1

# --- Build stage ---
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Cache dependencies separately from source changes
COPY pom.xml .
RUN mvn -B -ntp dependency:go-offline

# Copy sources, run unit tests, and package the JAR
COPY src ./src
RUN mvn -B -ntp package

# --- Runtime stage ---
FROM eclipse-temurin:17-jre AS runtime
WORKDIR /app

# Run as non-root user
RUN groupadd --system app && useradd --system --gid app --no-create-home app

COPY --from=build --chown=app:app /app/target/ci-cd-uebung-*.jar /app/app.jar

USER app

ENTRYPOINT ["java", "-cp", "/app/app.jar", "com.example.cicd.App"]
