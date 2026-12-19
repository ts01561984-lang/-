import SwiftUI

struct ContentView: View {
    @StateObject private var speech = JapaneseSpeechTranslator()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("日文即時翻譯")
                        .font(.largeTitle.bold())
                    Text("日文語音 → 繁體中文字幕")
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        Button {
                            speech.start()
                        } label: {
                            Label("開始收音", systemImage: "mic.fill")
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

                    Text(speech.status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    GroupBox("辨識到的日文") {
                        Text(speech.japanese.isEmpty ? "等待語音……" : speech.japanese)
                            .frame(maxWidth: .infinity, minHeight: 80, alignment: .topLeading)
                            .textSelection(.enabled)
                    }

                    GroupBox("繁體中文翻譯") {
                        Text(speech.chinese.isEmpty ? "翻譯會顯示在這裡。" : speech.chinese)
                            .font(.title3)
                            .frame(maxWidth: .infinity, minHeight: 100, alignment: .topLeading)
                            .textSelection(.enabled)
                    }

                    Text("請讓影片從 iPad 喇叭播放，並允許麥克風及語音辨識權限。翻譯服務需要網路。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("翻譯")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
