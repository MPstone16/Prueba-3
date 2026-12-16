# Verificación — TrasladoSeguro

**Entorno de prueba**
- Dispositivo: emulador Android 15 (API 35, `sdk gphone64 x86 64`).
- App: APK de release (`build/app/outputs/flutter-apk/app-release.apk`) instalado en el emulador.
- Base de datos: Supabase (proyecto `xwgkcktuilqxzenypdsd`) con realtime.
- Rutas: Valhalla como proveedor principal y OSRM como respaldo.
- Fecha: 16/12/2026. Las horas de las capturas están en UTC, la zona horaria del emulador.

**Qué significa "sensor real" y "simulado" en esta verificación**
- **Real:** la app usa el acelerómetro y el GPS del sistema Android, sin el modo simulación. En el emulador esos sensores se movieron desde la consola con `adb emu sensor set acceleration x:y:z` y `adb emu geo fix lon lat`. Así el dato pasa por el mismo camino que en un teléfono físico.
- **Simulado:** con el interruptor "Sensor y GPS simulados" de la pantalla de inicio, o con el botón "Simular frenazo".
- **Segundo dispositivo:** los escenarios que necesitan dos teléfonos (chat y seguimiento en el mapa del supervisor) usaron como segundo cliente la API REST de Supabase con `curl`, con la misma clave pública que la app.

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | 1. Entrar con un rol | No aplica sensor. Abrí la app; la pantalla de inicio muestra "Entrar como conductor" y "Entrar como supervisor". Presioné "Entrar como conductor" y se abrió la pantalla del conductor. Presioné "Entrar como supervisor" y se abrió la del supervisor. | Cumple | `docs/evidencias/01_inicio_roles.png`<br>`docs/evidencias/02_pantalla_conductor.png`<br>`docs/evidencias/05b_supervisor_aviso_conduccion_brusca.png` |
| Selección de rol | 2. Salir del rol | GPS real. Con la pantalla del conductor enviando posiciones, presioné "Salir" a las 20:40:23 y volví a la pantalla de inicio. Consulté la tabla `positions`: la última posición era la id 14 (20:40:20) y 40 s después seguía siendo la id 14, así que no se enviaron más posiciones. | Cumple | `docs/evidencias/02b_salir_vuelve_inicio.png` |
| Detección de frenazos | 1. Lectura del sensor | Sensor real: con la pantalla del conductor abierta cambié el acelerómetro virtual (de 0 / 9.81 / 0 a 3.10 / 7.90 / 4.40). Los valores X, Y, Z se actualizaron en vivo, el contador de lecturas avanzó y se ve la etiqueta "SENSOR REAL". Sensor simulado: activé el modo simulación y se ven lecturas que cambian solas con la etiqueta "SENSOR SIMULADO". | Cumple | `docs/evidencias/03a_sensor_real_reposo.png`<br>`docs/evidencias/03b_sensor_real_movimiento.png`<br>`docs/evidencias/03c_sensor_simulado.png` |
| Detección de frenazos | 2. Frenazo aislado | Sensor real: sin frenazos previos, apliqué una desaceleración de -9.5 m/s² en el eje Z durante 0.4 s. La app detectó 8.6 m/s² (umbral 6.0) y mostró "Frenazo aislado registrado. No se avisa al supervisor." En Supabase, `brakes` id 1 se guardó con la posición (-0.25600, -78.51800) y `alert_triggered = false`; la tabla `alerts` quedó vacía. | Cumple | `docs/evidencias/04_frenazo_aislado_sensor_real.png` |
| Detección de frenazos | 3. Conducción brusca | Sensor real para el primer frenazo (20:38:04) y el botón "Simular frenazo" para el segundo (20:38:19), a 14 s de distancia. El conductor vio "CONDUCCIÓN BRUSCA … Se avisó al supervisor". En Supabase se creó la alerta id 1 y el mensaje id 1 con `sender = sistema`. Al abrir la pantalla del supervisor aparece el aviso rojo "AVISO: CONDUCCIÓN BRUSCA", y en el chat el mensaje del sistema de alerta. | Cumple | `docs/evidencias/05a_conduccion_brusca_conductor.png`<br>`docs/evidencias/05b_supervisor_aviso_conduccion_brusca.png`<br>`docs/evidencias/11_chat_historial_sistema.png` |
| Detección de frenazos | 4. Frenazos separados | Sensor real: después del frenazo de las 20:38:19 esperé 82 s y apliqué otra desaceleración (20:39:41). La app mostró "Frenazo aislado registrado (el anterior fue hace más de 1 minuto). No se avisa al supervisor." `brakes` id 3 quedó con `alert_triggered = false` y la tabla `alerts` siguió con un solo registro. | Cumple | `docs/evidencias/06_frenazos_separados_sensor_real.png` |
| Posición en el mapa | 1. Seguimiento | GPS real del lado del conductor: concedí el permiso ("While using the app") y moví la ubicación con `adb emu geo fix`. La tabla `positions` registró posiciones cada 15 s exactos (20:37:05, 20:37:20, 20:37:35, 20:37:50). Lado del supervisor: con su mapa abierto, inserté dos posiciones nuevas desde el segundo cliente (curl). El marcador "VEHÍCULO" se movió hacia la entrega sin recargar la pantalla (insignia "EN VIVO · 2"), junto al marcador fijo "ENTREGA" (-0.2105, -78.4910). GPS simulado: con el modo simulación el vehículo avanza solo y se guarda con `simulated = true`. | Cumple | `docs/evidencias/07a_seguimiento_conductor_envia.png`<br>`docs/evidencias/07b_supervisor_mapa_antes.png`<br>`docs/evidencias/07c_supervisor_mapa_movimiento_1.png`<br>`docs/evidencias/07d_supervisor_mapa_movimiento_2.png`<br>`docs/evidencias/07e_gps_simulado_conductor.png` |
| Posición en el mapa | 2. Permiso negado | Permiso real: reinicié los permisos de la app, entré como conductor y elegí "Don't allow" en el diálogo de Android. La pantalla muestra "Permiso de ubicación denegado" con la explicación de para qué se necesita y el botón "Volver a pedir permiso". La app no se cerró: el proceso siguió vivo y el sensor siguió funcionando. Simulado: activé "Negar permiso de ubicación" y obtuve el mismo resultado. | Cumple | `docs/evidencias/08a_permiso_dialogo_real.png`<br>`docs/evidencias/08b_permiso_negado_real.png`<br>`docs/evidencias/08c_permiso_negado_simulado.png` |
| Tiempo estimado de llegada | 1. Consulta de la ruta | No aplica sensor; usa la última posición guardada. Al abrir la pantalla del supervisor la tarjeta mostró 8.5 km y 24 min por carretera, calculado con Valhalla, más la ruta dibujada en el mapa. Con una posición nueva presioné "Actualizar" y se recalculó: 3.5 km y 10 min. | Cumple | `docs/evidencias/09a_eta_al_abrir_valhalla.png`<br>`docs/evidencias/09b_eta_actualizar.png` |
| Tiempo estimado de llegada | 2. Falla de la API | Simulado: con "Falla Valhalla" activo, la tarjeta usó OSRM (respaldo). Con "Falla Valhalla" y "Falla OSRM" activos se muestra "No se pudo calcular el tiempo de llegada" con el botón "Reintentar"; presioné "Reintentar" y la app siguió abierta. Falla real: desactivé el wifi y los datos del emulador y presioné "Actualizar"; apareció el mismo mensaje sin cierre de la app. Al reactivar la red, "Reintentar" volvió a calcular la ruta. | Cumple | `docs/evidencias/12a_simulacion_falla_valhalla_activa.png`<br>`docs/evidencias/12b_eta_respaldo_osrm.png`<br>`docs/evidencias/13a_falla_api_ambos_proveedores.png`<br>`docs/evidencias/13b_falla_api_real_sin_red.png`<br>`docs/evidencias/13c_reintentar_recupera.png` |
| Chat | 1. Mensaje en tiempo real | No aplica sensor. Abrí el chat como supervisor en el emulador. Desde el segundo cliente (curl) envié un mensaje del conductor ("Perdon por los frenazos…") y apareció en pantalla sin recargar. Luego escribí y envié un mensaje desde la app ("Entendido. Reduce la velocidad en la Maldonado."); el segundo cliente lo recibió y quedó guardado como id 5, `sender = supervisor`. | Cumple | `docs/evidencias/10a_chat_tiempo_real_recibido.png`<br>`docs/evidencias/10b_chat_tiempo_real_enviado.png` |
| Chat | 2. Historial y mensajes del sistema | No aplica sensor. Con mensajes ya guardados (alerta del sistema y mensajes de conductor y supervisor), abrí el chat. Se ven en orden cronológico. El mensaje del sistema se distingue: bloque negro a todo el ancho, franja roja y etiqueta "MENSAJE DEL SISTEMA". Los de las personas son burbujas blancas (el otro rol) o amarillas (el rol propio), con el nombre del remitente. | Cumple | `docs/evidencias/11_chat_historial_sistema.png` |

## Verificaciones complementarias

**Pruebas automáticas.** `flutter test`: 25 de 25 pasan.
- Regla de conducción peligrosa: 30 s y 59 s generan alerta; 61 s no.
- Detector de frenazos: umbral y enfriamiento de 3 s para no contar dos veces el mismo frenazo.
- Filtro de gravedad.
- Caso de uso `RegisterBrake` en los tres escenarios de frenazos.
- Respaldo Valhalla → OSRM: enfriamiento de 2 min y falla de ambos.
- Decodificación de la polilínea de Valhalla.
- Llegada: regla de 50 m, un único aviso por sesión y acelerómetro simulado en reposo.

**Avisos de conexión (función adicional, sin capturas).** Leyendo la pantalla del supervisor en el emulador con `uiautomator`:
- Al presionar "Salir", `driver_sessions` pasó a `active = false` y el supervisor vio "CONDUCTOR FUERA DE LÍNEA … salió a las 21:49:53".
- Con la sesión activa y sin posiciones nuevas apareció "SE PERDIÓ LA SEÑAL DEL VEHÍCULO … (hace 46 s)" y la insignia "SIN SEÑAL · hace 46 s".
- Al apagar la red del emulador se probó el aviso "SIN CONEXIÓN CON EL SERVIDOR".

**Aviso de llegada (función adicional, fuera de los escenarios).** Con GPS real puse la ubicación del emulador en el punto de entrega (`adb emu geo fix -78.4910 -0.2105`) y entré como conductor. En Supabase quedó un solo mensaje del sistema, "LLEGADA · CONDUCTOR-01 llegó al punto de entrega a las 21:30:41 (-0.21050, -78.49100)", que no se repitió en los envíos siguientes. Por indicación del cliente no se tomaron capturas de esta función.

**Análisis estático.** `flutter analyze` termina sin problemas.

**Nota sobre la versión.** Las capturas se tomaron antes de agregar el logo y la animación del camión en las pantallas de carga. Ese cambio solo reemplaza el ícono y los indicadores de carga, no la lógica de los escenarios. El APK final se volvió a instalar y arranca hasta la pantalla de inicio sin errores en logcat.
