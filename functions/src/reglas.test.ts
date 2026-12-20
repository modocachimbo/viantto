import { test } from "node:test";
import assert from "node:assert/strict";
import {
  celularValido,
  conductorHabilitado,
  dentroDeZona,
  generarPin,
  precioPermitido,
  precioSugerido,
} from "./reglas";

test("precio sugerido usa el mínimo en viajes cortos", () => {
  assert.equal(precioSugerido("taxi", 0.5), 6);
  assert.equal(precioSugerido("mototaxi", 0), 3);
});

test("precio sugerido crece con la distancia", () => {
  assert.equal(precioSugerido("taxi", 4), 8);
  assert.equal(precioSugerido("carga", 4), 15);
});

test("no se puede ofrecer menos de la mitad del sugerido", () => {
  assert.equal(precioPermitido("taxi", 4, 4), true);
  assert.equal(precioPermitido("taxi", 4, 3), false);
  assert.equal(precioPermitido("taxi", 4, 2.5), false);
});

test("Huacho y Huaura están en la zona; Lima no", () => {
  assert.equal(dentroDeZona({ lat: -11.1067, lng: -77.605 }), true);
  assert.equal(dentroDeZona({ lat: -11.0697, lng: -77.5997 }), true);
  assert.equal(dentroDeZona({ lat: -12.0464, lng: -77.0428 }), false);
});

test("conductor habilitado durante la prueba o con pago al día", () => {
  const hoy = new Date("2027-01-10");
  assert.equal(conductorHabilitado({ pruebaHasta: new Date("2027-03-01") }, hoy), true);
  assert.equal(conductorHabilitado({ pruebaHasta: new Date("2027-01-01") }, hoy), false);
  assert.equal(
    conductorHabilitado({ pruebaHasta: new Date("2027-01-01"), pagadoHasta: new Date("2027-01-15") }, hoy),
    true,
  );
  assert.equal(conductorHabilitado(undefined, hoy), false);
});

test("el PIN tiene 4 dígitos", () => {
  assert.equal(generarPin(() => 0), "1000");
  assert.equal(generarPin(() => 0.9999), "9999");
});

test("celular de quien recibe un envío", () => {
  assert.equal(celularValido("987654321"), true);
  assert.equal(celularValido("87654321"), false);
  assert.equal(celularValido("187654321"), false);
});
