const { onDocumentWritten, onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onCall } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const sgMail = require("@sendgrid/mail");

initializeApp();
const db = getFirestore();

// ---------------------------------------------------------------------------
// SendGrid Setup
// ---------------------------------------------------------------------------
// Store your SendGrid API key in Firebase Secret Manager:
//   firebase functions:secrets:set SENDGRID_API_KEY
// Then deploy: firebase deploy --only functions
const SENDGRID_API_KEY = process.env.SENDGRID_API_KEY || "";
const FROM_EMAIL        = "noreply@ihfactory.com";
const FROM_NAME         = "IH-Factory";
const FACTORY_EMAIL     = "pedidos@ihfactory.com"; // receives copies of all orders

sgMail.setApiKey(SENDGRID_API_KEY);

// ---------------------------------------------------------------------------
// Helper: send email with graceful failure (don't break the function on send error)
// ---------------------------------------------------------------------------
async function sendEmail({ to, subject, html }) {
  if (!SENDGRID_API_KEY) {
    console.warn("SENDGRID_API_KEY not set — skipping email to", to);
    return;
  }
  try {
    await sgMail.send({ to, from: { email: FROM_EMAIL, name: FROM_NAME }, subject, html });
    console.log(`Email sent → ${to} | Subject: ${subject}`);
  } catch (err) {
    console.error("SendGrid error:", err.response?.body || err.message);
  }
}

// ---------------------------------------------------------------------------
// Email Templates
// ---------------------------------------------------------------------------
function welcomeTemplate({ fullName, email, tempPassword, companyName }) {
  return `
  <div style="font-family:sans-serif;max-width:520px;margin:auto;color:#1a2030">
    <div style="background:#1a2030;padding:28px;border-radius:12px 12px 0 0;text-align:center">
      <h1 style="color:#ffffff;font-size:22px;margin:0">🏭 IH-Factory</h1>
      <p style="color:#7a9ab8;font-size:13px;margin:6px 0 0">Portal B2B da Fintih</p>
    </div>
    <div style="background:#f5f6f8;padding:32px;border-radius:0 0 12px 12px">
      <h2 style="color:#1a2030;font-size:20px">Bem-vindo, ${fullName}! 👋</h2>
      <p>Seu acesso ao portal <strong>IH-Factory</strong> foi criado para a empresa <strong>${companyName}</strong>.</p>
      <div style="background:#ffffff;padding:18px;border-radius:10px;border:1px solid #e5e7eb;margin:20px 0">
        <p style="margin:0 0 8px"><strong>E-mail:</strong> ${email}</p>
        <p style="margin:0"><strong>Senha temporária:</strong> <code style="background:#f0f0f0;padding:3px 8px;border-radius:5px">${tempPassword}</code></p>
      </div>
      <p style="color:#e53e3e;font-size:13px">⚠️ Por segurança, altere sua senha no primeiro acesso.</p>
      <p style="color:#4a5568;font-size:13px">Caso não reconheça este cadastro, entre em contato: <a href="mailto:${FACTORY_EMAIL}">${FACTORY_EMAIL}</a></p>
    </div>
  </div>`;
}

function orderStatusTemplate({ clientName, orderNumber, status, statusColor, note, estimatedDelivery }) {
  const deliveryLine = estimatedDelivery
    ? `<p><strong>Previsão de entrega:</strong> ${estimatedDelivery}</p>`
    : "";
  const noteLine = note
    ? `<div style="background:#fff7ed;padding:14px;border-radius:8px;border-left:4px solid #f59e0b;margin:16px 0">
         <strong>Nota:</strong> ${note}
       </div>`
    : "";
  return `
  <div style="font-family:sans-serif;max-width:520px;margin:auto;color:#1a2030">
    <div style="background:#1a2030;padding:28px;border-radius:12px 12px 0 0;text-align:center">
      <h1 style="color:#ffffff;font-size:22px;margin:0">🏭 IH-Factory</h1>
    </div>
    <div style="background:#f5f6f8;padding:32px;border-radius:0 0 12px 12px">
      <h2>Atualização do Pedido ${orderNumber}</h2>
      <p>Olá, <strong>${clientName}</strong>!</p>
      <p>Seu pedido foi atualizado:</p>
      <div style="background:#ffffff;padding:18px;border-radius:10px;margin:16px 0;border-left:4px solid ${statusColor}">
        <p style="margin:0;font-size:18px;font-weight:bold;color:${statusColor}">${status}</p>
      </div>
      ${deliveryLine}
      ${noteLine}
      <p style="color:#4a5568;font-size:13px">Acesse o app IH-Factory para mais detalhes.</p>
    </div>
  </div>`;
}

function paymentTemplate({ clientName, orderNumber, amount, method, stage }) {
  return `
  <div style="font-family:sans-serif;max-width:520px;margin:auto;color:#1a2030">
    <div style="background:#166534;padding:28px;border-radius:12px 12px 0 0;text-align:center">
      <h1 style="color:#ffffff;font-size:22px;margin:0">✅ Pagamento Registrado</h1>
    </div>
    <div style="background:#f5f6f8;padding:32px;border-radius:0 0 12px 12px">
      <h2>Olá, ${clientName}!</h2>
      <p>Registramos o seguinte pagamento para o pedido <strong>${orderNumber}</strong>:</p>
      <div style="background:#fff;padding:18px;border-radius:10px;border:1px solid #e5e7eb;margin:20px 0">
        <p style="margin:0 0 8px"><strong>Valor:</strong> R$ ${amount}</p>
        <p style="margin:0 0 8px"><strong>Meio:</strong> ${method}</p>
        <p style="margin:0"><strong>Etapa:</strong> ${stage}</p>
      </div>
      <p style="color:#4a5568;font-size:13px">Qualquer dúvida, entre em contato: <a href="mailto:${FACTORY_EMAIL}">${FACTORY_EMAIL}</a></p>
    </div>
  </div>`;
}

function newOrderTemplate({ orderNumber, companyName, total, items, note }) {
  const itemsHtml = items.map(i =>
    `<tr><td>${i.productName}</td><td style="text-align:center">${i.quantity}</td><td style="text-align:right">R$ ${i.unitPrice.toFixed(2)}</td><td style="text-align:right">R$ ${i.totalPrice.toFixed(2)}</td></tr>`
  ).join("");
  return `
  <div style="font-family:sans-serif;max-width:600px;margin:auto;color:#1a2030">
    <div style="background:#1a2030;padding:28px;border-radius:12px 12px 0 0;text-align:center">
      <h1 style="color:#ffffff;font-size:22px;margin:0">📦 Novo Pedido Recebido</h1>
    </div>
    <div style="background:#f5f6f8;padding:32px;border-radius:0 0 12px 12px">
      <h2>${orderNumber}</h2>
      <p><strong>Cliente:</strong> ${companyName}</p>
      <table style="width:100%;border-collapse:collapse;margin:16px 0">
        <thead>
          <tr style="background:#e5e7eb;font-size:12px">
            <th style="text-align:left;padding:8px">Produto</th>
            <th style="padding:8px">Qtd</th>
            <th style="text-align:right;padding:8px">Preço Un.</th>
            <th style="text-align:right;padding:8px">Total</th>
          </tr>
        </thead>
        <tbody style="font-size:13px">${itemsHtml}</tbody>
        <tfoot>
          <tr style="font-weight:bold;border-top:2px solid #1a2030">
            <td colspan="3" style="padding:8px">Total do Pedido</td>
            <td style="text-align:right;padding:8px">R$ ${total.toFixed(2)}</td>
          </tr>
        </tfoot>
      </table>
      ${note ? `<p><strong>Obs.:</strong> ${note}</p>` : ""}
    </div>
  </div>`;
}

// ---------------------------------------------------------------------------
// FUNCTION 1: Welcome email when a new user document is created
// ---------------------------------------------------------------------------
exports.onUserCreated = onDocumentCreated(
  { document: "users/{userId}", secrets: ["SENDGRID_API_KEY"] },
  async (event) => {
    const data = event.data.data();
    if (!data) return;

    let companyName = "Fintih";
    if (data.companyId) {
      const coSnap = await db.doc(`companies/${data.companyId}`).get();
      companyName = coSnap.data()?.tradeName || companyName;
    }

    await sendEmail({
      to: data.email,
      subject: `Bem-vindo ao IH-Factory — ${companyName}`,
      html: welcomeTemplate({
        fullName: data.fullName,
        email: data.email,
        tempPassword: data.tempPassword || "ihfactory@2024",
        companyName,
      }),
    });
  }
);

// ---------------------------------------------------------------------------
// FUNCTION 2: Notify client when order status changes
// ---------------------------------------------------------------------------
exports.onOrderStatusChanged = onDocumentWritten(
  { document: "orders/{orderId}", secrets: ["SENDGRID_API_KEY"] },
  async (event) => {
    const before = event.data.before?.data();
    const after  = event.data.after?.data();
    if (!after || !before) return;

    const oldStatus = before.orderStatus;
    const newStatus = after.orderStatus;
    if (oldStatus === newStatus) return;

    // Fetch company and user email
    const companySnap = await db.doc(`companies/${after.companyId}`).get();
    const company     = companySnap.data();
    if (!company) return;

    // Find client user linked to this company
    const usersSnap = await db.collection("users")
      .where("companyId", "==", after.companyId)
      .where("role", "==", "Cliente")
      .limit(1)
      .get();

    if (usersSnap.empty) return;
    const user = usersSnap.docs[0].data();

    const colorMap = {
      "Recebido": "#2563eb", "Em Análise Comercial": "#0891b2",
      "Em Produção": "#4f46e5", "Faturado": "#7c3aed",
      "Em Transporte": "#0891b2", "Entregue": "#16a34a",
      "Finalizado": "#15803d", "Cancelado": "#dc2626",
      "Aguardando Entrada": "#ea580c",
    };

    await sendEmail({
      to: user.email,
      subject: `Pedido ${after.orderNumber} — ${newStatus}`,
      html: orderStatusTemplate({
        clientName:       user.fullName,
        orderNumber:      after.orderNumber,
        status:           newStatus,
        statusColor:      colorMap[newStatus] || "#1a2030",
        note:             after.visibleNote || "",
        estimatedDelivery: after.estimatedDeliveryDate
          ? new Date(after.estimatedDeliveryDate * 1000).toLocaleDateString("pt-BR")
          : null,
      }),
    });

    // Also notify factory team
    await sendEmail({
      to: FACTORY_EMAIL,
      subject: `[Interno] ${after.orderNumber} → ${newStatus}`,
      html: `<p>Pedido <strong>${after.orderNumber}</strong> (${company.tradeName}) atualizado para <strong>${newStatus}</strong>.</p>`,
    });
  }
);

// ---------------------------------------------------------------------------
// FUNCTION 3: Notify client when a payment is logged
// ---------------------------------------------------------------------------
exports.onPaymentLogged = onDocumentWritten(
  { document: "orders/{orderId}", secrets: ["SENDGRID_API_KEY"] },
  async (event) => {
    const before = event.data.before?.data();
    const after  = event.data.after?.data();
    if (!before || !after) return;

    const prevCount = (before.payments || []).length;
    const newCount  = (after.payments  || []).length;
    if (newCount <= prevCount) return; // no new payment

    const newPayment = after.payments[after.payments.length - 1];

    const usersSnap  = await db.collection("users")
      .where("companyId", "==", after.companyId)
      .where("role", "==", "Cliente")
      .limit(1)
      .get();

    if (usersSnap.empty) return;
    const user = usersSnap.docs[0].data();

    await sendEmail({
      to: user.email,
      subject: `Pagamento registrado — Pedido ${after.orderNumber}`,
      html: paymentTemplate({
        clientName:  user.fullName,
        orderNumber: after.orderNumber,
        amount:      newPayment.amount.toFixed(2).replace(".", ","),
        method:      newPayment.paymentMethod,
        stage:       newPayment.stage,
      }),
    });
  }
);

// ---------------------------------------------------------------------------
// FUNCTION 4: Notify factory team when a new order is placed (callable or trigger)
// ---------------------------------------------------------------------------
exports.onNewOrder = onDocumentCreated(
  { document: "orders/{orderId}", secrets: ["SENDGRID_API_KEY"] },
  async (event) => {
    const data = event.data.data();
    if (!data) return;

    const companySnap = await db.doc(`companies/${data.companyId}`).get();
    const company     = companySnap.data();

    await sendEmail({
      to: FACTORY_EMAIL,
      subject: `🆕 Novo Pedido: ${data.orderNumber} — ${company?.tradeName || data.companyId}`,
      html: newOrderTemplate({
        orderNumber: data.orderNumber,
        companyName: company?.tradeName || data.companyId,
        total:       data.total || 0,
        items:       data.items || [],
        note:        data.visibleNote || "",
      }),
    });
  }
);

// ---------------------------------------------------------------------------
// FUNCTION 5: Callable — send welcome email manually (for admin panel)
// ---------------------------------------------------------------------------
exports.sendWelcomeEmail = onCall(
  { secrets: ["SENDGRID_API_KEY"] },
  async (request) => {
    const { email, fullName, tempPassword, companyName } = request.data;
    if (!email || !fullName) {
      throw new Error("email e fullName são obrigatórios");
    }
    await sendEmail({
      to: email,
      subject: `Bem-vindo ao IH-Factory — ${companyName}`,
      html: welcomeTemplate({ fullName, email, tempPassword: tempPassword || "ihfactory@2024", companyName }),
    });
    return { success: true };
  }
);
