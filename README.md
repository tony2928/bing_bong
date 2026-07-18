# Bing Bong Oracle

Aplicacion Flutter inspirada en un tipo 8ball, centrada en Bing Bong del juego PEAK. La pantalla principal permite mantener presionado el personaje durante 2 segundos para obtener una respuesta aleatoria con audio y texto, junto con una UI moderna y animaciones suaves.

## Proposito del proyecto

El objetivo es tener una experiencia rapida y sencilla:

- el usuario mantiene presionado el personaje central;
- aparece un anillo de carga en el punto de toque;
- al completar los 2 segundos, la app selecciona una respuesta al azar;
- la respuesta se muestra en pantalla;
- se reproduce un audio asociado a esa respuesta;
- el usuario puede cambiar opciones desde un dialogo de configuracion.

## Estructura actual

- [lib/main.dart](lib/main.dart): configura el tema global, la tipografia y la pantalla inicial.
- [lib/home.dart](lib/home.dart): contiene toda la logica principal de la app, la UI, el sistema de carga y la reproduccion de audio.
- [test/widget_test.dart](test/widget_test.dart): prueba basica que valida que la pantalla principal renderiza los elementos clave.

## Como funciona la app

### 1. Pantalla principal

La pantalla principal muestra:

- un titulo superior;
- un boton de engranaje para configuracion;
- el personaje en el centro como placeholder mientras no exista una imagen definitiva;
- una tarjeta inferior con la respuesta actual;
- una instruccion visual que indica que hay que mantener presionado durante 2 segundos.

### 2. Interaccion de presionado prolongado

La interaccion principal se controla desde `GestureDetector`.

Flujo:

- al tocar el personaje, se guarda la posicion local del toque;
- se activa un `AnimationController` de 2 segundos;
- durante ese tiempo se dibuja un anillo de progreso con `CustomPainter`;
- si el usuario suelta antes, el conteo se cancela;
- al completar el tiempo, se ejecuta la seleccion de respuesta.

### 3. Seleccion aleatoria de respuesta

La lista de respuestas se define dentro de `_answers` como una coleccion de objetos `BingBongAnswer`.

Cada respuesta incluye:

- `text`: el texto que se muestra en pantalla;
- `name`: identificador interno de la respuesta;
- `assetPath`: el audio local que se reproduce al activarse esa respuesta;
- `category`: categoria de la respuesta.

La seleccion es aleatoria y el texto cambia con animacion usando `AnimatedSwitcher`.

### 3.1 Categorias de respuestas

Las respuestas estan catalogadas en estas categorias:

- `positiva`
- `negativa`
- `incierta`
- `irrelevante`

Desde el dialogo de configuracion puedes activar o desactivar cada categoria para modificar la pool de respuestas posibles.

### 4. Reproduccion de audio

La app usa `audioplayers` para reproducir un clip asociado a la respuesta elegida.

Nota actual:

- los audios estan usando URLs temporales de ejemplo;
- cuando se agreguen archivos definitivos, conviene migrarlos a `assets/voices/` para tener control total sobre el proyecto.

### 5. Dialogo de configuracion

El engranaje superior abre un dialogo personalizado con animacion.

Opciones actuales:

- activar o desactivar sonido;
- activar o desactivar haptics;
- mostrar respuestas en mayusculas.
- activar o desactivar las categorias de respuestas: positivas, negativas, inciertas e irrelevantes.

## Dependencias principales

- `audioplayers`: reproduccion de audio.
- `google_fonts`: tipografia moderna para la UI.

## Tipografia actual

La app usa la fuente Google Fonts `Darumadrop One` como tipografia principal.

Referencia guardada por si se quiere volver atras:

- fuente anterior: `Lexend`.

Si mas adelante quieres cambiar la tipografia, revisa [lib/main.dart](lib/main.dart) y busca las constantes `kCurrentTextFontFamily` y `kPreviousTextFontFamily`.

## Assets de audio

Los audios ya estan cargados desde el proyecto local:

- `assets/Bing_Bong_audio/lines/`: respuestas principales de Bing Bong.
- `assets/Bing_Bong_audio/`: sonidos de squish al iniciar la pulsacion (`Au1.wav`, `Au2.wav`, `Au3.wav`).

## Localizacion de mensajes

Los textos de Bing Bong ya no se escriben solo en el codigo: ahora se cargan desde [assets/localization/localization-bing_bong.json](assets/localization/localization-bing_bong.json).

### Como funciona

- cada objeto del JSON representa una respuesta;
- el campo `CURRENT_LANGUAGE` es la clave interna de esa respuesta;
- las demas llaves son los idiomas disponibles;
- el selector de idioma de la configuracion cambia el idioma mostrado en pantalla.

### Dónde se cambia el texto completo

Si quieres cambiar el texto que ve el usuario, edita el valor del idioma correspondiente dentro del JSON.

### Dónde se agregan nuevos idiomas

Agrega una nueva llave de idioma en cada objeto del JSON usando exactamente el mismo nombre en todas las respuestas. El selector de idioma la detecta automaticamente si el archivo sigue ese formato.

### Dónde agregar o cambiar el texto visible

La base de la respuesta se define en [lib/home.dart](lib/home.dart), pero el texto final visible sale de la localizacion cargada desde [assets/localization/localization-bing_bong.json](assets/localization/localization-bing_bong.json). Cada entrada en el codigo tiene:

- `name`: identificador interno;
- `text`: fallback si falta traduccion;
- `localizationKey`: clave que apunta al objeto correcto del JSON;
- `assetPath`: la ruta del audio local;
- `category`: la categoria que decide si entra o no en la pool activa.

Si quieres cambiar el texto completo de una respuesta, edita el JSON. Si quieres cambiar la clave que usa esa respuesta, edita `localizationKey` en [lib/home.dart](lib/home.dart).

Si quieres mover una respuesta de categoria, cambia el valor de `category` en esa misma entrada.

### Boton de idioma en configuracion

En el dialogo de configuracion hay una fila llamada `Idioma`. Al tocarla se abre un selector con todos los idiomas detectados desde el JSON.

### Boton de soundboard

En la barra superior hay un boton nuevo en el lado contrario al engranaje. Abre un soundboard con todas las respuestas disponibles y reproduce el audio que elijas al instante.

Los textos de esta UI ya estan centralizados en constantes de [lib/home.dart](lib/home.dart) para que mas adelante sea facil conectarlos a localizacion sin rehacer la pantalla.

### Dónde agregar o cambiar el sonido de presionado

Los squish aleatorios se eligen desde `kPressSquishAssets` en [lib/home.dart](lib/home.dart). Si agregas mas sonidos, añade la ruta aqui y Flutter los empaquetara desde `pubspec.yaml`.

## Guia para continuar el trabajo

Si otro programador va a seguir este proyecto, estos son los puntos importantes:

1. Mantener la logica principal en `lib/home.dart` mientras la app siga siendo de una sola pantalla.
2. Si se agregan assets locales, actualizar `pubspec.yaml` y reemplazar las URLs de audio por rutas locales.
3. Si se cambia la imagen central de Bing Bong, sustituir el icono placeholder por un `Image.asset` o `Image.network` y ajustar las dimensiones del contenedor.
4. Si se agregan mas configuraciones, conviene extraer el dialogo a un widget separado para no crecer demasiado el archivo principal.
5. Si se necesita persistencia, agregar almacenamiento local para recordar las preferencias del dialogo.
6. Si el proyecto crece, separar el modelo de respuestas, los servicios de audio y la pantalla principal en archivos distintos.

## Reglas de mantenimiento

- Evitar gradientes, porque el estilo visual actual esta basado en superficies solidas y bordes suaves.
- No romper el flujo de 2 segundos del hold, porque es la interaccion central de la app.
- Si cambian las respuestas, mantener el formato `{ name, text, localizationKey, assetPath, category }` para que la logica actual siga funcionando.
- Cualquier ajuste visual importante debe conservar la legibilidad del texto de respuesta.

## Futuras mejoras

Esta seccion debe actualizarse cada vez que se haga una mejora importante.

### Pendientes sugeridos

- reemplazar el placeholder por la imagen final de Bing Bong;
- mover los audios a assets locales;
- guardar configuraciones en almacenamiento persistente;
- agregar vibracion configurable por intensidad;
- mejorar las transiciones del dialogo de ajustes;
- separar la logica de audio y respuestas en clases o archivos dedicados;
- agregar mas frases y variantes de audio.

### Registro de cambios futuros

Cuando hagas una mejora nueva, agrega una linea aqui con este formato:

- `2026-07-17`: descripcion breve del cambio.

## Ejecucion

Para probar el proyecto localmente:

```bash
flutter pub get
flutter run
```

Para validar que todo sigue correcto:

```bash
flutter analyze
flutter test
```

## Notas tecnicas actuales

- La app ya compila correctamente con `flutter analyze`.
- La UI actual usa un placeholder en el centro, mientras llega el arte final.
- El anillo de carga se dibuja sobre la posicion del toque y dura exactamente 1 segundo.

## Parametros faciles de ajustar

Los valores visuales y de interaccion del hold estan centralizados al inicio de [lib/home.dart](lib/home.dart). Si necesitas modificar comportamiento o apariencia, revisa estas constantes antes de tocar la logica:

- duracion del hold;
- diametro del anillo;
- grosor del anillo;
- colores del anillo y del personaje placeholder.

Esto permite cambiar el comportamiento sin buscar valores regados por toda la pantalla.

## Referencias utiles

- [Documentacion oficial de Flutter](https://docs.flutter.dev/)
- [Material 3](https://m3.material.io/)
