import SwiftUI
import UniformTypeIdentifiers
#if canImport(UIKit)
import UIKit
#endif

public struct DocumentsView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedSegment: Int = 0
    @State private var searchText: String = ""
    @State private var documents: [DocumentItem] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showCreateSheet: Bool = false
    @State private var showFileImporter: Bool = false
    @State private var isUploading: Bool = false
    @State private var previewDocument: DocumentItem?

    public init() {}

    private var filteredDocuments: [DocumentItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return documents }
        return documents.filter { doc in
            doc.title.lowercased().contains(query) ||
            doc.category.lowercased().contains(query) ||
            (doc.titleNepali?.lowercased().contains(query) ?? false)
        }
    }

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
                .background(colors.surface)
                .onChange(of: selectedSegment) { _ in
                    Task { await fetchDocuments() }
                }

                Divider().background(colors.divider)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        if isLoading && documents.isEmpty {
                            ProgressView("Loading legal vault...")
                                .padding(.top, 56)
                        } else if let errorMessage, documents.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle.fill")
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
                            .padding(.top, 56)
                        } else if filteredDocuments.isEmpty {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(colors.primarySoft)
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                }
                                Text(searchText.isEmpty ? "No Documents Yet" : "No Matching Documents")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text(searchText.isEmpty
                                     ? "Tap + to save a legal note, contract draft, or case document."
                                     : "Try a different title or category keyword.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 24)
                            }
                            .padding(.top, 64)
                        } else {
                            ForEach(filteredDocuments) { doc in
                                Button {
                                    previewDocument = doc
                                } label: {
                                    DocumentCard(document: doc)
                                }
                                .buttonStyle(ScalePressButtonStyle())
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
            .searchable(text: $searchText, prompt: "Search documents or categories...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showCreateSheet = true
                        } label: {
                            Label("New Legal Note", systemImage: "square.and.pencil")
                        }
                        Button {
                            showFileImporter = true
                        } label: {
                            Label("Upload File (PDF / Image)", systemImage: "arrow.up.doc")
                        }
                    } label: {
                        if isUploading {
                            ProgressView()
                        } else {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundColor(colors.primary)
                        }
                    }
                    .disabled(isUploading)
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.pdf, .plainText, .image, .data],
                allowsMultipleSelection: false
            ) { result in
                Task { await handleFileImport(result) }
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

    private func handleFileImport(_ result: Result<[URL], Error>) async {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            isUploading = true
            errorMessage = nil
            defer { isUploading = false }

            let granted = url.startAccessingSecurityScopedResource()
            defer {
                if granted {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let data = try Data(contentsOf: url)
                let mimeType = UTType(filenameExtension: url.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
                _ = try await APIService.shared.uploadDocument(
                    fileData: data,
                    filename: url.lastPathComponent,
                    mimeType: mimeType,
                    title: url.deletingPathExtension().lastPathComponent,
                    category: "Contracts",
                    folderType: "MY_VAULT"
                )
                await fetchDocuments()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct DocumentCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let document: DocumentItem

    private var categoryIcon: String {
        switch document.category.lowercased() {
        case "contracts": return "doc.text.fill"
        case "identity": return "person.text.rectangle.fill"
        case "court forms": return "building.columns.fill"
        case "tax docs": return "banknote.fill"
        case "statutes": return "book.closed.fill"
        default: return "doc.fill"
        }
    }

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(colors.primarySoft)
                    .frame(width: 48, height: 48)
                Image(systemName: document.isTemplate == true ? "doc.on.doc.fill" : categoryIcon)
                    .font(.title3)
                    .foregroundColor(colors.primary)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(document.title)
                    .font(AppTypography.headline)
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)

                if let nepaliTitle = document.titleNepali, !nepaliTitle.isEmpty {
                    Text(nepaliTitle)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    StatusPillBadge(
                        title: document.category.uppercased(),
                        foreground: colors.primary,
                        background: colors.primarySoft
                    )

                    Text(document.fileSize)
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {
                StatusPillBadge(
                    title: document.status.uppercased(),
                    foreground: colors.success,
                    background: colors.successSoft
                )

                Image(systemName: "chevron.right")
                    .font(.caption2.bold())
                    .foregroundColor(colors.textMuted)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }
}

public struct DocumentPreviewSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    public let document: DocumentItem

    @State private var readerFontSize: CGFloat = 15
    @State private var copied: Bool = false

    public init(document: DocumentItem) {
        self.document = document
    }

    private var documentBodyText: String {
        document.textContent ?? document.contentSnippet ?? "No text preview available for this document."
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppTheme.spacingMD) {
                    // Header Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            StatusPillBadge(
                                title: document.category.uppercased(),
                                icon: "tag.fill",
                                foreground: colors.primary,
                                background: colors.primarySoft
                            )

                            StatusPillBadge(
                                title: document.status.uppercased(),
                                icon: "checkmark.seal.fill",
                                foreground: colors.success,
                                background: colors.successSoft
                            )

                            Spacer()

                            Text(document.fileSize)
                                .font(.caption2.bold())
                                .foregroundColor(colors.textMuted)
                        }

                        Text(document.title)
                            .font(AppTypography.title)
                            .foregroundColor(colors.textPrimary)

                        if let titleNepali = document.titleNepali, !titleNepali.isEmpty {
                            Text(titleNepali)
                                .font(.subheadline)
                                .foregroundColor(colors.textSecondary)
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)

                    // Interactive Reader Controls
                    HStack(spacing: 10) {
                        Text("DOCUMENT READER")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        Spacer()

                        HStack(spacing: 4) {
                            Button {
                                readerFontSize = max(12, readerFontSize - 1)
                            } label: {
                                Text("A-")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(colors.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            Button {
                                readerFontSize = min(22, readerFontSize + 1)
                            } label: {
                                Text("A+")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(colors.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .foregroundColor(colors.textPrimary)

                        Button {
                            #if canImport(UIKit)
                            UIPasteboard.general.string = "\(document.title)\n\n\(documentBodyText)"
                            #endif
                            withAnimation { copied = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                withAnimation { copied = false }
                            }
                        } label: {
                            Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(copied ? colors.successSoft : colors.primarySoft)
                                .foregroundColor(copied ? colors.success : colors.primary)
                                .clipShape(Capsule())
                        }
                    }

                    // Paper Reader Card
                    Text(documentBodyText)
                        .font(.system(size: readerFontSize))
                        .lineSpacing(5)
                        .foregroundColor(colors.textPrimary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .elevatedCard(colors: colors, padding: 18)

                    if let downloadUrl = document.downloadUrl, let url = URL(string: downloadUrl) {
                        Link(destination: url) {
                            Label("Open / Download Attachment", systemImage: "arrow.down.doc.fill")
                                .font(.headline)
                                .foregroundColor(colors.textInverse)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    LinearGradient(
                                        colors: [colors.gradientStart, colors.gradientEnd],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                        }
                    }

                    ShareLink(
                        item: "\(document.title)\n\n\(documentBodyText)"
                    ) {
                        Label("Share Document Text", systemImage: "square.and.arrow.up")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(colors.primarySoft)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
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

    private let categories = ["Contracts", "Identity", "Court Forms", "Tax Docs", "Statutes"]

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
                        .frame(minHeight: 180)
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

    private func handleFileImport(_ result: Result<[URL], Error>) async {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            isUploading = true
            errorMessage = nil
            defer { isUploading = false }

            let granted = url.startAccessingSecurityScopedResource()
            defer {
                if granted {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let data = try Data(contentsOf: url)
                let mimeType = UTType(filenameExtension: url.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
                _ = try await APIService.shared.uploadDocument(
                    fileData: data,
                    filename: url.lastPathComponent,
                    mimeType: mimeType,
                    title: url.deletingPathExtension().lastPathComponent,
                    category: "Contracts",
                    folderType: "MY_VAULT"
                )
                await fetchDocuments()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
