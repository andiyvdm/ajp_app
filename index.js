const {onSchedule} = require("firebase-functions/v2/scheduler");
const {initializeApp} = require("firebase-admin/app");
const {
  FieldValue,
  GeoPoint,
  Timestamp,
  getFirestore,
} = require("firebase-admin/firestore");

initializeApp();

const db = getFirestore();

const FINAL_STATUSES = new Set(["Delivered", "Cancelled"]);

function text(value) {
  return (value ?? "").toString().trim();
}

function isBlank(value) {
  const valueText = text(value);
  return valueText.length === 0 || valueText === "-";
}

function dateFromFirestore(value) {
  if (!value) return null;
  if (value instanceof Timestamp) return value.toDate();
  if (typeof value.toDate === "function") return value.toDate();
  if (value instanceof Date) return value;
  return null;
}

function routeText(data) {
  return [
    data.origin_city,
    data.destination_city,
    data.origin_province,
    data.destination_province,
    data.sender_address,
    data.receiver_address,
  ].map(text).join(" ").toLowerCase();
}

function isJabodetabekRoute(data) {
  const route = routeText(data);
  const hasJakarta = route.includes("jakarta") || route.includes("dki");
  const hasBekasi = route.includes("bekasi");
  const hasBogor = route.includes("bogor");
  const hasDepok = route.includes("depok");
  const hasTangerang = route.includes("tangerang");

  return hasJakarta && (hasBekasi || hasBogor || hasDepok || hasTangerang);
}

function effectiveLeadTimeDays(data) {
  if (isJabodetabekRoute(data)) return 1;

  const leadTime = Number(data.lead_time_days);
  if (Number.isFinite(leadTime) && leadTime > 0) {
    return Math.min(Math.max(Math.ceil(leadTime), 1), 7);
  }

  const createdAt = dateFromFirestore(data.created_at);
  const estimatedDeliveryText = text(data.estimated_delivery);
  const estimatedDelivery = estimatedDeliveryText
    ? new Date(`${estimatedDeliveryText}T23:59:59+07:00`)
    : null;

  if (createdAt && estimatedDelivery && !Number.isNaN(estimatedDelivery.getTime())) {
    const diffMs = estimatedDelivery.getTime() - createdAt.getTime();
    const diffDays = Math.ceil(diffMs / 86400000);
    if (diffDays > 0) return Math.min(diffDays, 7);
  }

  return 3;
}

function statusStep(status) {
  switch (status) {
    case "Pending":
    case "Pickup Requested":
    case "Dropoff Requested":
      return 1;
    case "Processing":
      return 2;
    case "Picked Up":
      return 3;
    case "In Transit":
      return 4;
    case "Arrived at Sorting Center":
      return 5;
    case "Out for Delivery":
      return 6;
    case "Delivered":
      return 7;
    default:
      return 1;
  }
}

function targetStatus(data, now) {
  const currentStatus = text(data.status);
  if (FINAL_STATUSES.has(currentStatus)) return currentStatus;

  const createdAt = dateFromFirestore(data.created_at) ||
    dateFromFirestore(data.updated_at);
  if (!createdAt) return currentStatus;

  const elapsedHours = (now.getTime() - createdAt.getTime()) / 3600000;
  const leadTimeDays = effectiveLeadTimeDays(data);

  if (elapsedHours >= leadTimeDays * 24) return "Delivered";
  if (elapsedHours >= 3) return "In Transit";
  if (elapsedHours >= 2) return "Picked Up";

  return currentStatus;
}

function estimatedDeliveryText(data) {
  const createdAt = dateFromFirestore(data.created_at);
  if (!createdAt) return null;

  const date = new Date(createdAt.getTime());
  date.setDate(date.getDate() + effectiveLeadTimeDays(data));

  const year = date.getFullYear();
  const month = `${date.getMonth() + 1}`.padStart(2, "0");
  const day = `${date.getDate()}`.padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function defaultUnitAssignment(data) {
  const route = routeText(data);
  const originProvince = text(data.origin_province);
  const destinationProvince = text(data.destination_province);

  if (
    originProvince === "Jawa Timur" ||
    destinationProvince === "Jawa Timur" ||
    route.includes("pasuruan") ||
    route.includes("surabaya") ||
    route.includes("sidoarjo") ||
    route.includes("malang")
  ) {
    return {
      driver: "Budi Santoso",
      phone: "081234567890",
      unit: "CDD Box",
      plate: "L 1234 AJP",
      locationName: "Surabaya Hub",
      location: new GeoPoint(-7.257472, 112.75209),
      distance: "780 km menuju tujuan",
    };
  }

  if (
    route.includes("jakarta") ||
    route.includes("bekasi") ||
    route.includes("depok") ||
    route.includes("bogor")
  ) {
    return {
      driver: "Andi Wijaya",
      phone: "081122334455",
      unit: "CDD Box",
      plate: "B 9021 AJP",
      locationName: "Jakarta Hub",
      location: new GeoPoint(-6.208763, 106.845599),
      distance: "45 km menuju tujuan",
    };
  }

  if (
    originProvince === "Jawa Tengah" ||
    destinationProvince === "Jawa Tengah" ||
    route.includes("semarang") ||
    route.includes("surakarta")
  ) {
    return {
      driver: "Agus Prasetyo",
      phone: "082233445566",
      unit: "Engkel Box",
      plate: "H 8123 AJP",
      locationName: "Semarang Hub",
      location: new GeoPoint(-6.966667, 110.416664),
      distance: "320 km menuju tujuan",
    };
  }

  if (
    originProvince === "DI Yogyakarta" ||
    destinationProvince === "DI Yogyakarta" ||
    route.includes("yogyakarta")
  ) {
    return {
      driver: "Rizky Aditya",
      phone: "081398765432",
      unit: "Blind Van",
      plate: "AB 2045 AJP",
      locationName: "Yogyakarta Hub",
      location: new GeoPoint(-7.801389, 110.364444),
      distance: "260 km menuju tujuan",
    };
  }

  return {
    driver: "Deni Kurniawan",
    phone: "085712345678",
    unit: "CDD Box",
    plate: "D 7812 AJP",
    locationName: "Bandung Hub",
    location: new GeoPoint(-6.917464, 107.619125),
    distance: "180 km menuju tujuan",
  };
}

function hasValidTruckLocation(data) {
  const location = data.truck_location;
  if (!location) return false;

  const lat = Number(location.latitude);
  const lng = Number(location.longitude);
  return Number.isFinite(lat) && Number.isFinite(lng) && (lat !== 0 || lng !== 0);
}

function buildUpdate(data, nextStatus) {
  const assignment = defaultUnitAssignment(data);
  const leadTimeDays = effectiveLeadTimeDays(data);
  const update = {
    status: nextStatus,
    lead_time_days: leadTimeDays,
    updated_at: FieldValue.serverTimestamp(),
  };

  const estimatedDelivery = estimatedDeliveryText(data);
  if (estimatedDelivery) update.estimated_delivery = estimatedDelivery;

  if (!FINAL_STATUSES.has(nextStatus)) {
    if (isBlank(data.truck_driver)) update.truck_driver = assignment.driver;
    if (isBlank(data.truck_phone) && isBlank(data.driver_phone)) {
      update.truck_phone = assignment.phone;
    }
    if (isBlank(data.truck_unit) && isBlank(data.unit_type)) {
      update.truck_unit = assignment.unit;
    }
    if (isBlank(data.truck_plate)) update.truck_plate = assignment.plate;
    if (isBlank(data.truck_location_name)) {
      update.truck_location_name = assignment.locationName;
    }
    if (!hasValidTruckLocation(data)) update.truck_location = assignment.location;
    if (isBlank(data.truck_distance)) update.truck_distance = assignment.distance;
    update.location_updated_at = FieldValue.serverTimestamp();
  }

  if (nextStatus === "Picked Up") {
    update.auto_picked_up = true;
    update.current_location = text(data.origin_city) || assignment.locationName;
  }

  if (nextStatus === "In Transit") {
    update.auto_in_transit = true;
    update.current_location = assignment.locationName;
  }

  if (nextStatus === "Delivered") {
    update.auto_delivered = true;
    update.delivered_at = FieldValue.serverTimestamp();
    update.current_location = text(data.destination_city) || "Alamat tujuan";
    update.truck_distance = "Paket sudah sampai tujuan";
    update.location_updated_at = FieldValue.serverTimestamp();
  }

  return update;
}

function logPayload(data, nextStatus) {
  const assignment = defaultUnitAssignment(data);

  if (nextStatus === "Picked Up") {
    return {
      status: "Picked Up",
      location: text(data.origin_city) || assignment.locationName,
      description: "Paket sudah diterima oleh unit pengiriman.",
      created_at: FieldValue.serverTimestamp(),
    };
  }

  if (nextStatus === "In Transit") {
    return {
      status: "In Transit",
      location: assignment.locationName,
      description: "Paket sedang dalam perjalanan menuju kota tujuan.",
      created_at: FieldValue.serverTimestamp(),
    };
  }

  if (nextStatus === "Delivered") {
    return {
      status: "Delivered",
      location: text(data.destination_city) || "Alamat tujuan",
      description: "Paket sudah sampai tujuan.",
      created_at: FieldValue.serverTimestamp(),
    };
  }

  return null;
}

async function updateOneShipment(doc, now) {
  const data = doc.data();
  const currentStatus = text(data.status);
  const nextStatus = targetStatus(data, now);

  if (
    !nextStatus ||
    nextStatus === currentStatus ||
    statusStep(nextStatus) <= statusStep(currentStatus)
  ) {
    return false;
  }

  const update = buildUpdate(data, nextStatus);
  await doc.ref.update(update);

  const log = logPayload(data, nextStatus);
  if (log) {
    await doc.ref.collection("tracking_logs").add(log);
  }

  return true;
}

exports.updateShipmentStatuses = onSchedule(
  {
    schedule: "every 15 minutes",
    timeZone: "Asia/Jakarta",
    region: "asia-southeast2",
    timeoutSeconds: 300,
    memory: "256MiB",
  },
  async () => {
    const now = new Date();
    const snapshot = await db.collection("shipments").limit(500).get();
    let updated = 0;

    for (const doc of snapshot.docs) {
      try {
        const didUpdate = await updateOneShipment(doc, now);
        if (didUpdate) updated += 1;
      } catch (error) {
        console.error(`Failed to update shipment ${doc.id}`, error);
      }
    }

    console.log(`Shipment scheduler updated ${updated} shipment(s).`);
  },
);
