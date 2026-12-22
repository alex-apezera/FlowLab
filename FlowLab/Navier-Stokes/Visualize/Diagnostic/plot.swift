//
//  Plot.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 17.07.2025.
//
//MARK: - Diagnostic graph depending on the computational step

import SwiftUI
extension Visualizator {
    
    /// График диагностики в зависимости от вычислительного шага
    func plot(values: [Double], target: Double, color: Color, yTitle: String,  _ frameHeight: CGFloat) -> some View {
                
        VStack {
            let maxValue = values.max() ?? 300.0
            let minValue = values.min() ?? 0.0
            let range = maxValue - minValue > 0 ? maxValue - minValue : 1.0
            /// при превышении массивом values максимальной длины  - шкала Х сдвигается
            let count = values.count
            let step = solver.step
            let minStep = step <= count ? 0 : step - count
            let maxStep = step > 0 ? step :  0
            let rangeStep = maxStep - minStep > 0 ? maxStep - minStep : 1
            let fontValueSize: CGFloat = 8

            //Заголовок
            Text("\(yTitle): \(values.last ?? 0, specifier: "%.5f")")
                .font(.caption)
                .padding(.bottom, 2)
            GeometryReader { geometry in
                let width = geometry.size.width
                let height = geometry.size.height
                let stepWidth = width / CGFloat(rangeStep)
                
                // Фон графика
                Rectangle()
                    .fill(Color.white.opacity(0.35))
                    .border(Color.gray, width: 1)
                
                // Оси координат
                Path { path in
                    // Ось X
                    path.move(to: CGPoint(x: 0, y: height))
                    path.addLine(to: CGPoint(x: width, y: height))
                    
                    // Ось Y
                    path.move(to: CGPoint(x: 0, y: 0))
                    path.addLine(to: CGPoint(x: 0, y: height))
                }
                .stroke(Color.black, lineWidth: 1)
                
                // Линии сетки и подписи
                /// количество горизонтальных линий минус одна
                let hLines = iPadDevice ? 6 : 4

                ForEach(0...hLines, id: \.self) { i in
                    let yValue = minValue + range * Double(i)/Double(hLines)
                    let yPos = height * (1 - CGFloat(i)/CGFloat(hLines))
                    
                    // Горизонтальные линии
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: yPos))
                        path.addLine(to: CGPoint(x: width, y: yPos))
                    }
                    .stroke(Color.black.opacity(0.5), lineWidth: 0.5)

                    // Подписи оси Y со сдвигом внутрь графика
                    Text("\(yValue, specifier: "%.2e")")
                        .font(.system(size: fontValueSize))
                        .position(x: 25, y: yPos - 5)
                }
                
                // Значения величин по оси X
                /// количество вертикальных линий минус одна
                let vLines = iPadDevice ? 5 : 3
                
                ForEach(0...vLines, id: \.self) { i in
                    let xValue = minStep + rangeStep * (vLines-i)/vLines
                    let xPos = width * (1 - CGFloat(i)/CGFloat(vLines))
                    
                    // Вертикальные линии сетки (X)
                    Path { path in
                        path.move(to: CGPoint(x: xPos, y: 0))
                        path.addLine(to: CGPoint(x: xPos, y: height))
                    }
                    .stroke(Color.black.opacity(0.5), lineWidth: 0.5)
                    
                    Path { path in /// засечки высотой в 4 пункта
                        path.move(to: CGPoint(x: xPos, y: height))
                        path.addLine(to: CGPoint(x: xPos, y: height + 4))
                    }
                    .stroke(lineWidth: 1)
                    
                    // Вертикальная координатная линия
//                    Path { path in
//                        path.move(to: CGPoint(x: xPos, y: height))
//                        path.addLine(to: CGPoint(x: xPos, y: 0))
//                    }
//                    .stroke(Color.black/*.opacity(0.5)*/, lineWidth: 0.5)

                    let xPosShift = /// корректировка позиции
                        i == 0 ? xPos - 8 :
                        i == vLines ? xPos + 8 : xPos
                    /// значение со сдвигом вниз от оси х
                    Text("\(Double(xValue), specifier: "%.f")")
                        .font(.system(size: fontValueSize))
                        .position(x: xPosShift, y: height + 10)
                }
                
                // Заголовок оси X по центру со сдвигом вниз
                Text("step")
                    .font(.system(size: fontValueSize))
                    .position(x: width/2, y: height + 10)
                
                // Заголовок оси Y с вертикальным расположением
//                Text(yTitle)
//                    .font(.system(size: fontValueSize))
//                    .rotationEffect(.degrees(-90))
//                    .position(x: -8, y: height/2)
                
                // Кривая зависимости value от шага (step)
                Path { path in
                    for (index, value) in values.enumerated() {
                        let x = CGFloat(index) * stepWidth
                        let y = height - CGFloat((value - minValue) / range) * height
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(color, lineWidth: 2)
                
                // Целевое значение
                Path { path in
                    let targetY = height - CGFloat(target / maxValue) * height
                    path.move(to: CGPoint(x: 0, y: targetY))
                    path.addLine(to: CGPoint(x: width, y: targetY))
                }
                .stroke(Color.orange, style: StrokeStyle(lineWidth: 1, dash: [5]))
                
                Text("Target: \(target, specifier: "%.4f")")
                    .font(.system(size: fontValueSize))
                    .foregroundColor(.orange)
                    .position(x: width - 40, y: height - 30)
            }
            .padding(.bottom,5)
//            .padding(.horizontal,5)
        }
        .frame(height: frameHeight)
    }

}
