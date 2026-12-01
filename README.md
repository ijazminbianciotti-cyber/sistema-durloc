# DurLock · Sistema interno de ferretería de construcción en seco

Primera versión: **Productos, Precios y Stock**, en español rioplatense, ARS y zona horaria `America/Argentina/Cordoba`. Diseño adaptado a PC y celular.

> Proyecto independiente. No reutiliza repositorios, cuentas, despliegues ni bases de datos del hotel La Posta del Jesuita.

## Funcionalidad lista

- Alta y edición de productos: código único, nombre, categoría, marca, medida, unidad, proveedor, costo, precio y stock mínimo.
- Lista con buscador, filtros, estado de reposición y exportación CSV.
- Ingresos, ajustes positivos/negativos y devoluciones. Stock no negativo y registro de cada movimiento.
- Historial con fecha y hora de Córdoba, producto, tipo, cantidad, usuario (registrado en la base) y motivo.
- Acceso con cuentas por correo y contraseña mediante Supabase Auth.
- Sincronización por base central; con Realtime habilitado, las vistas abiertas se actualizan automáticamente.
- Modo demo local sin credenciales con seis productos ficticios. **No compartir ni usar la demo como inventario real.**

**Próxima etapa (no implementada en esta versión):** presupuestos, ventas, caja, cobros parciales, saldos, reversión de anulaciones y sus respectivos historiales. La regla prevista es que cotizar no mueva existencias y que confirmar una venta genere un único descuento idempotente; las anulaciones/devoluciones generan asientos inversos sin borrar el original.

## 1. Instalación local

Requisitos: Node.js 20.19+ o 22.12+ (se recomienda Node 22/24), npm.

```bash
npm install
npm run dev
```

Abrir la dirección indicada por Vite (normalmente `http://localhost:5173`). Si no hay variables de entorno, se abre la demo. Los datos de prueba se guardan en `localStorage` **solo en el navegador actual**.

## 2. Crear la base exclusiva y habilitar usuarios

1. Crear una **cuenta o proyecto Supabase independiente** para la ferretería desde https://supabase.com/dashboard. No seleccionar ninguna base del hotel.
2. Abrir **SQL Editor** dentro de ese proyecto nuevo y ejecutar completo `supabase/schema.sql`.
3. En **Authentication > Providers > Email**, mantener activado Email y deshabilitar la inscripción pública si el sistema será solo interno. Crear cada usuario autorizado en **Authentication > Users > Add user**, idealmente con una contraseña temporal y recuperación configurada.
4. En **Database > Publications** (o Database > Replication), agregar `products` y `stock_movements` a `supabase_realtime` para actualizaciones en vivo. La aplicación igualmente vuelve a consultar después de cada escritura propia.
5. En **Project Settings > API / Data API**, copiar **Project URL** y **publishable key** (o `anon` legacy). No copiar `service_role` ni `secret` key al frontend.
6. Copiar `.env.example` como `.env` y completar:

```env
VITE_SUPABASE_URL=https://TU-PROYECTO.supabase.co
VITE_SUPABASE_ANON_KEY=TU_CLAVE_PUBLICABLE
```

7. Reiniciar `npm run dev`. Aparecerá la pantalla de ingreso. Solo personas con usuarios activos podrán ver el catálogo.

**Seguridad:** RLS permite leer/escribir únicamente a usuarios autenticados; no hay eliminación de movimientos. El cliente no recibe permiso de modificar `stock` directamente: un trigger transaccional lo modifica al registrar cada movimiento y rechaza saldos negativos. La clave pública se puede exponer al navegador porque la protección real está en RLS y los permisos de base. No usar productos reales ni datos sensibles en las pruebas.

## 3. Pruebas

```bash
npm test
npm run build
```

En modo demo:

1. Verificar seis productos ficticios, alertas de reposición y filtros.
2. Crear un producto con stock inicial **0**; editar costo y precio.
3. Registrar un ingreso de 10 unidades y comprobar stock e historial.
4. Registrar ajuste de salida de 3 unidades y devolución de 2: el stock debe quedar en 9.
5. Intentar retirar 10 unidades: debe rechazarse sin cambiar existencias.
6. Probar desde celular y PC. En demo los datos **no** se comparten; con Supabase, sí.

Para restaurar demo original, borrar almacenamiento local del sitio desde las herramientas del navegador (solo en el navegador de prueba).

**Limitación de esta etapa:** el historial muestra los últimos 500 movimientos en modo conectado; la consulta paginada y los informes avanzados quedan para la próxima iteración.

## 4. Publicar en un sitio Netlify NUEVO

1. Verificar que el repositorio `ijazminbianciotti-cyber/sistema-durloc` sea **privado** en GitHub y que la carpeta y remoto `origin` estén correctos. No reutilizar el proyecto de La Posta.
2. Subir este código exclusivamente al repositorio autorizado.
3. En https://app.netlify.com/ seleccionar **Add new project > Import an existing project > GitHub** y elegir **solo** `sistema-durloc`.
4. Configurar build `npm run build`, publish directory `dist`, Node 22 o 24.
5. En **Site configuration > Environment variables**, crear `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` con los valores de la **ferretería**. Volver a desplegar.
6. En Supabase Auth configurar **Site URL** con el dominio nuevo de Netlify para enlaces de recuperación/invitaciones. Si se usan redirecciones de correo, agregarlas a la lista permitida.
7. Ingresar con dos cuentas diferentes desde dos dispositivos y comprobar que un ingreso de mercadería actualiza ambas vistas.

**No existe un despliegue Netlify ni una base creada automáticamente** con este paquete: deben crearse en servicios nuevos con las credenciales del titular. La aplicación no debe ponerse en producción con la demo como fuente de stock.

## Organización

```
src/                  Pantallas, estilos, lógica y cliente de Supabase
supabase/schema.sql    Tablas, permisos, políticas y trigger transaccional
tests/                Pruebas automatizadas de movimientos
.env.example          Variables de entorno de ejemplo, sin secretos
```
