####
# This Dockerfile is used to build a container that runs the Apache Camel Spring Boot application
#
# Build the image with:
#
# podman build -t quay.io/mcarlett/camel-springboot-devfile-builder .
#
# Then run the container using:
#
# podman run --rm -p 8080:8080 quay.io/mcarlett/camel-springboot-devfile-builder
####
FROM quay.io/devfile/maven:3.8.1-openjdk-17-slim

WORKDIR /build

# Build dependency offline to streamline build
COPY pom.xml .
RUN mvn dependency:go-offline

COPY src src
RUN mvn package -Dmaven.test.skip=true

FROM registry.access.redhat.com/ubi9/openjdk-17-runtime:latest
COPY --from=0 /build/target/*.jar /app/target/app.jar

ENTRYPOINT [ "java", "-jar", "/app/target/app.jar" ]