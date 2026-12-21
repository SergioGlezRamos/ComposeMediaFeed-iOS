import Testing
@testable import MediaFeed

struct SignInFormTests {
    @Test(arguments: [("ana@correo.es", true), (" ana.lopez+app@mail.co.uk ", true), ("ana@correo", false), ("ana", false), ("@correo.es", false)])
    func email(value: String, isValid: Bool) {
        #expect(SignInForm.isValidEmail(value) == isValid)
    }

    @Test(arguments: [("abcd1234", true), ("abcdefgh", false), ("12345678", false), ("abc123", false)])
    func password(value: String, isValid: Bool) {
        #expect(SignInForm.isValidPassword(value) == isValid)
    }

    @Test(arguments: [("600 11 22 33", true), ("+34 600-112-233", true), ("12345", false), ("6001122ab", false)])
    func phone(value: String, isValid: Bool) {
        #expect(SignInForm.isValidPhone(value) == isValid)
    }

    @Test("Deriva el perfil de los datos de acceso")
    func session() {
        #expect(SignInForm.session(fromEmail: "Ana.Lopez+x@correo.es") == Session(displayName: "Ana Lopez", handle: "@ana.lopez"))
        #expect(SignInForm.session(fromPhone: "+34 600 112 233") == Session(displayName: "Usuario 2233", handle: "@usuario2233"))
    }

    @Test("No muestra errores antes del primer intento y olvida la contraseña al entrar")
    func submit() {
        var form = SignInForm()
        #expect(!form.emailError)
        #expect(form.submit() == nil)
        #expect(form.emailError && form.passwordError)

        form.email = "ana@correo.es"
        form.password = "prueba1234"
        #expect(form.submit()?.handle == "@ana")
        #expect(form.password.isEmpty)
    }

    @Test("Cambiar de método limpia los errores")
    func changeMethod() {
        var form = SignInForm()
        _ = form.submit()
        form.method = .phone
        #expect(!form.phoneError)
    }
}
