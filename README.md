# Pizarrón colaborativo – Rebates

Aplicación web para la actividad virtual **“Rebates que abren posibilidades”** de la capacitación Recupero de Mora.

## Archivos
- `index.html`: pizarrón colaborativo, adaptable a celular y computadora.
- `supabase-setup.sql`: creación de tabla, permisos públicos controlados por RLS y habilitación de Realtime.

## Configuración inicial de Supabase
1. Abrí tu proyecto en Supabase.
2. Entrá a **SQL Editor** y elegí **New query**.
3. Copiá el contenido completo de `supabase-setup.sql`, pegalo y ejecutalo con **Run**.
4. Abrí `index.html` desde GitHub Pages para probar el pizarrón.

## Publicar con GitHub Pages
En GitHub: **Settings → Pages → Build and deployment → Deploy from a branch**. Elegí la rama `main` y la carpeta `/ (root)`, y guardá.

## Acceso y privacidad
No requiere crear cuentas. Cada participante escribe su nombre o iniciales. Cualquier persona que tenga el enlace puede leer y publicar; por eso no debe compartirse información personal, datos de asociados ni información confidencial. La política de base de datos permite lectura e inserción anónimas, pero no edición ni borrado desde la aplicación.

La publishable key de Supabase está diseñada para uso en el navegador. Nunca incluir una `service_role` key ni credenciales secretas en este repositorio.
