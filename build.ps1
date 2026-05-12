param(
    [string]$Command = "help"
)

function Show-Help {
    Write-Host ""
    Write-Host "Spring OAuth2 Demo - Build Helper Script"
    Write-Host ""
    Write-Host "Usage: .\build.ps1 -Command [COMMAND]"
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  build       - Build the application"
    Write-Host "  run         - Run the application"
    Write-Host "  test        - Run tests"
    Write-Host "  clean       - Clean build artifacts"
    Write-Host "  all         - Build and run the application"
    Write-Host "  help        - Show this help message"
    Write-Host ""
    Write-Host "Examples:"
    Write-Host "  .\build.ps1 -Command build       # Compile the project"
    Write-Host "  .\build.ps1 -Command run         # Run the OAuth2 server"
    Write-Host "  .\build.ps1 -Command test        # Execute unit tests"
    Write-Host "  .\build.ps1 -Command all         # Build and start the server"
    Write-Host ""
    Write-Host "After starting the server, test the health endpoint:"
    Write-Host "  curl -k https://localhost:8443/oauth/health"
    Write-Host ""
}

function Invoke-Build {
    Write-Host "Building Spring OAuth2 Demo Application..."
    & .\gradlew clean build
}

function Invoke-Run {
    Write-Host "Running Spring OAuth2 Demo Application..."
    Write-Host "Server will be available at: https://localhost:8443"
    Write-Host ""
    & .\gradlew bootRun
}

function Invoke-Test {
    Write-Host "Running tests..."
    & .\gradlew test
}

function Invoke-Clean {
    Write-Host "Cleaning build artifacts..."
    & .\gradlew clean
}

function Invoke-All {
    Write-Host "Building and Running Spring OAuth2 Demo Application..."
    & .\gradlew clean build
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Build successful! Starting application..."
        Write-Host "Server will be available at: https://localhost:8443"
        Write-Host ""
        & .\gradlew bootRun
    } else {
        Write-Host "Build failed!"
    }
}

switch ($Command.ToLower()) {
    "build" { Invoke-Build }
    "run" { Invoke-Run }
    "test" { Invoke-Test }
    "clean" { Invoke-Clean }
    "all" { Invoke-All }
    "help" { Show-Help }
    default {
        Write-Host "Unknown command: $Command"
        Show-Help
    }
}

