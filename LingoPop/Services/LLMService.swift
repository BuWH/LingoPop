import Foundation

actor LLMService {
    struct ChatMessage: Encodable {
        let role: String
        let content: String
    }

    struct ChatRequest: Encodable {
        let model: String
        let messages: [ChatMessage]
        let max_completion_tokens: Int
    }

    struct ChatResponse: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable {
                let content: String
            }
            let message: Message
        }
        let choices: [Choice]
    }

    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    func complete(
        systemPrompt: String,
        userPrompt: String,
        endpoint: String,
        apiKey: String,
        model: String,
        maxTokens: Int = 2000
    ) async throws -> String {
        let url = URL(string: "\(endpoint)/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ChatRequest(
            model: model,
            messages: [
                ChatMessage(role: "system", content: systemPrompt),
                ChatMessage(role: "user", content: userPrompt)
            ],
            max_completion_tokens: maxTokens
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMError.networkError
        }

        switch httpResponse.statusCode {
        case 200:
            let result = try JSONDecoder().decode(ChatResponse.self, from: data)
            guard let content = result.choices.first?.message.content else {
                throw LLMError.emptyResponse
            }
            return content.trimmingCharacters(in: .whitespacesAndNewlines)
        case 401:
            throw LLMError.invalidAPIKey
        case 429:
            throw LLMError.rateLimited
        default:
            throw LLMError.apiError(statusCode: httpResponse.statusCode)
        }
    }
}

enum LLMError: LocalizedError {
    case networkError
    case emptyResponse
    case invalidAPIKey
    case rateLimited
    case apiError(statusCode: Int)
    case parseError(String)

    var errorDescription: String? {
        switch self {
        case .networkError: return "Network error - check your connection"
        case .emptyResponse: return "No response from API"
        case .invalidAPIKey: return "Invalid API key"
        case .rateLimited: return "Rate limited - try again later"
        case .apiError(let code): return "API error (status \(code))"
        case .parseError(let detail): return "Failed to parse response: \(detail)"
        }
    }
}
