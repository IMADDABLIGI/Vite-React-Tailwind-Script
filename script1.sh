#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Setting up Vite React Tailwind v3 project ${NC}"

# Create Vite React project
echo -e "${BLUE}📦 Creating Vite React project...${NC}"
npm create vite@latest . -- --template react

# Install dependencies
echo -e "${BLUE}📥 Installing dependencies...${NC}"
npm install