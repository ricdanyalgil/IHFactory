import Foundation

// MARK: - MockData

struct MockData {

    static let categories: [ProductCategory] = [
        ProductCategory(id: "cat1", name: "Estruturas Metálicas", isActive: true, createdAt: Date()),
        ProductCategory(id: "cat2", name: "Chapas e Bobinas",    isActive: true, createdAt: Date()),
        ProductCategory(id: "cat3", name: "Tubos Industriais",   isActive: true, createdAt: Date()),
        ProductCategory(id: "cat4", name: "Fixadores e Conexões",isActive: true, createdAt: Date())
    ]

    static let products: [Product] = [
        Product(id: "p1", code: "EST-001", name: "Viga H W200x46",
                shortDescription: "Viga H estrutural laminada, aço ASTM A572",
                technicalDescription: "Perfil I laminado a quente, aço carbono ASTM A572 Gr50. Momento de inércia Ix = 45,0 cm⁴.",
                categoryId: "cat1", segment: "Construção Civil", unit: "un", basePrice: 1850.00,
                minimumQuantity: 1, saleMultiple: 1, manufacturingLeadDays: 21,
                imageName: "square.stack.3d.up.fill", imageURL: nil, isActive: true,
                stockStatus: .madeToOrder, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p2", code: "EST-002", name: "Perfil U 150x60",
                shortDescription: "Perfil U dobrado a frio, galvanizado",
                technicalDescription: "Perfil U formado a frio, aço ASTM A36, galvanizado Z275.",
                categoryId: "cat1", segment: "Construção Civil", unit: "un", basePrice: 420.00,
                minimumQuantity: 5, saleMultiple: 5, manufacturingLeadDays: 14,
                imageName: "rectangle.split.3x1.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p3", code: "CHP-001", name: "Chapa Grossa 12.7mm",
                shortDescription: "Chapa de aço carbono ASTM A36",
                technicalDescription: "Chapa grossa laminada a quente, espessura 12.7mm, aço carbono ASTM A36.",
                categoryId: "cat2", segment: "Indústria", unit: "chapa", basePrice: 3200.00,
                minimumQuantity: 1, saleMultiple: 1, manufacturingLeadDays: 28,
                imageName: "rectangle.fill", imageURL: nil, isActive: true,
                stockStatus: .madeToOrder, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p4", code: "CHP-002", name: "Bobina Galvanizada 0.5mm",
                shortDescription: "Bobina de aço galvanizado a quente",
                technicalDescription: "Bobina de aço galvanizado a quente, espessura 0.5mm, Z275.",
                categoryId: "cat2", segment: "Indústria", unit: "bobina", basePrice: 8500.00,
                minimumQuantity: 1, saleMultiple: 1, manufacturingLeadDays: 35,
                imageName: "circle.fill", imageURL: nil, isActive: true,
                stockStatus: .madeToOrder, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p5", code: "TUB-001", name: "Tubo Redondo 3\"",
                shortDescription: "Tubo de aço carbono sem costura SCH40",
                technicalDescription: "Tubo de aço carbono sem costura SCH40, OD 3\" (88.9mm).",
                categoryId: "cat3", segment: "Petróleo & Gás", unit: "barra 6m", basePrice: 290.00,
                minimumQuantity: 10, saleMultiple: 5, manufacturingLeadDays: 21,
                imageName: "cylinder.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p6", code: "TUB-002", name: "Tubo Quadrado 100x100",
                shortDescription: "Tubo quadrado estrutural, espessura 4.75mm",
                technicalDescription: "Tubo quadrado estrutural 100x100mm, espessura 4.75mm, ASTM A500.",
                categoryId: "cat3", segment: "Construção Civil", unit: "barra 6m", basePrice: 380.00,
                minimumQuantity: 5, saleMultiple: 5, manufacturingLeadDays: 14,
                imageName: "square.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p7", code: "FIX-001", name: "Parafuso Estrutural M20",
                shortDescription: "Parafuso alta resistência ASTM A325",
                technicalDescription: "Parafuso de alta resistência M20x60mm, ASTM A325, galvanizado.",
                categoryId: "cat4", segment: "Geral", unit: "un", basePrice: 12.50,
                minimumQuantity: 50, saleMultiple: 50, manufacturingLeadDays: 7,
                imageName: "wrench.and.screwdriver.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p8", code: "FIX-002", name: "Flange Cego 4\" 150#",
                shortDescription: "Flange cego aço carbono ASTM A105",
                technicalDescription: "Flange cego de aço carbono forjado ASTM A105, 4\" Class 150.",
                categoryId: "cat4", segment: "Petróleo & Gás", unit: "un", basePrice: 185.00,
                minimumQuantity: 2, saleMultiple: 2, manufacturingLeadDays: 14,
                imageName: "gear.circle.fill", imageURL: nil, isActive: true,
                stockStatus: .madeToOrder, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p9", code: "EST-003", name: "Coluna W150x24",
                shortDescription: "Coluna H laminada, aço ASTM A36",
                technicalDescription: "Perfil W150x24 laminado a quente, aço ASTM A36.",
                categoryId: "cat1", segment: "Construção Civil", unit: "un", basePrice: 980.00,
                minimumQuantity: 1, saleMultiple: 1, manufacturingLeadDays: 21,
                imageName: "building.columns.fill", imageURL: nil, isActive: true,
                stockStatus: .madeToOrder, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p10", code: "TUB-003", name: "Tubo Retangular 80x40",
                shortDescription: "Tubo estrutural retangular 80x40mm",
                technicalDescription: "Tubo estrutural retangular 80x40mm, espessura 3mm, ASTM A500.",
                categoryId: "cat3", segment: "Geral", unit: "barra 6m", basePrice: 210.00,
                minimumQuantity: 10, saleMultiple: 5, manufacturingLeadDays: 14,
                imageName: "rectangle.ratio.3.to.4.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p11", code: "CHP-003", name: "Chapa Xadrez 6mm",
                shortDescription: "Chapa xadrez antiderrapante, aço carbono",
                technicalDescription: "Chapa xadrez laminada a quente, espessura 6mm, aço ASTM A36.",
                categoryId: "cat2", segment: "Construção Civil", unit: "chapa", basePrice: 1850.00,
                minimumQuantity: 1, saleMultiple: 1, manufacturingLeadDays: 21,
                imageName: "square.grid.3x3.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date()),
        Product(id: "p12", code: "FIX-003", name: "Chumbador M16",
                shortDescription: "Chumbador de aço, M16x200mm",
                technicalDescription: "Chumbador de aço carbono M16x200mm, porca e arruela incluídas.",
                categoryId: "cat4", segment: "Construção Civil", unit: "un", basePrice: 8.90,
                minimumQuantity: 100, saleMultiple: 100, manufacturingLeadDays: 7,
                imageName: "bolt.fill", imageURL: nil, isActive: true,
                stockStatus: .available, commercialNotes: "", createdAt: Date(), updatedAt: Date())
    ]

    static let paymentRules: [PaymentRule] = [
        PaymentRule(id: "pr1", name: "Padrão 50/50",
                    ruleDescription: "50% na entrada e 50% na entrega",
                    entryPercentage: 50, intermediatePercentage: 0, deliveryPercentage: 50,
                    otherStages: [], numberOfInstallments: 1,
                    requiresEntryBeforeProduction: true, requiresManualConfirmation: false,
                    allowsPostDeliveryBilling: false, notes: "", createdAt: Date()),
        PaymentRule(id: "pr2", name: "30/70",
                    ruleDescription: "30% na entrada e 70% na entrega",
                    entryPercentage: 30, intermediatePercentage: 0, deliveryPercentage: 70,
                    otherStages: [], numberOfInstallments: 1,
                    requiresEntryBeforeProduction: true, requiresManualConfirmation: false,
                    allowsPostDeliveryBilling: false, notes: "", createdAt: Date()),
        PaymentRule(id: "pr3", name: "À Vista",
                    ruleDescription: "100% antecipado antes de iniciar a produção",
                    entryPercentage: 100, intermediatePercentage: 0, deliveryPercentage: 0,
                    otherStages: [], numberOfInstallments: 1,
                    requiresEntryBeforeProduction: true, requiresManualConfirmation: true,
                    allowsPostDeliveryBilling: false, notes: "Produção só inicia após confirmação", createdAt: Date()),
        PaymentRule(id: "pr4", name: "Faturado 28 dias",
                    ruleDescription: "100% faturado 28 dias após emissão",
                    entryPercentage: 0, intermediatePercentage: 0, deliveryPercentage: 100,
                    otherStages: [], numberOfInstallments: 1,
                    requiresEntryBeforeProduction: false, requiresManualConfirmation: false,
                    allowsPostDeliveryBilling: true, notes: "Para clientes com limite de crédito aprovado", createdAt: Date())
    ]

    static let companies: [ClientCompany] = [
        ClientCompany(id: "comp1", corporateName: "Construtora Horizonte Ltda",
                      tradeName: "Horizonte Construções", cnpj: "12.345.678/0001-90",
                      stateRegistration: "111.222.333.444", segment: "Construção Civil",
                      contactName: "Carlos Mendes", contactEmail: "carlos@horizonte.com",
                      phone: "(11) 98765-4321",
                      address: Address(street: "Av. Paulista", number: "1000", complement: "Sala 50",
                                       neighborhood: "Bela Vista", city: "São Paulo", state: "SP", zipCode: "01310-100"),
                      status: .active, allowedProductIds: ["p1","p2","p3","p5","p6","p7","p9","p12"],
                      allowedCategoryIds: [], paymentRuleId: "pr1", creditLimit: nil,
                      internalNotes: "Cliente prioritário — entrega sempre urgente",
                      discountPercentage: 2, createdAt: Date(), updatedAt: Date(), createdByUserId: "u1"),
        ClientCompany(id: "comp2", corporateName: "Metalúrgica Progresso S.A.",
                      tradeName: "Progresso Metais", cnpj: "98.765.432/0001-10",
                      stateRegistration: "222.333.444.555", segment: "Indústria Metalúrgica",
                      contactName: "Ana Ferreira", contactEmail: "ana@progresso.com",
                      phone: "(21) 91234-5678",
                      address: Address(street: "Rua das Indústrias", number: "500", complement: "",
                                       neighborhood: "Distrito Industrial", city: "Rio de Janeiro", state: "RJ", zipCode: "21531-000"),
                      status: .active, allowedProductIds: ["p1","p3","p4","p5","p7","p8","p11"],
                      allowedCategoryIds: [], paymentRuleId: "pr2", creditLimit: 250000,
                      internalNotes: "Limite de crédito aprovado: R$ 250.000",
                      discountPercentage: 5, createdAt: Date(), updatedAt: Date(), createdByUserId: "u1"),
        ClientCompany(id: "comp3", corporateName: "Engenharia Delta Eireli",
                      tradeName: "Delta Engenharia", cnpj: "45.678.901/0001-23",
                      stateRegistration: "", segment: "Engenharia",
                      contactName: "Roberto Lima", contactEmail: "roberto@delta.com",
                      phone: "(31) 99876-5432",
                      address: Address(street: "Rua BH", number: "200", complement: "",
                                       neighborhood: "Centro", city: "Belo Horizonte", state: "MG", zipCode: "30140-000"),
                      status: .active, allowedProductIds: ["p2","p3","p5","p6","p7","p8","p10","p12"],
                      allowedCategoryIds: [], paymentRuleId: "pr3", creditLimit: nil,
                      internalNotes: "", discountPercentage: 0,
                      createdAt: Date(), updatedAt: Date(), createdByUserId: "u1"),
        ClientCompany(id: "comp4", corporateName: "SteelTech Industrial Ltda",
                      tradeName: "SteelTech", cnpj: "67.890.123/0001-45",
                      stateRegistration: "444.555.666.777", segment: "Petróleo & Gás",
                      contactName: "Marcos Oliveira", contactEmail: "marcos@steeltech.com",
                      phone: "(85) 99112-3344",
                      address: Address(street: "Av. Santos Dumont", number: "8500", complement: "Bloco B",
                                       neighborhood: "Aldeota", city: "Fortaleza", state: "CE", zipCode: "60150-160"),
                      status: .active, allowedProductIds: ["p5","p8","p3","p7","p4"],
                      allowedCategoryIds: [], paymentRuleId: "pr4", creditLimit: 500000,
                      internalNotes: "Cliente premium — faturamento a prazo aprovado",
                      discountPercentage: 7, createdAt: Date(), updatedAt: Date(), createdByUserId: "u1")
    ]

    static let users: [User] = [
        User(id: "u1", fullName: "Fernando Almeida", email: "admin@ihfactory.com",
             role: .admin, companyId: nil, isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date()),
        User(id: "u2", fullName: "Juliana Costa", email: "operador@ihfactory.com",
             role: .operatorRole, companyId: nil, isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date()),
        User(id: "u3", fullName: "Carlos Mendes", email: "carlos@horizonte.com",
             role: .client, companyId: "comp1", isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date()),
        User(id: "u4", fullName: "Ana Ferreira", email: "ana@progresso.com",
             role: .client, companyId: "comp2", isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date()),
        User(id: "u5", fullName: "Roberto Lima", email: "roberto@delta.com",
             role: .client, companyId: "comp3", isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date()),
        User(id: "u6", fullName: "Marcos Oliveira", email: "marcos@steeltech.com",
             role: .client, companyId: "comp4", isActive: true, mustChangePassword: false, createdAt: Date(), updatedAt: Date())
    ]

    static let customPrices: [CustomPrice] = [
        CustomPrice(companyId: "comp1", productId: "p1", customPrice: 1750.00),
        CustomPrice(companyId: "comp2", productId: "p3", customPrice: 3000.00),
        CustomPrice(companyId: "comp3", productId: "p5", customPrice: 270.00),
        CustomPrice(companyId: "comp4", productId: "p8", customPrice: 170.00)
    ]

    static func makeOrders() -> [Order] {
        let cal = Calendar.current
        let now = Date()

        func date(_ daysAgo: Int) -> Date { cal.date(byAdding: .day, value: -daysAgo, to: now) ?? now }

        func event(_ id: String, _ title: String, _ desc: String, _ by: String, _ daysAgo: Int) -> OrderEvent {
            OrderEvent(id: id, date: date(daysAgo), title: title, eventDescription: desc, createdBy: by, isVisibleToClient: true)
        }

        return [
            Order(id: "o1", orderNumber: "IH-2026-0001", companyId: "comp1",
                  createdByUserId: "u3", createdByName: "Carlos Mendes",
                  createdAt: date(15), updatedAt: date(10),
                  items: [
                    OrderItem(id: "oi1", productId: "p1", productName: "Viga H W200x46", productCode: "EST-001",
                              quantity: 20, unitPrice: 1750.00, discount: 0, totalPrice: 35000.00, estimatedLeadDays: 21),
                    OrderItem(id: "oi2", productId: "p7", productName: "Parafuso Estrutural M20", productCode: "FIX-001",
                              quantity: 200, unitPrice: 12.50, discount: 0, totalPrice: 2500.00, estimatedLeadDays: 7)
                  ],
                  subtotal: 37500.00, discount: 750.00, freight: 1200.00, total: 37950.00,
                  paymentRuleId: "pr1", paymentRuleName: "Padrão 50/50",
                  orderStatus: .inProduction, financialStatus: .entryPaid,
                  estimatedDeliveryDate: cal.date(byAdding: .day, value: 15, to: now),
                  actualDeliveryDate: nil,
                  visibleNote: "Entregar no canteiro de obras — portão lateral", internalNote: "Cliente prioritário",
                  timelineEvents: [
                    event("ev1","Pedido criado","Pedido gerado pelo cliente via app","Carlos Mendes",15),
                    event("ev2","Pedido recebido","Fábrica recebeu e está revisando","Fernando Almeida",14),
                    event("ev3","Entrada confirmada","Pagamento de 50% (R$ 18.975,00) confirmado","Fernando Almeida",12),
                    event("ev4","Em produção","Ordem de produção emitida","Juliana Costa",10)
                  ],
                  payments: [
                    PaymentRecord(id: "pay1", orderId: "o1", amount: 18975.00, paymentDate: date(12),
                                  paymentMethod: .pix, stage: "entrada", notes: "Pix confirmado",
                                  receiptURL: nil, registeredBy: "Fernando Almeida", registeredAt: date(12), isConfirmed: true)
                  ], attachmentURLs: []),

            Order(id: "o2", orderNumber: "IH-2026-0002", companyId: "comp2",
                  createdByUserId: "u4", createdByName: "Ana Ferreira",
                  createdAt: date(7), updatedAt: date(6),
                  items: [
                    OrderItem(id: "oi3", productId: "p3", productName: "Chapa Grossa 12.7mm", productCode: "CHP-001",
                              quantity: 5, unitPrice: 3000.00, discount: 0, totalPrice: 15000.00, estimatedLeadDays: 28),
                    OrderItem(id: "oi4", productId: "p8", productName: "Flange Cego 4\" 150#", productCode: "FIX-002",
                              quantity: 30, unitPrice: 185.00, discount: 0, totalPrice: 5550.00, estimatedLeadDays: 14)
                  ],
                  subtotal: 20550.00, discount: 1027.50, freight: 800.00, total: 20322.50,
                  paymentRuleId: "pr2", paymentRuleName: "30/70",
                  orderStatus: .awaitingEntryPayment, financialStatus: .awaitingEntry,
                  estimatedDeliveryDate: nil, actualDeliveryDate: nil,
                  visibleNote: "", internalNote: "Aguardando confirmação da entrada para iniciar",
                  timelineEvents: [
                    event("ev5","Pedido criado","Pedido gerado pelo cliente","Ana Ferreira",7),
                    event("ev6","Pedido recebido","Aguardando pagamento da entrada (30%)","Fernando Almeida",6)
                  ], payments: [], attachmentURLs: []),

            Order(id: "o3", orderNumber: "IH-2026-0003", companyId: "comp1",
                  createdByUserId: "u3", createdByName: "Carlos Mendes",
                  createdAt: date(45), updatedAt: date(5),
                  items: [
                    OrderItem(id: "oi5", productId: "p5", productName: "Tubo Redondo 3\"", productCode: "TUB-001",
                              quantity: 50, unitPrice: 290.00, discount: 0, totalPrice: 14500.00, estimatedLeadDays: 21)
                  ],
                  subtotal: 14500.00, discount: 290.00, freight: 600.00, total: 14810.00,
                  paymentRuleId: "pr1", paymentRuleName: "Padrão 50/50",
                  orderStatus: .finished, financialStatus: .fullyPaid,
                  estimatedDeliveryDate: date(7), actualDeliveryDate: date(5),
                  visibleNote: "", internalNote: "",
                  timelineEvents: [
                    event("ev7","Pedido criado","Pedido gerado pelo cliente","Carlos Mendes",45),
                    event("ev8","Entrada confirmada","50% confirmado","Fernando Almeida",43),
                    event("ev9","Em produção","Produção iniciada","Juliana Costa",40),
                    event("ev10","Entregue","Entrega realizada","Juliana Costa",5),
                    event("ev11","Finalizado","Pagamento final recebido e pedido encerrado","Fernando Almeida",3)
                  ],
                  payments: [
                    PaymentRecord(id: "pay2", orderId: "o3", amount: 7405.00, paymentDate: date(43),
                                  paymentMethod: .ted, stage: "entrada", notes: "TED recebido",
                                  receiptURL: nil, registeredBy: "Fernando Almeida", registeredAt: date(43), isConfirmed: true),
                    PaymentRecord(id: "pay3", orderId: "o3", amount: 7405.00, paymentDate: date(3),
                                  paymentMethod: .pix, stage: "entrega", notes: "Pagamento final",
                                  receiptURL: nil, registeredBy: "Fernando Almeida", registeredAt: date(3), isConfirmed: true)
                  ], attachmentURLs: []),

            Order(id: "o4", orderNumber: "IH-2026-0004", companyId: "comp3",
                  createdByUserId: "u5", createdByName: "Roberto Lima",
                  createdAt: date(3), updatedAt: date(3),
                  items: [
                    OrderItem(id: "oi6", productId: "p6", productName: "Tubo Quadrado 100x100", productCode: "TUB-002",
                              quantity: 30, unitPrice: 380.00, discount: 0, totalPrice: 11400.00, estimatedLeadDays: 14),
                    OrderItem(id: "oi7", productId: "p2", productName: "Perfil U 150x60", productCode: "EST-002",
                              quantity: 20, unitPrice: 420.00, discount: 0, totalPrice: 8400.00, estimatedLeadDays: 14),
                    OrderItem(id: "oi8", productId: "p7", productName: "Parafuso Estrutural M20", productCode: "FIX-001",
                              quantity: 100, unitPrice: 12.50, discount: 0, totalPrice: 1250.00, estimatedLeadDays: 7)
                  ],
                  subtotal: 21050.00, discount: 0, freight: 950.00, total: 22000.00,
                  paymentRuleId: "pr3", paymentRuleName: "À Vista",
                  orderStatus: .sent, financialStatus: .awaitingEntry,
                  estimatedDeliveryDate: nil, actualDeliveryDate: nil,
                  visibleNote: "URGENTE — obra com prazo crítico", internalNote: "",
                  timelineEvents: [
                    event("ev12","Pedido criado","Pedido gerado pelo cliente","Roberto Lima",3)
                  ], payments: [], attachmentURLs: []),

            Order(id: "o5", orderNumber: "IH-2026-0005", companyId: "comp4",
                  createdByUserId: "u6", createdByName: "Marcos Oliveira",
                  createdAt: date(20), updatedAt: date(2),
                  items: [
                    OrderItem(id: "oi9", productId: "p5", productName: "Tubo Redondo 3\"", productCode: "TUB-001",
                              quantity: 200, unitPrice: 290.00, discount: 0, totalPrice: 58000.00, estimatedLeadDays: 21),
                    OrderItem(id: "oi10", productId: "p8", productName: "Flange Cego 4\" 150#", productCode: "FIX-002",
                              quantity: 80, unitPrice: 170.00, discount: 0, totalPrice: 13600.00, estimatedLeadDays: 14)
                  ],
                  subtotal: 71600.00, discount: 5012.00, freight: 2500.00, total: 69088.00,
                  paymentRuleId: "pr4", paymentRuleName: "Faturado 28 dias",
                  orderStatus: .readyForDelivery, financialStatus: .invoicedInInstall,
                  estimatedDeliveryDate: cal.date(byAdding: .day, value: 2, to: now),
                  actualDeliveryDate: nil,
                  visibleNote: "Entrega no porto de Pecém", internalNote: "Confirmar logística com transportadora",
                  timelineEvents: [
                    event("ev13","Pedido criado","Pedido gerado pelo cliente","Marcos Oliveira",20),
                    event("ev14","Pedido recebido","Revisão comercial concluída","Fernando Almeida",19),
                    event("ev15","Em produção","Produção iniciada","Juliana Costa",17),
                    event("ev16","Em separação","Itens sendo separados","Juliana Costa",3),
                    event("ev17","Pronto para entrega","Aguardando coleta da transportadora","Juliana Costa",2)
                  ],
                  payments: [], attachmentURLs: [])
        ]
    }
}
