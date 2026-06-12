import SwiftUI

struct SettingsView: View {
    @State private var apiKey = KeychainService.shared.get(for: "OpenRouterAPIKey") ?? ""
    @AppStorage("DefaultAIModel") private var defaultModel = AIModelConfig.gpt4o.id

    var body: some View {
        Form {
            Section("AI Configuration") {
                SecureField("OpenRouter API Key", text: $apiKey)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: apiKey) { _, newValue in
                        KeychainService.shared.save(newValue, for: "OpenRouterAPIKey")
                    }

                Picker("Default Model", selection: $defaultModel) {
                    ForEach(AIModelConfig.defaultModels) { model in
                        Text(model.name).tag(model.id)
                    }
                }
            }

            Section("General") {
                Text("Version 1.0.0")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 400, height: 200)
    }
}
