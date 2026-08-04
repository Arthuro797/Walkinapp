import SwiftUI

/// Join a league (README §5.9): search, public list, and a 6-char invite code.
struct JoinLeagueView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var activeFilter = "Près de moi"
    @State private var publicLeagues: [League] = []
    @State private var code: [Character] = Array(repeating: " ", count: 6)
    @State private var focusedIndex = 0
    @State private var showCreate = false
    @State private var joined: League?

    private let filters = ["Près de moi", "Débutants", "Boulot"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    CircleBackButton { dismiss() }
                    Text("Rejoindre une ligue")
                        .font(AppFont.score(21, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)
                    Spacer()
                }

                searchField
                filterChips
                publicSection

                Divider().overlay(Palette.cardBorder)

                codeSection

                Button("Créer ma ligue") { showCreate = true }
                    .buttonStyle(SecondaryButtonStyle())
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.bottom, 40)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .task { publicLeagues = await MockLeagueService.shared.searchPublic(query: "") }
        .navigationDestination(item: $joined) { league in
            LeagueDetailView(league: league)
        }
        .sheet(isPresented: $showCreate) {
            CreateLeagueView { league in
                showCreate = false
                joined = league
            }
        }
    }

    // MARK: Search

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.textSecondary)
            TextField("", text: $query, prompt: Text("Nom, ville ou thème").foregroundColor(Palette.textSecondary))
                .foregroundStyle(Palette.textPrimary)
                .autocorrectionDisabled()
                .onSubmit { search() }
        }
        .padding(.horizontal, 14).padding(.vertical, 13)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.navySteel))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    let active = filter == activeFilter
                    Text(filter)
                        .font(AppFont.text(12.5, weight: .semibold))
                        .foregroundStyle(active ? .white : Palette.textSecondary)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Capsule().fill(active ? Palette.electricBlue : Palette.navySteel))
                        .overlay(Capsule().strokeBorder(active ? .clear : Palette.cardBorder, lineWidth: 1))
                        .onTapGesture { activeFilter = filter }
                }
            }
        }
    }

    private var publicSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ligues publiques").sectionTitle()
            VStack(spacing: 0) {
                ForEach(Array(publicLeagues.enumerated()), id: \.element.id) { index, league in
                    HStack(spacing: 12) {
                        IconPill(size: 40, radius: 12) { Text(league.emoji).font(.system(size: 18)) }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(league.name)
                                .font(AppFont.text(14.5, weight: .bold))
                                .foregroundStyle(Palette.textPrimary)
                            Text("\(league.memberCount) membres · \(league.subgroupLabel)")
                                .font(AppFont.text(11.5, weight: .medium))
                                .foregroundStyle(Palette.textSecondary)
                        }
                        Spacer()
                        Button("Rejoindre") { joined = league }
                            .font(AppFont.text(13, weight: .bold))
                            .foregroundStyle(Palette.electricBlue)
                    }
                    .padding(.vertical, 13)
                    if index < publicLeagues.count - 1 { Divider().overlay(Palette.cardBorder) }
                }
            }
            .padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
        }
    }

    // MARK: Code entry

    private var codeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("J'ai un code").sectionTitle()
            // A single hidden field drives 6 visual boxes.
            ZStack {
                TextField("", text: codeBinding)
                    .keyboardType(.asciiCapable)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .foregroundStyle(.clear)
                    .accentColor(.clear)
                    .frame(height: 56)

                HStack(spacing: 8) {
                    ForEach(0..<6, id: \.self) { i in
                        let filled = i < filledCount
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Palette.navySteel)
                            .frame(height: 56)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(i == filledCount ? Palette.electricBlue : Color.white.opacity(0.1),
                                                  lineWidth: i == filledCount ? 2 : 1)
                            )
                            .overlay(
                                Group {
                                    if filled {
                                        Text(String(code[i]))
                                            .font(AppFont.score(20, weight: .bold))
                                            .foregroundStyle(Palette.textPrimary)
                                    } else {
                                        Circle().fill(Color(hex: 0x3B537D)).frame(width: 6, height: 6)
                                    }
                                }
                            )
                            .allowsHitTesting(false)
                    }
                }
            }

            Button("Valider le code") { validateCode() }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(filledCount < 6)
                .opacity(filledCount < 6 ? 0.6 : 1)
        }
    }

    private var filledCount: Int { code.filter { $0 != " " }.count }

    private var codeBinding: Binding<String> {
        Binding(
            get: { String(code.filter { $0 != " " }) },
            set: { newValue in
                let chars = Array(newValue.uppercased().prefix(6))
                var next = Array(repeating: Character(" "), count: 6)
                for (i, c) in chars.enumerated() { next[i] = c }
                code = next
            }
        )
    }

    private func search() {
        Task { publicLeagues = await MockLeagueService.shared.searchPublic(query: query) }
    }

    private func validateCode() {
        let raw = String(code.filter { $0 != " " })
        Task { joined = await MockLeagueService.shared.join(inviteCode: raw) }
    }
}

/// Minimal "Create league" screen (README §10 open point).
struct CreateLeagueView: View {
    var onCreated: (League) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var kind: LeagueKind = .privateLeague

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Créer ma ligue")
                    .font(AppFont.score(24, weight: .bold))
                    .foregroundStyle(Palette.textPrimary)

                TextField("", text: $name, prompt: Text("Nom de la ligue").foregroundColor(Palette.textSecondary))
                    .foregroundStyle(Palette.textPrimary)
                    .padding(.horizontal, 14).padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Palette.navySteel))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Palette.cardBorder, lineWidth: 1))

                Picker("Type", selection: $kind) {
                    Text("Privée").tag(LeagueKind.privateLeague)
                    Text("Publique").tag(LeagueKind.publicLeague)
                }
                .pickerStyle(.segmented)

                Text(kind == .privateLeague
                     ? "Un code d'invitation à 6 caractères et un lien seront générés."
                     : "Ta ligue sera visible dans la recherche publique.")
                    .font(AppFont.text(12.5, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)

                Spacer()

                Button("Créer la ligue") {
                    Task {
                        let league = await MockLeagueService.shared.create(name: name.isEmpty ? "Ma ligue" : name, kind: kind)
                        onCreated(league)
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(name.isEmpty)
                .opacity(name.isEmpty ? 0.6 : 1)
            }
            .padding(Layout.screenMargin)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(ScreenBackground())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }.foregroundStyle(Palette.textSecondary)
                }
            }
        }
    }
}
