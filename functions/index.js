
const {onDocumentCreated, onDocumentUpdated} =
  require("firebase-functions/v2/firestore");
const {initializeApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");
const logger = require("firebase-functions/logger");

initializeApp();

const db = getFirestore();

/**
 * Mengirim notifikasi ke semua token milik pengguna.
 * @param {string} uid UID penerima.
 * @param {string} title Judul notifikasi.
 * @param {string} body Isi notifikasi.
 * @param {Object} data Data tambahan notifikasi.
 * @return {Promise<void>}
 */
async function kirimNotifikasi(uid, title, body, data = {}) {
  if (!uid) {
    logger.warn("UID penerima tidak ditemukan.");
    return;
  }

  const tokenSnapshot = await db
      .collection("users")
      .doc(uid)
      .collection("fcmTokens")
      .get();

  const tokens = tokenSnapshot.docs
      .map((doc) => doc.data().token)
      .filter((token) => typeof token === "string" && token.length > 0);

  if (tokens.length === 0) {
    logger.warn(`Token FCM tidak ditemukan untuk pengguna ${uid}.`);
    return;
  }

  const response = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {
      title,
      body,
    },
    data,
    android: {
      notification: {
        channelId: "smart_canteen_channel",
      },
    },
  });

  logger.info("Hasil pengiriman notifikasi:", {
    uid,
    berhasil: response.successCount,
    gagal: response.failureCount,
  });
}

// 1. PESANAN BARU MASUK -> NOTIFIKASI PENJUAL
exports.notifikasiPesananBaru = onDocumentCreated(
    {
      document: "orders/{orderId}",
      region: "asia-southeast2",
    },
    async (event) => {
      const order = event.data.data();
      const warungId = order.warungId;
      const nomorAntrean = order.nomorAntrean ?
      order.nomorAntrean.toString() :
      "-";

      if (!warungId) {
        logger.warn("Pesanan tidak memiliki warungId.");
        return;
      }

      const sellerSnapshot = await db
          .collection("users")
          .where("warungId", "==", warungId)
          .get();

      const sellers = sellerSnapshot.docs.filter(
          (doc) => doc.data().role === "penjual",
      );

      if (sellers.length === 0) {
        logger.warn(`Penjual untuk warung ${warungId} tidak ditemukan.`);
        return;
      }

      await Promise.all(
          sellers.map((seller) => kirimNotifikasi(
              seller.id,
              "Pesanan Baru Masuk!",
              `Ada pesanan baru dengan nomor antrean ${nomorAntrean}.`,
              {
                type: "new_order",
                orderId: event.params.orderId,
              },
          )),
      );
    },
);

// 2. STATUS SIAP DIAMBIL -> NOTIFIKASI SISWA
exports.notifikasiPesananSiap = onDocumentUpdated(
    {
      document: "orders/{orderId}",
      region: "asia-southeast2",
    },
    async (event) => {
      const sebelum = event.data.before.data();
      const sesudah = event.data.after.data();

      if (
        sebelum.status === sesudah.status ||
      sesudah.status !== "Siap Diambil"
      ) {
        return;
      }

      const siswaId = sesudah.siswaId;
      const nomorAntrean = sesudah.nomorAntrean ?
      sesudah.nomorAntrean.toString() :
      "-";

      await kirimNotifikasi(
          siswaId,
          "Pesanan Siap Diambil!",
          `Pesanan dengan nomor antrean ${nomorAntrean} sudah siap. ` +
        "Silakan ambil di warung.",
          {
            type: "order_ready",
            orderId: event.params.orderId,
          },
      );
    },
);
