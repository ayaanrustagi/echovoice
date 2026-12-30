import SwiftUI

struct QuickSetupSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var form = QuickSetup.Form()
    @State private var phraseReview = QuickSetup.Review()
    @State private var reviewing = false
    @State private var includeHospitalBoard = false
    @State private var hospitalFirst = false
    /// On by default, so page one holds only the four most urgent phrases.
    @State private var usesBiggerButtons = true
    @State private var showSaveError = false

    let language: String

    private var canSave: Bool {
        let selected = phraseReview.drafts.filter(\.included)
        let hasHospitalChanges = includeHospitalBoard && (hospitalFirst || store.hasMissingHospitalPhrases)
        return (hasHospitalChanges || !selected.isEmpty) && selected.allSatisfy(\.canAdd)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if reviewing {
                        review
                    } else {
                        participationForm
                    }
                }
                .padding(20)
                .readableContentWidth()
            }
            .id(reviewing)
            .interactiveDismissDisabled(form != QuickSetup.Form())
            .scrollDismissesKeyboard(.immediately)
            .background(Palette.background)
            .navigationTitle(reviewing ? String(localized: "Review Phrases") : String(localized: "Quick Setup"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if reviewing {
                        Button(String(localized: "Back")) { reviewing = false }
                    } else {
                        Button(String(localized: "Cancel")) { dismiss() }
                    }
                }
                // Reachable while the keyboard covers the button at the bottom.
                if !reviewing {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(String(localized: "Review")) { showReview() }
                            .fontWeight(.bold)
                    }
                }
            }
            .alert(String(localized: "Couldn't Add Phrases"), isPresented: $showSaveError) {
                Button(String(localized: "OK"), role: .cancel) {}
            } message: {
                Text(String(localized: "Your phrases couldn't be saved. Please try again."))
            }
        }
    }

    private var participationForm: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(String(localized: "Fill in any details you want to use for personal phrases. Enter one item per line, up to three per field. Entries over 100 characters are skipped."))
                .font(EchoFont.body(15))
                .foregroundStyle(Palette.secondaryText)
            field(String(localized: "What should we call you?"), value: $form.name)
            field(String(localized: "People to contact"), value: $form.people, multiline: true)
            field(String(localized: "Places to talk about"), value: $form.places, multiline: true)
            field(String(localized: "Interests and topics"), value: $form.topics, multiline: true)
            field(String(localized: "What helps you feel comfortable?"), value: $form.comfort, multiline: true)

            actionButton(String(localized: "Review phrases"), action: showReview)
        }
    }

    private func showReview() {
        phraseReview.prepare(for: form, language: language)
        reviewing = true
    }

    private var review: some View {
        VStack(alignment: .leading, spacing: 18) {
            if phraseReview.drafts.isEmpty {
                Text(String(localized: "There are no personal phrases to review. Go back to enter a few details."))
                    .font(EchoFont.body(15))
                    .foregroundStyle(Palette.secondaryText)
            } else {
                Text(String(localized: "Edit and check each personal phrase you want on the board."))
                    .font(EchoFont.body(15))
                    .foregroundStyle(Palette.secondaryText)

                ForEach($phraseReview.drafts) { $draft in
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(isOn: $draft.included) {
                            Text(draft.label.isEmpty ? String(localized: "Include phrase") : draft.label)
                                .font(EchoFont.body(16, weight: .bold))
                        }
                        .tint(Palette.controlAccent)
                        .frame(minHeight: 44)
                        field(String(localized: "Button label"), value: $draft.label)
                        field(String(localized: "Spoken sentence"), value: $draft.text, multiline: true)
                    }
                    .padding(14)
                    .background(Palette.surface, in: .rect(cornerRadius: 16))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Toggle(isOn: $includeHospitalBoard) {
                    Text(String(localized: "Include hospital phrases"))
                        .font(EchoFont.body(16, weight: .bold))
                }
                .tint(Palette.controlAccent)
                .frame(minHeight: 44)
                HospitalPackNotice()

                if includeHospitalBoard {
                    Toggle(isOn: $hospitalFirst) {
                        Text(String(localized: "Put hospital phrases first"))
                            .font(EchoFont.body(16, weight: .bold))
                    }
                    .tint(Palette.controlAccent)
                    .frame(minHeight: 44)

                    if hospitalFirst {
                        Toggle(isOn: $usesBiggerButtons) {
                            Text(String(localized: "Fewer, bigger buttons: about 4 on each page."))
                                .font(EchoFont.body(16, weight: .bold))
                        }
                        .tint(Palette.controlAccent)
                        .frame(minHeight: 44)
                    }
                }
            }

            actionButton(String(localized: "Add to board"), enabled: canSave, action: save)
        }
    }

    private func field(_ title: String, value: Binding<String>, multiline: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(EchoFont.body(14, weight: .bold))
                .accessibilityHidden(true)
            TextField(title, text: value, prompt: Text(verbatim: ""), axis: multiline ? .vertical : .horizontal)
                .lineLimit(multiline ? 2...5 : 1...1)
                .font(EchoFont.body(17))
                .padding(12)
                .frame(minHeight: 48)
                .background(Palette.surface, in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Palette.controlAccent.opacity(0.35), lineWidth: 1)
                }
        }
        .foregroundStyle(Palette.primaryText)
    }

    private func actionButton(_ title: String, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(EchoFont.body(16, weight: .bold))
                .multilineTextAlignment(.center)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 48)
                .foregroundStyle(enabled ? Palette.onControlAccent : Palette.secondaryText)
                .background(enabled ? Palette.controlAccent : Palette.surface, in: .rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    private func save() {
        var phrases = phraseReview.drafts.filter(\.included).map {
            Phrase(
                text: $0.text.trimmingCharacters(in: .whitespacesAndNewlines),
                label: $0.label.trimmingCharacters(in: .whitespacesAndNewlines),
                symbol: $0.symbol,
                tint: .lime
            )
        }
        if includeHospitalBoard {
            phrases += Phrase.hospitalPhrases(for: language)
        }
        let putsHospitalFirst = includeHospitalBoard && hospitalFirst
        if store.addPhrases(phrases, hospitalFirstFor: putsHospitalFirst ? language : nil) {
            if putsHospitalFirst && usesBiggerButtons { store.boardDensity = "fewer" }
            dismiss()
        } else {
            showSaveError = true
        }
    }
}

struct HospitalPackNotice: View {
    var body: some View {
        Text(String(localized: "Student-made starter phrases. Not reviewed by a clinician yet. Keep using the nurse call button."))
            .font(EchoFont.body(15))
            .foregroundStyle(Palette.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
    }
}
