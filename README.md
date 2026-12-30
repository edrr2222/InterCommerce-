# InterCommerce

MVP de e-commerce en Flutter para Android: catálogo offline-first, detalle de producto y carrito persistente. Consume la API pública de [DummyJSON](https://dummyjson.com/docs/products).

## Descargar el APK

El APK de cada versión está adjunto en la pestaña **Releases** del repositorio. Cada push a `develop`, `release` o `main` también lo deja como artefacto `intercommerce-apk` en **Actions**.

## Requisitos

- Flutter 3.35.7 (stable) y Dart 3.9
- Android SDK; dispositivo o emulador con Android 7.0 (API 24) o superior

## Ejecutar

```bash
flutter pub get
flutter run
```

Compilar el APK:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

## Pruebas y calidad

```bash
flutter test                 # unitarias, de widgets e integración con base en memoria
flutter analyze              # reglas de very_good_analysis
dart format --set-exit-if-changed lib test
```

Si se modifica un modelo, una tabla, una ruta o una clase inyectable, hay que regenerar el código:

```bash
dart run build_runner build -d
```

## Funcionalidades

| Módulo | Qué incluye |
|---|---|
| Catálogo | Grilla, skeleton de carga, scroll infinito de 10 en 10, pull to refresh, búsqueda con debounce, aviso y modo sin conexión |
| Detalle | Ruta tipada `/product/:id`, galería con animación Hero, caché de imágenes en disco y memoria, botón con vibración háptica |
| Carrito | Estado reactivo, persistencia en SQLite, límite por stock, totales, descuentos e IVA calculados en el dominio |

## Arquitectura

Clean Architecture por funcionalidad. Cada módulo tiene tres capas y las dependencias apuntan siempre hacia el dominio:

```
presentation  ──▶  domain  ◀──  data
(Cubit, UI)        (entidades,    (DTO, API, SQLite,
                    casos de uso,  repositorios
                    contratos)     concretos)
```

- **domain**: Dart puro, sin Flutter, Dio ni Drift. Tiene las entidades inmutables, los contratos de repositorio y los casos de uso. Aquí viven las reglas de negocio, como el cálculo de totales.
- **data**: implementa los contratos. Combina la fuente remota (Dio) con la local (Drift) y traduce los DTO a entidades.
- **presentation**: Cubits que exponen un estado inmutable y pantallas que solo lo dibujan.

```
lib/
├── app/            # MaterialApp, tema y rutas tipadas
├── core/           # base compartida
│   ├── database/   # AppDatabase (Drift) y migraciones
│   ├── di/         # get_it + injectable
│   ├── error/      # Failure y ErrorMapper
│   ├── network/    # Dio, interceptores, conectividad
│   ├── presentation/widgets/
│   └── utils/      # Result, formato de dinero
└── features/
    ├── catalog/
    ├── product_detail/
    └── cart/       # cada uno con data/ domain/ presentation/
```

### Equivalencias con el stack Android pedido

El documento original describe la prueba para Kotlin. Esta es la correspondencia que se usó:

| Kotlin / Android | Flutter (este proyecto) |
|---|---|
| ViewModel + StateFlow | Cubit (`flutter_bloc`) |
| Hilt | `get_it` + `injectable` |
| Retrofit + OkHttp interceptors | Dio + interceptores |
| Room | Drift (SQLite) |
| Navigation Type-Safe | `go_router` + `go_router_builder` |
| Coil | `cached_network_image` |
| `data class` + kotlinx.serialization | `freezed` + `json_serializable` |
| Shimmer | `skeletonizer` |
| `Dispatchers.IO` | Isolate de fondo de `drift_flutter` |

### Manejo de errores

Los repositorios nunca lanzan excepciones a la UI: devuelven `Result<T>` (`Ok` / `Err`). Toda excepción pasa por un único punto, `ErrorMapper`, que la convierte en un `Failure` tipado con un mensaje en español:

| Origen | Failure |
|---|---|
| Sin red, DNS, socket cerrado | `ConnectionFailure` |
| Timeout de conexión (10 s) o de respuesta (15 s) | `TimeoutFailure` |
| HTTP 404 | `NotFoundFailure` |
| Otros HTTP 4xx/5xx | `ServerFailure(statusCode)` |
| JSON inválido o campos faltantes | `ParsingFailure` |
| Stock insuficiente | `StockLimitFailure` |

## Persistencia

Se eligió **Drift sobre SQLite** porque:

- El documento exige SQLite u ObjectBox y descarta SharedPreferences. Drift es la opción equivalente a Room: SQL tipado y verificado al compilar, DAOs y migraciones versionadas.
- Ofrece consultas reactivas (`Stream`): la UI se actualiza sola cuando cambia la tabla, sin recargar a mano.
- Permite transacciones. Una página del catálogo se guarda de forma atómica.
- Las pruebas usan una base en memoria (`NativeDatabase.memory()`), así que los DAOs, repositorios y migraciones se prueban de verdad, sin mocks.
- Todas las consultas corren en un isolate de fondo y no bloquean la UI.

Tablas:

- `products`: caché del catálogo y del detalle. Guarda la posición en el catálogo para mantener el orden de la paginación sin conexión.
- `cart_items`: el carrito. Guarda una copia del precio, el descuento y el stock del momento en que se agregó.

### Estrategia offline y de pérdida de datos

- **Única fuente de verdad local.** La UI lee siempre de SQLite. La red solo escribe en la base, así que si la API falla se siguen viendo los datos guardados.
- **El carrito vive solo en el dispositivo.** Cada cambio se escribe en SQLite en el momento, no al cerrar la app. Sobrevive a que Android mate el proceso o a un reinicio.
- **Migraciones versionadas.** `schemaVersion` 2 agrega la tabla del carrito sin borrar la caché existente. Hay una prueba que lo verifica.
- **Escrituras atómicas.** Si la app se cierra a mitad de guardar una página, la transacción se revierte y no quedan datos a medias.
- **Búsqueda degradada.** Sin red, la búsqueda consulta los productos guardados con `LIKE`.
- **Reconexión automática.** Al volver la red, el catálogo reintenta la carga solo.

## Rendimiento

- Imágenes con caché en disco (7 días, máximo 300 archivos) y en memoria, decodificadas al tamaño en pantalla (`memCacheWidth`) en lugar de a tamaño completo.
- `ImageCache` limitado a 200 imágenes y 60 MB para evitar picos de memoria al hacer scroll.
- Grilla con slivers: solo se construyen las celdas visibles.
- La paginación tiene protección contra peticiones duplicadas y precarga la siguiente página 600 px antes del final.
- Estados inmutables con igualdad por valor (`freezed`), así `BlocBuilder` no reconstruye si nada cambió.
- Las peticiones piden solo los campos necesarios con `select`.

## Calidad y flujo de trabajo

- **Pruebas:** unitarias (cálculo de totales, casos de uso, mapeo de errores, mappers), de datos (DAOs, repositorios y migración con SQLite en memoria), de cubits (paginación, caché primero, búsqueda) y de widgets (pantallas, modo offline, vibración, límite de stock).
- **CI con GitHub Actions:** cada push y PR revisa formato, análisis estático y pruebas. Los pushes a ramas compilan además el APK, y las etiquetas `v*` lo adjuntan al release.
- **Ramas:** `main` (versiones publicadas), `release` (preparación de versión), `develop` (integración) y una rama por módulo unida con `--no-ff`.
- **Commits:** Conventional Commits (`feat`, `fix`, `test`, `build`, `ci`, `docs`, `chore`) con descripción en español.

## Supuestos y decisiones

- **Dinero en centavos (`int`)** para evitar errores de redondeo de `double`. El descuento se redondea por unidad para que el precio mostrado y el total siempre cuadren.
- **IVA del 16 %** sobre el subtotal ya descontado. DummyJSON no define impuestos; la tasa es un parámetro de `CartPricingCalculator`.
- **El precio se congela al agregar al carrito.** Así el total no cambia de forma inesperada si la API actualiza el precio.
- **La cantidad máxima por producto es el stock** que reporta la API.
- **No hay usuario ni checkout:** el carrito es local y el MVP termina en el resumen de totales.
- **Solo Android**, como pide el documento.
- El APK de release se firma con la clave de depuración. Es suficiente para instalarlo y evaluarlo; publicar en Play Store requiere una clave propia.

## Preguntas técnicas

### 1. ¿Cómo cambiar Drift por ObjectBox sin tocar la UI ni los casos de uso?

Gracias a la **inversión de dependencias**. La UI y los casos de uso dependen solo de contratos del dominio como `CatalogRepository` y `CartRepository`, nunca de Drift. Para cambiar de motor:

1. Crear nuevas implementaciones de las fuentes locales (`CatalogLocalDataSource`, `CartRepository`) usando ObjectBox.
2. Registrarlas en la inyección de dependencias en lugar de las de Drift, con la misma anotación `@LazySingleton(as: ...)`.
3. Escribir una migración de datos única que copie lo que hay en SQLite a ObjectBox en el primer arranque.

Las pantallas, los Cubits, los casos de uso y sus pruebas no cambian. Las pruebas con repositorios falsos lo demuestran: la UI funciona con cualquier implementación del contrato.

### 2. ¿Cómo sincronizar cambios offline y resolver conflictos?

Si el carrito tuviera que sincronizarse con un servidor:

- **Cola de operaciones pendientes (outbox).** Cada cambio offline se guarda en una tabla `pending_operations` con tipo, datos, marca de tiempo y un id único (clave de idempotencia).
- **Sincronización al volver la red.** Con el monitor de conectividad o con WorkManager, para que también corra en segundo plano. Se envían las operaciones en orden, con reintentos y backoff exponencial, y se borran solo cuando el servidor confirma.
- **Resolución de conflictos** según el dato:
  - Carrito: *last-write-wins* por producto con marca de tiempo del servidor, o fusión sumando cantidades si el usuario usó dos dispositivos.
  - Stock y precio: siempre gana el servidor. Si el precio cambió, se avisa al usuario antes de pagar.
- La idempotencia evita duplicados si una petición se envió pero se perdió la respuesta.

### 3. ¿Cómo proteger los datos locales y medir el rendimiento?

**Cifrado:**

- La base SQLite completa se puede cifrar con **SQLCipher** (`sqlcipher_flutter_libs`), que Drift soporta.
- La clave se genera aleatoriamente en el primer arranque y se guarda en **Android Keystore** mediante `flutter_secure_storage`. Nunca va en el código.
- Tokens o datos sensibles sueltos van en `flutter_secure_storage`, no en SharedPreferences.
- Además: HTTPS siempre, *certificate pinning* para la API propia y ofuscación del código con `flutter build apk --obfuscate --split-debug-info`.

**Profiling:**

- **Flutter DevTools** en modo profile (`flutter run --profile`): Performance para detectar frames que pasan de 16 ms, CPU Profiler para encontrar funciones costosas y Memory para buscar fugas y medir el peso de la caché de imágenes.
- **Android Studio Profiler** para CPU, memoria nativa, red y consumo de batería del proceso.
- En producción, **Firebase Performance Monitoring** para tiempos de arranque y de red reales, y **Crashlytics** para errores.
- Pruebas de rendimiento automatizadas con `integration_test` y `traceAction` para detectar regresiones en CI.
