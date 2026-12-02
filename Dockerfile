# -------------------------------------------------------------
# Estágio 1: Compilação e geração do banco SQLite oficial
# -------------------------------------------------------------
FROM maven:3-eclipse-temurin-25 AS builder

WORKDIR /app

# Copia pom.xml, código-fonte e migrações do banco
COPY pom.xml ./
COPY src ./src
COPY flyway ./flyway

# Cria a pasta do banco e gera o SQLite oficial da Receita Federal
RUN mkdir -p ./calculadora/db
RUN mvn flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --batch-mode --errors

# Compila a aplicação gerando o JAR oficial
RUN mvn clean package -DskipTests

# -------------------------------------------------------------
# Estágio 2: Imagem final leve de execução
# -------------------------------------------------------------
FROM eclipse-temurin:25-jre

WORKDIR /app

# Copia o JAR compilado e o banco de dados oficial gerado
COPY --from=builder /app/target/api-regime-geral.jar /app/api-regime-geral.jar
COPY --from=builder /app/calculadora/db/calculadora-pro.db /app/calculadora/db/calculadora-pro.db

EXPOSE 8080

ENV PORT=8080

# Inicia a API no perfil offline com a porta dinâmica do Render
CMD ["sh", "-c", "java -Dserver.port=${PORT:-8080} -Dspring.profiles.active=offline -jar api-regime-geral.jar"]
