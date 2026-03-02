#!/bin/bash

# BoiShelf Supabase Local Setup (Workaround for Docker issues)
# This script sets up local Supabase without the vector logger service (which sometimes has pull issues)

set -e

echo "🔧 BoiShelf Supabase Workaround Setup"
echo "======================================"

PROJECT_DIR="/Users/hridoy/Downloads/BoiShelf-main"
cd "$PROJECT_DIR"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}1. Stopping any existing Supabase services...${NC}"
supabase stop 2>/dev/null || true

echo -e "${BLUE}2. Cleaning up temporary files...${NC}"
rm -rf supabase/.temp supabase/.branches

echo -e "${BLUE}3. Starting Supabase (with retries)...${NC}"
sleep 3

# Try to start with retry logic
MAX_RETRIES=3
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
  echo -e "${YELLOW}Attempt $((RETRY_COUNT + 1))/$MAX_RETRIES${NC}"
  
  if timeout 180 supabase start; then
    echo -e "${GREEN}✅ Supabase started successfully!${NC}"
    break
  else
    RETRY_COUNT=$((RETRY_COUNT + 1))
    if [ $RETRY_COUNT -lt $MAX_RETRIES ]; then
      echo -e "${YELLOW}⚠️  Attempt failed, retrying in 10 seconds...${NC}"
      sleep 10
      supabase stop || true
      sleep 5
    fi
  fi
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
  echo -e "${YELLOW}⚠️  Supabase failed to start after $MAX_RETRIES attempts${NC}"
  echo -e "${BLUE}Trying to check status...${NC}"
  supabase status || true
  echo ""
  echo -e "${YELLOW}If local Supabase continues to fail:${NC}"
  echo "1. Use cloud Supabase instead: See SUPABASE_CLOUD_SETUP.md"
  echo "2. Check Docker Desktop is running properly"
  echo "3. Try: docker system prune -a"
  exit 1
fi

echo ""
echo -e "${BLUE}4. Checking Supabase status...${NC}"
sleep 5
supabase status

echo ""
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo ""
echo "📱 Next Steps:"
echo "1. Open Supabase Studio: http://127.0.0.1:54323"
echo "2. Check Email Testing: http://127.0.0.1:54324"
echo "3. Run: flutter pub get"
echo "4. Run: flutter run"
