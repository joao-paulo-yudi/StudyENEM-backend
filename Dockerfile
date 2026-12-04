FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
# Restaura só com os projetos e as configurações de build: a camada fica em cache até eles mudarem.
COPY Directory.Build.props Directory.Packages.props .editorconfig ./
COPY src/Estudenem.Domain/Estudenem.Domain.csproj src/Estudenem.Domain/
COPY src/Estudenem.Application/Estudenem.Application.csproj src/Estudenem.Application/
COPY src/Estudenem.Infrastructure/Estudenem.Infrastructure.csproj src/Estudenem.Infrastructure/
COPY src/Estudenem.Api/Estudenem.Api.csproj src/Estudenem.Api/
RUN dotnet restore src/Estudenem.Api/Estudenem.Api.csproj
COPY src/ src/
RUN dotnet publish src/Estudenem.Api/Estudenem.Api.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/publish .
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
# Sem privilégios de root dentro do container.
USER app
ENTRYPOINT ["dotnet", "Estudenem.Api.dll"]
