import SwiftUI

struct VoiceInputButton: View {
    @Bindable var speechRecognizer: SpeechRecognizer
    var onTranscription: (String) -> Void

    var body: some View {
        Button {
            HapticManager.voiceToggle()
            Task {
                if speechRecognizer.isRecording {
                    let finalText = speechRecognizer.transcribedText
                    speechRecognizer.stopRecording()
                    if !finalText.isEmpty {
                        onTranscription(finalText)
                    }
                } else {
                    if !speechRecognizer.isAuthorized {
                        await speechRecognizer.requestAuthorization()
                    }
                    if speechRecognizer.isAuthorized {
                        await speechRecognizer.startRecording()
                    }
                }
            }
        } label: {
            Image(systemName: speechRecognizer.isRecording ? "mic.fill" : "mic")
                .font(.title3)
                .foregroundStyle(speechRecognizer.isRecording ? .red : .secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(speechRecognizer.isRecording ? "Stop recording" : "Start voice input")
        .accessibilityHint(speechRecognizer.isRecording ? "Tap to stop recording and use transcribed text" : "Tap to start speaking your message")
    }
}
