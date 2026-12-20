//
//  switchContent.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 17.11.2025.
//
//MARK: - Managing the viewing of solution results

import SwiftUI
extension Visualizator {
    
    /// Управление просмотром результатов решения
    var switchContent: some View {
        
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack/*(spacing: 5)*/ {
                
                // Всплывающее окно-инфо по горячим клавишам
                Button { withAnimation(.easeInOut(duration: 0.5)) {shortKeys.toggle()}
                } label: {
                    Image(systemName:  "questionmark.square")
                }
                .keyboardShortcut("/", modifiers: [.shift])
                .help("? (⇧ + /): Shortkeys info")
                
                // Переключение объекта наблюдения
                Picker("Switcher", selection: $selectedObject) {
                    ForEach(0..<visualizationObjects.count, id: \.self) { index in
                        Text(visualizationObjects[index]).tag(index)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .help("Select object to visualize: 1..8")
                
                // Переключатели режимов просмотра

                /// цветовая схема тепловой карты
                Toggle("🌈", isOn: $toggleColorScheme).clipMode()
                    .help("Toggle thermal map color scheme: ⌥ + c")
                    .keyboardShortcut("c", modifiers: [.option])
 
                /// наложение линии фронта плавления на тепловых картах
                if solver.allowMelt && solver.useEnthalpyMethod {
                    Toggle("🌗", isOn: $showFrontLine).clipMode()
                        .help("Show melting front line: ⌥ + f")
                        .keyboardShortcut("f", modifiers: [.option])
                }
                
                /// наложение скоростей на тепловые карты
                Toggle("⌥𝐕", isOn: $addVelocityField).clipMode()
                    .help("Velocity arrows overlay: ⌥ + v")
                    .keyboardShortcut("v", modifiers: [.option])
                
                /// управление стрелками вектора скорости
                if addVelocityField { arrows }

                // масштаб тепловой карты
                thermalMapScale(step: 0.1, maximumScale: 2.0, minimumScale: 0.5)
                Spacer()
                // Сброс трансформаций тепловой карты
                Button(action: resetTransformations) {
                    Image(systemName: "arrow.2.circlepath.circle")
                }
                .keyboardShortcut(.escape, modifiers: [])
                .help("Reset transformations: .escape")
            }
        }
        .onChange(of: solver.params.allowMelt) { _, newValue in
            if newValue {
                if solver.latentHeat >= 1e6 { solver.params.allowMelt = false }
                else { solver.params.startMeltingStep = 0 }
            } else {
                solver.params.startMeltingStep =  1000000
            }
        }
        .contentShape(Rectangle())  /// зона кликабельности
        .padding(.horizontal)
        .background { /// горячие клавиши: дублирование действий
            // Дублирование Picker
            ForEach(0..<visualizationObjects.count, id: \.self) { index in
                Button("") { selectedObject = index }
                    .keyboardShortcut(
                        KeyEquivalent(Character("\(index + 1)")),
                        modifiers: []
                    )
                    .hidden()
            }
        }
    }
    
    /// Масштаб тепловой карты
    @ViewBuilder
    private func thermalMapScale(step: CGFloat, maximumScale: CGFloat, minimumScale: CGFloat) -> some View {
        // Масштаб тепловой карты
        Stepper("±: 🔳 \(scale, specifier: "%.1f")") {
            if scale < maximumScale {
                withAnimation(.easeInOut(duration: 0.5)) { scale += step }
            }
        }
        onDecrement: {
            if scale > minimumScale {
                withAnimation(.easeInOut(duration: 0.5)) { scale -= step }
            }
        }
        .help("Thermal map scale: +, -")
        .clipMode(190)
        
        // Дублирование с горячими клавишами: масштаб тепловой карты
        Button("") {
            if scale < maximumScale {
                withAnimation(.easeInOut(duration: 0.5)) { scale += step }
            }
        }
        .keyboardShortcut("+", modifiers: [])
        Button("") {
            if scale > minimumScale {
                withAnimation(.easeInOut(duration: 0.5)) { scale -= step }
            }
        }
        .keyboardShortcut("-", modifiers: [])
    }
    
    /// Управление стрелками вектора скоростей на тепловых картах
    @ViewBuilder private var arrows: some View {

        /// Цвет стрелок вектора скорости
        Toggle("🚥𝐕", isOn: $toggleVelocityColor).clipMode()
            .help("Velocity color cheme toggle: ⇧ + ⌥ + v")
            .keyboardShortcut("v", modifiers: [.shift,  .option])

        // Плотность стрелок для скоростей
        Stepper("⌥↔️ \(arrowDensity)") {
            arrowDensity += 1
        } onDecrement: {
            if arrowDensity > 1 {
                arrowDensity  -= 1
            }
        }
        .help("Arrows density of the velocity: ⌥ + ↔️")
        .clipMode(190)
        
        // Масштаб стрелок для скоростей
        Stepper("⌥↕️ \(arrowScale, specifier: "%.1f")") {
            arrowScale *= 2
        } onDecrement: {
            if arrowScale >= 0.5 {
                arrowScale /= 2
            }
        }
        .help("Arrows scale of the velocity: ↕️")
        .clipMode(190)
        
        // Дублирование: плотность стрелок для скоростей
        Button("") { arrowDensity += 1 }
            .keyboardShortcut(.rightArrow, modifiers: [.option])
        Button("") { if arrowDensity > 1 {arrowDensity  -= 1} }
            .keyboardShortcut(.leftArrow, modifiers: [.option])

        // Дублирование: масштаб стрелок для скоростей
        Button("") { arrowScale *= 2 }
            .keyboardShortcut(.upArrow, modifiers: [.option])
        Button("") { if arrowScale >= 0.5 { arrowScale /= 2 } }
            .keyboardShortcut(.downArrow, modifiers: [.option])
    }
}
