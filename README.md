# TrasladoSeguro

Aplicación móvil (Flutter, Android) para una empresa de logística que traslada autos nuevos desde el patio de un concesionario hasta el punto de entrega. Si el auto sufre un choque o el conductor comete una infracción durante el traslado, la empresa paga el daño o la multa; por eso la app vigila la conducción.

La app tiene dos roles, sin autenticación:

- **Conductor:** comparte su posición cada 15 s y detecta frenazos bruscos con el acelerómetro.
- **Supervisor de operaciones:** ve el vehículo en el mapa en tiempo real, consulta cuánto falta para llegar y conversa con el conductor por chat.

Al llegar a 50 m o menos del punto de entrega, el conductor y el supervisor ven un aviso de llegada y el chat recibe un mensaje del sistema.

El supervisor ve avisos de conexión: **sin conexión con el servidor** (su propio teléfono), **señal del vehículo perdida** (más de 45 s sin posiciones con la sesión del conductor activa) y **conductor fuera de línea** (salió con "Salir"; se registra en la tabla `driver_sessions`).

Regla de negocio: un frenazo aislado solo se registra. **Dos frenazos en menos de un minuto** son conducción peligrosa: el supervisor recibe un aviso en pantalla y el chat muestra un mensaje del sistema.

**Punto de entrega:** latitud `-0.2105`, longitud `-78.4910` (Quito).

## Documentación

| Documento | Contenido |
|---|---|
| [Guia de Uso.md](Guia%20de%20Uso.md) | Manual para conductor y supervisor, modo simulación y solución de problemas. |
| [Verificación.md](Verificación.md) | Una fila por escenario: cómo se probó (sensor real o simulado), resultado y evidencia. |
| [docs/evidencias/](docs/evidencias/) | Capturas de pantalla de las pruebas. |
| [supabase/schema.sql](supabase/schema.sql) | Esquema de la base de datos. |

## Tecnologías

| Área | Tecnología |
|---|---|
| App | Flutter 3.50 / Dart 3.14 (`material_ui`) |
| Estado | `flutter_bloc` (Cubits) |
| Base de datos y tiempo real | Supabase (`supabase_flutter`) con Realtime |
| Mapa | OpenStreetMap con `flutter_map` |
| Rutas, distancia y tiempo | **Valhalla** (principal) y **OSRM** (respaldo). Ambos son servidores públicos y gratuitos |
| Sensores | `sensors_plus` (acelerómetro) y `geolocator` (GPS y permisos) |
| Ícono y pantalla nativa | `flutter_launcher_icons` y `flutter_native_splash` |

## Arquitectura

Clean Architecture separada por features. Cada feature tiene las capas `domain` (entidades, contratos, casos de uso), `data` (fuentes de datos, modelos, implementaciones) y `presentation` (cubits, páginas, widgets).

```
lib/
├── main.dart                 # Arranque, pantalla de carga e inyección de dependencias
├── core/
│   ├── config/               # AppConfig: valores fijos (Supabase, conductor, punto de entrega, umbrales)
│   ├── di/                   # AppDependencies: composición de repositorios
│   ├── simulation/           # SimulationSettings: interruptores del modo simulación
│   ├── theme/                # Tema neobrutalista (colores de señalización vial)
│   ├── utils/                # Formateo de horas, distancias y duraciones
│   └── widgets/              # NeoBox, NeoButton, TruckLoader, logo (CustomPainter)
└── features/
    ├── role_selection/       # Inicio: elección de rol y panel de simulación
    ├── splash/               # Pantalla de carga con el camión animado
    ├── driver/               # Pantalla del conductor (compone tracking + braking)
    ├── supervisor/           # Pantalla del supervisor (compone tracking + braking + eta)
    ├── tracking/             # GPS real o simulado, envío cada 15 s, posición en vivo, llegada
    ├── braking/              # Acelerómetro, detector de frenazos, regla de 1 minuto, alertas
    ├── eta/                  # Proveedores de rutas con respaldo automático Valhalla → OSRM
    └── chat/                 # Mensajes en tiempo real y mensajes del sistema
```

Decisiones de diseño:

- **Detección de frenazos:** un filtro paso bajo separa la gravedad de la aceleración, así que la detección no depende de cómo esté orientado el teléfono en el soporte. Se considera frenazo una fuerza neta de **6 m/s²** o más. Un enfriamiento de 3 s evita contar el mismo frenazo dos veces.
- **Regla de conducción peligrosa:** se evalúa contra el último frenazo **guardado en la base de datos**, así que funciona aunque la app se reinicie. Los registros se procesan en serie para que cada frenazo vea al anterior.
- **Respaldo de rutas:** si Valhalla falla o tarda más de 8 s, responde OSRM. Un proveedor que falla se omite durante 2 minutos. El mensaje "No se pudo calcular el tiempo de llegada" aparece solo si fallan los dos.

## Puesta en marcha

### 1. Base de datos (Supabase)

En el **SQL Editor** del proyecto de Supabase, ejecuta completo [supabase/schema.sql](supabase/schema.sql). El script crea:

- las tablas `positions`, `brakes`, `alerts` y `messages`;
- los `GRANT` para el rol `anon` (el proyecto no expone tablas nuevas automáticamente);
- políticas RLS abiertas, porque la app no tiene autenticación;
- la publicación de las cuatro tablas en `supabase_realtime`.

Se puede ejecutar varias veces sin problema.

La URL y la clave pública (publishable key) están en [lib/core/config/app_config.dart](lib/core/config/app_config.dart).

### 2. Ejecutar y compilar

```bash
flutter pub get
flutter run                     # en un emulador o teléfono Android
flutter build apk --release     # genera build/app/outputs/flutter-apk/app-release.apk
```

Permisos de Android declarados: internet y ubicación (precisa y aproximada).

### 3. Pruebas

```bash
flutter test      # 25 pruebas: regla de 1 minuto, detector, filtro de gravedad,
                  # RegisterBrake, respaldo de rutas, polilíneas, llegada y sensor en reposo
flutter analyze   # análisis estático
```

## Modo simulación

En la pantalla de inicio hay interruptores para probar todas las funciones sin conducir:

| Interruptor | Efecto |
|---|---|
| Sensor y GPS simulados | Acelerómetro con vibración de marcha; el vehículo avanza del patio a la entrega en unos 5 min y al llegar se detiene (sensor en reposo) |
| Negar permiso de ubicación | Simula que el conductor negó el permiso |
| Falla Valhalla | Fuerza el uso del respaldo OSRM |
| Falla OSRM | Junto con el anterior, simula que ningún servicio de rutas responde |

Además, la pantalla del conductor tiene el botón **Simular frenazo**, que funciona tanto con el sensor real como con el simulado.

## Logo

El logo, un camión portavehículos sobre fondo amarillo, se dibuja en código con un `CustomPainter` en [lib/core/widgets/brand/truck_painter.dart](lib/core/widgets/brand/truck_painter.dart). Lo usan la app y la animación de carga. Para regenerar los PNG del ícono y de la pantalla nativa:

```bash
flutter test tool/generate_brand_assets_test.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
