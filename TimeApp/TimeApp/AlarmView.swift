//
//  AlarmView.swift
//  TimeApp
//
//

import SwiftUI
import UIKit

// MARK: - AlarmView
// Esta é a view responsável pela funcionalidade de alarme
struct AlarmView: View {
    // MARK: - Propriedades
    // Estado para armazenar o horário selecionado para o alarme
    @State private var alarmTime = Date()
    
    // Estado para controlar se o alarme está ativo
    @State private var isAlarmActive = false
    
    // Estado para controlar a animação de pulsação
    @State private var isPulsing = false
    
    // Timer para verificar se o alarme deve tocar
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 30) {
            // Título da tela
            Text("Alarme")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Ícone de alarme com animação de pulsação
            Image(systemName: "alarm.fill")
                .font(.system(size: 100))
                .foregroundColor(isAlarmActive ? .red : .blue)
                .scaleEffect(isPulsing ? 1.2 : 1.0)
                .animation(
                    isAlarmActive ? 
                        Animation.easeInOut(duration: 0.5).repeatForever(autoreverses: true) : 
                        .default,
                    value: isPulsing
                )
                .onAppear {
                    // Inicia a animação de pulsação se o alarme estiver ativo
                    if isAlarmActive {
                        isPulsing = true
                    }
                }
                .onChange(of: isAlarmActive) { oldValue, newValue in
                    // Atualiza o estado de pulsação quando o alarme é ativado/desativado
                    isPulsing = newValue
                }
            
            // Seletor de horário para o alarme
            DatePicker(
                "Selecione o horário:",
                selection: $alarmTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(WheelDatePickerStyle())
            .labelsHidden()
            .padding()
            
            // Botão para ativar/desativar o alarme
            Button(action: {
                // Alterna o estado do alarme
                isAlarmActive.toggle()
                
                // Feedback visual para o usuário
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }) {
                Text(isAlarmActive ? "Desativar Alarme" : "Ativar Alarme")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 200, height: 50)
                    .background(isAlarmActive ? Color.red : Color.blue)
                    .cornerRadius(10)
            }
            
            // Status do alarme
            Text(isAlarmActive ? "Alarme ativado para \(formattedTime)" : "Alarme desativado")
                .font(.subheadline)
                .foregroundColor(isAlarmActive ? .green : .gray)
                .padding()
            
            Spacer()
        }
        .padding()
        // Receptor do timer para verificar se o alarme deve tocar
        .onReceive(timer) { _ in
            checkAlarm()
        }
        // Cancela o timer quando a view desaparece
        .onDisappear {
            timer.upstream.connect().cancel()
        }
    }
    
    // MARK: - Métodos
    
    // Formata a hora do alarme para exibição
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: alarmTime)
    }
    
    // Verifica se o alarme deve tocar
    func checkAlarm() {
        guard isAlarmActive else { return }
        
        let calendar = Calendar.current
        let now = Date()
        
        // Compara apenas hora e minuto
        let alarmComponents = calendar.dateComponents([.hour, .minute], from: alarmTime)
        let currentComponents = calendar.dateComponents([.hour, .minute], from: now)
        
        if alarmComponents.hour == currentComponents.hour && 
           alarmComponents.minute == currentComponents.minute {
            // Aqui você poderia adicionar um som de alarme
            // Para simplicidade, apenas mantemos a animação visual
            isPulsing = true
        }
    }
}

// MARK: - Preview
#Preview {
    AlarmView()
}
