# Stage 1: Base
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 5285
ENV ASPNETCORE_URLS=http://+:5285

# Stage 2: Build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy csproj files and restore
COPY ["GdjeIdes.API/GdjeIdes.API.csproj", "GdjeIdes.API/"]
COPY ["GdjeIdes.Service/GdjeIdes.Service.csproj", "GdjeIdes.Service/"]
COPY ["GdjeIdes.Model/GdjeIdes.Model.csproj", "GdjeIdes.Model/"]
RUN dotnet restore "GdjeIdes.API/GdjeIdes.API.csproj"

# Copy everything else and build
COPY . .
WORKDIR "/src/GdjeIdes.API"
RUN dotnet build "GdjeIdes.API.csproj" -c Release -o /app/build

# Stage 3: Publish
FROM build AS publish
RUN dotnet publish "GdjeIdes.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 4: Final
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "GdjeIdes.API.dll"]
