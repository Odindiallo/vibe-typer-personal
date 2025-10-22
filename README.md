# VIBE TYPER - Personal Edition

A voice-to-text productivity desktop application that lets you speak instead of type. Works in any application without special integration, powered by OpenAI's Whisper API.

## 🎯 Project Overview

**VIBE TYPER** solves the problem of slow manual typing by providing hands-free voice-to-text input. Speak 3-5x faster than typing (150-200 WPM speaking vs 40-60 WPM typing) and reduce keyboard fatigue and RSI (repetitive strain injury).

### Key Features

- **Global Hotkey Activation**: Press Ctrl+Space anywhere to start recording
- **Universal Text Insertion**: Works in ANY application (browsers, IDEs, email, terminals, etc.)
- **Cloud Transcription**: Powered by OpenAI Whisper API (99%+ accuracy)
- **Custom Dictionary**: Create custom replacements for repeated words/phrases
- **Transcription History**: View, search, and copy past transcriptions
- **Usage Statistics**: Track words typed, minutes recorded, transcription count
- **Cross-Platform**: Windows, macOS, Linux support (v1.0 focuses on Linux)
- **Minimal Setup**: No authentication required, just add your OpenAI API key

## 📋 Prerequisites

### Required

- **Node.js** v22.0.0 or higher ([Download](https://nodejs.org))
- **npm** v10.0.0 or higher (comes with Node.js)
- **OpenAI API Key** (free tier works, ~$0.006 per minute with Whisper API)
  - Get one here: https://platform.openai.com/api-keys
- **Neon PostgreSQL** database (free tier available, 0.5GB storage)
  - Sign up here: https://console.neon.tech

### System-Specific

**Linux (Pop!_OS, Ubuntu, Fedora, Arch):**
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install build-essential libssl-dev pkg-config

# Fedora
sudo dnf install gcc openssl-devel

# Arch
sudo pacman -S base-devel openssl

# For X11 keyboard events (xdotool)
sudo apt install xdotool  # Ubuntu/Debian
sudo dnf install xdotool  # Fedora
sudo pacman -S xdotool    # Arch
```

**macOS:**
```bash
# Using Homebrew (https://brew.sh)
brew install openssl
```

**Windows:**
- Build Tools for Visual Studio (comes with Node.js installer)

## 🚀 Getting Started

### 1. Clone / Download the Project

```bash
cd /path/to/vibe-typer-personal
```

### 2. Install Dependencies

```bash
npm install
```

This will install:
- Electron (desktop framework)
- React 18 (UI framework)
- TypeScript (language)
- Build tools and development dependencies

### 3. Configure Environment

Copy the example environment file:

```bash
cp .env.example .env
```

Edit `.env` and add your credentials:

```bash
# Get from: https://platform.openai.com/api-keys
OPENAI_API_KEY=sk-your-actual-key-here

# Get from: https://console.neon.tech
# Connection string looks like: postgresql://user:password@host/dbname
DATABASE_URL=postgresql://user:password@host/dbname
```

### 4. Initialize Database

The application will auto-create tables on first run. However, you can manually initialize:

```bash
npm run db:init  # (when available)
```

### 5. Run Development Server

```bash
npm run electron-dev
```

This starts:
- Vite dev server on http://localhost:5173
- Electron application with hot-reload

The recording indicator should appear when the app starts.

### 6. Test the Application

1. Press **Ctrl+Space** to start recording
2. Speak clearly into your microphone
3. Wait for transcription (~3-7 seconds)
4. Text will be automatically inserted via clipboard + Ctrl+V

## 🧪 Testing

```bash
# Run all tests
npm run test

# Run with coverage
npm run test:coverage

# Run in UI mode
npm run test:ui
```

## 🏗️ Building for Production

```bash
# Build the application
npm run electron-build

# Output in: dist-electron/ and build/
```

### Platform-Specific Builds

```bash
# Linux (AppImage + .deb)
npm run build

# macOS (DMG)
# (requires macOS)
npm run build

# Windows (NSIS installer + portable)
# (requires Windows or Wine)
npm run build
```

## 📁 Project Structure

```
vibe-typer-personal/
├── src/
│   ├── main/                    # Electron main process
│   │   ├── index.ts            # Entry point
│   │   ├── hotkey-manager.ts   # Global hotkey listener
│   │   ├── audio-recorder.ts   # Audio recording logic
│   │   ├── text-inserter.ts    # Cross-platform text insertion
│   │   ├── database.ts         # Neon DB connection
│   │   └── api-client.ts       # OpenAI Whisper API
│   │
│   ├── renderer/               # React UI components
│   │   ├── App.tsx            # Main app component
│   │   ├── Recording.tsx       # Recording indicator window
│   │   ├── Dashboard.tsx       # Main dashboard window
│   │   ├── components/         # Reusable UI components
│   │   └── hooks/              # Custom React hooks
│   │
│   ├── shared/                 # Shared types & utilities
│   │   ├── types.ts           # TypeScript interfaces
│   │   ├── constants.ts       # App constants
│   │   └── utils.ts           # Utility functions
│   │
│   └── services/               # Business logic services
│       ├── recording.ts
│       ├── transcription.ts
│       ├── dictionary.ts
│       └── statistics.ts
│
├── config/                      # Configuration files
│   ├── electron-builder.json   # Electron build config
│   └── database.sql            # Database schema
│
├── scripts/                     # Build & setup scripts
│   ├── verify-setup.sh         # Environment verification
│   └── db-init.sql             # Database initialization
│
├── docs/                        # Documentation
│   ├── architecture.md         # System architecture
│   ├── api.md                  # API reference
│   ├── troubleshooting.md      # Common issues & fixes
│   └── development.md          # Development guide
│
├── resources/                   # Icons, assets
│   ├── icon.png               # App icon
│   ├── icon.icns              # macOS icon
│   └── icon.ico               # Windows icon
│
├── tests/                       # Test files
│   ├── unit/
│   ├── integration/
│   └── e2e/
│
├── .env.example                # Environment template
├── .eslintrc.json              # ESLint config
├── .prettierrc.json            # Prettier config
├── tsconfig.json               # TypeScript config
├── vite.config.ts              # Vite build config
├── tailwind.config.ts          # Tailwind CSS config
├── vitest.config.ts            # Test framework config
├── package.json                # Dependencies & scripts
└── README.md                   # This file
```

## 🛠️ Development Workflow

### Code Quality

```bash
# Check for linting issues
npm run lint

# Fix linting issues automatically
npm run lint:fix

# Check code formatting
npm run format:check

# Auto-format code
npm run format

# Run all checks (lint, format, build)
npm run verify
```

### Branching Strategy

For solo development:

```bash
# Create feature branch
git checkout -b feature/voice-recording

# Make changes & commit
git add .
git commit -m "Add voice recording functionality"

# Merge to main
git checkout main
git merge feature/voice-recording
git push origin main
```

### Commit Message Convention

Follow Conventional Commits:

```
feat:      A new feature
fix:       A bug fix
docs:      Documentation changes
refactor:  Code refactoring
test:      Adding or updating tests
style:     Code style changes (formatting, missing semicolons, etc.)
```

Example:
```bash
git commit -m "feat: add voice recording with Whisper API transcription"
```

## 📚 Documentation

- **[Architecture Documentation](./docs/architecture.md)** - System design, component breakdown, data flow
- **[API Reference](./docs/api.md)** - Whisper API, Database schema, IPC messages
- **[Troubleshooting Guide](./docs/troubleshooting.md)** - Common issues and solutions
- **[Development Guide](./docs/development.md)** - Adding features, extending functionality

## 🐛 Troubleshooting

### Issue: "Cannot find module 'electron'"

**Solution:**
```bash
rm -rf node_modules
npm install
```

### Issue: "OPENAI_API_KEY not found"

**Solution:**
1. Ensure `.env` file exists in project root
2. Add your API key: `OPENAI_API_KEY=sk-...`
3. Restart the application

### Issue: "PORT 5173 already in use"

**Solution:**
```bash
# Kill the process using the port
lsof -i :5173
kill -9 <PID>

# Or use different port (requires config change)
```

### Issue: "xdotool not found" (Linux)

**Solution:**
```bash
# Ubuntu/Debian
sudo apt install xdotool

# Fedora
sudo dnf install xdotool

# Arch
sudo pacman -S xdotool
```

See [Complete Troubleshooting Guide](./docs/troubleshooting.md) for more issues.

## ✅ Verification Checklist

Before starting development, verify:

- [ ] Node.js v22.0.0+ installed: `node --version`
- [ ] npm v10.0.0+ installed: `npm --version`
- [ ] Dependencies installed: `npm install` completes successfully
- [ ] Environment configured: `.env` file exists with API keys
- [ ] TypeScript compiles: `npm run build` succeeds
- [ ] Electron starts: `npm run electron-dev` launches application
- [ ] Recording indicator appears
- [ ] Tests run: `npm run test` executes without errors

## 🔗 Resources & Links

### Official Documentation
- [Electron Documentation](https://www.electronjs.org/docs)
- [React Documentation](https://react.dev)
- [OpenAI Whisper API](https://platform.openai.com/docs/guides/speech-to-text)
- [Neon PostgreSQL](https://neon.tech/docs)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)

### Project Resources
- **[Original VIBE TYPER Reference](../vibetyperReverseeing/)** - Real implementation to learn from
- **[Technical PRD](../TECHNICAL_PRD_FINAL.md)** - Complete specifications
- **[Research Findings](../PHASE_1_AND_2_RESEARCH_FINDINGS.md)** - Tech stack justification

## 📊 Project Status

| Component | Status | Notes |
|-----------|--------|-------|
| Project Setup | ✅ Complete | Directories, configs, dependencies |
| Hotkey System | 🔄 In Progress | Global Ctrl+Space listener |
| Audio Recording | 🔄 In Progress | Web Audio API capture |
| Whisper Integration | 🔄 In Progress | API client setup |
| Text Insertion | 🔄 In Progress | Clipboard + keyboard simulation |
| Dashboard UI | 🔄 In Progress | React UI components |
| Database | 🔄 In Progress | Neon PostgreSQL integration |
| Testing | ⏳ Planned | Unit & integration tests |
| Build & Distribution | ⏳ Planned | Electron builder setup |

## 🎯 Next Steps

1. **Start Development Server**: `npm run electron-dev`
2. **Implement Core Hotkey System**: See [Core Features](../PHASE_3_CORE_FEATURES_RESEARCH.md)
3. **Add Audio Recording**: Set up Web Audio API capture
4. **Integrate Whisper API**: Add transcription service
5. **Build Dashboard UI**: Create React components
6. **Connect Database**: Implement Neon PostgreSQL
7. **Run Tests**: Ensure reliability
8. **Build for Distribution**: Create installer

## 🤝 Contributing

This is a personal project, but the codebase follows best practices suitable for future open-source release.

### Code Standards
- **TypeScript strict mode** - Type safety throughout
- **ESLint + Prettier** - Consistent code style
- **Component testing** - Unit tests for critical functionality
- **Clear comments** - Self-documenting code

## 📄 License

This project is personal but structured for potential future open-source release under MIT License.

## 📞 Support

For issues or questions:
1. Check [Troubleshooting Guide](./docs/troubleshooting.md)
2. Review [Technical PRD](../TECHNICAL_PRD_FINAL.md) for specifications
3. Check existing issue discussions

---

## 🎓 Learning Resources Used

**Reverse Engineering Reference:**
- [Original VIBE TYPER Application](../vibetyperReverseeing/) - Real implementation to learn from
- [Professional Architecture](https://github.com/thewh1teagle/vibe) - Patterns only (no code copying)

**Technology Stack:**
- [Electron Best Practices](https://www.electronjs.org/docs/tutorial/best-practices)
- [React Hooks Guide](https://react.dev/reference/react/hooks)
- [Web Audio API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API)
- [OpenAI Documentation](https://platform.openai.com/docs)

---

**Generated:** October 22, 2025
**Status:** Ready for Implementation
**Next Phase:** Core Feature Development

*For detailed project planning, see [TECHNICAL_PRD_FINAL.md](../TECHNICAL_PRD_FINAL.md)*
