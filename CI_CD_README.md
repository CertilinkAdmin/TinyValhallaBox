# CI/CD Pipeline Documentation

## Overview

This project uses GitHub Actions for continuous integration and deployment. The pipeline includes automated testing, building, and deployment stages.

## Pipeline Stages

### 1. Testing (`test`)
- Runs on Ubuntu latest
- Sets up Python 3.11 environment
- Installs pytest and pytest-godot
- Runs all test suites (Python and GDScript)
- Validates game modules and payment integration

### 2. Building (`build-windows`, `build-linux`)
- Creates platform-specific builds using Godot 4.3 headless
- Windows: Creates .exe executable
- Linux: Creates .x86_64 executable
- Uploads builds as artifacts for deployment

### 3. Docker Testing (`docker-test`)
- Tests Docker Compose setup with LNbits integration
- Validates PostgreSQL database connectivity
- Tests Lightning payment infrastructure
- Ensures all services start correctly

### 4. Security Scanning (`security-scan`)
- Runs Trivy vulnerability scanner
- Scans for security vulnerabilities in dependencies
- Uploads results to GitHub Security tab
- Provides actionable security insights

### 5. Staging Deployment (`deploy-staging`)
- Deploys to staging environment on main branch
- Downloads build artifacts
- Configures staging environment
- Validates deployment success

### 6. Release Creation (`release`)
- Creates GitHub releases on tag pushes
- Includes build artifacts
- Generates release notes
- Publishes to GitHub releases

## Local Development

### Prerequisites
- Godot 4.3
- Python 3.11
- Docker and Docker Compose
- pytest and pytest-godot

### Running Tests Locally
```bash
# Install dependencies
pip install pytest pytest-godot

# Run Python tests
python -m pytest tests/ -v

# Run GDScript tests
godot --headless --script run_tests.py
```

### Building Locally
```bash
# Windows
godot --headless --export-release "Windows Desktop" build/windows/game.exe

# Linux
godot --headless --export-release "Linux/X11" build/linux/game.x86_64
```

## Configuration

### Environment Variables
- `GODOT_VERSION`: Godot version to use (default: 4.3)
- `PYTHON_VERSION`: Python version for testing (default: 3.11)

### Secrets (GitHub Repository Settings)
- `STAGING_DEPLOY_KEY`: SSH key for staging deployment
- `PRODUCTION_DEPLOY_KEY`: SSH key for production deployment
- `DOCKER_REGISTRY_TOKEN`: Token for container registry

## Troubleshooting

### Common Issues

1. **Build Failures**
   - Check Godot version compatibility
   - Verify export presets configuration
   - Ensure all dependencies are installed

2. **Test Failures**
   - Run tests locally to reproduce
   - Check Python environment setup
   - Verify test file paths

3. **Docker Issues**
   - Ensure Docker is running locally
   - Check docker-compose.yml configuration
   - Verify service health checks

### Debugging

1. **View Workflow Logs**
   - Go to Actions tab in GitHub
   - Click on failed workflow
   - Review step-by-step logs

2. **Local Reproduction**
   - Clone repository
   - Install dependencies
   - Run failing step locally

3. **Artifact Inspection**
   - Download build artifacts
   - Test builds locally
   - Verify file integrity

## Best Practices

1. **Branch Protection**
   - Require CI to pass before merge
   - Enable status checks
   - Protect main branch

2. **Testing**
   - Write tests for new features
   - Maintain test coverage
   - Use descriptive test names

3. **Security**
   - Regular dependency updates
   - Security scanning enabled
   - Vulnerability monitoring

4. **Deployment**
   - Use staging environment first
   - Validate deployments
   - Monitor application health

## Next Steps

After completing this CI/CD setup:

1. **Task 16**: Create production deployment documentation
2. **Configure staging environment**: Set up actual staging server
3. **Add monitoring**: Implement application monitoring
4. **Security hardening**: Additional security measures
5. **Performance optimization**: Build and deployment optimization
