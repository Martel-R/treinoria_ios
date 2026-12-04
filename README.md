# 🏋️‍♂️ TreinorIA PRO — Aplicativo Nativo iOS (SwiftUI)

Aplicativo oficial **TreinorIA PRO para iOS (iPhone & iPad)** desenvolvido em **Swift 5.9+ & SwiftUI (iOS 16+)**, integrado em tempo real com o ecossistema **TreinorIA (`https://treinoria.raevan.com.br`)** e banco de dados dedicado **`gym.users` / `gym.*`** no Supabase (`https://api-supabase.martel.page`).

---

## ✨ Principais Recursos

1. **Autenticação Nativa na Tabela `gym.users` (`SupabaseService.swift` & `SessionManager.swift`)**
   - Login, cadastro e renovação de sessão via RPCs dedicadas do schema `gym` (`authenticate_gym_user`, `register_gym_user`, `get_gym_user_by_id`) com JWT HS256 assinado pelo banco — **sem dependência do Supabase Auth**.
   - Desbloqueio biométrico rápido via **Face ID / Touch ID (`LocalAuthentication`)**.

2. **Painel do Atleta & CrossFit (`DashboardView.swift`)**
   - Card do **Treino do Dia / WOD**, alternador rápido entre fichas de periodização, rastreador de **Hábitos Diários** (Hidratação em ml + Creatina 5g) e visualização das **Aulas Coletivas & CrossFit WODs** da academia vinculada.

3. **Treino Ativo & Coach IA (`ActiveWorkoutView.swift`)**
   - Cronômetro de treino ativo, **Timer de Descanso automático** ao concluir cada série, **Metrônomo de Cadência Biomecânica (`3-1-1`, `4-1-1`, `2-0-2`)**, ajuste rápido de carga (`kg`) e repetições, e dicas em tempo real do **Coach IA (`/api/ai/coach`)**.

4. **Nutrição IA & Bioimpedância (`NutritionEvolutionView.swift`)**
   - Diário de refeições e macronutrientes (Calorias, Proteínas, Carboidratos e Gorduras) com avaliação nutricional pelo Coach IA e registro de medidas corporais/bioimpedância.

5. **Desempenho & Studio Personal Trainer (`PerformanceAndTrainerView.swift`)**
   - Histórico completo de sessões concluídas, tonelagem acumulada e **Carteira de Alunos (`trainer_students_roster`)** para contas de Personal Trainer / Coach CREF.

---

## 🛠️ Como Compilar Localmente (macOS + Xcode 15.4+)

```bash
# 1. Instalar XcodeGen (caso ainda não tenha)
brew install xcodegen

# 2. Gerar o projeto TreinorIA.xcodeproj a partir do project.yml
xcodegen generate

# 3. Abrir no Xcode
open TreinorIA.xcodeproj
```

---

## 🚀 Pipeline CI/CD Oficial (GitHub Actions • `macos-14`)

A cada push na branch `main`, o workflow `.github/workflows/build-ios.yml`:
1. Gera o projeto Xcode (`TreinorIA.xcodeproj`) com `xcodegen`,
2. Compila o aplicativo nativo para **iOS Device (`generic/platform=iOS`)** via `xcodebuild`,
3. Empacota o arquivo **`TreinorIA-iOS.ipa`** e o manifesto `version.json`,
4. Publica automaticamente na Release **`latest-ios`** do GitHub.
