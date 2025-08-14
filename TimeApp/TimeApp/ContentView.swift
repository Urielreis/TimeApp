//
//  ContentView.swift
//  TimeApp
//
//

import SwiftUI

// Definindo a estrutura principal do aplicativo com TabView
struct ContentView: View {
    // Estado para controlar a aba selecionada
    @State private var selectedTab = 0
    
    var body: some View {
        // TabView para navegação entre as três funcionalidades
        TabView(selection: $selectedTab) {
            // Primeira aba: Alarme
            AlarmView()
                .tabItem {
                    Image(systemName: "alarm")
                    Text("Alarme")
                }
                .tag(0)
            
            // Segunda aba: Cronômetro
            StopwatchView()
                .tabItem {
                    Image(systemName: "stopwatch")
                    Text("Cronômetro")
                }
                .tag(1)
            
            // Terceira aba: Timer
            TimerView()
                .tabItem {
                    Image(systemName: "timer")
                    Text("Timer")
                }
                .tag(2)
        }
        // Aplicando estilo de tabulação para iOS
        .accentColor(.blue) // Cor de destaque para a aba selecionada
    }
}

// Visualização prévia do aplicativo
#Preview {
    ContentView()
}
