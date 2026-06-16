import Foundation

protocol AIRecipeServing {
    func generateRecipe(style: String, ingredients: [String]) async throws -> Recipe
}

enum AIRecipeServiceError: Error {
    case emptyResponse
    case networkError
}

final class AIRecipeService: AIRecipeServing {
    private let apiKey: String = {
        guard let key = Bundle.main.infoDictionary?["GROQ_API_KEY"] as? String else {
            fatalError("找不到 GROQ_API_KEY")
        }
        return key
    }()

    init() throws {}

    func generateRecipe(style: String, ingredients: [String]) async throws -> Recipe {
        guard let url = URL(string: "https://api.groq.com/openai/v1/chat/completions") else {
            throw AIRecipeServiceError.networkError
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": "llama-3.3-70b-versatile",
            "messages": [
                ["role": "user", "content": Self.makePrompt(style: style, ingredients: ingredients)]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        print("Groq 原始回傳：", String(data: data, encoding: .utf8) ?? "無法解碼")

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let choices = json?["choices"] as? [[String: Any]]
        let message = choices?.first?["message"] as? [String: Any]
        guard let text = message?["content"] as? String else {
            throw AIRecipeServiceError.emptyResponse
        }

        return Self.parseRecipe(from: text, style: style)
            ?? Recipe(title: "魔法料理", style: style, description: "清冰箱創意料理", steps: [text])
    }

    private static func makePrompt(style: String, ingredients: [String]) -> String {
        let ingList = ingredients.isEmpty ? "（無特定食材）" : ingredients.joined(separator: "、")
        return """
        你是一位剩食魔法廚師。請針對以下冰箱現有食材：[\(ingList)]，烹調出一道具有「\(style)風味」的創意清冰箱料理。
        請嚴格遵循以下格式回傳，不要有任何額外符號：
        
        料理名稱: [幫料理取一個名字]
        料理簡介: [說明這道菜如何幫忙拯救剩食並帶有\(style)特色]
        步驟1: [具體第一個步驟]
        步驟2: [具體第二個步驟]
        步驟3: [具體第三個步驟]
        步驟4: [具體第四個步驟]
        步驟5: [具體第五個步驟]
        """
    }

    private static func parseRecipe(from text: String, style: String) -> Recipe? {
        let lines = text.components(separatedBy: "\n")
        var title = ""
        var description = ""
        var steps: [String] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("料理名稱:") {
                title = trimmed.replacingOccurrences(of: "料理名稱:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("料理簡介:") {
                description = trimmed.replacingOccurrences(of: "料理簡介:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("步驟") {
                if let content = trimmed.components(separatedBy: ":").last {
                    steps.append(content.trimmingCharacters(in: .whitespaces))
                }
            }
        }

        if title.isEmpty && steps.isEmpty { return nil }
        return Recipe(
            title: title.isEmpty ? "魔法料理" : title,
            style: style,
            description: description.isEmpty ? "美味的清冰箱料理" : description,
            steps: steps.isEmpty ? ["將食材洗淨下鍋拌炒。"] : steps
        )
    }
}
