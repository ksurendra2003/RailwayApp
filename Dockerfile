# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project file
COPY ["RailwayApp.csproj", "."]

# Restore dependencies
RUN dotnet restore "RailwayApp.csproj"

# Copy source code
COPY . .

# Build the application
RUN dotnet build "RailwayApp.csproj" -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish "RailwayApp.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app

# Copy published application
COPY --from=publish /app/publish .

# Expose port
EXPOSE 8080
EXPOSE 8443

# Set environment variables
ENV ASPNETCORE_URLS=http://+:8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=1 \
    CMD dotnet --version

# Run the application
ENTRYPOINT ["dotnet", "RailwayApp.dll"]
