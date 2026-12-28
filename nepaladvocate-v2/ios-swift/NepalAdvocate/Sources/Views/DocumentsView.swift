import SwiftUI

public struct DocumentsView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedSegment: Int = 0
    @State private var documents: [DocumentItem] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showCreateSheet: Bool = false
    @State private var previewDocument: DocumentItem?

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                Picker("Folder", selection: $selectedSegment) {
                    Text("My Vault").tag(0)
                    Text("Templates").tag(1)
                    Text("All").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, AppTheme.spacingMD)
                .padding(.vertical, 10)
                .onChange(of: selectedSegment) { _ in
                    Task { await fetchDocuments() }
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if isLoading && documents.isEmpty {
                            ProgressView("Loading documents...")
                                .padding(.top, 48)
                        } else if let errorMessage, documents.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.warning)
                                Text(errorMessage)
                                    .font(.subheadline)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                                Button("Retry") {
                                    Task { await fetchDocuments() }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .padding(.top, 48)
                        } else if documents.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.textMuted)
                                Text("No Documents Yet")
                                    .font(.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Tap + to save a legal note, contract draft, or case document.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 56)
                        } else {
                            ForEach(documents) { doc in
                                Button {
                                    previewDocument = doc
                                } label: {
                                    DocumentCard(document: doc)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .refreshable {
                    await fetchDocuments()
                }
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Legal Vault")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .task {
                if documents.isEmpty {
                    await fetchDocuments()
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateDocumentSheet {
                    Task { await fetchDocuments() }
                }
            }
            .sheet(item: $previewDocument) { doc in
                DocumentPreviewSheet(document: doc)
            }
        }
    }

    private func fetchDocuments() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            if selectedSegment == 1 {
                let response = try await APIService.shared.getTemplates()
                documents = response.data ?? []
            } else {
                let folder: String? = selectedSegment == 0 ? "MY_VAULT" : nil
                let response = try await APIService.shared.getMyDocuments(folder: folder)
                documents = response.data ?? []
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct DocumentCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let document: DocumentItem

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(colors.primarySoft)
                    .frame(width: 46, height: 46)
                Image(systemName: document.isTemplate == true ? "doc.on.doc.fill" : "doc.text.fill")
                    .foregroundColor(colors.primary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(document.title)
                    .font(.subheadline.bold())
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)

                if let nepaliTitle = document.titleNepali, !nepaliTitle.isEmpty {
                    Text(nepaliTitle)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    Text(document.category)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(colors.primarySoft)
                        .foregroundColor(colors.primary)
                        .cornerRadius(AppTheme.cornerRadiusPill)

                    Text(document.fileSize)
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text(document.status)
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(colors.successSoft)
                    .foregroundColor(colors.success)
                    .cornerRadius(AppTheme.cornerRadiusPill)

                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundColor(colors.textMuted)
            }
        }
        .padding(14)
        .background(colors.cardBackground)
        .cornerRadius(AppTheme.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

public struct DocumentPreviewSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    public let document: DocumentItem

    public init(document: DocumentItem) {
        self.document = document
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.spacingMD) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(document.title)
                            .font(.title3.bold())
                            .foregroundColor(colors.textPrimary)

                        if let titleNepali = document.titleNepali, !titleNepali.isEmpty {
                            Text(titleNepali)
                                .font(.subheadline)
                                .foregroundColor(colors.textSecondary)
                        }

                        HStack(spacing: 8) {
                            Label(document.category, systemImage: "tag.fill")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(colors.primarySoft)
                                .foregroundColor(colors.primary)
                                .cornerRadius(AppTheme.cornerRadiusPill)

                            Text(document.status)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(colors.successSoft)
                                .foregroundColor(colors.success)
                                .cornerRadius(AppTheme.cornerRadiusPill)
                        }
                    }

                    Divider().background(colors.divider)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Document Content")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.textPrimary)

                        let bodyText = document.textContent ?? document.contentSnippet ?? "No text preview available for this document."
                        Text(bodyText)
                            .font(.body)
                            .foregroundColor(colors.textSecondary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(colors.cardBackground)
                            .cornerRadius(AppTheme.cornerRadiusCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                                    .stroke(colors.cardBorder, lineWidth: 1)
                            )
                    }

                    if let downloadUrl = document.downloadUrl, let url = URL(string: downloadUrl) {
                        Link(destination: url) {
                            Label("Open / Download Attachment", systemImage: "arrow.down.doc.fill")
                                .font(.headline)
                                .foregroundColor(colors.textInverse)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(colors.primary)
                                .cornerRadius(AppTheme.cornerRadiusButton)
                        }
                    }

                    ShareLink(
                        item: "\(document.title)\n\n\(document.textContent ?? document.contentSnippet ?? "")"
                    ) {
                        Label("Share Document Text", systemImage: "square.and.arrow.up")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(colors.primarySoft)
                            .cornerRadius(AppTheme.cornerRadiusButton)
                    }
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Document Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct CreateDocumentSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let onCreated: () -> Void

    @State private var title: String = ""
    @State private var titleNepali: String = ""
    @State private var category: String = "Contracts"
    @State private var textContent: String = ""
    @State private var isSaving: Bool = false
    @State private var errorMessage: String?

    private let categories = ["Contracts", "Property", "Affidavit", "Court Filing", "Employment", "Other"]

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            Form {
                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(colors.error)
                            .font(.footnote)
                    }
                }

                Section("Document Details") {
                    TextField("Title (e.g. Rental Agreement)", text: $title)
                    TextField("Nepali Title (optional)", text: $titleNepali)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                }

                Section("Content / Legal Notes") {
                    TextEditor(text: $textContent)
                        .frame(minHeight: 160)
                }
            }
            .navigationTitle("New Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveDocument() }
                    }
                    .disabled(isSaving || title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func saveDocument() async {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let snippet = String(textContent.prefix(140))
        let payload = CreateDocumentRequest(
            title: title.trimmingCharacters(in: .whitespaces),
            titleNepali: titleNepali.isEmpty ? nil : titleNepali,
            category: category,
            contentSnippet: snippet.isEmpty ? nil : snippet,
            folderType: "MY_VAULT",
            textContent: textContent.isEmpty ? nil : textContent
        )

        do {
            _ = try await APIService.shared.createDocument(payload)
            onCreated()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
