import { app, BrowserWindow, ipcMain, globalShortcut } from 'electron'
import path from 'path'
import isDev from 'electron-is-dev'

let mainWindow: BrowserWindow | null = null

// Create the main window
function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1200,
    height: 700,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      preload: path.join(__dirname, 'preload.ts'),
    },
  })

  const startUrl = isDev
    ? 'http://localhost:5173'
    : `file://${path.join(__dirname, '../build/index.html')}`

  mainWindow.loadURL(startUrl)

  // Open DevTools in development
  if (isDev) {
    mainWindow.webContents.openDevTools()
  }

  mainWindow.on('closed', () => {
    mainWindow = null
  })
}

// Create recording indicator window
// function createRecordingIndicator() {
//   const indicatorWindow = new BrowserWindow({
//     width: 400,
//     height: 60,
//     frame: false,
//     alwaysOnTop: true,
//     transparent: true,
//     webPreferences: {
//       nodeIntegration: false,
//       contextIsolation: true,
//     },
//   })
//
//   const startUrl = isDev
//     ? 'http://localhost:5173/recording'
//     : `file://${path.join(__dirname, '../build/recording.html')}`
//
//   indicatorWindow.loadURL(startUrl)
//
//   return indicatorWindow
// }

// App event listeners
app.on('ready', () => {
  createWindow()

  // Register global hotkey
  globalShortcut.register('ctrl+space', () => {
    console.log('Hotkey Ctrl+Space pressed!')
    if (mainWindow) {
      mainWindow.webContents.send('hotkey:pressed', { hotkey: 'ctrl+space' })
    }
  })
})

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit()
  }
})

app.on('activate', () => {
  if (mainWindow === null) {
    createWindow()
  }
})

// IPC handlers
ipcMain.on('app:ready', () => {
  console.log('App is ready')
})

ipcMain.on('recording:start', () => {
  console.log('Recording started')
})

ipcMain.on('recording:stop', () => {
  console.log('Recording stopped')
})
