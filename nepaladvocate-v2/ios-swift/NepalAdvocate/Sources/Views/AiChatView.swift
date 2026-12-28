import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public struct AiChatView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var messages: [ChatMessageItem] = []
    @State private var inputText: String = ""
    @State private var selectedLanguage: String = "auto"
    @State private var conversationId: String = UUID().uuidString
    @State private var isSending: Bool = false
    @State private var errorMessage: String?

    private let languages: [(code: String, label: String, icon: String)] = [
        ("auto", "Auto", "wand.and.stars"),
        ("en", "English", "globe"),
        ("ne", "नेपाली", "character.book.closed"),
        ("ne-roman", "Romanized", "textformat.abc"),
        ("ne-mixed", "Mixed", "sparkles")
    ]

    private let starterPrompts: [(title: String, prompt: String, icon: String)] = [
        (
            "Tenant Lockout Rights",
            "My landlord locked my room without notice. What are my rights under Nepal law?",
            "house.fill"
        ),
        (
            "Cyber Defamation (ETA 2063)",
            "What is the punishment for cyber bullying or defamation under Electronic Transactions Act 2063?",
            "shield.lefthalf.filled"
        ),
        (
            "Property Division (Anshabanda)",
            "How is property divided (Anshabanda) after divorce in Muluki Dewani Samhita?",
            "doc.text.fill"
        ),
        (
            "Cheque Bounce (Romanized)",
            "Cheque bounce bhayo bhane kanooni prakriya ke ho?",
            "banknote.fill"
        )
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
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    selectedLanguage = item.code
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: item.icon)
                                        .font(.caption2)
                                    Text(item.label)
                                        .font(.caption.weight(.semibold))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(selected ? colors.primary : colors.cardBackground)
                                .foregroundColor(selected ? colors.textInverse : colors.textSecondary)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(selected ? colors.primary : colors.cardBorder, lineWidth: 1)
                                )
                            }
                            .buttonStyle(ScalePressButtonStyle())
                        }
                    }
                    .padding(.horizontal, AppTheme.spacingMD)
                    .padding(.vertical, 10)
                }
                .background(colors.surface)

                Divider().background(colors.divider)

                // Chat stream
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 16) {
                            if messages.isEmpty {
                                VStack(spacing: 20) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [colors.gradientStart, colors.gradientEnd],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 72, height: 72)
                                            .shadow(color: colors.primary.opacity(0.25), radius: 14, y: 6)

                                        Image(systemName: "sparkles")
                                            .font(.title)
                                            .foregroundColor(colors.textInverse)
                                    }
                                    .padding(.top, 20)

                                    VStack(spacing: 8) {
                                        Text("NepalAdvocate Legal AI")
                                            .font(AppTypography.title)
                                            .foregroundColor(colors.textPrimary)

                                        Text("Grounded in Muluki Samhita 2074, Labor Act, Electronic Transactions Act 2063 & Nepal Supreme Court precedents.")
                                            .font(.caption)
                                            .foregroundColor(colors.textSecondary)
                                            .multilineTextAlignment(.center)
                                            .lineSpacing(3)
                                            .padding(.horizontal, 16)
                                    }

                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("SUGGESTED LEGAL QUERIES")
                                            .font(AppTypography.micro)
                                            .tracking(0.8)
                                            .foregroundColor(colors.textMuted)

                                        ForEach(starterPrompts, id: \.prompt) { item in
                                            Button {
                                                inputText = item.prompt
                                                Task { await sendMessage() }
                                            } label: {
                                                HStack(spacing: 12) {
                                                    ZStack {
                                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                            .fill(colors.primarySoft)
                                                            .frame(width: 36, height: 36)
                                                        Image(systemName: item.icon)
                                                            .font(.subheadline)
                                                            .foregroundColor(colors.primary)
                                                    }

                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(item.title)
                                                            .font(.caption.bold())
                                                            .foregroundColor(colors.textPrimary)
                                                        Text(item.prompt)
                                                            .font(.caption2)
                                                            .foregroundColor(colors.textSecondary)
                                                            .lineLimit(2)
                                                            .multilineTextAlignment(.leading)
                                                    }

                                                    Spacer()

                                                    Image(systemName: "arrow.up.right")
                                                        .font(.caption.bold())
                                                        .foregroundColor(colors.accent)
                                                }
                                                .elevatedCard(colors: colors, padding: 12, cornerRadius: AppTheme.cornerRadiusButton)
                                            }
                                            .buttonStyle(ScalePressButtonStyle())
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
                                HStack(spacing: 10) {
                                    ProgressView()
                                        .tint(colors.primary)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Consulting Nepal Statutes...")
                                            .font(.caption.bold())
                                            .foregroundColor(colors.textPrimary)
                                        Text("Verifying citations & legal provisions")
                                            .font(.caption2)
                                            .foregroundColor(colors.textMuted)
                                    }
                                    Spacer()
                                }
                                .elevatedCard(colors: colors, padding: 12, cornerRadius: AppTheme.cornerRadiusButton)
                                .id("typing-indicator")
                            }
                        }
                        .padding(AppTheme.spacingMD)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }

                if let errorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(colors.error)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(colors.textPrimary)
                        Spacer()
                        Button("Dismiss") {
                            self.errorMessage = nil
                        }
                        .font(.caption2.bold())
                        .foregroundColor(colors.error)
                    }
                    .padding(.horizontal, AppTheme.spacingMD)
                    .padding(.vertical, 8)
                    .background(colors.errorSoft)
                }

                Divider().background(colors.divider)

                // Composer
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("Ask a Nepal legal question...", text: $inputText, axis: .vertical)
                        .lineLimit(1...5)
                        .font(AppTypography.body)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(colors.inputBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(colors.cardBorder, lineWidth: 1)
                        )

                    Button {
                        Task { await sendMessage() }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending
                                        ? colors.textMuted.opacity(0.3)
                                        : colors.primary
                                )
                                .frame(width: 40, height: 40)
                            Image(systemName: "arrow.up")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(colors.textInverse)
                        }
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                    .buttonStyle(ScalePressButtonStyle())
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
                        Label("New Chat", systemImage: "square.and.pencil")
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

    @State private var copied: Bool = false

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        HStack {
            if message.isUser { Spacer(minLength: 48) }

            VStack(alignment: .leading, spacing: 10) {
                if !message.isUser {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.caption2.bold())
                            .foregroundColor(colors.accent)
                        Text("NEPALADVOCATE AI")
                            .font(AppTypography.micro)
                            .tracking(0.6)
                            .foregroundColor(colors.accent)

                        Spacer()

                        Button {
                            #if canImport(UIKit)
                            UIPasteboard.general.string = message.text
                            #endif
                            withAnimation {
                                copied = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                withAnimation {
                                    copied = false
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                                Text(copied ? "Copied" : "Copy")
                            }
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(copied ? colors.success : colors.textMuted)
                        }
                    }

                    if !message.legalDomains.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(message.legalDomains, id: \.self) { domain in
                                    Text(domain)
                                        .font(AppTypography.micro)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 4)
                                        .background(colors.primarySoft)
                                        .foregroundColor(colors.primary)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }

                Text(message.text)
                    .font(AppTypography.body)
                    .lineSpacing(3)
                    .foregroundColor(message.isUser ? colors.textInverse : colors.textPrimary)
                    .textSelection(.enabled)

                if !message.isUser && !message.citations.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("LEGAL CITATIONS & STATUTES")
                            .font(AppTypography.micro)
                            .tracking(0.6)
                            .foregroundColor(colors.textMuted)

                        ForEach(message.citations, id: \.self) { cite in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "book.closed.fill")
                                    .font(.caption2)
                                    .foregroundColor(colors.accent)
                                    .padding(.top, 2)
                                Text(cite)
                                    .font(.caption)
                                    .foregroundColor(colors.textPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(colors.elevatedSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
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
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(message.isUser ? Color.clear : colors.cardBorder, lineWidth: 1)
            )
            .shadow(color: colors.cardShadow, radius: 6, x: 0, y: 2)

            if !message.isUser { Spacer(minLength: 24) }
        }
    }
}
