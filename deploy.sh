#!/bin/bash
set -e

# Deploy script for pushing ros-mcp Docker image to GitHub Container Registry
# Usage: ./deploy.sh [--dry-run]

# Configuration
REGISTRY="ghcr.io"
IMAGE_NAME="lopisan/ros-mcp"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Parse arguments
DRY_RUN=false
if [[ "$1" == "--dry-run" ]]; then
    DRY_RUN=true
    echo -e "${YELLOW}Running in dry-run mode (no push)${NC}"
fi

# Change to script directory
cd "$SCRIPT_DIR"

# Extract version from pyproject.toml
VERSION=$(grep -m1 'version = ' pyproject.toml | cut -d'"' -f2)
if [[ -z "$VERSION" ]]; then
    echo -e "${RED}Error: Could not extract version from pyproject.toml${NC}"
    exit 1
fi

echo -e "${GREEN}Building ros-mcp version ${VERSION}${NC}"

# Full image tags
IMAGE_VERSION="${REGISTRY}/${IMAGE_NAME}:${VERSION}"
IMAGE_LATEST="${REGISTRY}/${IMAGE_NAME}:latest"

# Build the Docker image
echo -e "${GREEN}Building Docker image...${NC}"
docker build -t "${IMAGE_VERSION}" -t "${IMAGE_LATEST}" .

echo -e "${GREEN}Successfully built:${NC}"
echo "  - ${IMAGE_VERSION}"
echo "  - ${IMAGE_LATEST}"

# Push to registry (unless dry-run)
if [[ "$DRY_RUN" == "true" ]]; then
    echo -e "${YELLOW}Dry-run mode: Skipping push to registry${NC}"
    exit 0
fi

# Check for authentication
if [[ -z "$GITHUB_TOKEN" ]]; then
    echo -e "${YELLOW}GITHUB_TOKEN not set. Attempting to use gh CLI...${NC}"
    if command -v gh &> /dev/null; then
        GITHUB_TOKEN=$(gh auth token 2>/dev/null || true)
    fi
fi

if [[ -z "$GITHUB_TOKEN" ]]; then
    echo -e "${RED}Error: GITHUB_TOKEN environment variable is required${NC}"
    echo "Set it with: export GITHUB_TOKEN=<your-token>"
    echo "Or install GitHub CLI and run: gh auth login"
    exit 1
fi

# Login to GitHub Container Registry
echo -e "${GREEN}Logging in to ${REGISTRY}...${NC}"
echo "$GITHUB_TOKEN" | docker login "$REGISTRY" -u lopisan --password-stdin

# Push images
echo -e "${GREEN}Pushing images to registry...${NC}"
docker push "${IMAGE_VERSION}"
docker push "${IMAGE_LATEST}"

echo -e "${GREEN}Successfully pushed:${NC}"
echo "  - ${IMAGE_VERSION}"
echo "  - ${IMAGE_LATEST}"
