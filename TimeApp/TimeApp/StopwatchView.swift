//
//  StopwatchView.swift
//  TimeApp
//

import SwiftUI
import UIKit

// MARK: - StopwatchView
// Esta é a view responsável pela funcionalidade de cronômetro
struct StopwatchView: View {
    // MARK: - Propriedades
    // Estado para armazenar o tempo decorrido em segundos
    @State private var elapsedTime: Double = 0
    
    // Estado para controlar se o cronômetro está em execução
    @State private var isRunning = false
    
    // Timer para atualizar o cronômetro
    @State private var timer = Timer.publish(every: 0.01, on: .main, in: .common).autoconnect()
    
    // Estado para controlar a animação do círculo
    @State private var animationAmount: CGFloat = 1.0
    
    // Lista de voltas registradas
    @State private var laps: [Double] = []
    
    // MARK: - Body
    var body: some View {
        VStack {
            // Título da tela
            Text("Cronômetro")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Círculo animado que simula batimentos
            ZStack {
                // Círculo externo (estático)
                Circle()
                    .stroke(lineWidth: 8)
                    .foregroundColor(.gray.opacity(0.2))
                    .frame(width: 250, height: 250)
                
                // Círculo de progresso (animado)
                Circle()
                    .trim(from: 0, to: min(CGFloat(elapsedTime.truncatingRemainder(dividingBy: 60)) / 60, 1.0))
                    .stroke(style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .foregroundColor(isRunning ? .red : .blue)
                    .rotationEffect(.degrees(-90))
                    .frame(width: 250, height: 250)
                    .scaleEffect(animationAmount)
                    .animation(
                        isRunning ? 
                            Animation.easeOut(duration: 0.5)
                                .repeatForever(autoreverses: true) : 
                            .default,
                        value: animationAmount
                    )
                    .onAppear {
                        if isRunning {
                            // Inicia a animação de "batimento"
                            withAnimation {
                                animationAmount = 1.1
                            }
                        }
                    }
                    .onChange(of: isRunning) { oldValue, newValue in
                        // Atualiza a animação quando o estado muda
                        if newValue {
                            withAnimation {
                                animationAmount = 1.1
                            }
                        } else {
                            withAnimation {
                                animationAmount = 1.0
                            }
                        }
                    }
                
                // Exibição do tempo formatado
                VStack {
                    Text(formattedElapsedTime)
                        .font(.system(size: 54, weight: .bold, design: .monospaced))
                        .foregroundColor(isRunning ? .red : .blue)
                    
                    Text("\(String(format: "%.2f", elapsedTime.truncatingRemainder(dividingBy: 1) * 100))")
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(.gray)
                }
            }
            .padding(30)
            
            // Botões de controle
            HStack(spacing: 30) {
                // Botão de reset
                Button(action: resetStopwatch) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title)
                        .foregroundColor(.blue)
                        .frame(width: 60, height: 60)
                        .background(Color.blue.opacity(0.2))
                        .clipShape(Circle())
                }
                .disabled(elapsedTime == 0 || isRunning)
                
                // Botão de iniciar/pausar
                Button(action: toggleStopwatch) {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(isRunning ? Color.red : Color.green)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
                
                // Botão de volta
                Button(action: recordLap) {
                    Image(systemName: "flag.fill")
                        .font(.title)
                        .foregroundColor(.orange)
                        .frame(width: 60, height: 60)
                        .background(Color.orange.opacity(0.2))
                        .clipShape(Circle())
                }
                .disabled(!isRunning)
            }
            .padding(.vertical, 30)
            
            // Lista de voltas
            if !laps.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Voltas:")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 5) {
                            ForEach(0..<laps.count, id: \.self) { index in
                                HStack {
                                    Text("Volta \(laps.count - index)")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                    
                                    Spacer()
                                    
                                    Text(formatTime(laps[index]))
                                        .font(.system(.subheadline, design: .monospaced))
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 5)
                                .background(index % 2 == 0 ? Color.gray.opacity(0.1) : Color.clear)
                                .cornerRadius(5)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 150)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding()
        // Receptor do timer para atualizar o cronômetro
        .onReceive(timer) { _ in
            if isRunning {
                elapsedTime += 0.01
            }
        }
        // Cancela o timer quando a view desaparece
        .onDisappear {
            timer.upstream.connect().cancel()
        }
    }
    
    // MARK: - Métodos
    
    // Formata o tempo decorrido para exibição (minutos:segundos)
    var formattedElapsedTime: String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Formata um tempo específico para exibição
    func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    // Inicia ou pausa o cronômetro
    func toggleStopwatch() {
        isRunning.toggle()
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    // Reinicia o cronômetro
    func resetStopwatch() {
        elapsedTime = 0
        laps.removeAll()
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    // Registra uma volta
    func recordLap() {
        laps.insert(elapsedTime, at: 0)
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Preview
#Preview {
    StopwatchView()
}
