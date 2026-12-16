# Guía de uso — TrasladoSeguro

TrasladoSeguro acompaña el traslado de un auto nuevo desde el patio del concesionario hasta el punto de entrega.
- **Conductor:** su teléfono, en el soporte del auto, comparte la posición y detecta frenazos bruscos.
- **Supervisor de operaciones:** ve el vehículo en el mapa, sabe cuánto falta para llegar y conversa con el conductor por chat.

---

## 1. Instalación

1. Copia `app-release.apk` al teléfono Android. Está en `build/app/outputs/flutter-apk/` dentro del proyecto.
2. Ábrelo y acepta "Instalar apps de origen desconocido" si el teléfono lo pide.
3. Abre **TrasladoSeguro** (ícono amarillo con un camión portavehículos).
4. El teléfono necesita conexión a internet.

Al abrir, aparece una pantalla de carga con un camión en movimiento mientras la app se conecta con el servidor. Después llega la pantalla de inicio.

## 2. Pantalla de inicio

Hay dos botones:
- **Entrar como conductor**
- **Entrar como supervisor**

No hay usuario ni contraseña: cada teléfono elige su rol. Debajo está el panel **Modo simulación**, que sirve para hacer pruebas (ver la sección 6).

## 3. Conductor

### Antes de salir
1. Coloca el teléfono en el soporte del auto.
2. Presiona **Entrar como conductor**.
3. Cuando Android pida el permiso de ubicación, elige **Mientras se usa la app**.

### Qué ves en pantalla
- **Posición en vivo:** la app guarda tu ubicación cada **15 segundos** y muestra a qué distancia en línea recta está el punto de entrega. Se ven las posiciones enviadas, la cuenta regresiva del próximo envío y la última coordenada. La etiqueta indica **GPS REAL** o **GPS SIMULADO**.
- **Acelerómetro:** las lecturas X, Y y Z se actualizan en vivo. La barra **Fuerza neta** muestra la fuerza del movimiento sin la gravedad, y la línea negra marca el umbral de frenazo (6 m/s²). La etiqueta indica **SENSOR REAL** o **SENSOR SIMULADO**.
- **Simular frenazo:** registra un frenazo sin frenar de verdad. Sirve para pruebas.
- **Frenazos registrados:** la lista de frenazos de la sesión, con hora, fuerza, ubicación y si fue **AISLADO** o **ALERTA**.

### Cómo se tratan los frenazos

| Situación | Qué pasa |
|---|---|
| Un frenazo y ninguno en el último minuto (por ejemplo, un semáforo) | Se guarda con la posición. **No** se avisa al supervisor. |
| Un segundo frenazo **antes** de que pase un minuto del anterior | Conducción peligrosa: el supervisor recibe un **aviso en su pantalla** y en el chat aparece un **mensaje del sistema**. |
| El siguiente frenazo llega **después** de más de un minuto | Se guarda como aislado y **no** se avisa al supervisor. |

### Si negaste el permiso de ubicación
La app no se cierra. Muestra para qué se necesita la ubicación:
- que el supervisor vea el vehículo en el mapa,
- calcular cuánto falta para llegar,
- registrar dónde ocurre cada frenazo.

Presiona **Volver a pedir permiso**. Si Android ya no muestra el diálogo, usa **Abrir ajustes** y activa la ubicación para TrasladoSeguro. Mientras tanto puedes seguir usando el sensor y el chat.

### Llegada al punto de entrega
Cuando el vehículo queda a **50 m o menos** del punto de entrega:
- aparece en verde **LLEGASTE AL PUNTO DE ENTREGA**;
- se envía al chat **un** mensaje del sistema de llegada, con la hora y la ubicación, y el supervisor ve el aviso;
- si usas el sensor simulado, el acelerómetro pasa a reposo (solo mide la gravedad) y aparece **VEHÍCULO DETENIDO · SENSOR EN REPOSO**. El sensor real no cambia, porque mide el teléfono físico.

Después de entregar el vehículo, presiona **Salir**.

### Chat y salida
- **Abrir chat con supervisor:** abre la conversación.
- **Salir** (arriba a la derecha): vuelve al inicio y la app **deja de enviar posiciones**.

## 4. Supervisor

1. Presiona **Entrar como supervisor**.
2. **Aviso de conducción brusca:** aparece en rojo arriba de la pantalla cuando el conductor frena bruscamente dos veces en menos de un minuto. Indica la hora, los dos frenazos y la ubicación. Presiona **Entendido** para descartarlo.
3. **Avisos de conexión:**
   - **SIN CONEXIÓN CON EL SERVIDOR** (rojo): tu propio teléfono perdió internet; los datos pueden estar desactualizados. Desaparece solo al reconectar.
   - **SE PERDIÓ LA SEÑAL DEL VEHÍCULO**: el conductor sigue en su pantalla pero no llegan posiciones desde hace más de 45 s (su teléfono puede estar sin conexión). La insignia del mapa cambia a **SIN SEÑAL · hace X**.
   - **CONDUCTOR FUERA DE LÍNEA**: el conductor presionó **Salir**; no es una falla.
   Vehículo en el punto de entrega: aviso verde que aparece en vivo cuando la última posición del vehículo está a 50 m o menos de la entrega.
4. **Vehículo en el mapa:** es un mapa de OpenStreetMap con dos marcadores:
   - **VEHÍCULO** (amarillo): se mueve solo cada vez que llega una posición nueva; no hace falta recargar. La insignia **EN VIVO · n** cuenta cuántas posiciones llegaron.
   - **ENTREGA** (negro): fijo, en el punto de entrega (latitud -0.2105, longitud -78.4910).
   - La línea azul es la ruta por carretera. El botón con el ícono de enfoque vuelve a encuadrar el vehículo y la entrega.
5. **Tiempo estimado de llegada:** muestra la **distancia** y el **tiempo** que faltan por carretera. Se calcula al abrir la pantalla y cada vez que presionas **Actualizar**. También indica si la ruta tiene peaje o autopista, y qué servicio respondió:
   - **Valhalla** es el principal.
   - **OSRM** es el respaldo y se usa automáticamente si Valhalla falla.
   - Si ninguno responde, aparece **"No se pudo calcular el tiempo de llegada"** con el botón **Reintentar**.
6. **Abrir chat con conductor** abre la conversación. **Salir** vuelve al inicio.

## 5. Chat

- Los mensajes llegan **en tiempo real**: si el otro rol escribe, su mensaje aparece sin recargar.
- Al abrir el chat ves el **historial completo en orden**.
- Tipos de mensaje:
  - **Tus mensajes:** burbujas amarillas a la derecha.
  - **Mensajes del otro rol:** burbujas blancas a la izquierda.
  - **Mensajes del sistema** (alertas de conducción brusca y aviso de llegada): bloque negro a todo el ancho, con franja roja y la etiqueta **MENSAJE DEL SISTEMA**.
- Escribe en el campo inferior y presiona **Enviar**.

## 6. Modo simulación (para pruebas)

Está en la pantalla de inicio. Sirve para probar todas las funciones sin conducir y sin sensores. Configúralo **antes** de entrar a un rol.

| Interruptor | Efecto |
|---|---|
| **Sensor y GPS simulados** | El acelerómetro genera la vibración normal de la marcha. El vehículo avanza solo desde el patio del concesionario hasta el punto de entrega en unos 5 minutos; al llegar se detiene, se envía el aviso de llegada y el sensor pasa a reposo. Las etiquetas cambian a **SIMULADO**. |
| **Negar permiso de ubicación** | Requiere el anterior. Simula que el conductor negó el permiso. |
| **Falla Valhalla (rutas principal)** | Simula la caída del servicio principal de rutas; el tiempo de llegada se calcula con OSRM. |
| **Falla OSRM (rutas respaldo)** | Con el anterior activo, simula que **ningún** servicio responde; aparece el mensaje de error con **Reintentar**. |

### Recetas rápidas de prueba
- **Frenazo aislado:** entra como conductor y presiona **Simular frenazo** una vez.
- **Conducción brusca:** presiona **Simular frenazo** dos veces con menos de un minuto entre ellas. Luego entra como supervisor y verás el aviso y el mensaje del sistema en el chat.
- **Frenazos separados:** presiona **Simular frenazo**, espera más de un minuto y presiónalo de nuevo.
- **Seguimiento:** con "Sensor y GPS simulados" activo, entra como conductor. En otro teléfono, entra como supervisor y mira cómo avanza el marcador cada 15 segundos.
- **Falla de la API:** activa las dos fallas de rutas y entra como supervisor.
- **Llegada:** con "Sensor y GPS simulados" activo, entra como conductor y espera unos 5 minutos sin salir de la pantalla.

> Con el sensor real, el botón **Simular frenazo** también funciona: suma una desaceleración brusca a la lectura real del acelerómetro.

## 7. Solución de problemas

| Problema | Qué hacer |
|---|---|
| La pantalla de carga muestra "No se pudo iniciar" | Revisa la conexión a internet y presiona **Reintentar**. |
| El marcador del vehículo no aparece | El conductor todavía no ha enviado posiciones. Verifica que tenga la pantalla de conductor abierta y el permiso de ubicación concedido. |
| "Acelerómetro no disponible" | El teléfono no tiene el sensor. Activa **Sensor y GPS simulados**. |
| El tiempo de llegada no se calcula | Presiona **Reintentar**. La app usa automáticamente el servicio de respaldo. |

## 8. Información técnica (para quien instala el sistema)

- **Base de datos:** Supabase con realtime. Para crear las tablas `positions`, `brakes`, `alerts` y `messages`, con sus permisos, políticas y publicación realtime, ejecuta `supabase/schema.sql` en el SQL Editor de Supabase. Se puede ejecutar varias veces sin problema.
- **Roles y conductor:** valores fijos en `lib/core/config/app_config.dart` (`CONDUCTOR-01`); no hay autenticación.
- **Arquitectura:** Clean separada por features en `lib/features/` (`tracking`, `braking`, `eta`, `chat`, `driver`, `supervisor`, `role_selection`, `splash`). Cada feature tiene sus capas `domain`, `data` y `presentation`.
- **Compilar el APK:** `flutter build apk --release`
- **Pruebas:** `flutter test`
- **Regenerar el logo:**
  1. `flutter test tool/generate_brand_assets_test.dart`
  2. `dart run flutter_launcher_icons`
  3. `dart run flutter_native_splash:create`
