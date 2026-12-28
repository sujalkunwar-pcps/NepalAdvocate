import SwiftUI

public struct AiChatView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var messages: [ChatMessageItem] = []
    @State private var inputText: String = ""
    @State private var selectedLanguage: String = "auto"
    @State private var conversationId: String = UUID().uuidString
    @State private var isSending: Bool = false
    @State private var errorMessage: String?

    private let languages: [(code: String, label: String)] = [
        ("auto", "Auto"),
        ("en", "English"),
        ("ne", "नेपाली"),
        ("ne-roman", "Romanized"),
        ("ne-mixed", "Mixed")
    ]

    private let starterPrompts: [String] = [
        "My landlord locked my room without notice. What are my rights under Nepal law?",
        "What is the punishment for cyber bullying or defamation under Electronic Transactions Act 2063?",
        "How is property divided (Anshabanda) after divorce in Muluki Dewani Samhita?",
        "Cheque bounce bhayo bhane kanooni prakriya ke ho?"
    ]

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                // Language selector strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(languages, id: \.code) { item in
                            let selected = selectedLanguage == item.code
                            Button {
                                selectedLanguage = item.code
                            } label: {
                                Text(item.label)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selected ? colors.primary : colors.cardBackground)
                                    .foregroundColor(selected ? colors.textInverse : colors.textSecondary)
                                    .cornerRadius(AppTheme.cornerRadiusPill)
                                    .overlay(
                                        Capsule().stroke(selected ? colors.primary : colors.cardBorder, lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.spacingMD)
                    .padding(.vertical, 8)
                }

                Divider().background(colors.divider)

                // Chat stream
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            if messages.isEmpty {
                                VStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(colors.primarySoft)
                                            .frame(width: 68, height: 68)
                                        Image(systemName: "sparkles")
                                            .font(.title)
                                            .foregroundColor(colors.primary)
                                    }
                                    .padding(.top, 24)

                                    VStack(spacing: 6) {
                                        Text("NepalAdvocate Legal AI")
                                            .font(.title3.bold())
                                            .foregroundColor(colors.textPrimary)
                                        Text("Grounded in Muluki Samhita 2074, Labor Act, ETA 2063, and Nepal Supreme Court precedents.")
                                            .font(.caption)
                                            .foregroundColor(colors.textSecondary)
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal, 20)
                                    }

                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Try asking:")
                                            .font(.caption.bold())
                                            .foregroundColor(colors.textMuted)

                                        ForEach(starterPrompts, id: \.self) { prompt in
                                            Button {
                                                inputText = prompt
                                                Task { await sendMessage() }
                                            } label: {
                                                HStack {
                                                    Text(prompt)
                                                        .font(.caption)
                                                        .foregroundColor(colors.textPrimary)
                                                        .multilineTextAlignment(.leading)
                                                    Spacer()
                                                    Image(systemName: "arrow.up.right")
                                                        .font(.caption2)
                                                        .foregroundColor(colors.accent)
                                                }
                                                .padding(12)
                                                .background(colors.cardBackground)
                                                .cornerRadius(AppTheme.cornerRadiusButton)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                                                        .stroke(colors.cardBorder, lineWidth: 1)
                                                )
                                            }
                                        }
                                    }
                                }
                            } else {
                                ForEach(messages) { msg in
                                    ChatBubbleView(message: msg)
                                        .id(msg.id)
                                }
                            }

                            if isSending {
                                HStack(spacing: 8) {
                                    ProgressView()
                                    Text("Analyzing Nepal statutes...")
                                        .font(.caption)
                                        .foregroundColor(colors.textSecondary)
                                    Spacer()
                                }
                                .padding(12)
                                .background(colors.cardBackground)
                                .cornerRadius(AppTheme.cornerRadiusButton)
                                .id("typing-indicator")
                            }
                        }
                        .padding(AppTheme.spacingMD)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }

                if let errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(colors.error)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(colors.textPrimary)
                        Spacer()
                    }
                    .padding(.horizontal, AppTheme.spacingMD)
                    .padding(.vertical, 8)
                    .background(colors.errorSoft)
                }

                Divider().background(colors.divider)

                // Composer
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("Ask a Nepal legal question...", text: $inputText, axis: .vertical)
                        .lineLimit(1...4)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(colors.inputBackground)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(colors.cardBorder, lineWidth: 1)
                        )

                    Button {
                        Task { await sendMessage() }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 34))
                            .foregroundColor(
                                inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending
                                    ? colors.textMuted
                                    : colors.primary
                            )
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                }
                .padding(.horizontal, AppTheme.spacingMD)
                .padding(.vertical, 10)
                .background(colors.surface)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Legal AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await resetChat() }
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .disabled(isSending)
                }
            }
        }
    }

    private func sendMessage() async {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        errorMessage = nil
        inputText = ""

        let userMsg = ChatMessageItem(isUser: true, text: trimmed)
        messages.append(userMsg)
        isSending = true
        defer { isSending = false }

        do {
            let response = try await APIService.shared.askLegalAi(
                question: trimmed,
                language: selectedLanguage,
                conversationId: conversationId
            )
            if let aiData = response.data {
                if let serverConvId = aiData.conversationId, !serverConvId.isEmpty {
                    conversationId = serverConvId
                }
                let aiMsg = ChatMessageItem(
                    isUser: false,
                    text: aiData.answer,
                    citations: aiData.citations,
                    category: aiData.category,
                    legalDomains: aiData.legalDomains ?? [],
                    disclaimer: aiData.disclaimer
                )
                messages.append(aiMsg)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func resetChat() async {
        let oldId = conversationId
        conversationId = UUID().uuidString
        messages.removeAll()
        errorMessage = nil
        _ = try? await APIService.shared.resetLegalAiSession(conversationId: oldId)
    }
}

private struct ChatBubbleView: View {
    @Environment(\.colorScheme) private var colorScheme
    let message: ChatMessageItem

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        HStack {
            if message.isUser { Spacer(minLength: 48) }

            VStack(alignment: .leading, spacing: 8) {
                if !message.isUser && !message.legalDomains.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(message.legalDomains, id: \.self) { domain in
                                Text(domain)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(colors.primarySoft)
                                    .foregroundColor(colors.primary)
                                    .cornerRadius(AppTheme.cornerRadiusPill)
                            }
                        }
                    }
                }

                Text(message.text)
                    .font(.subheadline)
                    .foregroundColor(message.isUser ? colors.textInverse : colors.textPrimary)
                    .textSelection(.enabled)

                if !message.isUser && !message.citations.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Citations")
                            .font(.caption2.bold())
                            .foregroundColor(colors.textMuted)
                        ForEach(message.citations, id: \.self) { cite in
                            Label(cite, systemImage: "book.closed.fill")
                                .font(.caption2)
                                .foregroundColor(colors.accent)
                        }
                    }
                    .padding(.top, 2)
                }

                if !message.isUser, let disclaimer = message.disclaimer, !disclaimer.isEmpty {
                    Text(disclaimer)
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
                        .padding(.top, 2)
                }
            }
            .padding(14)
            .background(
                message.isUser
                    ? AnyShapeStyle(
                        LinearGradient(
                            colors: [colors.gradientStart, colors.gradientEnd],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyShapeStyle(colors.cardBackground)
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(message.isUser ? Color.clear : colors.cardBorder, lineWidth: 1)
            )

            if !message.isUser { Spacer(minLength: 28) }
        }
    }
}
