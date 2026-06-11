import SwiftUI

struct AIWritingSuiteView: View {
    var contextText: String = ""
    @State private var viewModel = AIWritingViewModel()
    @State private var selectedTab = 0
    @State private var inputText = ""
    @State private var outputText = ""
    @State private var selectedModel = AIModelConfig.gpt4o.id
    @State private var isGenerating = false

    // Essay specific
    @State private var essayTopic = ""

    // Email specific
    @State private var emailRecipient = ""
    @State private var emailContext = ""
    @State private var emailTone = "Professional"

    // Rewrite specific
    @State private var rewriteGoal = "More professional"

    var body: some View {
        VStack {
            Picker("", selection: $selectedTab) {
                Text("Essay").tag(0)
                Text("Email").tag(1)
                Text("Rewrite").tag(2)
                Text("Summarize").tag(3)
                Text("Grammar").tag(4)
            }
            .pickerStyle(.segmented)
            .padding()

            HStack {
                VStack(alignment: .leading) {
                    Text("Configuration").font(.headline)
                    Picker("Model", selection: $selectedModel) {
                        ForEach(AIModelConfig.defaultModels) { model in
                            Text(model.name).tag(model.id)
                        }
                    }

                    Divider().padding(.vertical)

                    Group {
                        if selectedTab == 0 {
                            EssayInputs(topic: $essayTopic)
                        } else if selectedTab == 1 {
                            EmailInputs(recipient: $emailRecipient, context: $emailContext, tone: $emailTone)
                        } else if selectedTab == 2 {
                            RewriteInputs(goal: $rewriteGoal, text: $inputText)
                        } else if selectedTab == 3 {
                            SummarizeInputs(text: $inputText)
                        } else if selectedTab == 4 {
                            GrammarInputs(text: $inputText)
                        }
                    }

                    Spacer()

                    Button(action: runAI) {
                        if isGenerating {
                            ProgressView().controlSize(.small).padding(.horizontal)
                        } else {
                            Text("Generate")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isGenerating)
                    .frame(maxWidth: .infinity)
                }
                .frame(width: 250)
                .padding()

                Divider()

                VStack(alignment: .leading) {
                    Text("Result").font(.headline)
                    TextEditor(text: .constant(outputText))
                        .font(.system(.body, design: .monospaced))
                        .padding(5)
                        .background(Color(NSColor.textBackgroundColor))
                        .cornerRadius(5)
                }
                .padding()
            }
        }
        .navigationTitle("AI Writing Suite")
    }

    func runAI() {
        isGenerating = true
        outputText = ""

        let stream: AsyncThrowingStream<String, Error>
        let textToUse = inputText.isEmpty ? contextText : inputText

        switch selectedTab {
        case 0: stream = viewModel.generateEssay(topic: essayTopic, model: selectedModel)
        case 1: stream = viewModel.generateEmail(recipient: emailRecipient, context: emailContext, tone: emailTone, model: selectedModel)
        case 2: stream = viewModel.rewrite(text: textToUse, goal: rewriteGoal, model: selectedModel)
        case 3: stream = viewModel.summarize(text: textToUse, model: selectedModel)
        case 4: stream = viewModel.checkGrammar(text: textToUse, model: selectedModel)
        default: return
        }

        Task {
            do {
                for try await chunk in stream {
                    outputText += chunk
                }
            } catch {
                outputText = "Error: \(error.localizedDescription)"
            }
            isGenerating = false
        }
    }
}

struct EssayInputs: View {
    @Binding var topic: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("Topic").font(.subheadline)
            TextField("What's the essay about?", text: $topic)
        }
    }
}

struct EmailInputs: View {
    @Binding var recipient: String
    @Binding var context: String
    @Binding var tone: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("Recipient").font(.subheadline)
            TextField("e.g. Boss, Client", text: $recipient)
            Text("Context").font(.subheadline).padding(.top)
            TextField("e.g. Requesting a meeting", text: $context)
            Text("Tone").font(.subheadline).padding(.top)
            Picker("Tone", selection: $tone) {
                Text("Professional").tag("Professional")
                Text("Casual").tag("Casual")
                Text("Persuasive").tag("Persuasive")
                Text("Concise").tag("Concise")
            }
        }
    }
}

struct RewriteInputs: View {
    @Binding var goal: String
    @Binding var text: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("Goal").font(.subheadline)
            TextField("e.g. More concise, More friendly", text: $goal)
            Text("Original Text").font(.subheadline).padding(.top)
            TextEditor(text: $text).frame(height: 100)
        }
    }
}

struct SummarizeInputs: View {
    @Binding var text: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("Text to Summarize").font(.subheadline)
            TextEditor(text: $text).frame(height: 200)
        }
    }
}

struct GrammarInputs: View {
    @Binding var text: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("Text to Check").font(.subheadline)
            TextEditor(text: $text).frame(height: 200)
        }
    }
}
