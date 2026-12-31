import SwiftUI

/// Экран предпросмотра независимых эффектов внутри обычного приложения.
public struct VisualTweaksPreview: View {
    @AppStorage("visual.preview.pet") private var pet = true
    @AppStorage("visual.preview.hud") private var hud = true
    @AppStorage("visual.preview.iconStyle") private var iconStyle = "squircle"

    public init() {}

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Визуальные модули").font(.title2.bold())
                    Text("Предпросмотр внутри приложения").font(.subheadline)
                        .foregroundColor(.secondary)
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 24).fill(Color(red: 0.06, green: 0.13, blue: 0.22))
                        VStack(spacing: 24) {
                            if hud { PulseHUD() }
                            else { Text("PulseHUD выключен").font(.caption).foregroundColor(.white.opacity(0.7)) }
                            HStack(spacing: 24) {
                                ForEach(["star.fill", "heart.fill", "bolt.fill"], id: \.self) { name in
                                    IconShape(image: Image(systemName: name),
                                        style: IconShape.Style(rawValue: iconStyle) ?? .squircle, size: 52)
                                        .foregroundColor(.white)
                                }
                            }.padding(.top, 30)
                        }.padding(16)
                        if pet { AoiPet() }
                    }
                    .frame(height: 300)
                    .clipped()
                    Toggle("AoiPet", isOn: $pet)
                    Toggle("PulseHUD", isOn: $hud)
                    Picker("Форма иконок", selection: $iconStyle) {
                        Text("Скруглённая").tag("rounded")
                        Text("Круг").tag("circle")
                        Text("Squircle").tag("squircle")
                    }.pickerStyle(.segmented)
                    Text("Нажмите на питомца или перетащите его. Параметры сохраняются автоматически.")
                        .font(.footnote).foregroundColor(.secondary)
                    Button("Сбросить настройки") {
                        pet = true; hud = true; iconStyle = "squircle"
                    }
                }.padding()
            }.navigationTitle("VisualTweaks")
        }.navigationViewStyle(.stack)
    }
}
