import SwiftUI

struct ContentView: View {
    @StateObject private var speech = JapaneseSpeechTranslator()

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.width < 520

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: compact ? 10 : 16) {
                        if !compact {
                            Text("日文即時翻譯")
                                .font(.largeTitle.bold())
                            Text("日文語音 → 繁體中文字幕")
                                .foregroundStyle(.secondary)
                        }

                        HStack(spacing: 10) {
                            Button {
                                speech.start()
                            } label: {
                                Label(compact ? "開始" : "開始收音", systemImage: "mic.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            .disabled(speech.isListening)

                            Button {
                                speech.stop()
                            } label: {
                                Label("停止", systemImage: "stop.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .disabled(!speech.isListening)
                        }
                        .controlSize(compact ? .regular : .large)

                        HStack(spacing: 6) {
                            Circle()
                                .fill(speech.isListening ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            Text(speech.status)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }

                        GroupBox {
                            Text(speech.chinese.isEmpty ? "繁體中文字幕會顯示在這裡" : speech.chinese)
                                .font(compact ? .title3.weight(.semibold) : .title2.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: compact ? 90 : 130, alignment: .topLeading)
                                .textSelection(.enabled)
                        } label: {
                            Label("繁體中文", systemImage: "captions.bubble")
                        }

                        GroupBox {
                            Text(speech.japanese.isEmpty ? "等待日文語音……" : speech.japanese)
                                .font(.body)
                                .frame(maxWidth: .infinity, minHeight: compact ? 55 : 80, alignment: .topLeading)
                                .textSelection(.enabled)
                        } label: {
                            Label("日文辨識", systemImage: "waveform")
                        }

                        if !compact {
                            Text("請讓影片從 iPad 喇叭播放，並允許麥克風及語音辨識權限。翻譯服務需要網路。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(compact ? 10 : 16)
                }
                .navigationTitle(compact ? "即時翻譯" : "翻譯")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}
