# VIBE TYPER - System Architecture Documentation

## 1. System Overview

VIBE TYPER Personal Edition is a voice-to-text desktop application that:
1. Listens for global hotkey (Ctrl+Space)
2. Records audio from microphone
3. Sends audio to OpenAI Whisper API for transcription
4. Applies custom dictionary rules
5. Inserts text into active application via clipboard

The application is built with Electron (desktop framework) and React (UI), communicating between the main process (Electron) and renderer process (UI) via IPC.

## 2. System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      USER APPLICATION                            │
│                  (Any text editor, IDE, etc.)                    │
└──────────────────────┬──────────────────────────────────────────┘
                       │
                       │ (Ctrl+V paste after hotkey detection)
                       │
        ┌──────────────┴──────────────┐
        │                             │
        ▼                             ▼
┌──────────────────┐        ┌──────────────────┐
│  RECORDING       │        │  DASHBOARD       │
│  INDICATOR       │        │  WINDOW          │
│                  │        │                  │
│ - State: idle    │        │ - Settings       │
│ - Recording      │        │ - History        │
│ - Processing     │        │ - Statistics     │
│ - Success        │        │ - Dictionary     │
│ - Error          │        │ - Help           │
└────────┬─────────┘        └────────┬─────────┘
         │                           │
         └───────────┬───────────────┘
                     │
                     ▼
        ┌────────────────────────────┐
        │  ELECTRON MAIN PROCESS     │
        │  (Node.js Backend)         │
        └────────────────────────────┘
                     │
        ┌────────────┴────────────┐
        │                         │
        ▼                         ▼
    ┌─────────────┐          ┌─────────────┐
    │ SERVICES    │          │ PLATFORM    │
    │             │          │ HANDLERS    │
    │ - Hotkey    │          │             │
    │ - Audio     │          │ - Linux     │
    │ - API       │          │   (xdotool)│
    │ - Database  │          │ - Windows   │
    │ - Dict      │          │   (Win32)   │
    └─────────────┘          │ - macOS     │
        │                    │   (AppleScript)
        │                    └─────────────┘
        │
        ├─────────────┬──────────────┬──────────────┐
        │             │              │              │
        ▼             ▼              ▼              ▼
    ┌────────┐  ┌────────┐     ┌────────┐    ┌────────┐
    │ OpenAI │  │ Neon   │     │Clipboard   │
    │Whisper │  │ PostgreSQL   │Management  │
    │  API   │  │ Database│     │    + KB    │
    │        │  │        │     │ Simulation │
    └────────┘  └────────┘     └────────┘   └────────┘
```

## 3. Component Architecture

### 3.1 Electron Main Process (`src/main/`)

The Electron main process runs as a Node.js backend and handles:
- System integration (hotkeys, keyboard events)
- Audio capture from microphone
- API communication with external services
- Database operations
- IPC communication with UI

**Key Modules:**

```
src/main/
├── index.ts                 # Entry point, initializes all systems
├── hotkey-manager.ts       # Global hotkey listener (Ctrl+Space)
├── audio-recorder.ts       # Web Audio API recording & encoding
├── text-inserter.ts        # Cross-platform text insertion
├── api-client.ts           # OpenAI Whisper API client
├── database.ts             # Neon PostgreSQL connection & queries
├── dictionary-engine.ts    # Custom word replacement logic
├── window-manager.ts       # Create/manage app windows
├── ipc-handlers.ts         # IPC event handlers (main ↔ renderer)
└── state-machine.ts        # Recording state management
```

**Responsibilities:**

| Module | Responsibility |
|--------|-----------------|
| `hotkey-manager.ts` | Listen for Ctrl+Space anywhere, trigger recording start/stop |
| `audio-recorder.ts` | Capture audio via mediaDevices.getUserMedia, encode to WAV |
| `api-client.ts` | Send WAV to Whisper API, handle authentication & errors |
| `text-inserter.ts` | Put text in clipboard, simulate Ctrl+V in active window |
| `database.ts` | Store/retrieve transcriptions, settings, statistics |
| `dictionary-engine.ts` | Apply custom word replacements to transcription |
| `window-manager.ts` | Create recording indicator & dashboard windows |
| `ipc-handlers.ts` | Expose main process functionality to React UI |

### 3.2 React Renderer Process (`src/renderer/`)

The renderer process runs the UI in a Chromium browser window and handles:
- User interface rendering
- User interactions (clicks, form inputs)
- Local state management (Zustand)
- Communication with main process via IPC

**Component Structure:**

```
src/renderer/
├── App.tsx                  # Root component, initializes UI
├── Recording.tsx            # Floating recording indicator window
├── Dashboard.tsx            # Main application window
├── components/
│   ├── ui/                 # Reusable UI components
│   │   ├── Button.tsx
│   │   ├── TextInput.tsx
│   │   ├── Modal.tsx
│   │   └── ...
│   ├── Recording/          # Recording indicator specific
│   │   ├── IndicatorBar.tsx
│   │   ├── StateIcon.tsx
│   │   └── DragHandle.tsx
│   ├── Dashboard/          # Dashboard window specific
│   │   ├── Header.tsx
│   │   ├── Tabs.tsx
│   │   ├── Home.tsx        # Quick stats tab
│   │   ├── History.tsx     # Transcription history
│   │   ├── Settings.tsx    # Settings configuration
│   │   ├── Dictionary.tsx  # Custom dictionary
│   │   └── Help.tsx
│   └── Notifications/      # Toast notifications
│       └── Toast.tsx
├── hooks/
│   ├── useRecording.ts     # Recording state & controls
│   ├── useDatabase.ts      # Database queries
│   ├── useSettings.ts      # Settings management
│   └── useHistory.ts       # Transcription history
├── stores/
│   ├── recording-store.ts  # Zustand recording state
│   ├── settings-store.ts   # Zustand settings state
│   └── ui-store.ts         # Zustand UI state
├── utils/
│   ├── api.ts             # API communication
│   ├── ipc.ts             # IPC wrapper functions
│   └── formatting.ts      # Text formatting utilities
└── styles/
    ├── globals.css        # Global styles
    ├── tailwind.css       # Tailwind imports
    └── components.css     # Component-specific styles
```

**Component Hierarchy:**

```
App
├── Recording (Window 1 - Floating Indicator)
│   ├── IndicatorBar
│   │   ├── StateIcon
│   │   ├── Timer (during recording)
│   │   └── DragHandle
│   └── TrayIcon
└── Dashboard (Window 2 - Main Application)
    ├── Header
    │   ├── AppTitle
    │   └── CloseButton
    ├── Tabs
    │   ├── Home Tab
    │   │   ├── QuickStats
    │   │   ├── StartButton
    │   │   └── RecentTranscriptions
    │   ├── History Tab
    │   │   ├── SearchBar
    │   │   ├── TranscriptionList
    │   │   └── CopyButton
    │   ├── Settings Tab
    │   │   ├── HotkeyInput
    │   │   ├── LanguageSelect
    │   │   ├── MicrophoneSelect
    │   │   └── APIKeyInput
    │   ├── Dictionary Tab
    │   │   ├── RulesList
    │   │   ├── AddRuleForm
    │   │   └── DeleteButton
    │   └── Help Tab
    │       ├── Shortcuts
    │       ├── Troubleshooting
    │       └── About
    └── Notifications
        └── Toast (ephemeral)
```

### 3.3 Shared Layer (`src/shared/`)

Shared code between main and renderer processes:

```
src/shared/
├── types.ts                # TypeScript interfaces
│   ├── IPC Message types
│   ├── Recording state types
│   ├── API response types
│   └── Database model types
├── constants.ts            # App-wide constants
│   ├── Hotkey codes
│   ├── API endpoints
│   ├── Database config
│   └── Limits & timeouts
└── utils.ts               # Shared utility functions
    ├── Validation
    ├── Formatting
    └── Error handling
```

### 3.4 Services Layer (`src/services/`)

Business logic services called by main process:

```
src/services/
├── recording-service.ts    # Recording orchestration
├── transcription-service.ts# Whisper API + dictionary pipeline
├── database-service.ts     # Database CRUD operations
├── statistics-service.ts   # Aggregation & statistics
├── settings-service.ts     # Settings persistence
└── error-handler.ts        # Global error handling
```

## 4. Data Flow Diagrams

### 4.1 Recording & Transcription Flow

```
User presses Ctrl+Space
        │
        ▼
Hotkey Manager detects
        │
        ▼
Recording Indicator changes to "Recording"
        │
        ▼
Audio Recorder captures audio (16kHz, PCM)
        │
        ▼
User presses Ctrl+Space again (or timeout at 3min)
        │
        ▼
Audio Recorder stops & encodes to WAV
        │
        ▼
Recording Indicator changes to "Processing..."
        │
        ▼
API Client sends WAV to Whisper API
        │
        ▼
Whisper API returns text
        │
        ▼
Dictionary Engine applies replacements
        │
        ▼
Text Inserter puts text in clipboard
        │
        ▼
Text Inserter simulates Ctrl+V
        │
        ▼
Text appears in user's application
        │
        ▼
Database Service saves to Neon PostgreSQL
        │
        ▼
UI updates with statistics
        │
        ▼
Recording Indicator changes back to "Idle"
```

### 4.2 IPC Communication Flow

```
MAIN PROCESS                          RENDERER PROCESS (React)
     │                                        │
     │  ipcMain.on('record:start')  ◄────────│ User clicks record button
     │◄─ Argument: {}                          │
     │                                        │
     ├─► Start audio recording                │
     │                                        │
     │  ipcMain.handle('record:stop')        │ User clicks stop button
     │◄────────────────────────────────────────│
     │                                        │
     ├─► Stop recording & encode             │
     ├─► Send to Whisper API                 │
     ├─► Apply dictionary                    │
     ├─► Save to database                    │
     │                                        │
     │  ipcRenderer.invoke('record:getStatus') ──►│ React hook requests status
     │◄───────────────────────────────────────────│
     │  Return: { state, timer, text }      │
     │                                        │
     ├─► ipcRenderer.send('status:update')   │
     │  { state: 'processing' }              │
     │────────────────────────────────►│ React receives status
     │                                │ Updates UI
```

## 5. State Management

### 5.1 Main Process State Machine

Recording states:

```
    ┌─────────┐
    │  IDLE   │ (Default: app ready)
    └─────────┘
        │ Hotkey pressed (Ctrl+Space)
        ▼
    ┌─────────┐
    │RECORDING│ (Capturing audio)
    └─────────┘
        │ Hotkey pressed again OR 3min timeout
        ▼
    ┌──────────────┐
    │ENCODING/PREP │ (Converting audio to WAV)
    └──────────────┘
        │
        ▼
    ┌──────────────┐
    │  PROCESSING  │ (Sending to Whisper API)
    └──────────────┘
        │
        ├─ Success ──┐
        │            ▼
        │        ┌────────────┐
        │        │ INSERTING  │ (Putting text in clipboard)
        │        └────────────┘
        │            │
        │            ▼
        └─────── ┌──────────────┐
                 │ SAVING       │ (Saving to database)
                 └──────────────┘
                      │
                      ▼
                 ┌──────────────┐
                 │ SUCCESS      │
                 └──────────────┘
                      │
                      ▼ (Auto-reset after 2sec)
                 ┌─────────┐
                 │  IDLE   │
                 └─────────┘

Error at any point: IDLE + error toast
```

### 5.2 React State (Zustand)

Global state stores:

```typescript
// Recording Store
recording: {
  state: 'idle' | 'recording' | 'processing' | 'success' | 'error',
  timer: number,           // Seconds elapsed
  transcript: string,      // Raw transcription
  error: string | null,    // Error message
}

// Settings Store
settings: {
  hotkey: 'ctrl+space',    // Global hotkey
  language: 'en',          // Whisper language
  microphone: 'default',   // Audio input device
  theme: 'dark',           // UI theme
  autoFormat: boolean,     // Auto apply dictionary
  apiKey: string,          // OpenAI API key (encrypted)
}

// UI Store
ui: {
  activeTab: 'home' | 'history' | 'settings' | 'dictionary' | 'help',
  showRecordingWindow: boolean,
  notificationQueue: Toast[],
  searchQuery: string,
}
```

## 6. External Service Integration

### 6.1 OpenAI Whisper API

**Endpoint:** `https://api.openai.com/v1/audio/transcriptions`

**Request:**
```
POST /v1/audio/transcriptions
Authorization: Bearer $OPENAI_API_KEY
Content-Type: multipart/form-data

file=<WAV binary>
model=base
language=en
```

**Response:**
```json
{
  "text": "Hello this is a test transcription"
}
```

**Error Handling:**
- 401 Unauthorized: Invalid API key
- 429 Too Many Requests: Rate limited
- 500 Server Error: Retry with exponential backoff

### 6.2 Neon PostgreSQL Database

**Connection Pool:**
- Min connections: 2
- Max connections: 20
- Idle timeout: 30 seconds

**Tables:**
1. `transcriptions` - Voice recordings & results
2. `settings` - User configuration
3. `dictionary_rules` - Custom replacements
4. `statistics` - Usage aggregation

See `config/database.sql` for full schema.

### 6.3 Platform-Specific Text Insertion

**Linux (X11):**
```bash
# Via xdotool
xdotool key ctrl+v
```

**Windows:**
```javascript
// Via Windows API
SendKeys("^v")
```

**macOS:**
```applescript
tell application "System Events"
    keystroke "v" using {command down}
end tell
```

## 7. Database Schema

### 7.1 Tables

**transcriptions**
```sql
id UUID PRIMARY KEY
user_id VARCHAR(255)       -- Device identifier
audio_duration INTEGER     -- Seconds
recorded_at TIMESTAMP
transcription TEXT        -- Raw output from Whisper
processed TEXT            -- After dictionary
language VARCHAR(10)      -- Language code
tokens_used INTEGER       -- Whisper API usage
```

**settings**
```sql
id UUID PRIMARY KEY
user_id VARCHAR(255)
key VARCHAR(100)          -- Setting name
value TEXT               -- Setting value
updated_at TIMESTAMP
```

**dictionary_rules**
```sql
id UUID PRIMARY KEY
user_id VARCHAR(255)
pattern TEXT              -- Regex pattern
replacement TEXT         -- Replacement text
enabled BOOLEAN
```

**statistics**
```sql
id UUID PRIMARY KEY
user_id VARCHAR(255)
date DATE
words_typed INTEGER
minutes_recorded INTEGER
transcription_count INTEGER
```

## 8. Build System

### 8.1 Development Build

```
npm run electron-dev
  │
  ├─► Vite starts dev server (HMR enabled)
  ├─► Electron launches with localhost:5173
  └─► Hot reload on file changes
```

### 8.2 Production Build

```
npm run electron-build
  │
  ├─► TypeScript compiles to dist/
  ├─► Vite builds React to dist/
  ├─► Electron-builder packages
  │   ├─ Linux: .AppImage + .deb
  │   ├─ Windows: NSIS installer + portable
  │   └─ macOS: DMG
  └─► Output in: build/
```

## 9. Error Handling Strategy

### 9.1 Error Categories

1. **User Errors** (Toast notification)
   - Microphone not available
   - Network timeout
   - Invalid settings

2. **System Errors** (Error modal)
   - Database connection failed
   - Out of memory
   - Electron crash

3. **External Errors** (Retry + fallback)
   - Whisper API down
   - Network unreachable
   - Database unreachable

### 9.2 Recovery Strategies

```
Recording Error
  │
  ├─ Audio capture failed
  │   └─ Fallback: Prompt to select microphone
  │
  ├─ Whisper API failed (4xx)
  │   └─ Fallback: Show error, let user retry
  │
  ├─ Whisper API failed (5xx)
  │   └─ Fallback: Exponential backoff (max 3 retries)
  │
  └─ Database failed
      └─ Fallback: Queue in memory, sync when back online
```

## 10. Security Considerations

### 10.1 API Key Protection

- Stored in `.env` file (never committed)
- Loaded into environment variable at runtime
- Never logged or displayed in UI
- Not stored in database or settings

### 10.2 Database Security

- Connection string from Neon includes SSL/TLS
- No direct SQL injection (use parameterized queries)
- Prepared statements for all queries

### 10.3 Keyboard/Clipboard Access

- Only access when user presses Ctrl+Space
- Clipboard temporarily holds transcription
- Original clipboard content restored after paste

## 11. Performance Considerations

### 11.1 Audio Recording

- **Sample rate:** 16kHz (Whisper API requirement)
- **Bit depth:** 16-bit PCM
- **Channels:** Mono (1 channel)
- **Max duration:** 3 minutes (180 seconds)

**Memory usage:**
```
16kHz × 180sec × 2bytes/sample = 5.76MB max
```

### 11.2 API Communication

- **Request timeout:** 60 seconds
- **Retry strategy:** Exponential backoff (1s, 2s, 4s, 8s)
- **Max retries:** 3
- **Connection pooling:** 10-20 persistent connections

### 11.3 UI Rendering

- **Recording indicator:** 60 FPS animations
- **Dashboard:** React.memo for component optimization
- **History list:** Virtual scrolling (10000+ items)

## 12. Testing Architecture

### 12.1 Test Types

1. **Unit Tests** (Vitest + React Testing Library)
   - Audio encoding logic
   - Dictionary replacements
   - Text formatting utilities

2. **Integration Tests**
   - Recording → Whisper API → Dictionary → Database
   - IPC communication (main ↔ renderer)
   - Database CRUD operations

3. **E2E Tests** (Playwright)
   - Full user workflows
   - Cross-platform text insertion
   - Error scenarios

### 12.2 Coverage Goals

- **Core Services:** 80%+ coverage
- **UI Components:** 60%+ coverage
- **Overall:** 70%+ coverage

## 13. Scalability & Future Enhancements

### 13.1 Multi-Device Sync

Currently per-device, future:
- User accounts & authentication
- Cloud data sync (transcriptions, settings)
- Conflict resolution

### 13.2 Enhanced Features

- Real-time transcription streaming
- AI text rewriting
- Advanced search with filters
- Plugin system

### 13.3 Performance Improvements

- Binary protocol for IPC (instead of JSON)
- Worker threads for audio encoding
- Database query optimization

---

**Document Version:** 1.0
**Last Updated:** October 22, 2025
**Status:** Complete
