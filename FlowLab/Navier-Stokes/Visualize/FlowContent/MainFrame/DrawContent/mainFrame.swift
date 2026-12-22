//
//  mainFrame.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 12.11.2025.
//
//MARK: - Main visualization area

import SwiftUI
extension Visualizator {
    
    /// Основная  область визуализации
    var mainFrame: some View {
        
        ZStack {
            // Фон
            Rectangle()
                .fill(Color.gray.opacity(0.25))
                .border(Color.blue, width: 1)
            
            // Для ранее выбранных объектов selectedObject ∈ [0...7]
            if useMaxAccelerate { disableView } else {
                
                // Отрисовка полей переменных [0...3]
                drawFieldsContent
                
                // График температуры в горизонтальном сечении
                if selectedObject == 4 { drawTProfile }
                
                // График для тепловых потоков на границах
                if selectedObject == 5 { drawHeatFluxes }
                
                // График для чисел Нуссельта на границах
                if selectedObject == 6 { drawNusselts }

                // Редактирование объектов твердой фазы в жидкости
                if selectedObject == 7 { editFractionContent }
                
                // Всплывающее сообщение в случае расходимости
                alertMessage
            }
        }
        .padding(.bottom,10)
    }
    
    /// Отключение просмотра
    var disableView: some View {
        VStack {
            Text("Acceleration mode")
        }
        .padding()
    }

}
