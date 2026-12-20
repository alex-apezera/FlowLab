//
//  iPhoneContent.swift
//  FlowLab
//
//  Created by Алексей Езерский on 14.07.2026.
//
//MARK: - Presentation for iPhone (portrait and landscape orientations)

import SwiftUI
extension Visualizator {
    
    /// Presentation will be use for only iPhone (portrait and landscape)
    func iPhoneContent(_ header: String) -> some View {
        GeometryReader { geometry in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 30) {

                    HStack {
                        controlButtons
                        VStack {
                            gravityLegend /// управление вектором гравитации
                            buttonFreeze /// заморозка скорости
                            toggleMelt /// процесс плавления
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 10) {
                            parametersInfo
                            diagnostics
                            switchContent
                            historyFrame
                        }
                        .font(.system(.footnote, design: .monospaced))
                        .buttonStyle(.borderless)
                    }
                    mainFrame.frame(width: isLandscape ? 800 : 400, height: 400)
                    
                }
                .padding(.vertical,20).padding(.horizontal,15)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            
            // Вычисление ориентации устройства
            .onAppear {
                // Определяем ориентацию при появлении
                isLandscape = geometry.size.width > geometry.size.height
            }
            .onChange(of: geometry.size) { _, newSize in
                // Обновляем при изменении размера (повороте)
                isLandscape = newSize.width > newSize.height
            }
        }
        // Исчезающий заголовок задачи
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: { withAnimation {showHeader = false} }) }
    }
}
