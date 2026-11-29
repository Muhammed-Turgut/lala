/**
 * Lala App - Firebase Cloud Functions DeepSeek AI Entegrasyonu & Öğretmen Hafıza Sistemi
 *
 * Bu şablon, DeepSeek API anahtarını (sk-8641967b94f34c2893dbf6634da278d4) Firebase sunucusunda
 * güvenli bir şekilde saklamak ve istekleri Cloud Function üzerinden yürütmek isteyen geliştiriciler içindir.
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const axios = require("axios");

if (!admin.apps.length) {
  admin.initializeApp();
}

const DEEPSEEK_API_KEY = "sk-8641967b94f34c2893dbf6634da278d4";
const DEEPSEEK_API_URL = "https://api.deepseek.com/chat/completions";

exports.askDeepSeekAi = functions.https.onCall(async (data, context) => {
  // 1. Oturum Kontrolü
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Bu işlemi gerçekleştirmek için oturum açmalısınız."
    );
  }

  const teacherUid = context.auth.uid;
  const userQuery = data.userQuery;

  if (!userQuery || typeof userQuery !== "string") {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Geçerli bir soru girilmelidir."
    );
  }

  try {
    // 2. Firestore Öğretmen Bilgisi ve Hafıza Grafiği (Memory Graph) Sorgulama
    const teacherDoc = await admin.firestore().collection("teachers").doc(teacherUid).get();
    const teacherData = teacherDoc.exists ? teacherDoc.data() : {};
    const teacherName = `${teacherData.firstName || "Canan"} ${teacherData.lastName || "Öğretmen"}`;

    const graphDoc = await admin.firestore()
      .collection("teachers")
      .doc(teacherUid)
      .collection("memory_graph")
      .doc("main")
      .get();

    const graphData = graphDoc.exists ? graphDoc.data() : {};

    // 3. System Prompt Oluşturma
    let systemPrompt = `Sen Lala uygulamasının Öğretmen Yapay Zekâ Asistanısın. 🤖\n`;
    systemPrompt += `Konuştuğun Öğretmen: ${teacherName} (${teacherData.subject || "Sınıf Öğretmeni"})\n`;
    systemPrompt += `Öğretmenin Hafıza Grafiği (Memory Graph):\n`;
    systemPrompt += `Genel Özet: ${graphData.summary || "Yeni öğretmen profili."}\n`;

    if (graphData.studentInsights) {
      systemPrompt += `Öğrenci Düğümleri: ${JSON.stringify(graphData.studentInsights)}\n`;
    }
    if (graphData.courseInsights) {
      systemPrompt += `Ders Düğümleri: ${JSON.stringify(graphData.courseInsights)}\n`;
    }

    // 4. DeepSeek API Çağrısı
    const apiResponse = await axios.post(
      DEEPSEEK_API_URL,
      {
        model: "deepseek-chat",
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userQuery },
        ],
        temperature: 0.7,
      },
      {
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${DEEPSEEK_API_KEY}`,
        },
      }
    );

    const replyText = apiResponse.data.choices[0].message.content;

    // 5. Arka Planda Hafıza Grafiğini Güncelleme (Distillation)
    if (userQuery.toLowerCase().includes("zeynep") || userQuery.toLowerCase().includes("4-a")) {
      await admin.firestore()
        .collection("teachers")
        .doc(teacherUid)
        .collection("memory_graph")
        .doc("main")
        .set(
          {
            summary: `Öğretmen ${teacherName} için aktif öğrenci ve ders tespitleri güncellendi.`,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true }
        );
    }

    return { reply: replyText };
  } catch (error) {
    console.error("DeepSeek Cloud Function Error:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Yapay zekâ yanıt verirken bir hata oluştu."
    );
  }
});
