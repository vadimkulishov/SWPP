import SwiftUI
import AuthenticationServices
import UIKit

struct AccountScreen: View {

    enum AuthMode: String, CaseIterable, Identifiable {
        case login = "Вход"
        case register = "Регистрация"

        var id: Self { self }
    }

    private enum Field: Hashable {
        case name
        case email
        case password
    }

    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var focusedField: Field?

    @State private var mode: AuthMode = .login
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    // Подключи эти обработчики к своему backend / сервису авторизации.
    // Без обработчиков экран показывает честное сообщение, а не имитирует вход.
    var onEmailAuthentication: ((AuthMode, String, String, String) -> Void)? = nil
    var onAppleAuthentication: ((ASAuthorizationAppleIDCredential) -> Void)? = nil

    private let accent = Color(red: 0.96, green: 0.39, blue: 0.13)
    private let accentDark = Color(red: 0.84, green: 0.25, blue: 0.12)

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isEmailValid: Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return normalizedEmail.range(
            of: pattern,
            options: .regularExpression
        ) != nil
    }

    private var isFormValid: Bool {
        let passwordIsValid = password.count >= 8

        switch mode {
        case .login:
            return isEmailValid && passwordIsValid
        case .register:
            return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && isEmailValid
                && passwordIsValid
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    brandHeader
                    introduction
                    modeSelector
                    credentialsForm
                    primaryAction
                    alternativeSignIn
                    legalFooter
                }
                .frame(maxWidth: 460)
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 34)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(accent)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("Понятно", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .sensoryFeedback(.selection, trigger: mode)
        .onChange(of: mode) { _, _ in
            focusedField = nil
            isPasswordVisible = false
        }
    }

    // MARK: - Brand

    private var brandHeader: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accent, accentDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)

                Image(systemName: "swift")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text("SWPP")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .tracking(1.4)
                    .foregroundStyle(.primary)

                Text("LEARN  ·  BUILD  ·  GROW")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("SWIFT")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(accent)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(accent.opacity(0.09), in: Capsule())
        }
    }

    // MARK: - Introduction

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(mode == .login ? "С возвращением." : "Начни свой путь.")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .tracking(-0.9)
                .foregroundStyle(.primary)
                .contentTransition(.opacity)
                .accessibilityAddTraits(.isHeader)

            Text(
                mode == .login
                ? "Войди, чтобы продолжить обучение Swift и SwiftUI."
                : "Создай аккаунт и сохраняй свой прогресс обучения."
            )
            .font(.system(size: 15))
            .foregroundStyle(.secondary)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
        }
        .animation(.snappy(duration: 0.25), value: mode)
    }

    // MARK: - Mode Selector

    private var modeSelector: some View {
        Picker("Способ входа", selection: $mode.animation(.snappy(duration: 0.25))) {
            ForEach(AuthMode.allCases) { item in
                Text(item.rawValue).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Вход или регистрация")
    }

    // MARK: - Form

    private var credentialsForm: some View {
        VStack(spacing: 0) {
            if mode == .register {
                inputRow(
                    icon: "person",
                    placeholder: "Имя",
                    accessibilityName: "Имя"
                ) {
                    TextField("Имя", text: $name)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($focusedField, equals: .name)
                        .onSubmit { focusedField = .email }
                }

                rowDivider
            }

            inputRow(
                icon: "envelope",
                placeholder: "Email",
                accessibilityName: "Адрес электронной почты"
            ) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.emailAddress)
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit { focusedField = .password }
            }

            rowDivider

            inputRow(
                icon: "lock",
                placeholder: "Пароль",
                accessibilityName: "Пароль"
            ) {
                Group {
                    if isPasswordVisible {
                        TextField("Пароль", text: $password)
                    } else {
                        SecureField("Пароль", text: $password)
                    }
                }
                .textContentType(mode == .login ? .password : .newPassword)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .password)
                .submitLabel(.go)
                .onSubmit(submitEmailAuthentication)

                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 34, height: 34)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isPasswordVisible ? "Скрыть пароль" : "Показать пароль"
                )
            }
        }
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.045), lineWidth: 1)
        }
        .animation(.snappy(duration: 0.22), value: mode)
        .animation(.snappy(duration: 0.18), value: isPasswordVisible)
    }

    private func inputRow<Content: View>(
        icon: String,
        placeholder: String,
        accessibilityName: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 21)
                .accessibilityHidden(true)

            content()
                .font(.system(size: 16))
                .tint(accent)
                .accessibilityLabel(accessibilityName)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 58)
        .contentShape(Rectangle())
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.07))
            .frame(height: 1)
            .padding(.leading, 50)
    }

    // MARK: - Primary Action

    private var primaryAction: some View {
        VStack(spacing: 12) {
            Button(action: submitEmailAuthentication) {
                HStack(spacing: 9) {
                    Text(mode == .login ? "Войти" : "Создать аккаунт")
                        .font(.system(size: 16, weight: .semibold))

                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [accent, accentDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 17, style: .continuous)
                )
                .shadow(
                    color: accent.opacity(isFormValid ? 0.20 : 0.07),
                    radius: 13,
                    x: 0,
                    y: 6
                )
            }
            .buttonStyle(.plain)
            .disabled(!isFormValid)
            .opacity(isFormValid ? 1 : 0.58)
            .animation(.easeInOut(duration: 0.18), value: isFormValid)

            if mode == .login {
                Button("Забыли пароль?") {
                    showMessage(
                        title: "Восстановление пароля",
                        message: "Восстановление станет доступно после подключения сервиса авторизации."
                    )
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(accent)
                .frame(minHeight: 30)
            } else {
                Text("Пароль должен содержать не менее 8 символов.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Alternative Sign In

    private var alternativeSignIn: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Rectangle()
                    .fill(Color.primary.opacity(0.10))
                    .frame(height: 1)

                Text("ИЛИ")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.3)
                    .foregroundStyle(.tertiary)

                Rectangle()
                    .fill(Color.primary.opacity(0.10))
                    .frame(height: 1)
            }

            SignInWithAppleButton(
                mode == .login ? .continue : .signUp,
                onRequest: { request in
                    request.requestedScopes = [.fullName, .email]
                },
                onCompletion: handleAppleSignIn
            )
            .signInWithAppleButtonStyle(
                colorScheme == .dark ? .white : .black
            )
            .frame(height: 54)
            .clipShape(
                RoundedRectangle(cornerRadius: 17, style: .continuous)
            )
        }
    }

    // MARK: - Footer

    private var legalFooter: some View {
        Text("Продолжая, ты соглашаешься с условиями использования и политикой конфиденциальности SWPP.")
            .font(.system(size: 11))
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .frame(maxWidth: .infinity)
            .padding(.top, 1)
    }

    // MARK: - Actions

    private func submitEmailAuthentication() {
        focusedField = nil

        guard isFormValid else { return }

        guard let onEmailAuthentication else {
            showMessage(
                title: "Авторизация не подключена",
                message: "Интерфейс готов. Чтобы вход и регистрация действительно работали, подключи backend или сервис авторизации."
            )
            return
        }

        onEmailAuthentication(
            mode,
            name.trimmingCharacters(in: .whitespacesAndNewlines),
            normalizedEmail,
            password
        )
    }

    private func handleAppleSignIn(
        _ result: Result<ASAuthorization, Error>
    ) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential
                as? ASAuthorizationAppleIDCredential else {
                showMessage(
                    title: "Не удалось войти",
                    message: "Apple не вернула ожидаемые данные для авторизации."
                )
                return
            }

            guard let onAppleAuthentication else {
                showMessage(
                    title: "Нужна проверка на сервере",
                    message: "Apple вернула учётные данные. Для завершения входа их нужно проверить на сервере приложения."
                )
                return
            }

            onAppleAuthentication(credential)

        case .failure(let error):
            let nsError = error as NSError
            guard nsError.code != ASAuthorizationError.canceled.rawValue else {
                return
            }

            showMessage(
                title: "Не удалось войти через Apple",
                message: error.localizedDescription
            )
        }
    }

    private func showMessage(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

#Preview {
    AccountScreen()
}
