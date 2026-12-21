import SwiftUI

/// Invitación a iniciar sesión para las pantallas que la necesitan.
struct SignInPrompt: View {
    let onSignIn: () -> Void

    var body: some View {
        MessageState(
            icon: "person.crop.circle",
            title: "Aún no has iniciado sesión",
            message: "Entra para tener tu perfil y publicar tus vídeos.",
            actionLabel: "Iniciar sesión",
            action: onSignIn
        )
    }
}

struct SignInScreen: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var form = SignInForm()
    @State private var isPasswordVisible = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Iniciar sesión", selection: $form.method) {
                    Text("Correo electrónico").tag(SignInMethod.email)
                    Text("Teléfono").tag(SignInMethod.phone)
                }
                .pickerStyle(.segmented)

                switch form.method {
                case .email: emailFields
                case .phone: phoneField
                }

                Button("Continuar", action: submit)
                    .buttonStyle(PrimaryButtonStyle(fillsWidth: true))

                Text("Esta app es una demostración sin servidor. La contraseña no se envía ni se guarda.")
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .foregroundStyle(Theme.text)
        .navigationTitle("Iniciar sesión")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var emailFields: some View {
        FormField(
            hint: form.emailError ? "Escribe un correo válido, como ana@correo.es." : nil,
            isError: form.emailError
        ) {
            TextField("Correo electrónico", text: $form.email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        FormField(
            hint: "Al menos \(SignInForm.minPasswordLength) caracteres, con letras y números.",
            isError: form.passwordError
        ) {
            HStack {
                Group {
                    if isPasswordVisible {
                        TextField("Contraseña", text: $form.password)
                    } else {
                        SecureField("Contraseña", text: $form.password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit(submit)

                Button(
                    isPasswordVisible ? "Ocultar contraseña" : "Mostrar contraseña",
                    systemImage: isPasswordVisible ? "eye.slash" : "eye"
                ) {
                    isPasswordVisible.toggle()
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(Theme.secondaryText)
                .frame(minWidth: 44, minHeight: 44)
            }
        }
    }

    private var phoneField: some View {
        FormField(
            hint: form.phoneError ? "Escribe entre 9 y 15 cifras, con prefijo si hace falta." : nil,
            isError: form.phoneError
        ) {
            TextField("Teléfono", text: $form.phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
        }
    }

    private func submit() {
        guard let newSession = form.submit() else { return }
        session.signIn(newSession)
        dismiss()
    }
}

/// Campo con borde y un texto de ayuda o de error debajo.
private struct FormField<Field: View>: View {
    let hint: LocalizedStringKey?
    let isError: Bool
    @ViewBuilder let field: Field

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            field
                .padding(.horizontal, 14)
                .frame(minHeight: 52)
                .overlay {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(isError ? Color.red : Theme.outline)
                }
            if let hint {
                Text(hint)
                    .font(.caption)
                    .foregroundStyle(isError ? Color.red : Theme.secondaryText)
                    .padding(.horizontal, 14)
            }
        }
    }
}
