//
//  iPadContent.swift
//  FlowLab
//
//  Created by Алексей Езерский on 14.07.2026.
//
//MARK: - Presentation for iPad, Mac (landscape orientation)

import SwiftUI
extension Visualizator {
    /// Presentation will be use for only iPad or Mac
    func iPadContent(_ header: String) -> some View {
        VStack(alignment: .leading) {
            HStack {
                controlButtons /// кнопки управления
                VStack {
                    gravityLegend /// управление вектором гравитации
                    buttonFreeze /// заморозка скорости
                    toggleMelt /// ВКЛ/ВЫКЛ процесса плавления

                }
                ScrollView(.horizontal, showsIndicators: false) {
                    parametersInfo /// основные параметры задачи
                }
            }
            switchContent /// переключатели для визуализации
            historyFrame  /// слайдер истории с кнопками управления
            mainFrame /// область визуализации
            diagnostics /// диагностика (если включена)
        }
        .padding(.horizontal, 15)
    }
}
