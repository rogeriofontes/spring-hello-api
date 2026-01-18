# -------------- Stage 1: Build the application --------------
FROM maven:3.9.9-eclipse-temurin-21 AS builder
WORKDIR /build
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B -q clean package -DskipTests

# -------------- Stage 2: Create the runtime image --------------
FROM eclipse-temurin:21-jre
RUN useradd -r -u 1001 appuser

WORKDIR /app
COPY --from=builder /build/target/*.jar ./app.jar

RUN chown appuser:appuser /app/app.jar
USER appuser

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]