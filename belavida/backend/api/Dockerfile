# ── Fase 1: compilar ──────────────────────────────────────────────────────────
# eclipse-temurin é a distribuição oficial do OpenJDK
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app

# Copia só os ficheiros de build primeiro — aproveita a cache do Docker
# se o código mudar mas o build.gradle não, o 'gradle dependencies' não re-executa
COPY gradlew .
COPY gradle/ gradle/
COPY build.gradle .
COPY settings.gradle .
RUN chmod +x gradlew && ./gradlew dependencies --no-daemon -q

# Agora copia o código e compila
COPY src/ src/
RUN ./gradlew bootJar -x test --no-daemon

# ── Fase 2: runtime ────────────────────────────────────────────────────────────
# JRE Alpine: imagem mínima (~85MB vs ~500MB do JDK)
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

COPY --from=build /app/build/libs/*.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
