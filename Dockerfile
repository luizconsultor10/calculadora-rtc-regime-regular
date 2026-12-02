# -------------------------------------------------------------
# Estágio 1: Compilação e preparação do banco SQLite
# -------------------------------------------------------------
FROM eclipse-temurin:25-jdk AS builder

WORKDIR /app

# Copia arquivos do Maven Wrapper e dependências
COPY mvnw mvnw.cmd pom.xml ./
COPY .mvn .mvn
RUN chmod +x ./mvnw

# Baixa as dependências offline para acelerar o build
RUN ./mvnw dependency:go-offline -B || true

# Copia o código-fonte e configurações
COPY src ./src
COPY flyway ./flyway

# Cria a pasta do banco e roda as migrações do Flyway
RUN mkdir -p /app/data
ENV SPRING_DATASOURCE_URL=jdbc:sqlite:/app/data/calculadora-pro.db

# Executa o build da aplicação ignorando testes unitários
RUN ./mvnw clean package -DskipTests

# Localiza o arquivo .jar gerado e renomeia para facilitar a execução
RUN cp target/*.jar /app/api-regime-geral.jar

# -------------------------------------------------------------
# Estágio 2: Imagem final leve para execução
# -------------------------------------------------------------
FROM eclipse-temurin:25-jre

WORKDIR /app

# Cria a pasta para o banco SQLite
RUN mkdir -p /app/data

# Copia o JAR compilado e o banco de dados gerado
COPY --from=builder /app/api-regime-geral.jar /app/api-regime-geral.jar
COPY --from=builder /app/data/calculadora-pro.db /app/data/calculadora-pro.db

# Expõe a porta padrão
EXPOSE 8080

# Configurações do Spring Boot para usar o SQLite local e porta dinâmica do Render
ENV PORT=8080
ENV SPRING_DATASOURCE_URL=jdbc:sqlite:/app/data/calculadora-pro.db

CMD ["sh", "-c", "java -Dserver.port=${PORT:-8080} -jar api-regime-geral.jar"]
