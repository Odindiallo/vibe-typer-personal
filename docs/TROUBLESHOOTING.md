# VIBE TYPER - Troubleshooting Guide

## Setup Issues

### Issue: "Cannot find module 'electron'"

**Symptoms:**
```
Error: Cannot find module 'electron'
```

**Causes:**
- `node_modules` not installed
- Corrupted installation
- Wrong Node version

**Solutions:**

1. **Clean reinstall dependencies:**
   ```bash
   rm -rf node_modules package-lock.json
   npm install
   ```

2. **Verify Node.js version:**
   ```bash
   node --version  # Should be v22.0.0+
   ```

3. **If on M1/M2 Mac:**
   ```bash
   # Use native version of Node
   arch -arm64 npm install
   ```

---

### Issue: "OPENAI_API_KEY is not defined"

**Symptoms:**
```
Error: OPENAI_API_KEY environment variable not set
```

**Causes:**
- `.env` file doesn't exist
- API key not configured
- `.env` file in wrong directory

**Solutions:**

1. **Create `.env` file:**
   ```bash
   cp .env.example .env
   ```

2. **Add your API key:**
   ```bash
   # Get from: https://platform.openai.com/api-keys
   OPENAI_API_KEY=sk-your-actual-key-here
   ```

3. **Verify file location:**
   ```bash
   ls -la .env  # Should be in project root
   ```

4. **Restart the application after editing**

---

### Issue: "PORT 5173 already in use"

**Symptoms:**
```
Error: listen EADDRINUSE :::5173
```

**Causes:**
- Another process using port 5173
- Previous dev server didn't shut down cleanly
- Port already in use by another application

**Solutions:**

1. **Find and kill the process (Linux/macOS):**
   ```bash
   lsof -i :5173
   kill -9 <PID>
   ```

2. **Find and kill the process (Windows):**
   ```bash
   netstat -ano | findstr :5173
   taskkill /PID <PID> /F
   ```

3. **Use a different port:**
   - Edit `vite.config.ts` and change port
   - Or use environment variable:
   ```bash
   VITE_PORT=5174 npm run electron-dev
   ```

---

### Issue: "npm: command not found"

**Symptoms:**
```
command not found: npm
```

**Causes:**
- Node.js not installed
- npm not in PATH

**Solutions:**

1. **Install Node.js:**
   - Download from: https://nodejs.org (v22.0.0+)
   - Run installer
   - Verify: `node --version` and `npm --version`

2. **Add npm to PATH (Linux/macOS):**
   ```bash
   # Usually automatic, but if not:
   echo 'export PATH="/usr/local/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   ```

---

## Development Issues

### Issue: Electron app won't start

**Symptoms:**
```
Uncaught Exception
Error: Failed to load main electron file
```

**Causes:**
- Build failed
- TypeScript errors
- Missing dependencies
- Corrupted electron installation

**Solutions:**

1. **Rebuild everything:**
   ```bash
   npm run build
   npm run electron-start
   ```

2. **Check for TypeScript errors:**
   ```bash
   npx tsc --noEmit
   ```

3. **Reinstall Electron:**
   ```bash
   npm install --save-dev electron@latest
   ```

4. **Check console for more details:**
   ```bash
   npm run electron-start  # Look at console output
   ```

---

### Issue: Hot reload not working

**Symptoms:**
- Changes to files don't reflect in running app
- Manual refresh required
- Vite not detecting changes

**Causes:**
- File watcher limit exceeded (Linux)
- Symlink issues
- File in excluded directory

**Solutions:**

1. **Increase file watcher limit (Linux):**
   ```bash
   # Check current limit
   cat /proc/sys/fs/inotify/max_user_watches

   # Increase to 524288
   echo fs.inotify.max_user_watches=524288 | sudo tee -a /etc/sysctl.conf
   sudo sysctl -p
   ```

2. **Restart dev server:**
   ```bash
   # Kill process
   pkill -f "electron-dev"

   # Restart
   npm run electron-dev
   ```

3. **Clear Vite cache:**
   ```bash
   rm -rf node_modules/.vite
   npm run electron-dev
   ```

---

### Issue: Recording doesn't work

**Symptoms:**
- Ctrl+Space doesn't trigger recording
- No audio captured
- Recording stuck in "Recording" state

**Causes:**
- Hotkey not working
- Microphone access denied
- Audio device problem

**Solutions:**

1. **Check microphone access:**
   ```bash
   # Linux: Test with arecord
   arecord -f cd test.wav  # Record 5 seconds, Ctrl+C to stop
   ```

2. **Verify hotkey binding:**
   - Restart app: `npm run electron-dev`
   - Press Ctrl+Space
   - Check console for hotkey events

3. **Try different microphone:**
   - Settings tab → Microphone dropdown
   - Select different device
   - Try "Default" first

4. **Check permissions (Linux):**
   ```bash
   # Verify pulseaudio/alsa access
   speaker-test -t wav -c 2
   ```

---

### Issue: Whisper API returns 401 (Unauthorized)

**Symptoms:**
```
Error: 401 Unauthorized from OpenAI API
Response: "Incorrect API key provided"
```

**Causes:**
- Invalid API key
- Expired API key
- Using wrong key format

**Solutions:**

1. **Verify API key format:**
   ```bash
   # Should start with "sk-"
   grep OPENAI_API_KEY .env
   ```

2. **Generate new API key:**
   - Go to: https://platform.openai.com/api-keys
   - Create new key
   - Copy the FULL key (all characters)
   - Update `.env` file
   - Restart app

3. **Check for extra spaces/quotes:**
   ```bash
   # Wrong:
   OPENAI_API_KEY = "sk-..."
   OPENAI_API_KEY='sk-...'

   # Correct:
   OPENAI_API_KEY=sk-...
   ```

---

### Issue: Database connection fails

**Symptoms:**
```
Error: connect ECONNREFUSED 127.0.0.1:5432
Error: getaddrinfo ENOTFOUND neon host
```

**Causes:**
- Database URL incorrect
- Neon server down
- Network connectivity issue
- Wrong password

**Solutions:**

1. **Verify database URL:**
   ```bash
   # Should look like:
   DATABASE_URL=postgresql://username:password@host:5432/dbname?sslmode=require
   ```

2. **Test connection (Linux/macOS):**
   ```bash
   # Install psql if needed
   sudo apt install postgresql-client  # Ubuntu
   brew install postgresql              # macOS

   # Test connection
   psql "$DATABASE_URL"
   ```

3. **Regenerate connection string:**
   - Go to: https://console.neon.tech
   - Select project
   - Copy fresh connection string
   - Update `.env` file

4. **Check network:**
   ```bash
   # Can you reach the host?
   ping ep-floral-sun-agv50mwr.us-east-1.aws.neon.tech

   # Check DNS resolution
   nslookup ep-floral-sun-agv50mwr.us-east-1.aws.neon.tech
   ```

---

### Issue: Text insertion doesn't work (Linux)

**Symptoms:**
- Recording works, transcription succeeds
- Text doesn't appear in target application
- No error messages

**Causes:**
- xdotool not installed
- X11/Wayland compatibility issue
- Window manager doesn't support keystroke simulation

**Solutions:**

1. **Install xdotool:**
   ```bash
   # Ubuntu/Debian
   sudo apt install xdotool

   # Fedora
   sudo dnf install xdotool

   # Arch
   sudo pacman -S xdotool
   ```

2. **Test xdotool:**
   ```bash
   # Open a text editor
   gedit &

   # Type with xdotool
   xdotool type "Hello World"
   ```

3. **Check display server:**
   ```bash
   echo $DISPLAY     # Should show :0, :1, etc.
   echo $WAYLAND_DISPLAY  # If using Wayland
   ```

4. **Switch to X11 if on Wayland:**
   - At login screen, select "Ubuntu on Xorg" or similar
   - X11 has better compatibility with xdotool

---

### Issue: Clipboard paste fails

**Symptoms:**
- Whisper transcription succeeds
- Text not in clipboard
- Ctrl+V doesn't insert anything

**Causes:**
- Clipboard manager not accessible
- Original clipboard content not restored
- Permission issues

**Solutions:**

1. **Check clipboard (Linux):**
   ```bash
   # Install xclip if needed
   sudo apt install xclip

   # Test clipboard
   echo "test" | xclip -selection clipboard
   xclip -selection clipboard -o
   ```

2. **Try clipboard reset:**
   ```bash
   # Clear clipboard
   echo -n "" | xclip -selection clipboard
   ```

---

## UI/UX Issues

### Issue: Recording indicator window is off-screen

**Symptoms:**
- Window visible on startup but disappears
- Can't see recording status
- Window stuck in corner

**Causes:**
- Monitor disconnected since last run
- Multi-monitor setup changed
- Window position saved outside visible area

**Solutions:**

1. **Reset window position:**
   ```bash
   # Delete saved window positions
   rm ~/.config/vibe-typer/window-state.json
   npm run electron-dev
   ```

2. **Drag window back:**
   - Look for floating bar near top-left
   - Click and drag to visible area

---

### Issue: Dark mode doesn't work

**Symptoms:**
- UI appears in light theme always
- Theme toggle has no effect

**Causes:**
- Theme setting not persisted
- CSS media query issue

**Solutions:**

1. **Force dark mode:**
   - Settings → Theme → Dark
   - Wait for save confirmation
   - Restart app

2. **Clear theme cache:**
   ```bash
   rm ~/.config/vibe-typer/settings.json
   npm run electron-dev
   ```

---

## Platform-Specific Issues

### macOS Issues

#### Issue: "Cannot find xdotool" on macOS

This is expected! macOS uses AppleScript, not xdotool.

**Solution:**
- Text insertion uses AppleScript on macOS (automatic)
- No action needed

---

#### Issue: "App cannot be opened because Apple cannot check it"

**Symptoms:**
```
"VIBE TYPER.app" cannot be opened because Apple cannot check it for malicious software
```

**Causes:**
- App not code-signed
- Running unsigned build

**Solutions:**

1. **Allow app in Security Settings:**
   - Open System Settings → Privacy & Security
   - Look for VIBE TYPER in "Security" section
   - Click "Allow Anyway"

2. **Or remove quarantine attribute:**
   ```bash
   xattr -d com.apple.quarantine "/Applications/VIBE TYPER.app"
   ```

---

### Windows Issues

#### Issue: "Application failed to initialize"

**Symptoms:**
```
Application Error
Error: Cannot find module 'electron'
```

**Causes:**
- Missing Visual Studio Build Tools
- Corrupted electron binary
- Permission issues

**Solutions:**

1. **Install build tools:**
   - Download: https://visualstudio.microsoft.com/downloads/
   - Select "Desktop development with C++"
   - Install

2. **Reinstall electron:**
   ```bash
   npm install --save-dev electron@latest
   npm run electron-dev
   ```

---

#### Issue: Text insertion doesn't work in Windows

**Symptoms:**
- Recording works, transcription succeeds
- Text doesn't appear
- No error in logs

**Causes:**
- Win32 API not available
- Insufficient permissions
- Antivirus blocking

**Solutions:**

1. **Check permissions:**
   - Run app as Administrator:
   ```bash
   # Right-click cmd.exe
   # Select "Run as Administrator"
   npm run electron-dev
   ```

2. **Disable antivirus temporarily:**
   - Some antivirus blocks keystroke simulation
   - Temporarily disable to test
   - Add app to whitelist

---

### Linux Distribution Issues

#### Ubuntu/Debian

**Missing system libraries:**
```bash
sudo apt install build-essential libssl-dev pkg-config
```

#### Fedora

**Missing system libraries:**
```bash
sudo dnf install gcc openssl-devel
```

#### Arch

**Missing system libraries:**
```bash
sudo pacman -S base-devel openssl
```

---

## Database Issues

### Issue: Database tables don't exist

**Symptoms:**
```
Error: relation "transcriptions" does not exist
```

**Causes:**
- Database schema not initialized
- Migration not run
- Wrong database connection

**Solutions:**

1. **Initialize database manually:**
   ```bash
   npm run db:init  # When available

   # Or manually:
   psql "$DATABASE_URL" < scripts/database.sql
   ```

2. **Verify connection works:**
   ```bash
   psql "$DATABASE_URL" -c "SELECT version();"
   ```

---

## Testing Issues

### Issue: Tests fail with "Cannot find module"

**Symptoms:**
```
Cannot find module '@/types' from 'src/test.ts'
```

**Causes:**
- vitest config not resolving aliases
- Dependencies not installed

**Solutions:**

1. **Rebuild test cache:**
   ```bash
   rm -rf node_modules/.vitest
   npm run test
   ```

2. **Verify paths in vitest.config.ts:**
   - Check alias mappings
   - Ensure they match tsconfig.json

---

## Performance Issues

### Issue: App is slow / laggy

**Symptoms:**
- Recording indicator animations stutter
- Dashboard slow to load
- High CPU/memory usage

**Causes:**
- Too many transcriptions in history
- Unoptimized components re-rendering
- Database queries slow

**Solutions:**

1. **Clear old transcriptions:**
   - Settings → Clear History
   - Or: `npm run db:clear`

2. **Check performance:**
   - DevTools: F12
   - Check CPU/Memory tabs
   - Look for slow queries/renders

3. **Optimize database:**
   ```bash
   # Vacuum and optimize
   psql "$DATABASE_URL" -c "VACUUM ANALYZE;"
   ```

---

## Getting Help

If you've tried these solutions and still have issues:

1. **Check console logs:**
   ```bash
   # Development console
   F12 in app, check Console tab

   # Or run in debug mode
   npm run electron-dev 2>&1 | tee debug.log
   ```

2. **Check logs directory:**
   ```bash
   # Linux/macOS
   ~/.config/vibe-typer/logs/

   # Windows
   %APPDATA%\vibe-typer\logs\
   ```

3. **Search existing issues:**
   - GitHub Issues (if public repo)
   - Stack Overflow

4. **Minimal reproduction:**
   - Create minimal test case
   - Document exact steps
   - Share error message & logs

---

**Last Updated:** October 22, 2025
**Troubleshooting Version:** 1.0
