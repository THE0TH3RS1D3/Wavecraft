import SwiftUI

/// Bottom transport: skip to start, stop, play/pause, record, loop, skip to end.
struct TransportBar: View {
    @Bindable var store: EditorStore

    private var stopEnabled: Bool {
        store.playback.isPlaying || store.recorder.isRecording
    }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(WCTheme.strokeSoft)
                .frame(height: 1)

            HStack(spacing: 0) {
                TransportButton(symbol: "backward.end.fill",
                                label: "Go to start",
                                size: 36,
                                enabled: store.canEdit) {
                    store.skipToStart()
                }

                Spacer(minLength: 4)

                TransportButton(symbol: "stop.fill",
                                label: "Stop",
                                size: 38,
                                enabled: stopEnabled) {
                    store.stopTransport()
                }

                Spacer(minLength: 4)

                Group {
                    PlayButton(store: store)

                    Spacer(minLength: 4)

                    RecordButton(store: store)

                    Spacer(minLength: 4)

                    LoopButton(store: store)
                }

                Spacer(minLength: 4)

                TransportButton(symbol: "forward.end.fill",
                                label: "Go to end",
                                size: 36,
                                enabled: store.canEdit) {
                    store.skipToEnd()
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 9)
            .padding(.bottom, 7)
        }
        .background(
            LinearGradient(colors: [WCTheme.panel, WCTheme.background],
                           startPoint: .top,
                           endPoint: .bottom)
        )
    }
}

private struct TransportButton: View {
    let symbol: String
    let label: String
    let size: CGFloat
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(enabled ? WCTheme.textPrimary : WCTheme.textFaint)
                .frame(width: size, height: size)
                .background(Circle().fill(WCTheme.panel))
                .overlay(Circle().stroke(WCTheme.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.6)
        .accessibilityLabel(label)
    }
}

private struct PlayButton: View {
    @Bindable var store: EditorStore

    private var isPlaying: Bool { store.playback.isPlaying }
    private var isEnabled: Bool { store.canEdit && !store.project.isEmpty }

    var body: some View {
        Button {
            store.togglePlay()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isPlaying
                                ? [WCTheme.amber, Color(hex: 0xE09B2D)]
                                : [WCTheme.accent, WCTheme.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 21, weight: .black))
                    .foregroundStyle(WCTheme.background)
                    .offset(x: isPlaying ? 0 : 2)
            }
            .frame(width: 56, height: 56)
            .shadow(color: (isPlaying ? WCTheme.amber : WCTheme.accent).opacity(0.28),
                    radius: 10, x: 0, y: 4)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(isPlaying ? "Pause" : "Play")
    }
}

private struct RecordButton: View {
    @Bindable var store: EditorStore

    var body: some View {
        let recording = store.recorder.isRecording
        let preparing = store.isPreparingRecording

        Button {
            store.toggleRecording()
        } label: {
            ZStack {
                Circle()
                    .fill(recording ? WCTheme.danger.opacity(0.22) : WCTheme.panel)
                Circle()
                    .stroke(recording ? WCTheme.danger : WCTheme.stroke, lineWidth: recording ? 2 : 1.2)

                if preparing {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(WCTheme.danger)
                } else if recording {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(WCTheme.danger)
                        .frame(width: 15, height: 15)
                } else {
                    Circle()
                        .fill(WCTheme.danger)
                        .frame(width: 18, height: 18)
                }
            }
            .frame(width: 42, height: 42)
            .opacity(store.canEdit || recording || preparing ? 1 : 0.4)
        }
        .buttonStyle(.plain)
        .disabled((!store.canEdit && !recording) || preparing)
        .accessibilityLabel(recording ? "Stop recording" : "Record")
    }
}

private struct LoopButton: View {
    @Bindable var store: EditorStore

    var body: some View {
        let isOn = store.playback.loopEnabled

        Button {
            store.toggleLoop()
        } label: {
            Image(systemName: "repeat")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(isOn ? WCTheme.background : WCTheme.textSecondary)
                .frame(width: 38, height: 38)
                .background(Circle().fill(isOn ? WCTheme.accent : WCTheme.panel))
                .overlay(Circle().stroke(isOn ? WCTheme.accent : WCTheme.stroke, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
        .disabled(!store.canEdit)
        .opacity(store.canEdit ? 1 : 0.45)
        .accessibilityLabel(isOn ? "Turn loop off" : "Turn loop on")
    }
}
