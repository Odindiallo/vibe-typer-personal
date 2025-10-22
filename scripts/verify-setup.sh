#!/bin/bash

echo "================================================"
echo "  VIBE TYPER - Development Environment Check"
echo "================================================"
echo ""

ERRORS=0
WARNINGS=0

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Node.js
echo "1. Checking Node.js installation..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓${NC} Node.js installed: $NODE_VERSION"

    # Check version is >= 22.0.0
    REQUIRED_VERSION="v22.0.0"
    if [[ "$NODE_VERSION" < "$REQUIRED_VERSION" ]]; then
        echo -e "${YELLOW}⚠${NC} Node.js version should be >= $REQUIRED_VERSION (you have $NODE_VERSION)"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${RED}✗${NC} Node.js not found. Install from https://nodejs.org"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# Check npm
echo "2. Checking npm installation..."
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✓${NC} npm installed: v$NPM_VERSION"
else
    echo -e "${RED}✗${NC} npm not found (should come with Node.js)"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# Check project structure
echo "3. Checking project structure..."
DIRS=("src" "config" "scripts" "docs" "resources" "tests")
MISSING_DIRS=0

for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓${NC} Directory exists: $dir/"
    else
        echo -e "${YELLOW}⚠${NC} Directory not found: $dir/"
        MISSING_DIRS=$((MISSING_DIRS + 1))
    fi
done

if [ $MISSING_DIRS -gt 0 ]; then
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Check critical config files
echo "4. Checking configuration files..."
CONFIGS=("package.json" "tsconfig.json" "vite.config.ts" ".eslintrc.json" ".prettierrc.json")

for config in "${CONFIGS[@]}"; do
    if [ -f "$config" ]; then
        echo -e "${GREEN}✓${NC} File exists: $config"
    else
        echo -e "${RED}✗${NC} Missing critical file: $config"
        ERRORS=$((ERRORS + 1))
    fi
done
echo ""

# Check .env configuration
echo "5. Checking environment configuration..."
if [ -f ".env" ]; then
    echo -e "${GREEN}✓${NC} .env file exists"

    # Check for required API keys
    if grep -q "OPENAI_API_KEY=" .env && [ ! -z "$(grep 'OPENAI_API_KEY=' .env | cut -d'=' -f2)" ]; then
        if grep "OPENAI_API_KEY=sk-" .env > /dev/null 2>&1; then
            echo -e "${GREEN}✓${NC} OPENAI_API_KEY configured"
        else
            echo -e "${YELLOW}⚠${NC} OPENAI_API_KEY appears to be placeholder"
            WARNINGS=$((WARNINGS + 1))
        fi
    else
        echo -e "${YELLOW}⚠${NC} OPENAI_API_KEY not configured (required for transcription)"
        WARNINGS=$((WARNINGS + 1))
    fi

    if grep -q "DATABASE_URL=" .env && [ ! -z "$(grep 'DATABASE_URL=' .env | cut -d'=' -f2)" ]; then
        if grep "DATABASE_URL=postgresql://" .env > /dev/null 2>&1; then
            echo -e "${GREEN}✓${NC} DATABASE_URL configured"
        else
            echo -e "${YELLOW}⚠${NC} DATABASE_URL appears to be placeholder"
            WARNINGS=$((WARNINGS + 1))
        fi
    else
        echo -e "${YELLOW}⚠${NC} DATABASE_URL not configured (required for data persistence)"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠${NC} .env file not found"
    echo -e "   Create it with: ${YELLOW}cp .env.example .env${NC}"
    echo -e "   Then add your API keys to: OPENAI_API_KEY and DATABASE_URL"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Check node_modules
echo "6. Checking dependencies..."
if [ -d "node_modules" ]; then
    PACKAGE_COUNT=$(ls -1 node_modules | wc -l)
    echo -e "${GREEN}✓${NC} Dependencies installed ($PACKAGE_COUNT packages)"
else
    echo -e "${YELLOW}⚠${NC} node_modules not found"
    echo -e "   Run: ${YELLOW}npm install${NC}"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Check TypeScript compilation
echo "7. Checking TypeScript compilation..."
if npm run build > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} TypeScript compilation successful"
else
    echo -e "${YELLOW}⚠${NC} TypeScript compilation found issues (not critical for dev)"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Check system-specific dependencies (Linux)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "8. Checking Linux-specific dependencies..."

    if command -v xdotool &> /dev/null; then
        echo -e "${GREEN}✓${NC} xdotool installed (for text insertion)"
    else
        echo -e "${YELLOW}⚠${NC} xdotool not found (needed for text insertion on Linux)"
        echo -e "   Install with:"
        if command -v apt &> /dev/null; then
            echo -e "   ${YELLOW}sudo apt install xdotool${NC}"
        elif command -v dnf &> /dev/null; then
            echo -e "   ${YELLOW}sudo dnf install xdotool${NC}"
        elif command -v pacman &> /dev/null; then
            echo -e "   ${YELLOW}sudo pacman -S xdotool${NC}"
        fi
        WARNINGS=$((WARNINGS + 1))
    fi
    echo ""
fi

# Summary
echo "================================================"
echo "  SUMMARY"
echo "================================================"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo ""
    echo "Your development environment is ready."
    echo ""
    echo "Next steps:"
    echo "1. Start development server:"
    echo -e "   ${YELLOW}npm run electron-dev${NC}"
    echo ""
    echo "2. Press Ctrl+Space to start recording"
    echo "3. Speak clearly into your microphone"
    echo "4. Text will be inserted via clipboard"
    echo ""
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ Checks passed with $WARNINGS warning(s)${NC}"
    echo ""
    echo "You can proceed, but some features may not work:"
    echo "- Missing dependencies may cause runtime errors"
    echo "- Missing config values will cause API failures"
    echo ""
    echo "Recommended actions:"
    echo "1. Review warnings above"
    echo "2. Install missing packages/config as needed"
    echo ""
    exit 0
else
    echo -e "${RED}✗ Setup check failed with $ERRORS error(s)${NC}"
    echo ""
    echo "Please resolve these errors before proceeding:"
    echo "- Install missing dependencies"
    echo "- Create .env file with API keys"
    echo "- Ensure Node.js v22.0.0+ is installed"
    echo ""
    exit 1
fi
