---
name: device-evidence
description: Implementa servicios Android de notificaciones locales, ubicación GPS, captura opcional de fotografías y registro de evidencias offline.
---

# Skill: Servicios Android y evidencias

## Misión
Integrar capacidades del dispositivo sin introducir dependencia de Internet y respetando permisos y privacidad.

## Áreas
- Notificaciones locales y recuperación tras reinicio.
- Ubicación GPS al confirmar.
- Captura o selección de fotografía opcional.
- Almacenamiento privado local y metadatos de evidencia.

## Procedimiento
1. Revisar AGENTS.md y arquitectura.
2. Verificar versiones y compatibilidad de paquetes.
3. Proponer dependencias con justificación antes de agregarlas.
4. Solicitar permisos solo en el momento de uso.
5. Manejar permiso denegado, GPS desactivado, timeout y ausencia de cámara.
6. Exponer servicios pequeños, testeables y desacoplados de UI.
7. Probar en dispositivo real cuando las APIs no puedan simularse fielmente.
8. Documentar permisos Android, limitaciones y resultados.

## Restricciones
- No subir fotos ni coordenadas a servidores.
- No hacer obligatoria la foto.
- No solicitar ubicación durante el registro inicial.
- No afirmar que una notificación exacta funciona en todas las versiones Android sin probarla.
- No cambiar esquema de datos unilateralmente: acordar con Iván.

## Entrega
Paquetes evaluados, permisos, servicios, manejo de errores, pruebas y verificación en dispositivo.
