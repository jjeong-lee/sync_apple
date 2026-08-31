FROM maven:3.9.8-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml ./
COPY src ./src
RUN mvn -q -DskipTests package

FROM eclipse-temurin:17.0.12_7-jre-alpine
WORKDIR /app
RUN apk add --no-cache wget
COPY --from=build /app/target/premium-mall-0.0.1-SNAPSHOT.jar /app/app.jar
RUN addgroup -S app && adduser -S -G app app && chown -R app:app /app
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 CMD wget -q --spider http://localhost:8080/api/health || exit 1
USER app
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
