import SwiftUI
import Charts

// MARK: - Admin Tab View

struct AdminTabView: View {
    var body: some View {
        TabView {
            AdminDashboard()
                .tabItem { Label("Painel", systemImage: "chart.bar.fill") }
            AdminClientList()
                .tabItem { Label("Clientes", systemImage: "person.2.fill") }
            AdminProductList()
                .tabItem { Label("Produtos", systemImage: "shippingbox.fill") }
            AdminOrderList()
                .tabItem { Label("Pedidos", systemImage: "list.clipboard.fill") }
            AdminMoreView()
                .tabItem { Label("Mais", systemImage: "ellipsis.circle.fill") }
        }
        .tint(AppColors.accent)
    }
}

// MARK: - Operator Tab View

struct OperatorTabView: View {
    var body: some View {
        TabView {
            OperatorDashboard()
                .tabItem { Label("Painel", systemImage: "chart.bar.fill") }
            AdminOrderList()
                .tabItem { Label("Pedidos", systemImage: "list.clipboard.fill") }
            AdminClientList()
                .tabItem { Label("Clientes", systemImage: "person.2.fill") }
            ClientProfileView()
                .tabItem { Label("Perfil", systemImage: "person.fill") }
        }
        .tint(AppColors.accent)
    }
}

// MARK: - Admin Dashboard

struct AdminDashboard: View {
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedPeriod = 30

    var openOrders: [Order]     { dataService.orders.filter { $0.orderStatus != .finished && $0.orderStatus != .cancelled } }
    var inProduction: [Order]   { dataService.orders.filter { $0.orderStatus == .inProduction } }
    var awaitingEntry: [Order]  { dataService.orders.filter { $0.orderStatus == .awaitingEntryPayment } }
    var readyToDeliver: [Order] { dataService.orders.filter { $0.orderStatus == .readyForDelivery } }
    var pendingFinancial: [Order] { dataService.orders.filter {
        $0.financialStatus == .awaitingEntry || $0.financialStatus == .balancePending || $0.financialStatus == .overdue
    }}
    var totalRevenue: Double    { dataService.orders.filter { $0.orderStatus == .finished || $0.orderStatus == .delivered }.reduce(0) { $0 + $1.total } }
    var expectedRevenue: Double { dataService.orders.filter { $0.orderStatus != .cancelled }.reduce(0) { $0 + $1.total } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    // Greeting
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Painel Administrativo")
                                .font(.title2.bold()).foregroundStyle(AppColors.primary)
                            Text("Olá, \(authVM.currentUser?.fullName.components(separatedBy: " ").first ?? "")")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        // Quick alert badge
                        if !pendingFinancial.isEmpty {
                            Label("\(pendingFinancial.count)", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption.bold()).foregroundStyle(.white)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(.red).clipShape(Capsule())
                        }
                    }

                    // KPI Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SummaryCard(title: "Clientes Ativos",    value: "\(dataService.companies.filter { $0.status == .active }.count)",
                                    icon: "person.2.fill",            color: AppColors.accent)
                        SummaryCard(title: "Produtos Ativos",    value: "\(dataService.products.filter { $0.isActive }.count)",
                                    icon: "shippingbox.fill",          color: .purple)
                        SummaryCard(title: "Em Aberto",          value: "\(openOrders.count)",
                                    icon: "clock.fill",               color: .orange)
                        SummaryCard(title: "Em Produção",        value: "\(inProduction.count)",
                                    icon: "hammer.fill",              color: .indigo)
                        SummaryCard(title: "Aguardando Entrada", value: "\(awaitingEntry.count)",
                                    icon: "exclamationmark.circle.fill", color: .red)
                        SummaryCard(title: "Pend. Financeira",   value: "\(pendingFinancial.count)",
                                    icon: "banknote.fill",            color: Color(red: 0.7, green: 0.2, blue: 0.1))
                    }

                    // Revenue cards
                    VStack(spacing: 12) {
                        SectionHeader(title: "Financeiro")
                        HStack(spacing: 12) {
                            RevenueMiniCard(label: "Faturamento Previsto",  value: expectedRevenue, color: AppColors.accent)
                            RevenueMiniCard(label: "Receita Confirmada",     value: totalRevenue,    color: AppColors.secondaryAccent)
                        }
                    }

                    // Quick actions
                    VStack(spacing: 10) {
                        SectionHeader(title: "Ações Rápidas")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            NavigationLink { AdminClientFormView(company: nil) } label: {
                                QuickActionTile(label: "Novo Cliente",   icon: "person.badge.plus",     color: AppColors.accent)
                            }
                            NavigationLink { AdminProductFormView(product: nil) } label: {
                                QuickActionTile(label: "Novo Produto",   icon: "plus.app.fill",         color: .purple)
                            }
                            NavigationLink { AdminOrderList() } label: {
                                QuickActionTile(label: "Ver Pedidos",    icon: "list.clipboard.fill",   color: .indigo)
                            }
                            NavigationLink { ReportsView() } label: {
                                QuickActionTile(label: "Relatórios",     icon: "chart.bar.doc.horizontal", color: .orange)
                            }
                        }
                    }

                    // Recent orders
                    SectionHeader(title: "Pedidos Recentes", action: "Ver todos") {}
                    ForEach(dataService.orders.prefix(5)) { order in
                        NavigationLink { AdminOrderDetailView(orderId: order.id) } label: {
                            OrderRowCard(order: order)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct RevenueMiniCard: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(BRL.format(value)).font(.headline).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct QuickActionTile: View {
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.title3).foregroundStyle(color)
            Text(label).font(.caption.bold()).foregroundStyle(AppColors.primary)
            Spacer()
        }
        .padding(14)
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Operator Dashboard

struct OperatorDashboard: View {
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel

    var openOrders: Int    { dataService.orders.filter { $0.orderStatus != .finished && $0.orderStatus != .cancelled }.count }
    var inProduction: Int  { dataService.orders.filter { $0.orderStatus == .inProduction }.count }
    var awaitingEntry: Int { dataService.orders.filter { $0.orderStatus == .awaitingEntryPayment }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Painel do Operador")
                        .font(.title2.bold()).foregroundStyle(AppColors.primary)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SummaryCard(title: "Em Aberto",          value: "\(openOrders)",    icon: "clock.fill",    color: .orange)
                        SummaryCard(title: "Em Produção",        value: "\(inProduction)",  icon: "hammer.fill",   color: .indigo)
                        SummaryCard(title: "Aguardando Entrada", value: "\(awaitingEntry)", icon: "exclamationmark.circle.fill", color: .red)
                        SummaryCard(title: "Total Pedidos",      value: "\(dataService.orders.count)", icon: "list.clipboard.fill", color: AppColors.accent)
                    }

                    SectionHeader(title: "Pedidos Recentes")
                    ForEach(dataService.orders.prefix(5)) { order in
                        NavigationLink { AdminOrderDetailView(orderId: order.id) } label: {
                            OrderRowCard(order: order)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Dashboard")
        }
    }
}

// MARK: - Admin Client List

struct AdminClientList: View {
    @EnvironmentObject var dataService: DataService
    @State private var searchText = ""
    @State private var showNewClient = false

    var filtered: [ClientCompany] {
        if searchText.isEmpty { return dataService.companies }
        return dataService.companies.filter {
            $0.tradeName.localizedCaseInsensitiveContains(searchText) ||
            $0.cnpj.contains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    if filtered.isEmpty {
                        EmptyStateView(icon: "person.2", title: "Sem clientes", subtitle: "Nenhum cliente encontrado.")
                    } else {
                        ForEach(filtered) { company in
                            NavigationLink { AdminClientDetailView(company: company) } label: {
                                ClientRowCard(company: company)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Clientes")
            .searchable(text: $searchText, prompt: "Buscar por nome ou CNPJ...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewClient = true } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showNewClient) { AdminClientFormView(company: nil) }
        }
    }
}

struct ClientRowCard: View {
    let company: ClientCompany

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(company.tradeName).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                Spacer()
                StatusBadge(text: company.status.rawValue, color: company.status.color)
            }
            Text(company.corporateName).font(.caption).foregroundStyle(.secondary)
            HStack {
                Label(company.cnpj, systemImage: "doc.text").font(.caption2).foregroundStyle(.tertiary)
                Spacer()
                Label("\(company.allowedProductIds.count) produtos", systemImage: "shippingbox")
                    .font(.caption2).foregroundStyle(AppColors.accent)
            }
            HStack {
                Label(company.contactName, systemImage: "person").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Label(company.phone, systemImage: "phone").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
}

// MARK: - Admin Client Detail

struct AdminClientDetailView: View {
    let company: ClientCompany
    @EnvironmentObject var dataService: DataService
    @State private var showEdit   = false
    @State private var showMatrix = false

    var orders: [Order] { dataService.ordersForCompany(company.id) }
    var totalRevenue: Double { orders.filter { $0.orderStatus == .finished || $0.orderStatus == .delivered }.reduce(0) { $0 + $1.total } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Header
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        StatusBadge(text: company.status.rawValue, color: company.status.color)
                        StatusBadge(text: company.segment, color: AppColors.accent)
                    }
                    Text(company.tradeName).font(.title2.bold()).foregroundStyle(AppColors.primary)
                    Text(company.corporateName).font(.subheadline).foregroundStyle(.secondary)
                    Text("CNPJ: \(company.cnpj)").font(.caption).foregroundStyle(.tertiary)
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Stats
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    SummaryCard(title: "Pedidos",   value: "\(orders.count)",        icon: "list.clipboard.fill", color: AppColors.accent)
                    SummaryCard(title: "Faturado",  value: BRL.format(totalRevenue), icon: "banknote.fill",       color: .green)
                    SummaryCard(title: "Produtos",  value: "\(company.allowedProductIds.count)", icon: "shippingbox.fill", color: .purple)
                    SummaryCard(title: "Desconto",  value: "\(company.discountPercentage)%",    icon: "percent",          color: .orange)
                }

                // Contact info
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Contato")
                    InfoRow(label: "Responsável", value: company.contactName)
                    InfoRow(label: "E-mail",      value: company.contactEmail)
                    InfoRow(label: "Telefone",    value: company.phone)
                    InfoRow(label: "Endereço",    value: company.address.formatted)
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Commercial info
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Comercial")
                    if let rule = dataService.paymentRule(for: company.paymentRuleId) {
                        InfoRow(label: "Condição Padrão", value: rule.name)
                    }
                    if let limit = company.creditLimit {
                        InfoRow(label: "Limite de Crédito", value: BRL.format(limit))
                    }
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                if !company.internalNotes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionHeader(title: "Notas Internas")
                        Text(company.internalNotes).font(.subheadline).foregroundStyle(AppColors.primary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                // Actions
                VStack(spacing: 10) {
                    PrimaryButton(title: "Editar Cadastro", icon: "pencil", color: AppColors.accent) {
                        showEdit = true
                    }
                    PrimaryButton(title: "Matriz Produto × Cliente", icon: "tablecells.fill", color: .purple) {
                        showMatrix = true
                    }
                }

                // Orders
                if !orders.isEmpty {
                    SectionHeader(title: "Pedidos do Cliente")
                    ForEach(orders.prefix(5)) { order in
                        NavigationLink { AdminOrderDetailView(orderId: order.id) } label: {
                            OrderRowCard(order: order)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .background(AppColors.background)
        .navigationTitle(company.tradeName)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEdit) { AdminClientFormView(company: company) }
        .sheet(isPresented: $showMatrix) { MatrixProductClientView(company: company) }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .top) {
            Text(label).font(.caption).foregroundStyle(.secondary).frame(width: 110, alignment: .leading)
            Text(value).font(.caption).foregroundStyle(AppColors.primary)
            Spacer()
        }
    }
}

// MARK: - Admin Client Form (New / Edit)

struct AdminClientFormView: View {
    let company: ClientCompany?
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    @State private var tradeName      = ""
    @State private var corporateName  = ""
    @State private var cnpj           = ""
    @State private var segment        = ""
    @State private var contactName    = ""
    @State private var contactEmail   = ""
    @State private var phone          = ""
    @State private var city           = ""
    @State private var state          = ""
    @State private var selectedRuleId = ""
    @State private var discount       = 0.0
    @State private var internalNotes  = ""
    @State private var isSaving       = false

    var isEditing: Bool { company != nil }
    var title:     String { isEditing ? "Editar Cliente" : "Novo Cliente" }

    var body: some View {
        NavigationStack {
            Form {
                Section("Identificação") {
                    TextField("Nome Fantasia *", text: $tradeName)
                    TextField("Razão Social *",  text: $corporateName)
                    TextField("CNPJ *",          text: $cnpj)
                        .keyboardType(.numberPad)
                    TextField("Segmento",        text: $segment)
                }

                Section("Contato") {
                    TextField("Nome do Responsável",  text: $contactName)
                    TextField("E-mail",               text: $contactEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Telefone / WhatsApp",  text: $phone)
                        .keyboardType(.phonePad)
                }

                Section("Localização") {
                    TextField("Cidade", text: $city)
                    TextField("Estado (UF)", text: $state)
                }

                Section("Comercial") {
                    Picker("Condição de Pagamento", selection: $selectedRuleId) {
                        ForEach(dataService.paymentRules) { rule in
                            Text(rule.name).tag(rule.id)
                        }
                    }
                    HStack {
                        Text("Desconto geral (\(Int(discount))%)")
                        Slider(value: $discount, in: 0...30, step: 0.5)
                    }
                }

                Section("Notas Internas") {
                    TextField("Observações", text: $internalNotes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading)  { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await save() }
                    } label: {
                        if isSaving { ProgressView() }
                        else { Text("Salvar").bold() }
                    }
                    .disabled(tradeName.isEmpty || cnpj.isEmpty || isSaving)
                }
            }
            .onAppear { prefill() }
        }
    }

    func prefill() {
        if let co = company {
            tradeName = co.tradeName; corporateName = co.corporateName
            cnpj = co.cnpj; segment = co.segment; contactName = co.contactName
            contactEmail = co.contactEmail; phone = co.phone
            city = co.address.city; state = co.address.state
            selectedRuleId = co.paymentRuleId; discount = co.discountPercentage
            internalNotes = co.internalNotes
        } else {
            selectedRuleId = dataService.paymentRules.first?.id ?? ""
        }
    }

    func save() async {
        isSaving = true
        let clientCompany = ClientCompany(
            id:               company?.id ?? UUID().uuidString,
            corporateName:    corporateName, tradeName: tradeName, cnpj: cnpj,
            stateRegistration: company?.stateRegistration ?? "", segment: segment,
            contactName: contactName, contactEmail: contactEmail, phone: phone,
            address: Address(street: "", number: "", complement: "",
                             neighborhood: "", city: city, state: state, zipCode: ""),
            status: company?.status ?? .active,
            allowedProductIds: company?.allowedProductIds ?? [],
            allowedCategoryIds: company?.allowedCategoryIds ?? [],
            paymentRuleId: selectedRuleId, creditLimit: company?.creditLimit,
            internalNotes: internalNotes, discountPercentage: discount,
            createdAt: company?.createdAt ?? Date(), updatedAt: Date(),
            createdByUserId: authVM.currentUser?.id ?? ""
        )
        if let idx = dataService.companies.firstIndex(where: { $0.id == clientCompany.id }) {
            dataService.companies[idx] = clientCompany
        } else {
            dataService.companies.append(clientCompany)
        }
        try? await FirestoreService.shared.set(
            collection: FirestoreCollection.companies,
            id: clientCompany.id,
            data: clientCompany.toDict()
        )
        isSaving = false
        dismiss()
    }
}

// MARK: - Matrix Product × Client

struct MatrixProductClientView: View {
    let company: ClientCompany
    @EnvironmentObject var dataService: DataService
    @Environment(\.dismiss) var dismiss
    @State private var allowedIds: Set<String> = []
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(dataService.categories.filter { $0.isActive }) { category in
                    Section(category.name) {
                        ForEach(dataService.products.filter { $0.categoryId == category.id && $0.isActive }) { product in
                            HStack {
                                Image(systemName: product.effectiveImageName)
                                    .foregroundStyle(AppColors.accent)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(product.name).font(.subheadline)
                                    Text(product.code).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: allowedIds.contains(product.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(allowedIds.contains(product.id) ? AppColors.accent : .secondary)
                                    .font(.title3)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if allowedIds.contains(product.id) {
                                    allowedIds.remove(product.id)
                                } else {
                                    allowedIds.insert(product.id)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Produtos de \(company.tradeName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Fechar") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Salvar") {
                        Task { await save() }
                    }
                    .bold().disabled(isSaving)
                }
            }
            .onAppear { allowedIds = Set(company.allowedProductIds) }
        }
    }

    func save() async {
        isSaving = true
        if let idx = dataService.companies.firstIndex(where: { $0.id == company.id }) {
            dataService.companies[idx].allowedProductIds = Array(allowedIds)
            try? await FirestoreService.shared.update(
                collection: FirestoreCollection.companies,
                id: company.id,
                data: ["allowedProductIds": Array(allowedIds)]
            )
        }
        isSaving = false
        dismiss()
    }
}

// MARK: - Admin Product List

struct AdminProductList: View {
    @EnvironmentObject var dataService: DataService
    @State private var searchText   = ""
    @State private var showNewProduct = false

    var filtered: [Product] {
        if searchText.isEmpty { return dataService.products }
        return dataService.products.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.code.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filtered) { product in
                        NavigationLink { AdminProductFormView(product: product) } label: {
                            AdminProductRowCard(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Produtos")
            .searchable(text: $searchText, prompt: "Buscar...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewProduct = true } label: {
                        Image(systemName: "plus.app.fill")
                    }
                }
            }
            .sheet(isPresented: $showNewProduct) { AdminProductFormView(product: nil) }
        }
    }
}

struct AdminProductRowCard: View {
    let product: Product
    @EnvironmentObject var dataService: DataService

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: product.effectiveImageName)
                .font(.title2).foregroundStyle(AppColors.accent)
                .frame(width: 52, height: 52)
                .background(AppColors.accent.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                Text(product.code).font(.caption).foregroundStyle(.secondary)
                Text(dataService.categoryName(for: product.categoryId)).font(.caption2).foregroundStyle(.tertiary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(BRL.format(product.basePrice)).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                StatusBadge(text: product.isActive ? "Ativo" : "Inativo",
                            color: product.isActive ? .green : .gray)
            }
        }
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Admin Product Form

struct AdminProductFormView: View {
    let product: Product?
    @EnvironmentObject var dataService: DataService
    @Environment(\.dismiss) var dismiss

    @State private var code             = ""
    @State private var name             = ""
    @State private var shortDescription = ""
    @State private var technicalDesc    = ""
    @State private var categoryId       = ""
    @State private var unit             = "un"
    @State private var basePrice        = ""
    @State private var minimumQty       = "1"
    @State private var leadDays         = "30"
    @State private var isActive         = true
    @State private var stockStatus      = StockStatus.madeToOrder
    @State private var isSaving         = false

    var units = ["un", "kg", "m", "m²", "m³", "barra 6m", "chapa", "bobina", "par", "cx", "rolo"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Identificação") {
                    TextField("Código *", text: $code)
                    TextField("Nome *",   text: $name)
                    Picker("Categoria",  selection: $categoryId) {
                        ForEach(dataService.categories) { cat in
                            Text(cat.name).tag(cat.id)
                        }
                    }
                }
                Section("Descrição") {
                    TextField("Descrição curta",      text: $shortDescription, axis: .vertical).lineLimit(2...4)
                    TextField("Descrição técnica",    text: $technicalDesc,    axis: .vertical).lineLimit(2...6)
                }
                Section("Comercial") {
                    TextField("Preço base (R$)", text: $basePrice).keyboardType(.decimalPad)
                    Picker("Unidade de venda", selection: $unit) {
                        ForEach(units, id: \.self) { Text($0).tag($0) }
                    }
                    TextField("Quantidade mínima",    text: $minimumQty).keyboardType(.numberPad)
                    TextField("Prazo fabricação (dias)", text: $leadDays).keyboardType(.numberPad)
                }
                Section("Status") {
                    Toggle("Produto ativo", isOn: $isActive)
                    Picker("Disponibilidade", selection: $stockStatus) {
                        ForEach(StockStatus.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                }
            }
            .navigationTitle(product == nil ? "Novo Produto" : "Editar Produto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading)  { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { Task { await save() } } label: {
                        if isSaving { ProgressView() } else { Text("Salvar").bold() }
                    }
                    .disabled(name.isEmpty || code.isEmpty || isSaving)
                }
            }
            .onAppear {
                if let p = product {
                    code = p.code; name = p.name; shortDescription = p.shortDescription
                    technicalDesc = p.technicalDescription; categoryId = p.categoryId
                    unit = p.unit; basePrice = String(p.basePrice)
                    minimumQty = String(p.minimumQuantity); leadDays = String(p.manufacturingLeadDays)
                    isActive = p.isActive; stockStatus = p.stockStatus
                } else {
                    categoryId = dataService.categories.first?.id ?? ""
                }
            }
        }
    }

    func save() async {
        isSaving = true
        let p = Product(
            id: product?.id ?? UUID().uuidString,
            code: code, name: name, shortDescription: shortDescription,
            technicalDescription: technicalDesc, categoryId: categoryId,
            segment: "", unit: unit,
            basePrice: Double(basePrice.replacingOccurrences(of: ",", with: ".")) ?? 0,
            minimumQuantity: Int(minimumQty) ?? 1,
            saleMultiple: 1,
            manufacturingLeadDays: Int(leadDays) ?? 30,
            imageName: product?.imageName ?? "shippingbox.fill",
            imageURL: product?.imageURL,
            isActive: isActive, stockStatus: stockStatus,
            commercialNotes: "",
            createdAt: product?.createdAt ?? Date(), updatedAt: Date()
        )
        if let idx = dataService.products.firstIndex(where: { $0.id == p.id }) {
            dataService.products[idx] = p
        } else {
            dataService.products.append(p)
        }
        try? await FirestoreService.shared.set(collection: FirestoreCollection.products, id: p.id, data: p.toDict())
        isSaving = false
        dismiss()
    }
}

// MARK: - Admin Order List

struct AdminOrderList: View {
    @EnvironmentObject var dataService: DataService
    @State private var filterStatus: OrderStatus? = nil
    @State private var searchText = ""

    var filtered: [Order] {
        var list = dataService.orders
        if let f = filterStatus { list = list.filter { $0.orderStatus == f } }
        if !searchText.isEmpty {
            list = list.filter {
                $0.orderNumber.localizedCaseInsensitiveContains(searchText) ||
                dataService.companyName(for: $0.companyId).localizedCaseInsensitiveContains(searchText)
            }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "Todos", isSelected: filterStatus == nil) { filterStatus = nil }
                        ForEach([OrderStatus.sent, .received, .awaitingEntryPayment, .inProduction,
                                 .readyForDelivery, .delivered, .cancelled], id: \.self) { s in
                            FilterChip(title: s.rawValue, isSelected: filterStatus == s) {
                                filterStatus = filterStatus == s ? nil : s
                            }
                        }
                    }
                    .padding(.horizontal).padding(.vertical, 8)
                }
                .background(AppColors.cardBg)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filtered) { order in
                            NavigationLink { AdminOrderDetailView(orderId: order.id) } label: {
                                OrderRowCard(order: order)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .background(AppColors.background)
            .navigationTitle("Pedidos (\(filtered.count))")
            .searchable(text: $searchText, prompt: "Nº pedido ou cliente...")
        }
    }
}

// MARK: - Admin Order Detail

struct AdminOrderDetailView: View {
    let orderId: String
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedOrderStatus:    OrderStatus    = .sent
    @State private var selectedFinancialStatus: FinancialStatus = .awaitingEntry
    @State private var showPaymentSheet     = false
    @State private var showEtaPicker        = false
    @State private var estimatedDate        = Date()
    @State private var internalNoteText     = ""
    @State private var isUpdating           = false

    var order: Order? { dataService.orders.first { $0.id == orderId } }

    var body: some View {
        ScrollView {
            if let order = order {
                VStack(alignment: .leading, spacing: 20) {

                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: order.orderStatus.icon)
                                    .foregroundStyle(order.orderStatus.color)
                                Text(order.orderNumber).font(.title3.bold()).foregroundStyle(AppColors.primary)
                            }
                            Spacer()
                            StatusBadge(text: order.orderStatus.rawValue, color: order.orderStatus.color)
                        }
                        NavigationLink { AdminClientDetailView(company: dataService.companies.first { $0.id == order.companyId } ?? ClientCompany(id:"",corporateName:"",tradeName: dataService.companyName(for: order.companyId),cnpj:"",stateRegistration:"",segment:"",contactName:"",contactEmail:"",phone:"",address:Address(street:"",number:"",complement:"",neighborhood:"",city:"",state:"",zipCode:""),status:.active,allowedProductIds:[],allowedCategoryIds:[],paymentRuleId:"",creditLimit:nil,internalNotes:"",discountPercentage:0,createdAt:Date(),updatedAt:Date(),createdByUserId:"")) } label: {
                            Text(dataService.companyName(for: order.companyId))
                                .font(.subheadline).foregroundStyle(AppColors.accent)
                        }
                        Text(order.createdAt.brFormattedLong)
                            .font(.caption).foregroundStyle(.tertiary)
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Items & Totals
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Itens")
                        ForEach(order.items) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.productName).font(.subheadline).foregroundStyle(AppColors.primary)
                                    Text("\(item.quantity) × \(BRL.format(item.unitPrice))").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(BRL.format(item.totalPrice)).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                            }
                            Divider()
                        }
                        HStack {
                            Text("Total").font(.headline).foregroundStyle(AppColors.primary)
                            Spacer()
                            Text(BRL.format(order.total)).font(.headline).foregroundStyle(AppColors.accent)
                        }
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Financial
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Financeiro")
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Condição").font(.caption).foregroundStyle(.secondary)
                                Text(order.paymentRuleName).font(.subheadline).foregroundStyle(AppColors.primary)
                            }
                            Spacer()
                            StatusBadge(text: order.financialStatus.rawValue, color: order.financialStatus.color)
                        }
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Pago").font(.caption).foregroundStyle(.secondary)
                                Text(BRL.format(order.totalPaid)).font(.subheadline.bold()).foregroundStyle(.green)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Saldo").font(.caption).foregroundStyle(.secondary)
                                Text(BRL.format(order.remainingBalance))
                                    .font(.subheadline.bold())
                                    .foregroundStyle(order.remainingBalance > 0 ? .orange : .green)
                            }
                        }

                        if !order.payments.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Pagamentos registrados").font(.caption.bold()).foregroundStyle(.secondary)
                                ForEach(order.payments) { payment in
                                    HStack {
                                        Label(payment.stage.capitalized, systemImage: "star.circle")
                                            .font(.caption).foregroundStyle(.secondary)
                                        Spacer()
                                        Text(BRL.format(payment.amount)).font(.caption.bold()).foregroundStyle(.green)
                                        Text(payment.paymentDate.brFormatted).font(.caption2).foregroundStyle(.tertiary)
                                    }
                                }
                            }
                        }

                        PrimaryButton(title: "Registrar Pagamento", icon: "banknote.fill",
                                      color: AppColors.secondaryAccent) { showPaymentSheet = true }
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Status update
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Atualizar Status")

                        Picker("Status do Pedido", selection: $selectedOrderStatus) {
                            ForEach(OrderStatus.allCases, id: \.self) { s in Text(s.rawValue).tag(s) }
                        }
                        .pickerStyle(.menu).tint(AppColors.accent)

                        PrimaryButton(title: "Salvar Status do Pedido", icon: "arrow.triangle.2.circlepath",
                                      color: AppColors.accent) {
                            Task {
                                isUpdating = true
                                try? await dataService.updateOrderStatus(orderId, newStatus: selectedOrderStatus,
                                                                         by: authVM.currentUser?.fullName ?? "Admin")
                                isUpdating = false
                            }
                        }

                        Divider()

                        Picker("Status Financeiro", selection: $selectedFinancialStatus) {
                            ForEach(FinancialStatus.allCases, id: \.self) { s in Text(s.rawValue).tag(s) }
                        }
                        .pickerStyle(.menu).tint(AppColors.secondaryAccent)

                        PrimaryButton(title: "Salvar Status Financeiro", icon: "checkmark.seal",
                                      color: AppColors.secondaryAccent) {
                            Task {
                                isUpdating = true
                                try? await dataService.updateFinancialStatus(orderId, newStatus: selectedFinancialStatus,
                                                                              by: authVM.currentUser?.fullName ?? "Admin")
                                isUpdating = false
                            }
                        }
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Estimated delivery
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Previsão de Entrega")
                        if let eta = order.estimatedDeliveryDate {
                            Label("Atual: \(eta.brFormatted)", systemImage: "calendar.badge.checkmark")
                                .font(.subheadline).foregroundStyle(AppColors.accent)
                        }
                        DatePicker("Nova data estimada", selection: $estimatedDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .environment(\.locale, Locale(identifier: "pt_BR"))

                        PrimaryButton(title: "Definir Previsão de Entrega", icon: "calendar.badge.plus",
                                      color: .indigo) {
                            Task {
                                try? await dataService.setEstimatedDelivery(
                                    orderId: orderId, date: estimatedDate,
                                    by: authVM.currentUser?.fullName ?? "Admin")
                            }
                        }
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Internal note
                    if !order.internalNote.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nota Interna").font(.caption).foregroundStyle(.secondary)
                            Text(order.internalNote).font(.subheadline).foregroundStyle(AppColors.primary)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    if !order.visibleNote.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nota do Cliente").font(.caption).foregroundStyle(.secondary)
                            Text(order.visibleNote).font(.subheadline).foregroundStyle(AppColors.primary)
                        }
                        .padding()
                        .background(AppColors.cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Timeline
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Timeline Completa")
                        TimelineView(events: order.timelineEvents)
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding()
            }
        }
        .background(AppColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let o = order {
                selectedOrderStatus    = o.orderStatus
                selectedFinancialStatus = o.financialStatus
            }
        }
        .sheet(isPresented: $showPaymentSheet) {
            FinancialEntryView(orderId: orderId)
        }
        .overlay { if isUpdating { LoadingOverlay(message: "Atualizando...") } }
    }
}

// MARK: - Financial Entry View

struct FinancialEntryView: View {
    let orderId: String
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    @State private var amount        = ""
    @State private var paymentDate   = Date()
    @State private var paymentMethod = PaymentMethod.pix
    @State private var stage         = "entrada"
    @State private var notes         = ""
    @State private var isSaving      = false

    let stages = ["entrada", "parcela", "saldo", "pagamento final"]

    var order: Order? { dataService.orders.first { $0.id == orderId } }

    var body: some View {
        NavigationStack {
            Form {
                Section("Dados do Pagamento") {
                    HStack {
                        Text("Valor (R$)")
                        Spacer()
                        TextField("0,00", text: $amount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    DatePicker("Data recebimento", selection: $paymentDate, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "pt_BR"))
                    Picker("Meio de pagamento", selection: $paymentMethod) {
                        ForEach(PaymentMethod.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Etapa", selection: $stage) {
                        ForEach(stages, id: \.self) { Text($0.capitalized).tag($0) }
                    }
                }
                Section("Observações") {
                    TextField("Observações (opcional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
                if let order = order {
                    Section("Resumo do Pedido") {
                        HStack { Text("Total"); Spacer(); Text(BRL.format(order.total)).bold() }
                        HStack { Text("Pago");  Spacer(); Text(BRL.format(order.totalPaid)).foregroundStyle(.green) }
                        HStack { Text("Saldo"); Spacer(); Text(BRL.format(order.remainingBalance)).foregroundStyle(.orange) }
                    }
                }
            }
            .navigationTitle("Registrar Pagamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Registrar") {
                        Task { await save() }
                    }
                    .bold().disabled(amount.isEmpty || isSaving)
                }
            }
        }
    }

    func save() async {
        isSaving = true
        let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
        let payment = PaymentRecord(
            id: UUID().uuidString, orderId: orderId, amount: value,
            paymentDate: paymentDate, paymentMethod: paymentMethod,
            stage: stage, notes: notes, receiptURL: nil,
            registeredBy: authVM.currentUser?.fullName ?? "Admin",
            registeredAt: Date(), isConfirmed: true
        )
        try? await dataService.logPayment(payment, for: orderId)
        isSaving = false
        dismiss()
    }
}

// MARK: - Reports View

struct ReportsView: View {
    @EnvironmentObject var dataService: DataService
    @State private var selectedPeriod = 30

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    Picker("Período", selection: $selectedPeriod) {
                        Text("7 dias").tag(7)
                        Text("30 dias").tag(30)
                        Text("90 dias").tag(90)
                        Text("Todo período").tag(3650)
                    }
                    .pickerStyle(.segmented)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SummaryCard(title: "Pedidos",       value: "\(dataService.orders.count)",                 icon: "list.clipboard.fill", color: AppColors.accent)
                        SummaryCard(title: "Clientes",      value: "\(dataService.companies.count)",              icon: "person.2.fill",       color: .purple)
                        SummaryCard(title: "Recebido",      value: BRL.format(totalReceived),  icon: "banknote.fill",       color: .green)
                        SummaryCard(title: "A receber",     value: BRL.format(totalPending),  icon: "clock.badge.fill",    color: .orange)
                    }

                    SectionHeader(title: "Pedidos por Status")
                    ForEach(statusSummary, id: \.status) { item in
                        HStack {
                            StatusBadge(text: item.status, color: item.color)
                            Spacer()
                            Text("\(item.count) pedidos").font(.subheadline).foregroundStyle(.secondary)
                            Text(BRL.format(item.total)).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                        }
                        .padding(.vertical, 4)
                    }

                    SectionHeader(title: "Ranking de Clientes")
                    ForEach(clientRanking.prefix(5), id: \.name) { item in
                        HStack {
                            Label(item.name, systemImage: "building.2").font(.subheadline).foregroundStyle(AppColors.primary)
                            Spacer()
                            Text("\(item.count) pedidos").font(.caption).foregroundStyle(.secondary)
                            Text(BRL.format(item.total)).font(.subheadline.bold()).foregroundStyle(AppColors.accent)
                        }
                        .padding(.vertical, 4)
                        Divider()
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Relatórios")
        }
    }

    var totalReceived: Double { dataService.orders.flatMap { $0.payments }.filter { $0.isConfirmed }.reduce(0) { $0 + $1.amount } }
    var totalPending:  Double { dataService.orders.filter { $0.orderStatus != .cancelled }.reduce(0) { $0 + $1.remainingBalance } }

    struct StatusSummaryItem { let status: String; let count: Int; let total: Double; let color: Color }
    var statusSummary: [StatusSummaryItem] {
        OrderStatus.allCases.compactMap { s in
            let filtered = dataService.orders.filter { $0.orderStatus == s }
            guard !filtered.isEmpty else { return nil }
            return StatusSummaryItem(status: s.rawValue, count: filtered.count, total: filtered.reduce(0) { $0 + $1.total }, color: s.color)
        }
    }

    struct ClientRankingItem { let name: String; let count: Int; let total: Double }
    var clientRanking: [ClientRankingItem] {
        dataService.companies.map { co in
            let ords = dataService.ordersForCompany(co.id)
            return ClientRankingItem(name: co.tradeName, count: ords.count, total: ords.reduce(0) { $0 + $1.total })
        }.sorted { $0.total > $1.total }
    }
}

// MARK: - Admin More View (Settings + Users)

struct AdminMoreView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var showUserMgmt = false
    @State private var showPaymentRules = false
    @State private var showProfile = false

    var body: some View {
        NavigationStack {
            List {
                Section("Sistema") {
                    NavigationLink { UserManagementView() } label: {
                        Label("Usuários e Permissões", systemImage: "person.3.fill")
                    }
                    NavigationLink { PaymentRulesView() } label: {
                        Label("Condições de Pagamento", systemImage: "creditcard.fill")
                    }
                    NavigationLink { CategoryManagementView() } label: {
                        Label("Categorias", systemImage: "tag.fill")
                    }
                    NavigationLink { ReportsView() } label: {
                        Label("Relatórios", systemImage: "chart.bar.doc.horizontal")
                    }
                }
                Section("Conta") {
                    NavigationLink { ClientProfileView() } label: {
                        Label("Meu Perfil", systemImage: "person.fill")
                    }
                    Button(role: .destructive) { authVM.logout() } label: {
                        Label("Sair", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
                Section {
                    Text("\(AppConstants.appName) v\(AppConstants.appVersion)")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Mais Opções")
        }
    }
}

// MARK: - User Management View

struct UserManagementView: View {
    @EnvironmentObject var dataService: DataService
    @State private var showNewUser = false

    var internalUsers: [User] { dataService.users.filter { $0.role != .client } }

    var body: some View {
        List {
            ForEach(internalUsers) { user in
                HStack(spacing: 12) {
                    Image(systemName: user.role == .admin ? "shield.fill" : "wrench.fill")
                        .foregroundStyle(user.role == .admin ? .red : .orange)
                        .frame(width: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.fullName).font(.subheadline.bold())
                        Text(user.email).font(.caption).foregroundStyle(.secondary)
                        Text(user.role.rawValue).font(.caption2).foregroundStyle(.tertiary)
                    }
                    Spacer()
                    Image(systemName: user.isActive ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(user.isActive ? .green : .red)
                }
            }
        }
        .navigationTitle("Usuários Internos")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNewUser = true } label: { Image(systemName: "person.badge.plus") }
            }
        }
    }
}

// MARK: - Payment Rules View

struct PaymentRulesView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        List {
            ForEach(dataService.paymentRules) { rule in
                VStack(alignment: .leading, spacing: 6) {
                    Text(rule.name).font(.subheadline.bold())
                    Text(rule.ruleDescription).font(.caption).foregroundStyle(.secondary)
                    HStack {
                        if rule.entryPercentage > 0 {
                            StatusBadge(text: "Entrada \(Int(rule.entryPercentage))%", color: .orange)
                        }
                        if rule.deliveryPercentage > 0 {
                            StatusBadge(text: "Entrega \(Int(rule.deliveryPercentage))%", color: .blue)
                        }
                        if rule.requiresEntryBeforeProduction {
                            StatusBadge(text: "Obrigatória", color: .red)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Condições de Pagamento")
    }
}

// MARK: - Category Management View

struct CategoryManagementView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        List {
            ForEach(dataService.categories) { cat in
                HStack {
                    Label(cat.name, systemImage: "tag.fill").foregroundStyle(AppColors.primary)
                    Spacer()
                    let count = dataService.products.filter { $0.categoryId == cat.id }.count
                    Text("\(count) produtos").font(.caption).foregroundStyle(.secondary)
                    StatusBadge(text: cat.isActive ? "Ativa" : "Inativa", color: cat.isActive ? .green : .gray)
                }
            }
        }
        .navigationTitle("Categorias")
    }
}
