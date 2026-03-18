#!/usr/bin/env node
/**
 * IH-Factory — Firestore Seed Script
 * 
 * Usage:
 *   1. Install firebase-admin: npm install firebase-admin
 *   2. Download your Firebase service account key from:
 *      Firebase Console → Project Settings → Service Accounts → Generate new private key
 *   3. Run: GOOGLE_APPLICATION_CREDENTIALS=./serviceAccountKey.json node seed.js
 *
 * WARNING: This will OVERWRITE existing data in all seeded collections.
 */

const admin = require("firebase-admin");

// Init
admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});
const db = admin.firestore();

// ---------------------------------------------------------------------------
// Seed Data (mirrors MockData.swift)
// ---------------------------------------------------------------------------

const categories = [
  { id: "cat1", name: "Estruturas Metálicas",  isActive: true, createdAt: admin.firestore.Timestamp.now() },
  { id: "cat2", name: "Chapas e Bobinas",      isActive: true, createdAt: admin.firestore.Timestamp.now() },
  { id: "cat3", name: "Tubos Industriais",     isActive: true, createdAt: admin.firestore.Timestamp.now() },
  { id: "cat4", name: "Fixadores e Conexões",  isActive: true, createdAt: admin.firestore.Timestamp.now() },
];

const paymentRules = [
  {
    id: "pr1", name: "Padrão 50/50", ruleDescription: "50% na entrada e 50% na entrega",
    entryPercentage: 50, intermediatePercentage: 0, deliveryPercentage: 50,
    otherStages: [], numberOfInstallments: 1,
    requiresEntryBeforeProduction: true, requiresManualConfirmation: false,
    allowsPostDeliveryBilling: false, notes: "", createdAt: admin.firestore.Timestamp.now(),
  },
  {
    id: "pr2", name: "30/70", ruleDescription: "30% na entrada e 70% na entrega",
    entryPercentage: 30, intermediatePercentage: 0, deliveryPercentage: 70,
    otherStages: [], numberOfInstallments: 1,
    requiresEntryBeforeProduction: true, requiresManualConfirmation: false,
    allowsPostDeliveryBilling: false, notes: "", createdAt: admin.firestore.Timestamp.now(),
  },
  {
    id: "pr3", name: "À Vista", ruleDescription: "100% antecipado antes da produção",
    entryPercentage: 100, intermediatePercentage: 0, deliveryPercentage: 0,
    otherStages: [], numberOfInstallments: 1,
    requiresEntryBeforeProduction: true, requiresManualConfirmation: true,
    allowsPostDeliveryBilling: false, notes: "Produção só inicia após confirmação",
    createdAt: admin.firestore.Timestamp.now(),
  },
  {
    id: "pr4", name: "Faturado 28 dias", ruleDescription: "100% faturado 28 dias após emissão",
    entryPercentage: 0, intermediatePercentage: 0, deliveryPercentage: 100,
    otherStages: [], numberOfInstallments: 1,
    requiresEntryBeforeProduction: false, requiresManualConfirmation: false,
    allowsPostDeliveryBilling: true, notes: "Para clientes com limite de crédito aprovado",
    createdAt: admin.firestore.Timestamp.now(),
  },
];

const companies = [
  {
    id: "comp1", corporateName: "Construtora Horizonte Ltda",
    tradeName: "Horizonte Construções", cnpj: "12345678000190",
    stateRegistration: "111222333444", segment: "Construção Civil",
    contactName: "Carlos Mendes", contactEmail: "carlos@horizonte.com", phone: "(11) 98765-4321",
    address: { street: "Av. Paulista", number: "1000", complement: "Sala 50",
               neighborhood: "Bela Vista", city: "São Paulo", state: "SP", zipCode: "01310-100" },
    status: "Ativo", allowedProductIds: ["p1","p2","p3","p5","p6","p7","p9","p12"],
    allowedCategoryIds: [], paymentRuleId: "pr1", creditLimit: null,
    internalNotes: "Cliente prioritário — entrega sempre urgente",
    discountPercentage: 2, createdAt: admin.firestore.Timestamp.now(),
    updatedAt: admin.firestore.Timestamp.now(), createdByUserId: "admin",
  },
  {
    id: "comp2", corporateName: "Metalúrgica Progresso S.A.",
    tradeName: "Progresso Metais", cnpj: "98765432000110",
    stateRegistration: "222333444555", segment: "Indústria Metalúrgica",
    contactName: "Ana Ferreira", contactEmail: "ana@progresso.com", phone: "(21) 91234-5678",
    address: { street: "Rua das Indústrias", number: "500", complement: "",
               neighborhood: "Distrito Industrial", city: "Rio de Janeiro", state: "RJ", zipCode: "21531-000" },
    status: "Ativo", allowedProductIds: ["p1","p3","p4","p5","p7","p8","p11"],
    allowedCategoryIds: [], paymentRuleId: "pr2", creditLimit: 250000,
    internalNotes: "Limite de crédito aprovado: R$ 250.000",
    discountPercentage: 5, createdAt: admin.firestore.Timestamp.now(),
    updatedAt: admin.firestore.Timestamp.now(), createdByUserId: "admin",
  },
  {
    id: "comp3", corporateName: "Engenharia Delta Eireli",
    tradeName: "Delta Engenharia", cnpj: "45678901000123",
    stateRegistration: "", segment: "Engenharia",
    contactName: "Roberto Lima", contactEmail: "roberto@delta.com", phone: "(31) 99876-5432",
    address: { street: "Rua BH", number: "200", complement: "",
               neighborhood: "Centro", city: "Belo Horizonte", state: "MG", zipCode: "30140-000" },
    status: "Ativo", allowedProductIds: ["p2","p3","p5","p6","p7","p8","p10","p12"],
    allowedCategoryIds: [], paymentRuleId: "pr3", creditLimit: null,
    internalNotes: "", discountPercentage: 0,
    createdAt: admin.firestore.Timestamp.now(), updatedAt: admin.firestore.Timestamp.now(), createdByUserId: "admin",
  },
  {
    id: "comp4", corporateName: "SteelTech Industrial Ltda",
    tradeName: "SteelTech", cnpj: "67890123000145",
    stateRegistration: "444555666777", segment: "Petróleo & Gás",
    contactName: "Marcos Oliveira", contactEmail: "marcos@steeltech.com", phone: "(85) 99112-3344",
    address: { street: "Av. Santos Dumont", number: "8500", complement: "Bloco B",
               neighborhood: "Aldeota", city: "Fortaleza", state: "CE", zipCode: "60150-160" },
    status: "Ativo", allowedProductIds: ["p5","p8","p3","p7","p4"],
    allowedCategoryIds: [], paymentRuleId: "pr4", creditLimit: 500000,
    internalNotes: "Cliente premium — faturamento a prazo aprovado",
    discountPercentage: 7, createdAt: admin.firestore.Timestamp.now(),
    updatedAt: admin.firestore.Timestamp.now(), createdByUserId: "admin",
  },
];

const products = [
  { id: "p1",  code: "EST-001", name: "Viga H W200x46",           categoryId: "cat1", unit: "un",       basePrice: 1850.00, minimumQuantity: 1,   saleMultiple: 1,   manufacturingLeadDays: 21, imageName: "square.stack.3d.up.fill", isActive: true, stockStatus: "Sob Encomenda", shortDescription: "Viga H estrutural laminada, aço ASTM A572",              technicalDescription: "Perfil I laminado a quente, aço carbono ASTM A572 Gr50.", segment: "Construção Civil",  commercialNotes: "" },
  { id: "p2",  code: "EST-002", name: "Perfil U 150x60",          categoryId: "cat1", unit: "un",       basePrice: 420.00,  minimumQuantity: 5,   saleMultiple: 5,   manufacturingLeadDays: 14, imageName: "rectangle.split.3x1.fill", isActive: true, stockStatus: "Em Estoque",    shortDescription: "Perfil U dobrado a frio, galvanizado",                    technicalDescription: "Perfil U formado a frio, aço ASTM A36, galvanizado Z275.", segment: "Construção Civil", commercialNotes: "" },
  { id: "p3",  code: "CHP-001", name: "Chapa Grossa 12.7mm",      categoryId: "cat2", unit: "chapa",    basePrice: 3200.00, minimumQuantity: 1,   saleMultiple: 1,   manufacturingLeadDays: 28, imageName: "rectangle.fill",            isActive: true, stockStatus: "Sob Encomenda", shortDescription: "Chapa de aço carbono ASTM A36",                          technicalDescription: "Chapa grossa laminada a quente, espessura 12.7mm, ASTM A36.", segment: "Indústria",        commercialNotes: "" },
  { id: "p4",  code: "CHP-002", name: "Bobina Galvanizada 0.5mm", categoryId: "cat2", unit: "bobina",   basePrice: 8500.00, minimumQuantity: 1,   saleMultiple: 1,   manufacturingLeadDays: 35, imageName: "circle.fill",               isActive: true, stockStatus: "Sob Encomenda", shortDescription: "Bobina de aço galvanizado a quente",                     technicalDescription: "Bobina de aço galvanizado a quente, espessura 0.5mm, Z275.", segment: "Indústria",        commercialNotes: "" },
  { id: "p5",  code: "TUB-001", name: "Tubo Redondo 3\"",         categoryId: "cat3", unit: "barra 6m", basePrice: 290.00,  minimumQuantity: 10,  saleMultiple: 5,   manufacturingLeadDays: 21, imageName: "cylinder.fill",             isActive: true, stockStatus: "Em Estoque",    shortDescription: "Tubo de aço carbono sem costura SCH40",                  technicalDescription: "Tubo de aço carbono sem costura SCH40, OD 3\" (88.9mm).", segment: "Petróleo & Gás",   commercialNotes: "" },
  { id: "p6",  code: "TUB-002", name: "Tubo Quadrado 100x100",    categoryId: "cat3", unit: "barra 6m", basePrice: 380.00,  minimumQuantity: 5,   saleMultiple: 5,   manufacturingLeadDays: 14, imageName: "square.fill",               isActive: true, stockStatus: "Em Estoque",    shortDescription: "Tubo quadrado estrutural, espessura 4.75mm",             technicalDescription: "Tubo quadrado estrutural 100x100mm, espessura 4.75mm, ASTM A500.", segment: "Construção Civil",commercialNotes: "" },
  { id: "p7",  code: "FIX-001", name: "Parafuso Estrutural M20",  categoryId: "cat4", unit: "un",       basePrice: 12.50,   minimumQuantity: 50,  saleMultiple: 50,  manufacturingLeadDays: 7,  imageName: "wrench.and.screwdriver.fill",isActive: true, stockStatus: "Em Estoque",    shortDescription: "Parafuso alta resistência ASTM A325",                    technicalDescription: "Parafuso de alta resistência M20x60mm, ASTM A325, galvanizado.", segment: "Geral",            commercialNotes: "" },
  { id: "p8",  code: "FIX-002", name: "Flange Cego 4\" 150#",    categoryId: "cat4", unit: "un",       basePrice: 185.00,  minimumQuantity: 2,   saleMultiple: 2,   manufacturingLeadDays: 14, imageName: "gear.circle.fill",          isActive: true, stockStatus: "Sob Encomenda", shortDescription: "Flange cego aço carbono ASTM A105",                      technicalDescription: "Flange cego de aço carbono forjado ASTM A105, 4\" Class 150.", segment: "Petróleo & Gás",   commercialNotes: "" },
  { id: "p9",  code: "EST-003", name: "Coluna W150x24",           categoryId: "cat1", unit: "un",       basePrice: 980.00,  minimumQuantity: 1,   saleMultiple: 1,   manufacturingLeadDays: 21, imageName: "building.columns.fill",     isActive: true, stockStatus: "Sob Encomenda", shortDescription: "Coluna H laminada, aço ASTM A36",                        technicalDescription: "Perfil W150x24 laminado a quente, aço ASTM A36.", segment: "Construção Civil",  commercialNotes: "" },
  { id: "p10", code: "TUB-003", name: "Tubo Retangular 80x40",    categoryId: "cat3", unit: "barra 6m", basePrice: 210.00,  minimumQuantity: 10,  saleMultiple: 5,   manufacturingLeadDays: 14, imageName: "rectangle.ratio.3.to.4.fill",isActive: true, stockStatus: "Em Estoque",   shortDescription: "Tubo estrutural retangular 80x40mm",                     technicalDescription: "Tubo estrutural retangular 80x40mm, espessura 3mm, ASTM A500.", segment: "Geral",            commercialNotes: "" },
  { id: "p11", code: "CHP-003", name: "Chapa Xadrez 6mm",         categoryId: "cat2", unit: "chapa",    basePrice: 1850.00, minimumQuantity: 1,   saleMultiple: 1,   manufacturingLeadDays: 21, imageName: "square.grid.3x3.fill",      isActive: true, stockStatus: "Em Estoque",    shortDescription: "Chapa xadrez antiderrapante, aço carbono",               technicalDescription: "Chapa xadrez laminada a quente, espessura 6mm, aço ASTM A36.", segment: "Construção Civil", commercialNotes: "" },
  { id: "p12", code: "FIX-003", name: "Chumbador M16",            categoryId: "cat4", unit: "un",       basePrice: 8.90,    minimumQuantity: 100, saleMultiple: 100, manufacturingLeadDays: 7,  imageName: "bolt.fill",                 isActive: true, stockStatus: "Em Estoque",    shortDescription: "Chumbador de aço, M16x200mm",                           technicalDescription: "Chumbador de aço carbono M16x200mm, porca e arruela incluídas.", segment: "Construção Civil",commercialNotes: "" },
];

const customPrices = [
  { companyId: "comp1", productId: "p1",  customPrice: 1750.00 },
  { companyId: "comp2", productId: "p3",  customPrice: 3000.00 },
  { companyId: "comp3", productId: "p5",  customPrice: 270.00  },
  { companyId: "comp4", productId: "p8",  customPrice: 170.00  },
];

// Note: Users must be created in Firebase Auth first (or via Admin SDK).
// This script creates the Firestore user documents only.
// Replace the IDs below with the actual Firebase Auth UIDs after creating the accounts.
const users = [
  { id: "REPLACE_WITH_ADMIN_UID",    fullName: "Fernando Almeida", email: "admin@ihfactory.com",      role: "Administrador", companyId: null,    isActive: true, mustChangePassword: false },
  { id: "REPLACE_WITH_OPERATOR_UID", fullName: "Juliana Costa",    email: "operador@ihfactory.com",   role: "Operador",      companyId: null,    isActive: true, mustChangePassword: false },
  { id: "REPLACE_WITH_CLIENT1_UID",  fullName: "Carlos Mendes",    email: "carlos@horizonte.com",     role: "Cliente",       companyId: "comp1", isActive: true, mustChangePassword: true  },
  { id: "REPLACE_WITH_CLIENT2_UID",  fullName: "Ana Ferreira",     email: "ana@progresso.com",        role: "Cliente",       companyId: "comp2", isActive: true, mustChangePassword: true  },
  { id: "REPLACE_WITH_CLIENT3_UID",  fullName: "Roberto Lima",     email: "roberto@delta.com",        role: "Cliente",       companyId: "comp3", isActive: true, mustChangePassword: true  },
  { id: "REPLACE_WITH_CLIENT4_UID",  fullName: "Marcos Oliveira",  email: "marcos@steeltech.com",     role: "Cliente",       companyId: "comp4", isActive: true, mustChangePassword: true  },
];

// ---------------------------------------------------------------------------
// Seed function
// ---------------------------------------------------------------------------
async function seed() {
  console.log("🌱 Starting IH-Factory Firestore seed...\n");
  const batch = db.batch();

  const now = admin.firestore.Timestamp.now();

  // Categories
  for (const cat of categories) {
    const { id, ...data } = cat;
    batch.set(db.collection("categories").doc(id), { ...data, createdAt: now });
    console.log(`  ✅ category: ${cat.name}`);
  }

  // Payment Rules
  for (const rule of paymentRules) {
    const { id, ...data } = rule;
    batch.set(db.collection("paymentRules").doc(id), { ...data, createdAt: now });
    console.log(`  ✅ paymentRule: ${rule.name}`);
  }

  // Companies
  for (const co of companies) {
    const { id, ...data } = co;
    batch.set(db.collection("companies").doc(id), { ...data, updatedAt: now, createdAt: now });
    console.log(`  ✅ company: ${co.tradeName}`);
  }

  // Products
  for (const p of products) {
    const { id, ...data } = p;
    batch.set(db.collection("products").doc(id), { ...data, updatedAt: now, createdAt: now });
    console.log(`  ✅ product: ${p.code} — ${p.name}`);
  }

  // Custom Prices
  for (const cp of customPrices) {
    const docId = `${cp.companyId}_${cp.productId}`;
    batch.set(db.collection("customPrices").doc(docId), cp);
    console.log(`  ✅ customPrice: ${docId} → R$ ${cp.customPrice}`);
  }

  // Users (Firestore docs only — Auth users must be pre-created)
  for (const u of users) {
    const { id, ...data } = u;
    if (id.startsWith("REPLACE")) {
      console.log(`  ⚠️  Skipping user ${u.email} — replace UID placeholder first`);
      continue;
    }
    batch.set(db.collection("users").doc(id), { ...data, createdAt: now, updatedAt: now });
    console.log(`  ✅ user: ${u.email}`);
  }

  await batch.commit();
  console.log("\n✅  Seed completed successfully!\n");
  console.log("📝 Next steps:");
  console.log("   1. Create users in Firebase Authentication manually or via Admin SDK");
  console.log("   2. Replace 'REPLACE_WITH_*_UID' in this file with the actual UIDs");
  console.log("   3. Re-run the script to create the Firestore user documents");
  process.exit(0);
}

seed().catch((err) => {
  console.error("❌ Seed failed:", err);
  process.exit(1);
});
