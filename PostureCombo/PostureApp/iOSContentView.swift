import SwiftUI

struct iOSContentView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "applewatch")
                .font(.system(size: 64))
                .foregroundColor(.blue)

            Text("PostureWatch")
                .font(.largeTitle)
                .bold()

            Text("Usa la app en tu Apple Watch para monitorear tu postura.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 12) {
                HowToRow(number: "1", text: "Abre la app en tu Apple Watch")
                HowToRow(number: "2", text: "Siéntate con buena postura")
                HowToRow(number: "3", text: "Pulsa Calibrar")
                HowToRow(number: "4", text: "Recibirás alertas si te encovas")
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal, 24)
        }
        .padding()
    }
}

struct HowToRow: View {
    let number: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color.blue)
                .clipShape(Circle())
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    iOSContentView()
}
