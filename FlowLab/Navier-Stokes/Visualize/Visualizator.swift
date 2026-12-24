//
//  Visualizator.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 14.07.2025.
//
// MARK: - Flow visualizer with advanced features

import SwiftUI

/// Визуализатор потока с расширенными функциями
struct Visualizator: View {
    @ObservedObject var solver = NavierStokesSolver()
    @ObservedObject var history = HistoryStore()
    @StateObject var timerManager = TimeCounterManager()

    // Управление задачей
    @State var isSolving = false /// запуск процесса решения
    @State var showSettings = false /// управление настройками
    @State var useRestoreState: Bool = false /// откат на 20 шагов
    @State var meltingActive: Bool = false /// запуск задачи плавления
    @State var useMaxAccelerate: Bool = false /// отключение визуализации
    @State var freezeVelocities: Bool = false /// заморозка скоростей
    @State var resetSolution = false /// сброс к началу расчетов

    // Управление Историей
    @State var currentFrameIndex = 0
    @State var showHistoryManager = false
    @State var activeHistoryFile: String?
    @State var ySlice: Double = 0.5
    @State var isPlayingHistory = false
    @State var historyPlaybackSpeed: Double = 1.0
    @State var showHistoryPanel = false
    @State var showHistoryPlayView = false
    @State var isSavingHistory = false
    @AppStorage("loadedComment") var loadedComment = ""
    
    // Для применения жестов в области визуализации
    @State var scale: CGFloat = 1.0
    @State var lastScale: CGFloat = 1.0
    @State var offset: CGSize = .zero
    @State var lastOffset: CGSize = .zero
    @State var rotation: Double = 0
    @State var lastRotation: Double = 0
    @State var selectedCell: CellInfo? = nil
    @State var inspectorPos: CGPoint = .zero
    
    // Для управления асинхронными задачами
    @State var solvingTask: Task<Void, Error>?
    @State var playbackTask: Task<Void, Error>?
    
    // Для кнопок управления состоянием полей и графиками
    @State var showDiagnostics = false /// показать  диагностику
    @State var toggleDiagnostic: Bool = false /// режимы диагн.
    @State var addVelocityField: Bool = false /// наложение поля 𝐕
    @State var toggleColorScheme: Bool = true /// цветовая схема
    @State var toggleVelocityColor: Bool = true /// цвета для 𝐕
    @State var arrowDensity: Int = 4 /// прореживание стрелок
    @State var arrowScale: Double = 0.5 /// масштаб стрелок
    @State var showFrontLine: Bool = true ///показ фронта плавления
    @State var needsStream = true /// если необходим пересчёт ω
    @State var realSize: Bool = false /// размерность для meltWidth
    @State var isLandscape: Bool = false /// поворот для iPhone
    @State var shortKeys: Bool = false ///  панель горячих клавиш
    @State var notationMark: Bool = false /// формулы и обозначения
    @State var showNusselt = true /// показать среднее число Нуссельта
    
    // Выбор объекта демонстрации
    @State var selectedObject = 0
    let visualizationObjects: [String] = ["T", "p", "ψ", "ω", "T(x)", "q̄(t)", "Nu(t)", "🟦"]

    /// Заголовок задачи
    @State var showHeader = true
    let headerTask = "Solution of 2D Navier-Stokes Equations in the Boussinesq Approximation on a Collocation Grid in a Rectangular Domain with Melting Option"

    // Главный экран
    var body: some View {
        VStack {
            if showHeader || iPadDevice { Text(headerTask).bold() }
            if !solver.params.comment.isEmpty { Text("Comment: \(solver.params.comment)") }
            // Управление историей
            else if let activeHistoryFile {
                Text("File: \(activeHistoryFile) -   \(loadedComment)")
            }
        }
        .padding(5)
        
        VStack {
            if iPadDevice { iPadContent(headerTask) } else { iPhoneContent(headerTask) }
        }
        // Запуск панели настроек
        .sheet(isPresented: $showSettings) { SettingsView(solver: solver) }
        
        // Запуск панели информации о горячих клавишах
        .sheet(isPresented: $shortKeys) {
            ShortKeysView() }
        
        // Запуск панели с формулами и обозначениями
        .sheet(isPresented: $notationMark) {
            NotationInfo() }

        // Запуск панели со слайдером Истории
        .sheet(isPresented: $showHistoryManager) {
            HistoryManagerView(
                isPresented: $showHistoryManager,
                solver: solver,
                history: history,
                timerManager: timerManager,
                activeFile: $activeHistoryFile
            )
        }
        // Запуск процесса решения уравнений
        .onChange(of: isSolving) { _, solving in
            if solving { startSolving() } else { stopSolving() }
        }
        // Запуск Проигрывателя Истории
        .onChange(of: isPlayingHistory) { _, playing in
            if playing { startHistoryPlayback()
            } else { stopHistoryPlayback() }
        }
        // Контроль переключения режима запуска плавления
        .onChange(of: solver.allowMelt) { _, newValue in
            solver.allowMeltControl(newValue) }
        
        // Отменяем все задачи при исчезновении view
        .onDisappear { stopSolving(); stopHistoryPlayback() }
    }
    
}


