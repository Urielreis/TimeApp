# Tutorial de SwiftUI: Aplicativo de Tempo para Iniciantes

Este tutorial passo a passo ensina como criar um aplicativo de tempo completo usando SwiftUI, mesmo se você for iniciante em programação. O aplicativo possui três funcionalidades principais, cada uma em sua própria aba:

1. **Alarme** - Com animação de pulsação
2. **Cronômetro** - Com animação circular simulando batimentos
3. **Timer** - Com animação de ampulheta girando

## Pré-requisitos

- Um Mac com Xcode instalado (versão 13 ou superior recomendada)
- Conhecimentos básicos de como usar o Xcode

## Estrutura do Projeto

O projeto é organizado da seguinte forma:

- **ContentView.swift** - View principal com TabView para navegação entre as abas
- **AlarmView.swift** - Funcionalidade de alarme com animação pulsante
- **StopwatchView.swift** - Funcionalidade de cronômetro com animação circular
- **TimerView.swift** - Funcionalidade de timer com animação de ampulheta

## Passo a Passo do Desenvolvimento

### Passo 1: Configuração do Projeto

1. Abra o Xcode e crie um novo projeto iOS usando o template "App".
2. Dê o nome "TimeApp" ao seu projeto e selecione SwiftUI como interface.
3. Escolha um local para salvar o projeto e clique em "Create".

### Passo 2: Criação da Estrutura de Navegação

Primeiro, vamos modificar o `ContentView.swift` para criar a estrutura de navegação com TabView:

```swift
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
```

**Explicação:**
- Usamos `TabView` para criar uma navegação com abas na parte inferior da tela
- Cada aba tem um ícone e um texto descritivo
- Usamos `@State` para controlar qual aba está selecionada
- Cada aba carrega uma view diferente: `AlarmView`, `StopwatchView` e `TimerView`

### Passo 3: Criação da View de Alarme

Agora, vamos criar o arquivo `AlarmView.swift` para a funcionalidade de alarme:

```swift
import SwiftUI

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
                .onChange(of: isAlarmActive) { newValue in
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
```

**Explicação:**
- Criamos uma interface para configurar e ativar um alarme
- Implementamos uma animação de pulsação no ícone do alarme quando está ativo
- Usamos `DatePicker` para permitir que o usuário selecione o horário do alarme
- Adicionamos um timer que verifica a cada segundo se o alarme deve disparar

### Passo 4: Criação da View de Cronômetro

Agora, vamos criar o arquivo `StopwatchView.swift` para a funcionalidade de cronômetro:

```swift
import SwiftUI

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
                    .onChange(of: isRunning) { newValue in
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
```

**Explicação:**
- Criamos um cronômetro com precisão de centésimos de segundo
- Implementamos uma animação circular que simula batimentos cardíacos
- Adicionamos funcionalidade para registrar voltas
- Usamos feedback tátil para melhorar a experiência do usuário

### Passo 5: Criação da View de Timer

Por fim, vamos criar o arquivo `TimerView.swift` para a funcionalidade de timer (contagem regressiva):

```swift
import SwiftUI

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
                    .onChange(of: isRunning) { newValue in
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
```

**Explicação:**
- Criamos um timer com contagem regressiva
- Implementamos uma animação de ampulheta girando
- Adicionamos opções pré-definidas de tempo
- Usamos cores diferentes para indicar o progresso do timer

## Conceitos Aprendidos

Neste tutorial, você aprendeu:

1. **Navegação com TabView** - Como criar um aplicativo com múltiplas abas
2. **Gerenciamento de Estado** - Uso de `@State` para controlar o estado da interface
3. **Animações em SwiftUI** - Diferentes tipos de animações (pulsação, rotação, escala)
4. **Timers** - Como usar timers para atualizar a interface em intervalos regulares
5. **Formatação de Dados** - Como formatar datas e números para exibição
6. **Feedback Tátil** - Como fornecer feedback tátil para melhorar a experiência do usuário
7. **Componentes de Interface** - Uso de botões, pickers, listas e outros componentes

## Próximos Passos

Agora que você concluiu este tutorial, aqui estão algumas ideias para expandir o aplicativo:

1. Adicionar sons para o alarme e o timer
2. Implementar persistência de dados para salvar alarmes configurados
3. Adicionar notificações para o alarme funcionar mesmo com o aplicativo fechado
4. Personalizar a aparência com temas claros/escuros
5. Adicionar mais opções de personalização para cada funcionalidade

## Conclusão

Parabéns! Você criou um aplicativo completo de tempo com três funcionalidades diferentes e animações personalizadas usando SwiftUI. Este projeto demonstra como é possível criar