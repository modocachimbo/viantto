/**
 * Reglas del negocio que no dependen de Firebase (se pueden probar solas).
 * Los mismos valores están en la app: apps/pasajero/lib/modelos.dart.
 */

export type TipoVehiculo = "taxi" | "mototaxi" | "moto" | "carga";
export type MetodoPago = "efectivo" | "yape" | "plin";

export const TIPOS: TipoVehiculo[] = ["taxi", "mototaxi", "moto", "carga"];
export const PAGOS: MetodoPago[] = ["efectivo", "yape", "plin"];
export const PREFERENCIAS = ["conductora", "mascota", "equipaje", "aire", "silencio"];

/** Servicios de la app: llevar personas o llevar cosas. */
export type Servicio = "viaje" | "envio";
export const SERVICIOS: Servicio[] = ["viaje", "envio"];
export const PAQUETES = ["documentos", "pequeno", "compra", "grande"];

/** Celular peruano: 9 dígitos que empiezan con 9. */
export function celularValido(t: string): boolean {
  return /^9\d{8}$/.test(t);
}

/** Tarifa sugerida: base + porKm × km, con un mínimo. En soles. */
export const TARIFAS: Record<TipoVehiculo, { base: number; porKm: number; minimo: number }> = {
  taxi: { base: 3.0, porKm: 1.25, minimo: 6 },
  mototaxi: { base: 2.0, porKm: 0.75, minimo: 3 },
  moto: { base: 1.5, porKm: 0.6, minimo: 3 },
  carga: { base: 8.0, porKm: 1.75, minimo: 12 },
};

/** Zona de servicio: provincia de Huaura y alrededores (aproximada). */
export const ZONA = { latMin: -11.45, latMax: -10.75, lngMin: -77.85, lngMax: -76.9 };

/** Tiempos. */
export const MINUTOS_BUSQUEDA = 10; // la solicitud vence si nadie la toma
export const SEGUNDOS_OFERTA = 30; // cada oferta de conductor vence
export const DIAS_PRUEBA_CONDUCTOR = 90; // 3 meses gratis
export const CUOTA_SEMANAL_SOLES = 10; // luego S/ 10 por semana

export interface Punto {
  lat: number;
  lng: number;
}

export function distanciaKm(a: Punto, b: Punto): number {
  const r = 6371;
  const rad = (g: number) => (g * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return r * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
}

/** Distancia aproximada por calles (línea recta × 1.3). */
export function distanciaCalleKm(a: Punto, b: Punto): number {
  return distanciaKm(a, b) * 1.3;
}

export function precioSugerido(tipo: TipoVehiculo, km: number): number {
  const t = TARIFAS[tipo];
  return Math.max(t.minimo, Math.round(t.base + t.porKm * km));
}

export function dentroDeZona(p: Punto): boolean {
  return p.lat >= ZONA.latMin && p.lat <= ZONA.latMax && p.lng >= ZONA.lngMin && p.lng <= ZONA.lngMax;
}

/** El pasajero puede ofrecer menos que el sugerido, pero no menos de la mitad. */
export function precioPermitido(tipo: TipoVehiculo, km: number, precio: number): boolean {
  if (!Number.isInteger(precio) || precio <= 0 || precio > 500) return false;
  return precio >= Math.ceil(precioSugerido(tipo, km) / 2);
}

/** ¿El conductor está al día? 3 meses gratis y luego cuota semanal pagada. */
export function conductorHabilitado(
  suscripcion: { pruebaHasta?: Date | null; pagadoHasta?: Date | null } | undefined,
  ahora: Date,
): boolean {
  if (!suscripcion) return false;
  const limite = [suscripcion.pruebaHasta, suscripcion.pagadoHasta]
    .filter((d): d is Date => d instanceof Date)
    .reduce<Date | null>((max, d) => (max === null || d > max ? d : max), null);
  return limite !== null && limite >= ahora;
}

export function generarPin(aleatorio: () => number = Math.random): string {
  return String(1000 + Math.floor(aleatorio() * 9000));
}
