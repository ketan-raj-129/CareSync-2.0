# Build Stage
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
# Pre-fetch dependencies
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests

# Run Stage
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
COPY --from=build /app/target/caresync /app/target/caresync
COPY --from=build /app/target/classes /app/target/classes
COPY --from=build /app/target/dependency /app/target/dependency
COPY --from=build /app/pom.xml /app/pom.xml
COPY --from=build /root/.m2 /root/.m2

# Install maven for exec:java or run direct classpath
RUN apt-get update && apt-get install -y maven && rm -rf /var/lib/apt/lists/*

EXPOSE 8080
ENV PORT=8080

CMD ["mvn", "exec:java", "-Dexec.mainClass=com.caresync.Main"]
