import SwiftUI

struct ResultPanelView: View {
    let text: String
    let mode: ActionMode
    let settings: SettingsStore
    let onDismiss: () -> Void

    @State private var translationResult: TranslationResult?
    @State private var japaneseResult: JapaneseResult?
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: mode.icon)
                    .font(.system(size: 14, weight: .medium))
                Text(mode.label)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider()

            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if isLoading {
                        loadingView
                    } else if let error = errorMessage {
                        errorView(error)
                    } else {
                        resultContent
                    }
                }
                .padding(16)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
        .task { await performAction() }
        .onExitCommand { onDismiss() }
    }

    // MARK: - Loading

    private var loadingView: some View {
        HStack(spacing: 8) {
            ProgressView()
                .controlSize(.small)
            Text("Processing...")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
    }

    // MARK: - Error

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 24))
                .foregroundStyle(.orange)
            Text(message)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
    }

    // MARK: - Results

    @ViewBuilder
    private var resultContent: some View {
        switch mode {
        case .translate:
            if let result = translationResult {
                translateResultView(result)
            }
        case .japaneseHelper:
            if let result = japaneseResult {
                japaneseResultView(result)
            }
        }
    }

    private func translateResultView(_ result: TranslationResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionView(title: "Original", content: result.original, style: .secondary)
            sectionView(title: "Translation", content: result.translated, style: .primary)
            copyButton(text: result.translated)
        }
    }

    private func japaneseResultView(_ result: JapaneseResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionView(title: "Original", content: result.original, style: .secondary)
            sectionView(title: "Reading", content: result.reading, style: .primary)
            sectionView(title: "Translation", content: result.translation, style: .primary)

            if !result.grammarPoints.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Grammar Points")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)

                    ForEach(result.grammarPoints) { point in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(point.title)
                                .font(.system(size: 13, weight: .semibold))
                            Text(point.explanation)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.blue.opacity(0.08))
                        )
                    }
                }
            }

            copyButton(text: "\(result.reading)\n\(result.translation)")
        }
    }

    // MARK: - Components

    private enum SectionStyle {
        case primary, secondary
    }

    private func sectionView(title: String, content: String, style: SectionStyle) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            Text(content)
                .font(.system(size: style == .primary ? 14 : 12))
                .foregroundStyle(style == .primary ? .primary : .secondary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        }
    }

    private func copyButton(text: String) -> some View {
        Button(action: {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        }) {
            HStack(spacing: 4) {
                Image(systemName: "doc.on.doc")
                    .font(.system(size: 11))
                Text("Copy")
                    .font(.system(size: 12))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    // MARK: - Action

    private func performAction() async {
        do {
            switch mode {
            case .translate:
                translationResult = try await TranslateAction.run(
                    text: text,
                    targetLang: settings.targetLanguage,
                    settings: settings
                )
            case .japaneseHelper:
                japaneseResult = try await JapaneseAction.run(
                    text: text,
                    settings: settings
                )
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
