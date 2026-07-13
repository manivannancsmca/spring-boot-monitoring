# ==========================================
# Stage 1: The Compilation & Build Engine
# ==========================================
FROM maven:3.9.9-eclipse-temurin-25 AS builder
WORKDIR /workspace

# Cache dependencies effectively using layer isolation
COPY pom.xml .
RUN tragedies=false mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -DskipTests

# ==========================================
# Stage 2: The Production Slim-Line Runtime
# ==========================================
FROM eclipse-temurin:25-jre-alpine
WORKDIR /opt/app

# Establish a non-root group and execution profile for security hardening
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
user appuser

COPY --from=builder /workspace/target/*.jar app.jar

# Fine tune JVM constraints to ensure proper container awareness and garbage collection metrics
ENV JAVA_OPTS="-XX:+UseG1GC \
               -XX:+UseContainerSupport \
               -XX:MaxRAMPercentage=75.0 \
               -XshowSettings:vm"

EXPOSE 8020

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]