import SwiftUI

/// The 1-10 choice a Pain or Numbers card opens once it has spoken.
///
/// Pain shows a plain drawn face beside each number and speaks a sentence
/// ("My pain is 7 out of 10."); Numbers speaks the number alone. The faces are
/// this app's own drawing and the screen is a way to say a number out loud,
/// not a validated clinical scale.
///
/// A separate screen for the same reason as Listen: ten more targets on the
/// board would move every tile someone is aiming at. HELP stays on it, in the
/// same corner as on the board.
struct NumberScaleView: View {
    @Environment(AppStore.self) private var store
    @Environment(Speaker.self) private var speaker
    @Environment(EyeGazeManager.self) private var eyeGaze
    @Environment(\.dismiss) private var dismiss

    let scale: HospitalBoard.Scale
    let onHelp: () -> Void

    @State private var chosen: Int?
    @State private var appeared = Date()

    private var numbers: [Int] { Array(HospitalBoard.scaleRange) }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()
            VStack(spacing: 12) {
                header
                GeometryReader { geometry in
                    // Two columns of wide targets upright; one row of five
                    // pairs when the phone is on its side.
                    let columns = geometry.size.width > geometry.size.height ? 5 : 2
                    VStack(spacing: 10) {
                        ForEach(Array(stride(from: 0, to: numbers.count, by: columns)), id: \.self) { start in
                            HStack(spacing: 10) {
                                ForEach(numbers[start..<min(start + columns, numbers.count)], id: \.self) { number in
                                    numberButton(number, stacked: columns > 2)
                                }
                            }
                        }
                    }
                }
                bottomRow
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            if eyeGaze.isHandsFreeActive {
                GazeCursorOverlay().ignoresSafeArea()
            }
        }
        // This screen covers the board, whose controls drop out of dwell
        // selection while it is up. Its own controls have to opt back in.
        .environment(\.gazeSelectionEnabled, true)
        .onAppear { appeared = Date() }
        .accessibilityAction(.escape) { dismiss() }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text(scale == .pain ? String(localized: "How much pain?") : String(localized: "Numbers"))
                .font(EchoFont.display(26, weight: .extraBold))
                .foregroundStyle(Palette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            if scale == .pain {
                Text(String(localized: "1 is a little. 10 is the worst."))
                    .font(EchoFont.body(16, weight: .medium))
                    .foregroundStyle(Palette.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity)
        // The numbers need the room more than the heading does.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func spokenText(_ number: Int) -> String {
        scale == .pain ? HospitalBoard.painReport(number, language: store.boardLanguage) : String(number)
    }

    private func numberButton(_ number: Int, stacked: Bool) -> some View {
        let isChosen = chosen == number
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return Button {
            // In hold-to-speak mode the hold gesture below speaks instead.
            guard !store.holdToSpeak else { return }
            chooseFromTouch(number)
        } label: {
            layout {
                if scale == .pain {
                    painFace(number)
                }
                // A fixed size: already larger than any text setting asks for,
                // and it must never clip or wrap.
                Text(String(number))
                    .font(.system(size: scale == .pain ? 40 : 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(Palette.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.surface, in: .rect(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(isChosen ? Palette.orange : Palette.forest.opacity(0.12), lineWidth: isChosen ? 4 : 2)
            }
        }
        .buttonStyle(Pressable())
        .holdToSpeak(enabled: store.holdToSpeak) { chooseFromTouch(number) }
        .gazeSelectable(id: "scale-\(scale.rawValue)-\(number)") { choose(number) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText(number))
        .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityHint(scale == .pain ? String(localized: "Speaks this phrase aloud") : String(localized: "Speaks this number aloud"))
        .accessibilityInputLabels([String(number)])
        // VoiceOver and Switch Control activations are deliberate: skip the
        // touch filters, as the board's tiles do.
        .accessibilityAction(.default) { Haptics.tap(); choose(number) }
    }

    /// Green to red as well as smile to frown, so the order reads without the
    /// numbers. The colour is never the only cue.
    private func painFace(_ number: Int) -> some View {
        let distress = CGFloat(number - numbers[0]) / CGFloat(max(1, numbers.count - 1))
        return ZStack {
            Circle().fill(Color(hue: 0.33 * (1 - distress), saturation: 0.55, brightness: 0.92))
            VectorIconShape(rawPath: EchoIcon.face(distress: distress))
                .stroke(Palette.ink, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 52, maxHeight: 52)
        .accessibilityHidden(true)
    }

    private var bottomRow: some View {
        HStack(spacing: 12) {
            // The board raises HELP once this screen has closed; presenting the
            // alert from under a closing cover would drop it.
            EmergencyHelpButton { onHelp() }
                .gazeSelectable(id: "scale-help", kind: .emergency) { onHelp() }

            Button { dismiss() } label: {
                Text(String(localized: "Close"))
                    .font(EchoFont.display(20, weight: .extraBold))
                    .foregroundStyle(Palette.controlAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(Palette.surface, in: .rect(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Palette.controlAccent.opacity(0.3), lineWidth: 2))
            }
            .gazeSelectable(id: "scale-close") { dismiss() }
            .accessibilityHint(String(localized: "Closes without choosing a number"))
        }
        .buttonStyle(Pressable())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Touch path. The screen opens under the finger that just pressed Pain or
    /// Numbers, so a bounce or a second tap meant for that tile must not land
    /// on whichever number appeared beneath it.
    private func chooseFromTouch(_ number: Int) {
        let settle = store.ignoreRepeatTaps ? AppStore.repeatTapWindow : 0.4
        guard Date().timeIntervalSince(appeared) >= settle else { return }
        Haptics.tap()
        choose(number)
    }

    private func choose(_ number: Int) {
        let text = spokenText(number)
        chosen = number
        store.rememberSpokenMessage(text)
        speaker.speakRawText(text, rate: store.speechRate, volume: store.speechVolume)
        // One pain number answers the question. Numbers stays open: counting,
        // or answering several questions, takes more than one.
        if scale == .pain { dismiss() }
    }
}
