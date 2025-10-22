import { contextBridge, ipcRenderer } from 'electron'

// Expose safe IPC API to renderer
contextBridge.exposeInMainWorld('electron', {
  on: (channel: string, callback: (...args: any[]) => void) => {
    ipcRenderer.on(channel, (_event, ...args) => callback(...args))
  },
  send: (channel: string, data?: any) => {
    ipcRenderer.send(channel, data)
  },
  invoke: (channel: string, data?: any) => {
    return ipcRenderer.invoke(channel, data)
  },
  removeListener: (channel: string, callback: (...args: any[]) => void) => {
    ipcRenderer.removeListener(channel, callback as any)
  },
})
