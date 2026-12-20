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
                // Получение информации внутри поля
                Section(header: Text("Retrieving information within a field")) {
                    Text("Place the cursor at the desired point to obtain information about coordinates and variables.")
                }

                // Управление контрольной панелью
                Section(header: Text("Control panel buttons").font(.headline)) {
                    Text("q: Start/Pause solving")
                    Text("z: Diagnostics view")
                    Text("x: Reset solver")
                    Text("c: History files")
                    Text("/: Settings view")
                    Text(".tab: Accelerate mode")
                }
                
                // Заморозка скоростей
                Section(header: Text("Velocity")) {
                    Text("v: Velocity freezing/unfreezing")
                }
                
                // Переключатель процесса конвекция/+плавление
                Section(header: Text("Switching convection/+melting")) {
                    Text("m: Activate/deactivate melting process")
                }

                // Всплывающее окно-инфо по формулам и обозначениям
                Section(header: Text("Notation shortkey window")) {
                    Text("⌥ + ?: Notation info")
                }
                
                // Информация о процессе плавления
                Section(header: Text("Melting")) {
                    Text("f: Toggle melt width dimension info")
                }
                // Управление шагом по времени
                Section(header: Text("Time step Δt")) {
                    Text("t: Set default time step")
                    Text("[: Time step reduce")
                    Text("]: Time step increase")
                }
                // Действия в строке-переключателе объекта
                Section(header: Text("Switching objects")) {
                    Text("? (⇧ + /): Shortkeys info")
                    Text("1..8: Selection of the object")
                    Text("⌥ + c: Toggle thermal map color scheme")
                    Text("➕: Increase the scale of thermal map")
                    Text("➖: Reduce the scale of thermal map")
                    Text("⌥ + f: Show melting front line")
                    Text("⌥ + v: Velocity arrows overlay")
                    Text("⇧ + ⌥ + v: Velocity color cheme toggle")
                    Text("⌥ + ➡️: Increase arrows density")
                    Text("⌥ + ⬅️: Reduce arrows density")
                    Text("⌥ + ⬆️: Increase arrows scale")
                    Text("⌥ + ⬇️: Reduce arrows scale")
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
