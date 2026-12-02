//
//  GridSettings.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 13.11.2025.
//
//MARK: - Correction of geometric parameters

import SwiftUI

/// Корректировка геометрических параметров
struct GridSettings: View {
    @ObservedObject var solver: NavierStokesSolver
    
    @State private var nodesX: Int = 100
    @State private var nodesY: Int = 100
    @State private var stretchX: Double = 0
    @State private var stretchY: Double = 0
    @State private var lenghtX: Double = 1
    @State private var lenghtY: Double = 1
    @State private var initMeltWidth: Double = 0.15
    @State private var rangeX: Double = 1
    @State private var width: String = ""
    let thickness = "W₀ (δ₀) - initial melt thickness [mm]:"
    
    var body: some View {
        let settingsNotActive: Bool = solver.step > 0
        let mode = solver.allowMelt && !solver.useEnthalpyMethod
        NavigationView {
            Form {
                Section(header: Text("Geometry")) {
                    VStack {
                        EditIntValue(text: "Width nodes", value: $nodesX)
                        if !solver.params.useEnthalpyMethod {
                            EditIntValue(text: "Height nodes", value: $nodesY)
                            EditValue(text: "Width stretch", value: $stretchX)
                            EditValue(text: "Height stretch", value: $stretchY)
                        }
                        EditValue(text: mode ? thickness : "Width [mm]", value: $lenghtX)
                        if solver.params.useEnthalpyMethod {
                            EditValue(text: thickness, value: $initMeltWidth)
                        } else if solver.allowMelt {
                            EditValue(text: "Range for melt domain width: \(width)", value: $rangeX)

                        }
                        EditValue(text: "Height [mm]", value: $lenghtY)
                    }
                    .onAppear { width = String(format: "%.0fmm", Double(rangeX * lenghtX)) }
                    .onChange(of: rangeX) { width = String(format: "%.0fmm", Double(rangeX * lenghtX)) }
                    .onChange(of: lenghtX) { width = String(format: "%.0fmm", Double(rangeX * lenghtX)) }
        
                    .foregroundStyle(settingsNotActive ? .tertiary : .primary)
                    .disabled(settingsNotActive)
                    .padding()
                }
            }
        }
        .navigationModifier("Domain")
        .onAppear(perform: loadSettings)
        .onDisappear(perform: saveSettings)
        .onDisappear(perform: solver.reset)
        .done
    }
    
    private func loadSettings() {
        // Загружаем существующие параметры
        nodesX = solver.params.nx
        nodesY = solver.params.ny
        stretchX = solver.params.stretch_x
        stretchY = solver.params.stretch_y
        lenghtX = solver.params.Lx * 1000
        lenghtY = solver.params.Ly * 1000
        initMeltWidth = solver.params.initMeltWidth * 1000
        rangeX = solver.params.Rx
    }
    
    private func saveSettings() {
        // Обновляем параметры решателя
        solver.params.nx = nodesX
        solver.params.ny = nodesY
        solver.params.stretch_x = stretchX
        solver.params.stretch_y = stretchY
        solver.params.Lx = lenghtX / 1000
        solver.params.Ly = lenghtY / 1000
        if initMeltWidth > lenghtX {
            initMeltWidth = lenghtX
        }
        solver.params.initMeltWidth = initMeltWidth / 1000
        solver.params.Rx = rangeX

    }
}

