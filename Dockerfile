FROM eclipse-temurin:11-jre-alpine

WORKDIR /opt/app

ARG ARTIFACT_PATH=target/java-app.jar

COPY ${ARTIFACT_PATH} app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
