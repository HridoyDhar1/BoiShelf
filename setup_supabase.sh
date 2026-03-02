#!/bin/bash

# BoiShelf Supabase Setup Script
# This script automates the complete Supabase setup for your Flutter project

set -e

echo "🚀 Starting BoiShelf Supabase Setup..."
echo "======================================"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "${BLUE}📋 Checking prerequisites...${NC}"

if ! command -v supabase &> /dev/null; then
    echo -e "${RED}❌ Supabase CLI not found. Please install it first:${NC}"
    echo "brew install supabase/tap/supabase"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker not found. Please install Docker Desktop first.${NC}"
    exit 1
fi

if ! docker ps &> /dev/null; then
    echo -e "${YELLOW}⚠️  Docker is not running. Please start Docker Desktop and try again.${NC}"
    echo "Opening Docker..."
    open -a Docker
    sleep 5
fi

echo -e "${GREEN}✅ All prerequisites found${NC}"

# Get project directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo -e "${BLUE}📁 Project directory: $PROJECT_DIR${NC}"

# Change to project directory
cd "$PROJECT_DIR"

# Check if Supabase is already running
echo ""
echo -e "${BLUE}🔍 Checking Supabase status...${NC}"
if supabase status &> /dev/null; then
    echo -e "${YELLOW}⚠️  Supabase is already running${NC}"
    echo "To restart, run: supabase stop && supabase start"
else
    echo -e "${YELLOW}Starting Supabase...${NC}"
    echo ""
    supabase start
    echo ""
fi

# Wait for services
echo ""
echo -e "${BLUE}⏳ Waiting for Supabase services to be ready...${NC}"
sleep 5

# Display Supabase status
echo ""
echo -e "${BLUE}📊 Supabase Status:${NC}"
supabase status

# Extract keys from status output
echo ""
echo -e "${BLUE}🔑 Getting Supabase credentials...${NC}"

# Create or update .env.local
if [ -f ".env.local" ]; then
    echo -e "${YELLOW}ℹ️  Updating existing .env.local file${NC}"
else
    echo -e "${BLUE}📝 Creating .env.local file${NC}"
fi

# Get ANON key from status
ANON_KEY=$(supabase status | grep -A 1 "anon key" | tail -1 | xargs)

if [ -z "$ANON_KEY" ]; then
    echo -e "${YELLOW}⚠️  Could not extract ANON key automatically${NC}"
    echo "Please manually add the following to .env.local:"
    echo ""
    supabase status | grep -A 2 "API"
else
    echo -e "${GREEN}✅ Found ANON key: ${ANON_KEY:0:30}...${NC}"
fi

# Update env file
cat > .env.local << EOF
# BoiShelf Local Development Configuration (Auto-generated)
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=$ANON_KEY
ENVIRONMENT=development
DEBUG=true
SUPABASE_STUDIO_URL=http://127.0.0.1:54323
EOF

echo -e "${GREEN}✅ .env.local updated${NC}"

# Flutter setup
echo ""
echo -e "${BLUE}📦 Setting up Flutter dependencies...${NC}"
if command -v flutter &> /dev/null; then
    flutter pub get
    echo -e "${GREEN}✅ Flutter dependencies installed${NC}"
else
    echo -e "${YELLOW}⚠️  Flutter not found. Please run 'flutter pub get' manually.${NC}"
fi

# Summary
echo ""
echo "======================================"
echo -e "${GREEN}✅ Supabase Setup Complete!${NC}"
echo "======================================"
echo ""
echo -e "${BLUE}📱 Next Steps:${NC}"
echo ""
echo "1. Open Supabase Studio:"
echo -e "   ${YELLOW}http://127.0.0.1:54323${NC}"
echo ""
echo "2. View Supabase credentials:"
echo -e "   ${YELLOW}supabase status${NC}"
echo ""
echo "3. View Supabase logs:"
echo -e "   ${YELLOW}supabase log${NC}"
echo ""
echo "4. Run your Flutter app:"
echo -e "   ${YELLOW}flutter run${NC}"
echo ""
echo "5. To stop Supabase:"
echo -e "   ${YELLOW}supabase stop${NC}"
echo ""
echo "📚 Documentation:"
echo "   - Local Setup Guide: SUPABASE_COMPLETE_SETUP.md"
echo "   - Supabase Docs: https://supabase.com/docs"
echo ""
