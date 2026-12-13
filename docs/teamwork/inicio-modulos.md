# Inicio de trabajo de los módulos

## Carlos
Mantener app root, tema, navegación, reglas de dominio e integración. Revisar contratos y coordinar servicios Android. No cambiar esquema de Iván unilateralmente.

## Iván David
- Rama: feat/ivan-persistence.
- Leer modelo-datos.md y contratos-repositorios.md.
- Revisar la propuesta y comunicar ajustes a Carlos antes de cerrar APIs.
- Implementar SQLite/Drift en lib/core/database y lib/data.
- No tocar UI, navegación ni main.dart.

## Jorge Alejandro
- Rama: feat/jorge-ui-calendar.
- Implementar dashboard y calendario en lib/features/dashboard y lib/features/schedule.
- Puede usar fixtures/datos de demostración inicialmente.
- No inventar repositorios ni importar Drift.
- Conectar contratos cuando Iván los confirme.

## Nelson Guillermo
- Rama: feat/nelson-catalogs.
- Implementar formularios y pantallas de asignaturas, grupos, tipos y turnos en lib/features/catalogs.
- Puede preparar validaciones independientes de persistencia.
- No crear tablas, DAOs ni repositorios.
- Usar fixtures temporales hasta que Iván entregue contratos definitivos.

## Reglas comunes
- No trabajar en main.
- Actualizar rama desde main antes de comenzar.
- No modificar archivos compartidos en paralelo.
- No introducir dependencias sin coordinar.
- Añadir pruebas y documentación.
- Abrir un PR por módulo y esperar revisión.
