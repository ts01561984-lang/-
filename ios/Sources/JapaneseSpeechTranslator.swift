import Foundation
import Combine
import Speech
import AVFoundation

@MainActor
final class JapaneseSpeechTranslator: ObservableObject {
    @Published var japanese = ""
    @Published var chinese = ""
    @Published var status = "尚未開始。請允許麥克風及語音辨識權限。"
    @Published private(set) var isListening = false

    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var lastTranslated = ""
    private var translationTask: Task<Void, Never>?

    func start() {
        guard !isListening else { return }
        status = "正在確認權限……"

        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                guard let self else { return }
                guard granted else {
                    self.status = "未取得麥克風權限，請到設定開啟。"
                    return
                }
                self.requestSpeechPermission()
            }
        }
    }

    private func requestSpeechPermission() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authorization in
            Task { @MainActor in
                guard let self else { return }
                guard authorization == .authorized else {
                    self.status = "未取得語音辨識權限，請到設定開啟。"
                    return
                }
                self.beginRecognition()
            }
        }
    }

    private func beginRecognition() {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ja-JP")),
              recognizer.isAvailable else {
            status = "目前無法使用日文語音辨識服務。"
            return
        }
        self.recognizer = recognizer

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers])
            try session.setActive(true)

            let speechRequest = SFSpeechAudioBufferRecognitionRequest()
            speechRequest.shouldReportPartialResults = true
            request = speechRequest

            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                speechRequest.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
            status = "正在收聽日文……請讓影片從喇叭播放。"

            task = recognizer.recognitionTask(with: speechRequest) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }
                    if let result {
                        let text = result.bestTranscription.formattedString
                        self.japanese = text
                        if result.isFinal || text.count >= 8 {
                            self.translateIfNeeded(text)
                        }
                    }
                    if let error {
                        self.status = "辨識中斷：\(error.localizedDescription)"
                        self.stop()
                    }
                }
            }
        } catch {
            status = "無法啟動收音：\(error.localizedDescription)"
            stop()
        }
    }

    private func translateIfNeeded(_ text: String) {
        guard text != lastTranslated, !text.isEmpty else { return }
        lastTranslated = text
        translationTask?.cancel()
        translationTask = Task {
            // Wait briefly for partial speech text to settle before translating.
            try? await Task.sleep(for: .milliseconds(850))
            guard !Task.isCancelled, japanese == text else { return }
            do {
                var components = URLComponents(string: "https://api.mymemory.translated.net/get")!
                components.queryItems = [
                    URLQueryItem(name: "q", value: text),
                    URLQueryItem(name: "langpair", value: "ja|zh-TW")
                ]
                guard let url = components.url else { return }
                let (data, _) = try await URLSession.shared.data(from: url)
                let response = try JSONDecoder().decode(MyMemoryResponse.self, from: data)
                if !Task.isCancelled {
                    chinese = response.responseData.translatedText
                    status = isListening ? "收音中｜翻譯完成" : "翻譯完成"
                }
            } catch {
                if !Task.isCancelled {
                    status = "翻譯連線失敗，請檢查網路。"
                }
            }
        }
    }

    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        isListening = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        if status.hasPrefix("正在收聽") {
            status = "已停止收音。"
        }
    }
}

private struct MyMemoryResponse: Decodable {
    struct ResponseData: Decodable {
        let translatedText: String
    }
    let responseData: ResponseData
}
