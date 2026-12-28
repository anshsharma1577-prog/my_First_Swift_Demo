//
//  ContentView.swift
//  batch25th
//
//  Created by Student on 22/12/26.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \UserAccount.createdAt, order: .forward) private var accounts: [UserAccount]

    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("loggedInEmail") private var loggedInEmail: String = ""
    @AppStorage("loggedInName") private var loggedInName: String = ""

    @State private var authMode: AuthMode = .login
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?
    @State private var shakeTrigger: CGFloat = 0

    @FocusState private var focusedField: Field?

    private enum AuthMode: String, CaseIterable, Identifiable {
        case login = "Login"
        case signUp = "Sign Up"
        var id: String { rawValue }
    }

    private enum Field {
        case fullName, email, password
    }

    var body: some View {
        Group {
            if isLoggedIn {
                NavigationStack {
                    HomePage(
                        userEmail: loggedInEmail.isEmpty ? UserAccount.demoEmail : loggedInEmail,
                        userName: loggedInName,
                        onSignOut: signOut
                    )
                }
            } else {
                authView
            }
        }
        .onAppear {
            UserAccount.seedDemoAccountIfNeeded(in: modelContext)
        }
    }

    private var authView: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            Image("Teaching-pana")
                .resizable()
                .scaledToFit()
                .opacity(0.08)
                .padding(.horizontal, -24)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 22) {
                    Spacer(minLength: 20)

                    brandingHeader

                    // Login / Sign Up switcher
                    Picker("Mode", selection: $authMode) {
                        ForEach(AuthMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: authMode) {
                        errorMessage = nil
                        statusMessage = nil
                    }

                    // Form fields
                    VStack(spacing: 14) {
                        if authMode == .signUp {
                            inputContainer(isFocused: focusedField == .fullName) {
                                Image(systemName: "person.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 22)

                                TextField("Full name", text: $fullName)
                                    .textInputAutocapitalization(.words)
                                    .autocorrectionDisabled()
                                    .submitLabel(.next)
                                    .focused($focusedField, equals: .fullName)
                                    .onSubmit { focusedField = .email }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        inputContainer(isFocused: focusedField == .email) {
                            Image(systemName: "envelope.fill")
                                .foregroundStyle(.secondary)
                                .frame(width: 22)

                            TextField("Email address", text: $email)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.emailAddress)
                                .submitLabel(.next)
                                .focused($focusedField, equals: .email)
                                .onSubmit { focusedField = .password }
                        }

                        inputContainer(isFocused: focusedField == .password) {
                            Image(systemName: "key.fill")
                                .foregroundStyle(.secondary)
                                .frame(width: 22)

                            if showPassword {
                                TextField("Password", text: $password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .submitLabel(.go)
                                    .focused($focusedField, equals: .password)
                                    .onSubmit { submitForm() }
                            } else {
                                SecureField("Password", text: $password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .submitLabel(.go)
                                    .focused($focusedField, equals: .password)
                                    .onSubmit { submitForm() }
                            }

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                        }
                    }
                    .modifier(ShakeEffect(animatableData: shakeTrigger))

                    // Inline error or status feedback
                    if let errorMessage {
                        feedbackBanner(
                            icon: "exclamationmark.triangle.fill",
                            text: errorMessage,
                            color: .red
                        )
                    } else if let statusMessage {
                        feedbackBanner(
                            icon: "checkmark.circle.fill",
                            text: statusMessage,
                            color: .green
                        )
                    }

                    // Primary submit button (Login or Create Account)
                    Button(action: submitForm) {
                        Text(authMode == .login ? "Login" : "Create Account & Continue")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .indigo],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(.rect(cornerRadius: 14))
                            .contentShape(.rect(cornerRadius: 14))
                            .shadow(color: .blue.opacity(0.25), radius: 10, y: 5)
                    }
                    .buttonStyle(.plain)

                    // Direct demo shortcut to navigate straight to HomePage
                    Button(action: enterDemoDirectly) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.right.circle.fill")
                            Text("Continue to Home (Demo)")
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.blue.opacity(0.10))
                        .clipShape(.rect(cornerRadius: 14))
                        .contentShape(.rect(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)

                    if authMode == .login {
                        Button {
                            withAnimation(.snappy) {
                                email = UserAccount.demoEmail
                                password = UserAccount.demoPassword
                                errorMessage = nil
                                statusMessage = "Demo credentials filled — tap Login."
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.caption)
                                Text("Fill demo account (\(UserAccount.demoEmail) / \(UserAccount.demoPassword))")
                                    .font(.caption.weight(.medium))
                            }
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(.capsule)
                        }
                    }

                    // SwiftData saved accounts list for easy demo inspection
                    if !accounts.isEmpty {
                        savedAccountsCard
                    }

                    Spacer(minLength: 16)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 460)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .animation(.snappy, value: authMode)
        .animation(.snappy, value: errorMessage)
        .animation(.snappy, value: statusMessage)
    }

    private var brandingHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.orange, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 74, height: 74)
                    .shadow(color: .blue.opacity(0.25), radius: 14, y: 6)

                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
            }

            Text("CodeVerse")
                .font(.largeTitle.weight(.bold))

            Text("Learn Swift & C step by step")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func inputContainer<Content: View>(
        isFocused: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 12, content: content)
            .padding(.horizontal, 16)
            .frame(height: 54)
            .background(Color(.secondarySystemBackground))
            .clipShape(.rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        isFocused ? Color.accentColor : Color.primary.opacity(0.08),
                        lineWidth: isFocused ? 1.5 : 1
                    )
            }
    }

    private func feedbackBanner(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(text)
                .font(.footnote.weight(.medium))
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .clipShape(.rect(cornerRadius: 12))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var savedAccountsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Saved Accounts (SwiftData)", systemImage: "externaldrive.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(accounts.count)")
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.12))
                    .foregroundStyle(.blue)
                    .clipShape(.capsule)
            }

            ForEach(accounts) { account in
                Button {
                    withAnimation(.snappy) {
                        authMode = .login
                        email = account.email
                        password = account.password
                        errorMessage = nil
                        statusMessage = "Loaded \(account.fullName) from SwiftData."
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundStyle(account.isDemoAccount ? .orange : .blue)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(account.fullName)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(account.email)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(account.isDemoAccount ? "Demo" : "Tap to fill")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.blue)
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(Color(.systemBackground))
                    .clipShape(.rect(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(.rect(cornerRadius: 14))
    }

    private func submitForm() {
        focusedField = nil
        switch authMode {
        case .login:
            attemptLogin()
        case .signUp:
            attemptSignUp()
        }
    }

    private func attemptLogin() {
        UserAccount.seedDemoAccountIfNeeded(in: modelContext)

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty && !trimmedPassword.isEmpty else {
            triggerError("Please enter both your email and password.")
            return
        }

        if let matchedAccount = accounts.first(where: { $0.email == trimmedEmail }) {
            if matchedAccount.password == trimmedPassword {
                completeSignIn(email: matchedAccount.email, name: matchedAccount.fullName)
            } else {
                triggerError("Wrong password for \(matchedAccount.email).")
            }
            return
        }

        // Direct fallback for the built-in demo account in case SwiftData query hasn't refreshed yet
        if trimmedEmail == UserAccount.demoEmail && trimmedPassword == UserAccount.demoPassword {
            completeSignIn(email: UserAccount.demoEmail, name: UserAccount.demoName)
            return
        }

        triggerError("No account found for \(trimmedEmail). Switch to Sign Up or tap Continue to Home (Demo).")
    }

    private func attemptSignUp() {
        let trimmedName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            triggerError("Please enter your full name.")
            return
        }

        guard !trimmedEmail.isEmpty && trimmedEmail.contains("@") else {
            triggerError("Please enter a valid email address.")
            return
        }

        guard trimmedPassword.count >= 4 else {
            triggerError("Password must be at least 4 characters.")
            return
        }

        if accounts.contains(where: { $0.email == trimmedEmail }) {
            triggerError("An account with \(trimmedEmail) already exists. Switch to Login.")
            return
        }

        let newAccount = UserAccount(
            fullName: trimmedName,
            email: trimmedEmail,
            password: trimmedPassword
        )
        modelContext.insert(newAccount)
        try? modelContext.save()

        completeSignIn(email: newAccount.email, name: newAccount.fullName)
    }

    private func enterDemoDirectly() {
        focusedField = nil
        UserAccount.seedDemoAccountIfNeeded(in: modelContext)
        completeSignIn(email: UserAccount.demoEmail, name: UserAccount.demoName)
    }

    private func completeSignIn(email: String, name: String) {
        errorMessage = nil
        statusMessage = nil
        loggedInEmail = email
        loggedInName = name
        withAnimation(.snappy) {
            isLoggedIn = true
        }
    }

    private func triggerError(_ message: String) {
        statusMessage = nil
        errorMessage = message
        withAnimation(.default) {
            shakeTrigger += 1
        }
    }

    private func signOut() {
        password = ""
        errorMessage = nil
        statusMessage = nil
        withAnimation(.snappy) {
            isLoggedIn = false
        }
    }
}

private struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let offset = 8 * sin(animatableData * .pi * 3)
        return ProjectionTransform(CGAffineTransform(translationX: offset, y: 0))
    }
}

#Preview {
    ContentView()
        .environment(ProgressStore())
        .modelContainer(for: UserAccount.self, inMemory: true)
}
