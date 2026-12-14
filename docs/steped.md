# Diario del proyecto: process mining P2P

## Paso 1: base de datos y esquema
**Objetivo:**
**Código:** sql/01_schema.sql
**Qué aprendí:**
**Problemas y solución:**

## Paso 2: tabla EKKO
**Objetivo:**
**Código:** sql/02_create_ekko.sql
**Qué aprendí:**
**Problemas y solución:**

## Paso 3: tabla EKPO
**Objetivo:**
**Código:** sql/03_create_ekpo.sql
**Qué aprendí:**
**Problemas y solución:**

## Paso 4: tabla EBAN
**Objetivo:**
**Código:** sql/04_create_eban.sql
**Qué aprendí:**
**Problemas y solución:**

## Paso 5: tabla EKBE
**Objetivo:**
**Código:** sql/05_create_ekbe.sql
**Qué aprendí:**
vgabe: es lo que distingue el tipo de movimiento. Con 1 la fila es una entrada de mercancía y con 2 es una factura. Un mismo pedido puede tener varias de cada tipo, por ejemplo dos entradas parciales.
cputm de tipo time: es la primera tabla con hora, no solo fecha. Esto da timestamps precisos y evita empates entre eventos del mismo día.
Clave primaria de 7 columnas: el historial puede tener muchos movimientos para la misma posición, así que hace falta esta combinación para identificar cada fila.
belnr + gjahr: identifican el documento. Más adelante, el pago se enlazará con la factura a través de esta pareja.
**Problemas y solución:**
