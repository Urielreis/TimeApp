//
//  TimerView.swift
//  TimeApp
//

import SwiftUI
import UIKit

// MARK: - TimerView
// Esta é a view responsável pela funcionalidade de timer (contagem regressiva)
struct TimerView: View {
    // MARK: - Propriedades
    // Tempo selecionado em segundos
    @State private var selectedTime: TimeInterval = 60 // Padrão: 1 minuto
    
    // Tempo restante em segundos
    @State private var remainingTime: TimeInterval = 60
    
    // Estado para controlar se o timer está em execução
    @State private var isRunning = false
    
    // Estado para controlar se o timer está configurado
    @State private var isConfigured = false
    
    // Timer para atualizar a contagem regressiva
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Estado para controlar a animação de rotação
    @State private var rotationDegrees: Double = 0
    
    // Opções de tempo pré-definidas (em segundos)
    let timeOptions: [TimeInterval] = [60, 300, 600, 900, 1800, 3600]
    
    // MARK: - Body
    var body: some View {
        VStack {
            // Título da tela
            Text("Timer")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Visualização do timer com animação
            ZStack {
                // Círculo de fundo
                Circle()
                    .stroke(lineWidth: 15)
                    .opacity(0.3)
                    .foregroundColor(.gray)
                    .frame(width: 250, height: 250)
                
                // Círculo de progresso
                Circle()
                    .trim(from: 0, to: isConfigured ? CGFloat(remainingTime / selectedTime) : 1)
                    .stroke(style: StrokeStyle(lineWidth: 15, lineCap: .round))
                    .foregroundColor(timerColor)
                    .rotationEffect(.degrees(-90))
                    .frame(width: 250, height: 250)
                    .animation(.linear(duration: 1), value: remainingTime)
                
                // Ícone de ampulheta com animação de rotação
                Image(systemName: "hourglass")
                    .font(.system(size: 70))
                    .foregroundColor(timerColor)
                    .rotationEffect(.degrees(rotationDegrees))
                    .animation(
                        isRunning ? 
                            Animation.linear(duration: 2).repeatForever(autoreverses: false) : 
                            .default,
                        value: rotationDegrees
                    )
                    .onAppear {
                        // Inicia a animação de rotação se o timer estiver em execução
                        if isRunning {
                            withAnimation {
                                rotationDegrees = 360
                            }
                        }
                    }
                    .onChange(of: isRunning) { oldValue, newValue in
                        // Atualiza a animação quando o estado muda
                        if newValue {
                            withAnimation {
                                rotationDegrees = 360
                            }
                        }
                    }
                
                // Exibição do tempo restante
                VStack {
                    Spacer().frame(height: 100)
                    Text(formattedTime)
                        .font(.system(size: 44, weight: .bold, design: .monospaced))
                        .foregroundColor(timerColor)
                }
            }
            .padding(30)
            
            // Seletor de tempo (visível apenas quando o timer não está configurado)
            if !isConfigured {
                VStack(spacing: 20) {
                    Text("Selecione o tempo:")
                        .font(.headline)
                    
                    // Grade de opções de tempo
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 15) {
                        ForEach(timeOptions, id: \.self) { option in
                            Button(action: {
                                selectedTime = option
                                remainingTime = option
                            }) {
                                Text(formatTimeOption(option))
                                    .padding()
                                    .frame(minWidth: 80)
                                    .background(selectedTime == option ? Color.blue : Color.gray.opacity(0.2))
                                    .foregroundColor(selectedTime == option ? .white : .primary)
                                    .cornerRadius(10)
                            }
                        }
                    }
                    .padding()
                }
            }
            
            // Botões de controle
            HStack(spacing: 30) {
                // Botão de reset
                Button(action: resetTimer) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title)
                        .foregroundColor(.blue)
                        .frame(width: 60, height: 60)
                        .background(Color.blue.opacity(0.2))
                        .clipShape(Circle())
                }
                .disabled(!isConfigured || isRunning)
                
                // Botão de iniciar/pausar
                Button(action: toggleTimer) {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(isRunning ? Color.orange : Color.green)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
                .disabled(remainingTime == 0)
                
                // Botão de confirmar configuração
                Button(action: confirmTimer) {
                    Image(systemName: isConfigured ? "xmark" : "checkmark")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(isConfigured ? Color.red : Color.blue)
                        .clipShape(Circle())
                }
                .disabled(isRunning)
            }
            .padding(.vertical, 30)
            
            // Mensagem de status
            Text(statusMessage)
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding()
            
            Spacer()
        }
        .padding()
        // Receptor do timer para atualizar a contagem regressiva
        .onReceive(timer) { _ in
            updateTimer()
        }
        // Cancela o timer quando a view desaparece
        .onDisappear {
            timer.upstream.connect().cancel()
        }
    }
    
    // MARK: - Propriedades Computadas
    
    // Formata o tempo restante para exibição (minutos:segundos)
    var formattedTime: String {
        let minutes = Int(remainingTime) / 60
        let seconds = Int(remainingTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Determina a cor do timer com base no tempo restante
    var timerColor: Color {
        if !isConfigured {
            return .blue
        }
        
        let percentage = remainingTime / selectedTime
        if percentage > 0.5 {
            return .green
        } else if percentage > 0.25 {
            return .orange
        } else {
            return .red
        }
    }
    
    // Mensagem de status do timer
    var statusMessage: String {
        if !isConfigured {
            return "Configure o timer"
        } else if remainingTime == 0 {
            return "Tempo esgotado!"
        } else if isRunning {
            return "Timer em execução"
        } else {
            return "Timer pausado"
        }
    }
    
    // MARK: - Métodos
    
    // Formata uma opção de tempo para exibição
    func formatTimeOption(_ seconds: TimeInterval) -> String {
        if seconds < 60 {
            return "\(Int(seconds))s"
        } else if seconds < 3600 {
            return "\(Int(seconds / 60))m"
        } else {
            return "\(Int(seconds / 3600))h"
        }
    }
    
    // Atualiza o timer a cada segundo
    func updateTimer() {
        guard isRunning else { return }
        
        if remainingTime > 0 {
            remainingTime -= 1
        } else {
            // Timer chegou a zero
            isRunning = false
            
            // Feedback para o usuário
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
    
    // Inicia ou pausa o timer
    func toggleTimer() {
        isRunning.toggle()
        
        // Se estiver iniciando, atualiza a animação
        if isRunning {
            rotationDegrees = 360
        }
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    // Reinicia o timer
    func resetTimer() {
        remainingTime = selectedTime
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    // Confirma a configuração do timer ou volta para o modo de configuração
    func confirmTimer() {
        isConfigured.toggle()
        
        if !isConfigured {
            // Voltando para o modo de configuração
            isRunning = false
        }
        
        // Feedback tátil
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Preview
#Preview {
    TimerView()
}
