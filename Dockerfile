# ==========================================
# Stage 1: The Compilation & Build Engine
# ==========================================
# We use the JDK directly and let the Maven Wrapper handle the build tools
FROM eclipse-temurin:25-jdk-alpine AS builder
WORKDIR /workspace

# Copy the Maven wrapper configurations and the pom.xml first
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Grant execution permissions to the wrapper and cache dependencies
RUN chmod +x mvnw && ./mvnw dependency:go-offline -B

# Copy source code and build the production artifact
COPY src ./src
RUN ./mvnw clean package -DskipTests

# ==========================================
# Stage 2: The Production Slim-Line Runtime
# ==========================================
FROM eclipse-temurin:25-jre-alpine
WORKDIR /opt/app

# Establish a non-root group and execution profile for security hardening
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

COPY --from=builder /workspace/target/*.jar app.jar

# Fine tune JVM constraints for container awareness
ENV JAVA_OPTS="-XX:+UseG1GC \
               -XX:+UseContainerSupport \
               -XX:MaxRAMPercentage=75.0 \
               -XshowSettings:vm"

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]