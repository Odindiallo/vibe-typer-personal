import { useEffect, useState } from 'react'
import './App.css'

function App() {
  const [recordingState, setRecordingState] = useState<'idle' | 'recording' | 'processing'>('idle')
  const [transcription, setTranscription] = useState('')

  useEffect(() => {
    // Listen for hotkey events from main process
    if (window.electron) {
      window.electron.on('hotkey:pressed', (data: any) => {
        console.log('Hotkey detected:', data)
        if (recordingState === 'idle') {
          setRecordingState('recording')
        } else if (recordingState === 'recording') {
          setRecordingState('processing')
          // Simulate transcription
          setTimeout(() => {
            setTranscription('Sample transcription: Hello world!')
            setRecordingState('idle')
          }, 2000)
        }
      })
    }
  }, [recordingState])

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-900 via-purple-800 to-indigo-900 p-8">
      <div className="max-w-2xl mx-auto">
        {/* Header */}
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-white mb-2">VIBE TYPER</h1>
          <p className="text-purple-200">Voice-to-Text Desktop Application</p>
        </div>

        {/* Main Content */}
        <div className="bg-white rounded-lg shadow-2xl p-8">
          {/* Recording Status */}
          <div className="mb-8">
            <h2 className="text-xl font-semibold text-gray-800 mb-4">Status</h2>
            <div className="flex items-center gap-4">
              <div
                className={`w-4 h-4 rounded-full ${
                  recordingState === 'idle'
                    ? 'bg-green-500'
                    : recordingState === 'recording'
                      ? 'bg-red-500 animate-pulse'
                      : 'bg-yellow-500 animate-pulse'
                }`}
              ></div>
              <span className="text-lg text-gray-700">
                {recordingState === 'idle'
                  ? 'Ready (Press Ctrl+Space to record)'
                  : recordingState === 'recording'
                    ? 'Recording... (Press Ctrl+Space to stop)'
                    : 'Processing transcription...'}
              </span>
            </div>
          </div>

          {/* Transcription Display */}
          {transcription && (
            <div className="mb-8">
              <h2 className="text-xl font-semibold text-gray-800 mb-4">Last Transcription</h2>
              <div className="bg-gray-100 p-4 rounded-lg">
                <p className="text-gray-700">{transcription}</p>
              </div>
            </div>
          )}

          {/* Instructions */}
          <div className="bg-blue-50 border-l-4 border-blue-500 p-4 rounded">
            <p className="text-blue-700 font-semibold mb-2">How to use:</p>
            <ol className="list-decimal list-inside text-blue-600 space-y-1">
              <li>Press <kbd className="bg-gray-200 px-2 py-1 rounded">Ctrl+Space</kbd> to start recording</li>
              <li>Speak clearly into your microphone</li>
              <li>Press <kbd className="bg-gray-200 px-2 py-1 rounded">Ctrl+Space</kbd> again to stop</li>
              <li>Text will appear here and be inserted into your active window</li>
            </ol>
          </div>

          {/* Stats */}
          <div className="grid grid-cols-3 gap-4 mt-8">
            <div className="bg-gradient-to-br from-purple-500 to-purple-600 text-white p-4 rounded-lg text-center">
              <div className="text-2xl font-bold">0</div>
              <div className="text-sm opacity-90">Transcriptions</div>
            </div>
            <div className="bg-gradient-to-br from-indigo-500 to-indigo-600 text-white p-4 rounded-lg text-center">
              <div className="text-2xl font-bold">0 min</div>
              <div className="text-sm opacity-90">Recorded</div>
            </div>
            <div className="bg-gradient-to-br from-pink-500 to-pink-600 text-white p-4 rounded-lg text-center">
              <div className="text-2xl font-bold">0</div>
              <div className="text-sm opacity-90">Words Typed</div>
            </div>
          </div>
        </div>

        {/* Footer */}
        <div className="text-center mt-8 text-purple-200 text-sm">
          <p>Version 0.1.0 • Personal Edition</p>
          <p className="mt-2">Powered by OpenAI Whisper API</p>
        </div>
      </div>
    </div>
  )
}

declare global {
  interface Window {
    electron?: {
      on: (channel: string, callback: (...args: any[]) => void) => void
      send: (channel: string, data?: any) => void
      invoke: (channel: string, data?: any) => Promise<any>
      removeListener: (channel: string, callback: (...args: any[]) => void) => void
    }
  }
}

export default App
