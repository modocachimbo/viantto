/**
 * Cloud Functions de Viantto.
 *
 * Flujo de un viaje (colección "solicitudes"):
 *   buscando → aceptada → llego → en_viaje → finalizada
 *   (o cancelada / expirada)
 *
 * La app del pasajero llama: crearSolicitud, actualizarPrecio, aceptarOferta,
 * cancelarSolicitud y calificarViaje.
 * La app del conductor llama: registrarConductor, ofertar, marcarLlegada,
 * iniciarViaje (con el PIN), finalizarViaje y cancelarSolicitud.
 */
import { initializeApp } from "firebase-admin/app";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions/v2";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import {
  DIAS_PRUEBA_CONDUCTOR,
  MINUTOS_BUSQUEDA,
  MetodoPago,
  PAGOS,
  PAQUETES,
  PREFERENCIAS,
  SERVICIOS,
  Servicio,
  celularValido,
  Punto,
  SEGUNDOS_OFERTA,
  TIPOS,
  TipoVehiculo,
  conductorHabilitado,
  dentroDeZona,
  distanciaCalleKm,
  generarPin,
  precioPermitido,
  precioSugerido,
} from "./reglas";

initializeApp();
const db = getFirestore();

// Santiago de Chile: la región de Google más cercana a Huacho.
setGlobalOptions({ region: "southamerica-west1", maxInstances: 10 });

// ---------------------------------------------------------------------------
// Ayudas
// ---------------------------------------------------------------------------

function uid(req: CallableRequest): string {
  if (!req.auth) throw new HttpsError("unauthenticated", "Inicia sesión primero.");
  return req.auth.uid;
}

function texto(v: unknown, max: number): string {
  return typeof v === "string" ? v.trim().slice(0, max) : "";
}

function entero(v: unknown, nombre: string): number {
  if (typeof v !== "number" || !Number.isInteger(v)) {
    throw new HttpsError("invalid-argument", `${nombre} debe ser un número entero.`);
  }
  return v;
}

function lugar(v: unknown, nombre: string): Punto & { nombre: string; detalle: string } {
  const m = (v ?? {}) as Record<string, unknown>;
  const lat = Number(m.lat);
  const lng = Number(m.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
    throw new HttpsError("invalid-argument", `Falta la ubicación de ${nombre}.`);
  }
  const p = { lat, lng };
  if (!dentroDeZona(p)) {
    throw new HttpsError("out-of-range", `Por ahora Viantto solo funciona en Huacho y Huaura (${nombre}).`);
  }
  return { ...p, nombre: texto(m.nombre, 120), detalle: texto(m.detalle, 120) };
}

const solicitudRef = (id: string) => db.collection("solicitudes").doc(id);

async function leerSolicitud(id: unknown) {
  if (typeof id !== "string" || !id) throw new HttpsError("invalid-argument", "Falta la solicitud.");
  const snap = await solicitudRef(id).get();
  if (!snap.exists) throw new HttpsError("not-found", "El viaje no existe.");
  return { ref: snap.ref, datos: snap.data() as Record<string, any> };
}

// ---------------------------------------------------------------------------
// Pasajero
// ---------------------------------------------------------------------------

/** Publica una solicitud de viaje con el precio que ofrece el pasajero. */
export const crearSolicitud = onCall(async (req) => {
  const pasajeroId = uid(req);
  const d = (req.data ?? {}) as Record<string, unknown>;

  const tipo = d.tipoVehiculo as TipoVehiculo;
  if (!TIPOS.includes(tipo)) throw new HttpsError("invalid-argument", "Tipo de vehículo no válido.");
  const pago = d.metodoPago as MetodoPago;
  if (!PAGOS.includes(pago)) throw new HttpsError("invalid-argument", "Método de pago no válido.");

  const origen = lugar(d.origen, "origen");
  const destino = lugar(d.destino, "destino");
  const km = distanciaCalleKm(origen, destino);
  const precio = entero(d.precioOfrecido, "El precio");
  if (!precioPermitido(tipo, km, precio)) {
    throw new HttpsError("invalid-argument", "El precio está muy por debajo de lo justo para ese viaje.");
  }
  const servicio = (d.servicio ?? "viaje") as Servicio;
  if (!SERVICIOS.includes(servicio)) throw new HttpsError("invalid-argument", "Servicio no válido.");
  let envio: Record<string, string> | null = null;
  if (servicio === "envio") {
    const e = (d.envio ?? {}) as Record<string, unknown>;
    const paquete = texto(e.paquete, 20);
    if (!PAQUETES.includes(paquete)) throw new HttpsError("invalid-argument", "Tipo de paquete no válido.");
    const recibeTelefono = texto(e.recibeTelefono, 9);
    if (!celularValido(recibeTelefono)) {
      throw new HttpsError("invalid-argument", "El celular de quien recibe no es válido.");
    }
    envio = { paquete, recibeNombre: texto(e.recibeNombre, 60), recibeTelefono, detalle: texto(e.detalle, 120) };
  }
  const preferencias = Array.isArray(d.preferencias)
    ? d.preferencias.filter((p): p is string => typeof p === "string" && PREFERENCIAS.includes(p))
    : [];

  // Un pasajero no puede tener dos viajes abiertos.
  const abiertos = await db
    .collection("solicitudes")
    .where("pasajeroId", "==", pasajeroId)
    .where("estado", "in", ["buscando", "aceptada", "llego", "en_viaje"])
    .limit(1)
    .get();
  if (!abiertos.empty) {
    throw new HttpsError("failed-precondition", "Ya tienes un viaje en curso.");
  }

  const perfil = (await db.collection("usuarios").doc(pasajeroId).get()).data() ?? {};
  const ref = db.collection("solicitudes").doc();
  const pin = generarPin();
  const ahora = Timestamp.now();

  await db.runTransaction(async (tx) => {
    tx.set(ref, {
      pasajeroId,
      pasajeroNombre: texto(perfil.nombre, 60),
      pasajeroCalificacion: perfil.calificacion ?? 5,
      servicio,
      envio,
      origen,
      destino,
      distanciaKm: Math.round(km * 10) / 10,
      tipoVehiculo: tipo,
      precioOfrecido: precio,
      precioSugerido: precioSugerido(tipo, km),
      metodoPago: pago,
      preferencias,
      comentario: texto(d.comentario, 120),
      estado: "buscando",
      creadoEn: ahora,
      venceEn: Timestamp.fromMillis(ahora.toMillis() + MINUTOS_BUSQUEDA * 60_000),
    });
    // El PIN solo lo ve el pasajero; el conductor lo pide al recogerlo.
    tx.set(ref.collection("privado").doc("pin"), { pin });
  });

  return { id: ref.id, pin };
});

/** El pasajero cambia su oferta mientras espera. */
export const actualizarPrecio = onCall(async (req) => {
  const pasajeroId = uid(req);
  const { ref, datos } = await leerSolicitud(req.data?.solicitudId);
  if (datos.pasajeroId !== pasajeroId) throw new HttpsError("permission-denied", "No es tu viaje.");
  if (datos.estado !== "buscando") throw new HttpsError("failed-precondition", "El viaje ya no está buscando.");
  const precio = entero(req.data?.precio, "El precio");
  if (!precioPermitido(datos.tipoVehiculo, datos.distanciaKm, precio)) {
    throw new HttpsError("invalid-argument", "Ese precio no es válido.");
  }
  await ref.update({ precioOfrecido: precio, actualizadoEn: FieldValue.serverTimestamp() });
  return { ok: true };
});

/** El pasajero acepta una oferta: el viaje queda asignado a ese conductor. */
export const aceptarOferta = onCall(async (req) => {
  const pasajeroId = uid(req);
  const solicitudId = req.data?.solicitudId;
  const ofertaId = req.data?.ofertaId;
  if (typeof ofertaId !== "string") throw new HttpsError("invalid-argument", "Falta la oferta.");

  await db.runTransaction(async (tx) => {
    const ref = solicitudRef(String(solicitudId));
    const sol = await tx.get(ref);
    const ofertaRef = ref.collection("ofertas").doc(ofertaId);
    const oferta = await tx.get(ofertaRef);
    if (!sol.exists || !oferta.exists) throw new HttpsError("not-found", "La oferta ya no existe.");
    const s = sol.data()!;
    const o = oferta.data()!;
    if (s.pasajeroId !== pasajeroId) throw new HttpsError("permission-denied", "No es tu viaje.");
    if (s.estado !== "buscando") throw new HttpsError("failed-precondition", "El viaje ya fue asignado.");
    if (o.estado !== "activa" || (o.vence as Timestamp).toMillis() < Date.now()) {
      throw new HttpsError("deadline-exceeded", "Esa oferta venció. Elige otra.");
    }
    const conductorRef = db.collection("conductores").doc(o.conductorId);
    const conductor = await tx.get(conductorRef);
    if (conductor.data()?.ocupado) {
      throw new HttpsError("failed-precondition", "Ese conductor acaba de tomar otro viaje.");
    }

    const otras = await tx.get(ref.collection("ofertas").where("estado", "==", "activa"));
    tx.update(ref, {
      estado: "aceptada",
      conductorId: o.conductorId,
      conductor: o.conductor,
      precioFinal: o.precio,
      minutos: o.minutosLlegada ?? null,
      aceptadaEn: FieldValue.serverTimestamp(),
    });
    otras.docs.forEach((d) =>
      tx.update(d.ref, { estado: d.id === ofertaId ? "aceptada" : "descartada" }),
    );
    tx.update(conductorRef, { ocupado: true, viajeActual: ref.id });
  });
  return { ok: true };
});

/** Pasajero o conductor cancelan. */
export const cancelarSolicitud = onCall(async (req) => {
  const quien = uid(req);
  const { ref, datos } = await leerSolicitud(req.data?.solicitudId);
  const esPasajero = datos.pasajeroId === quien;
  const esConductor = datos.conductorId === quien;
  if (!esPasajero && !esConductor) throw new HttpsError("permission-denied", "No es tu viaje.");
  if (!["buscando", "aceptada", "llego"].includes(datos.estado)) {
    throw new HttpsError("failed-precondition", "Este viaje ya no se puede cancelar.");
  }
  const lote = db.batch();
  lote.update(ref, {
    estado: "cancelada",
    canceladoPor: esPasajero ? "pasajero" : "conductor",
    motivo: texto(req.data?.motivo, 200),
    canceladoEn: FieldValue.serverTimestamp(),
  });
  if (datos.conductorId) {
    lote.update(db.collection("conductores").doc(datos.conductorId), {
      ocupado: false,
      viajeActual: FieldValue.delete(),
    });
  }
  await lote.commit();
  return { ok: true };
});

/** Calificación, propina y conductor favorito, al terminar. */
export const calificarViaje = onCall(async (req) => {
  const pasajeroId = uid(req);
  const { ref, datos } = await leerSolicitud(req.data?.solicitudId);
  if (datos.pasajeroId !== pasajeroId) throw new HttpsError("permission-denied", "No es tu viaje.");
  if (datos.estado !== "finalizada") throw new HttpsError("failed-precondition", "El viaje aún no termina.");
  if (datos.calificado) return { ok: true };
  const estrellas = entero(req.data?.estrellas, "Las estrellas");
  if (estrellas < 1 || estrellas > 5) throw new HttpsError("invalid-argument", "Califica de 1 a 5.");
  const propina = Math.max(0, Math.min(50, Number(req.data?.propina) || 0));

  const conductorRef = db.collection("conductores").doc(datos.conductorId);
  await db.runTransaction(async (tx) => {
    const c = (await tx.get(conductorRef)).data() ?? {};
    const n = (c.calificaciones ?? 0) + 1;
    const promedio = ((c.calificacion ?? 5) * (n - 1) + estrellas) / n;
    tx.update(conductorRef, {
      calificacion: Math.round(promedio * 100) / 100,
      calificaciones: n,
    });
    tx.update(ref, { calificado: true, estrellas, propina });
    if (req.data?.favorito === true) {
      tx.set(
        db.collection("usuarios").doc(pasajeroId).collection("favoritos").doc(datos.conductorId),
        { desde: FieldValue.serverTimestamp(), nombre: datos.conductor?.nombre ?? "" },
      );
    }
  });
  return { ok: true };
});

// ---------------------------------------------------------------------------
// Conductor
// ---------------------------------------------------------------------------

/** Alta de conductor: empieza con 3 meses gratis. Queda pendiente de verificación. */
export const registrarConductor = onCall(async (req) => {
  const conductorId = uid(req);
  const d = (req.data ?? {}) as Record<string, unknown>;
  const tipo = d.tipo as TipoVehiculo;
  if (!TIPOS.includes(tipo)) throw new HttpsError("invalid-argument", "Tipo de vehículo no válido.");
  const ref = db.collection("conductores").doc(conductorId);
  const previo = await ref.get();
  const prueba = Timestamp.fromMillis(Date.now() + DIAS_PRUEBA_CONDUCTOR * 86_400_000);
  await ref.set(
    {
      nombre: texto(d.nombre, 60),
      telefono: req.auth?.token.phone_number ?? "",
      tipo,
      vehiculo: texto(d.vehiculo, 60),
      placa: texto(d.placa, 12).toUpperCase(),
      mujer: d.mujer === true,
      numeroYape: texto(d.numeroYape, 9) || null,
      numeroPlin: texto(d.numeroPlin, 9) || null,
      ...(previo.exists
        ? {}
        : {
            verificado: false, // lo aprueba el administrador tras revisar DNI, licencia y SOAT
            calificacion: 5,
            calificaciones: 0,
            viajes: 0,
            enLinea: false,
            ocupado: false,
            suscripcion: { pruebaHasta: prueba, pagadoHasta: null },
            creadoEn: FieldValue.serverTimestamp(),
          }),
    },
    { merge: true },
  );
  return { ok: true, pruebaHasta: prueba.toDate().toISOString() };
});

/** El conductor hace una oferta (igual al precio del pasajero o una contraoferta). */
export const ofertar = onCall(async (req) => {
  const conductorId = uid(req);
  const precio = entero(req.data?.precio, "El precio");
  const minutos = Math.max(1, Math.min(60, Number(req.data?.minutosLlegada) || 5));

  const conductorSnap = await db.collection("conductores").doc(conductorId).get();
  const c = conductorSnap.data();
  if (!c) throw new HttpsError("permission-denied", "Primero regístrate como conductor.");
  if (!c.verificado) throw new HttpsError("permission-denied", "Tu cuenta aún está en revisión.");
  const sus = c.suscripcion ?? {};
  const habilitado = conductorHabilitado(
    { pruebaHasta: sus.pruebaHasta?.toDate?.() ?? null, pagadoHasta: sus.pagadoHasta?.toDate?.() ?? null },
    new Date(),
  );
  if (!habilitado) throw new HttpsError("permission-denied", "Tu suscripción venció. Renuévala para seguir.");
  if (c.ocupado) throw new HttpsError("failed-precondition", "Termina tu viaje actual primero.");

  const { ref, datos } = await leerSolicitud(req.data?.solicitudId);
  if (datos.estado !== "buscando") throw new HttpsError("failed-precondition", "El viaje ya fue tomado.");
  if (datos.tipoVehiculo !== c.tipo) throw new HttpsError("failed-precondition", "Tu vehículo no es del tipo pedido.");
  if (datos.preferencias?.includes("conductora") && !c.mujer) {
    throw new HttpsError("failed-precondition", "La pasajera pidió conductora mujer.");
  }
  if (precio < datos.precioOfrecido) throw new HttpsError("invalid-argument", "No puedes ofrecer menos que el pasajero.");
  if (precio > datos.precioOfrecido * 2 + 5) throw new HttpsError("invalid-argument", "La contraoferta es demasiado alta.");

  await ref.collection("ofertas").doc(conductorId).set({
    conductorId,
    conductor: {
      nombre: c.nombre,
      calificacion: c.calificacion ?? 5,
      viajes: c.viajes ?? 0,
      vehiculo: c.vehiculo,
      placa: c.placa,
      tipo: c.tipo,
      verificado: true,
      mujer: c.mujer ?? false,
      telefono: c.telefono ?? "",
      numeroYape: c.numeroYape ?? null,
      numeroPlin: c.numeroPlin ?? null,
      qrYapeUrl: c.qrYapeUrl ?? null,
      qrPlinUrl: c.qrPlinUrl ?? null,
    },
    precio,
    esContraoferta: precio > datos.precioOfrecido,
    minutosLlegada: minutos,
    estado: "activa",
    creadoEn: FieldValue.serverTimestamp(),
    vence: Timestamp.fromMillis(Date.now() + SEGUNDOS_OFERTA * 1000),
  });
  return { ok: true };
});

async function viajeDelConductor(req: CallableRequest) {
  const conductorId = uid(req);
  const s = await leerSolicitud(req.data?.solicitudId);
  if (s.datos.conductorId !== conductorId) throw new HttpsError("permission-denied", "No es tu viaje.");
  return s;
}

/** El conductor avisa que llegó al punto de recojo. */
export const marcarLlegada = onCall(async (req) => {
  const { ref, datos } = await viajeDelConductor(req);
  if (datos.estado !== "aceptada") throw new HttpsError("failed-precondition", "Estado no válido.");
  await ref.update({ estado: "llego", minutos: 0, llegoEn: FieldValue.serverTimestamp() });
  return { ok: true };
});

/** El viaje empieza solo si el conductor escribe el PIN que le dice el pasajero. */
export const iniciarViaje = onCall(async (req) => {
  const { ref, datos } = await viajeDelConductor(req);
  if (!["aceptada", "llego"].includes(datos.estado)) throw new HttpsError("failed-precondition", "Estado no válido.");
  const pin = (await ref.collection("privado").doc("pin").get()).data()?.pin;
  if (String(req.data?.pin ?? "") !== pin) throw new HttpsError("permission-denied", "El PIN no coincide.");
  await ref.update({ estado: "en_viaje", iniciadoEn: FieldValue.serverTimestamp() });
  return { ok: true };
});

/** Fin del viaje: el conductor queda libre. */
export const finalizarViaje = onCall(async (req) => {
  const { ref, datos } = await viajeDelConductor(req);
  if (datos.estado !== "en_viaje") throw new HttpsError("failed-precondition", "Estado no válido.");
  const lote = db.batch();
  lote.update(ref, {
    estado: "finalizada",
    minutos: 0,
    finalizadoEn: FieldValue.serverTimestamp(),
    pagoConfirmado: req.data?.pagoConfirmado === true,
  });
  lote.update(db.collection("conductores").doc(datos.conductorId), {
    ocupado: false,
    viajeActual: FieldValue.delete(),
    viajes: FieldValue.increment(1),
  });
  await lote.commit();
  return { ok: true };
});

// ---------------------------------------------------------------------------
// Tareas programadas
// ---------------------------------------------------------------------------

/** Cada 5 minutos cierra las solicitudes que nadie tomó. */
export const expirarSolicitudes = onSchedule(
  { schedule: "every 5 minutes", timeZone: "America/Lima" },
  async () => {
    const vencidas = await db
      .collection("solicitudes")
      .where("estado", "==", "buscando")
      .where("venceEn", "<", Timestamp.now())
      .limit(400)
      .get();
    if (vencidas.empty) return;
    const lote = db.batch();
    vencidas.docs.forEach((d) => lote.update(d.ref, { estado: "expirada" }));
    await lote.commit();
  },
);
