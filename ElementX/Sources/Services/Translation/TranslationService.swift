import Foundation

protocol TranslationServiceProtocol {
    func translate(_ text: String, to targetLanguage: String) async throws -> String
}

class LibreTranslateService: TranslationServiceProtocol {
    private let baseURL: URL

    init(baseURL: URL) {
        self.baseURL = baseURL
    }

    func translate(_ text: String, to targetLanguage: String) async throws -> String {
        let endpoint = baseURL.appendingPathComponent("translate")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "q": text,
            "source": "auto",
            "target": targetLanguage,
            "format": "text"
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let translatedText = json?["translatedText"] as? String else {
            throw URLError(.cannotParseResponse)
        }

        return translatedText
    }
}
