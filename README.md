# IH-Factory — Portal B2B de Pedidos

Aplicativo iPhone-first para gestão de pedidos B2B entre a fábrica Fintih e seus clientes empresariais.

---

## 🔧 Setup do Projeto Xcode

### 1. Criar projeto Firebase
1. Acesse [console.firebase.google.com](https://console.firebase.google.com)
2. Crie um projeto chamado `ih-factory`
3. Adicione um app iOS com Bundle ID: `com.fintih.ihfactory`
4. Baixe o `GoogleService-Info.plist`
5. **Substitua** o arquivo placeholder em `IHFactory/App/GoogleService-Info.plist`

### 2. Ativar serviços Firebase
No console Firebase, ative:
- ✅ Authentication → Email/Password
- ✅ Firestore Database (modo de produção)
- ✅ Storage
- ✅ Functions (requer plano Blaze para envio de e-mails)

### 3. Abrir no Xcode
```bash
open IHFactory.xcodeproj
```

### 4. Adicionar Firebase via Swift Package Manager
No Xcode:
1. `File` → `Add Package Dependencies...`
2. URL: `https://github.com/firebase/firebase-ios-sdk`
3. Selecione a versão mais recente
4. Marque os products:
   - `FirebaseAuth`
   - `FirebaseFirestore`
   - `FirebaseStorage`
   - `FirebaseFirestoreSwift`

### 5. Seed dos dados de demonstração
```bash
cd firestore
npm install
node seed.js
```

### 6. Cloud Functions (opcional para e-mails)
```bash
cd functions
npm install
firebase deploy --only functions
```

---

## 👤 Usuários de Teste

| Perfil       | E-mail                     | Senha  |
|--------------|----------------------------|--------|
| Admin        | admin@ihfactory.com        | Admin@123 |
| Operador     | operador@ihfactory.com     | Op@123456 |
| Cliente 1    | carlos@horizonte.com       | Cliente@123 |
| Cliente 2    | ana@progresso.com          | Cliente@123 |
| Cliente 3    | roberto@delta.com          | Cliente@123 |
| Cliente 4    | marcos@steeltech.com       | Cliente@123 |

---

## 📁 Estrutura do Projeto

```
IHFactory/
├── App/                    ← Entry point + configuração Firebase
├── Models/                 ← Structs de dados (Codable + Firestore)
├── Services/               ← Auth, Firestore, Storage
├── Repositories/           ← Acesso a dados por entidade
├── ViewModels/             ← Lógica de negócio (ObservableObject)
├── Views/
│   ├── Auth/               ← Login, Recuperar senha, Trocar senha
│   ├── Client/             ← Dashboard, Catálogo, Carrinho, Pedidos
│   └── Admin/              ← Painel admin completo
├── Components/             ← Componentes reutilizáveis
└── Helpers/                ← BRL, AppColors, MockData
functions/                  ← Cloud Functions Node.js (e-mails)
firestore/                  ← Seed de dados + regras de segurança
```

---

## 🚀 Tecnologias

- **Swift** 5.9+ / **SwiftUI**
- **Firebase Auth** — autenticação segura
- **Cloud Firestore** — banco de dados em tempo real
- **Firebase Storage** — imagens e arquivos
- **Cloud Functions** — e-mails transacionais (Node.js)
- **SendGrid** — serviço de envio de e-mail

---

## 📱 Telas Implementadas

### Cliente
1. Splash Screen
2. Login
3. Recuperar Senha
4. Trocar Senha (primeiro acesso)
5. Dashboard do Cliente
6. Catálogo de Produtos
7. Detalhe do Produto (com viewer 3D)
8. Carrinho
9. Finalização do Pedido
10. Lista de Pedidos
11. Detalhe do Pedido (timeline visual)
12. Perfil

### Admin / Operador
13. Dashboard Administrativo
14. Lista de Clientes
15. Detalhe / Edição de Cliente
16. Lista de Produtos
17. Cadastro / Edição de Produto
18. Matriz Produto × Cliente
19. Condições de Pagamento
20. Lista de Pedidos (geral)
21. Detalhe Administrativo do Pedido
22. Lançamento Financeiro Manual
23. Relatórios
24. Gestão de Usuários e Permissões
25. Configurações do Sistema
