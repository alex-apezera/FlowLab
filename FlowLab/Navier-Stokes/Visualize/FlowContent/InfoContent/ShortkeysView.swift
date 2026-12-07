//
//  ShortkeysView.swift
//  FlowLab
//
//  Created by Алексей Езерский on 19.09.2026.
//

// MARK: - View for keyboardShortcut info

import SwiftUI

/// Представление для информации о горячих клавишах
struct ShortKeysView: View {
    
    var body: some View {
        NavigationView {
            Form {
                // Управление контрольной панелью
                Section(header: Text("Control panel buttons").font(.headline)) {
                    Text("q: Start/Pause solving")
                    Text("z: Diagnostics view")
                    Text("x: Reset solver")
                    Text("c: History files")
                    Text("/: Settings view")
                    Text(".tab: Accelerate mode")
                }
                
                // Информация о процессе плавления
                Section(header: Text("Melting")) {
                    Text("m: Activate/deactivate melting process")
                    Text("f: Toggle melt width dimension info")
                }
                // Заморозка скоростей
                Section(header: Text("Velocity")) {
                    Text("v: Velocity freezing/unfreezing")
                }
                // Управление шагом по времени
                Section(header: Text("Time step Δt")) {
                    Text("t: Set default time step")
                    Text("[: Time step reduce")
                    Text("]: Time step increase")
                }
                // Действия в строке-переключателе объекта
                Section(header: Text("Switching raw")) {
                    Text("? (⇧ + /): Shortkeys info")
                    Text("⌥ + /: Notation info")
                    Text("1..7: Selection of the object")
                    Text("m: Activate/deactivate melting process")
                    Text("⌥ + 1..4: Selection toggles")
                    Text("⌥ + 5..7: Increase a value in steppers")
                    Text("⇧ + ⌥ + 5..7: Decrease a value in steppers")
                    Text(".escape: Reset thermal map transformation ")
                    // Редактирование объектов в жидкости
                    Text("For editing objects in liquid, see 🟦")
                }
                
                // Опции в окне диагностики и истории
                Section(header: Text("In pop-up Diagnostics and Histoty player")) {
                    Text("p: Pressure iterations increase/reduce")
                    Text("⇧ + `: Toggle plots group")
                    Text(".space: Play/Pause History frames")
                    Text("⌥ + N: Toggle N̄u ↔︎ T̄   hot")
                }
            }
            .navigationModifier("Shortkeys info")
            .done
        }
    }
}
