# VIBE TYPER - Quick Start Guide (5 Minutes)

## ⚡ TL;DR - Get Running in 5 Minutes

### Step 1: Install Dependencies (2 min)
```bash
cd vibe-typer-personal
npm install
```

### Step 2: Configure API Keys (2 min)
```bash
cp .env.example .env
# Edit .env and add your keys:
# Get OPENAI_API_KEY from: https://platform.openai.com/api-keys
# Get DATABASE_URL from: https://console.neon.tech
```

### Step 3: Start Development (1 min)
```bash
npm run electron-dev
```

**Done!** The app is now running with hot-reload enabled.

---

## 🎮 Test It Out

1. **Press Ctrl+Space** to start recording
2. **Speak clearly** for 5-10 seconds
3. **Press Ctrl+Space again** to stop
4. **Text appears** automatically in your active window

---

## 🔧 Available Commands

```bash
# Development
npm run electron-dev       # Start with hot-reload
npm run dev               # Just Vite dev server

# Building
npm run build             # TypeScript + Vite build
npm run electron-build    # Package for distribution

# Code Quality
npm run lint              # Check for issues
npm run lint:fix          # Auto-fix issues
npm run format            # Auto-format code
npm run verify            # Run all checks

# Testing
npm run test              # Run tests
npm run test:coverage     # Test coverage report
```

---

## 📂 Important Files

### Configuration
- `package.json` - Dependencies and scripts
- `tsconfig.json` - TypeScript settings
- `vite.config.ts` - Build configuration
- `.env` - Your API keys (create from .env.example)

### Source Code
- `src/main/` - Electron main process (recording, APIs, database)
- `src/renderer/` - React UI components
- `src/services/` - Business logic

### Documentation
- `README.md` - Full project guide
- `docs/ARCHITECTURE.md` - System design
- `docs/TROUBLESHOOTING.md` - Common issues

---

## 🐛 Quick Troubleshooting

**"OPENAI_API_KEY not found"**
```bash
# Create .env file with API keys
cp .env.example .env
nano .env  # Add your keys
```

**"Cannot find module 'electron'"**
```bash
rm -rf node_modules
npm install
```

**"PORT 5173 already in use"**
```bash
lsof -i :5173
kill -9 <PID>
```

**"xdotool not found" (Linux)**
```bash
sudo apt install xdotool  # Ubuntu
sudo dnf install xdotool  # Fedora
sudo pacman -S xdotool    # Arch
```

See `docs/TROUBLESHOOTING.md` for more solutions.

---

## 📚 Learn More

- **Setup Guide:** See `README.md`
- **System Design:** See `docs/ARCHITECTURE.md`
- **Full Specs:** See `../TECHNICAL_PRD_FINAL.md`
- **Reference Code:** See `../vibetyperReverseeing/`

---

## 🎯 Start Implementing

First feature to implement: **Hotkey Manager** (`src/main/hotkey-manager.ts`)

Follow the architecture guide and check the reference implementation!

---

**Project Status:** Ready to develop
**Tech Stack:** Electron | React | TypeScript | Vite
**Next Step:** `npm install && npm run electron-dev`
