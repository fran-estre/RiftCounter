# Contador Riftbound (Flutter, Android)

Contador de puntos para Riftbound:
- Cada jugador puede elegir su leyenda (58, hasta Radiance), y su panel toma los colores de los dos dominios de esa leyenda.
- Antes de empezar se sortea, con una ruleta o con dados de 20 caras, quién elige ir primero o segundo.
- Los marcos imitan el estilo de las cartas.
- Al ganar hay una animación: el panel ganador embiste al perdedor, lo rompe en fragmentos y aparece «VICTORIA — ¡eres el Campeón de la Grieta!».

## Cómo generar el APK en Windows

### 1. Instalar las herramientas (solo la primera vez)

1. **Android Studio**: https://developer.android.com/studio
   - Instálalo con las opciones por defecto y ábrelo una vez. El asistente descarga el Android SDK.
   - Entra en *More Actions → SDK Manager → SDK Tools* y marca **Android SDK Command-line Tools**. Pulsa Apply.
2. **Flutter 3.47 o superior** (canal estable): https://docs.flutter.dev/get-started/install/windows/mobile
   - Descarga el zip de Flutter y descomprímelo en `C:\src\flutter`. No lo pongas en `Program Files`.
   - Añade `C:\src\flutter\bin` al PATH:
     1. Busca «variables de entorno» en el menú Inicio.
     2. En *Variables de entorno*, abre *Path* → *Nuevo* y pega la ruta.
3. Abre una terminal nueva (PowerShell) y ejecuta:

   ```
   flutter doctor
   flutter doctor --android-licenses
   ```

   Acepta las licencias escribiendo `y`. En `flutter doctor` debe salir la marca ✓ en *Flutter* y en *Android toolchain*. Lo de Chrome o Visual Studio no hace falta para Android.

### 2. Preparar el proyecto

En PowerShell, dentro de esta carpeta:

```
flutter create . --project-name riftbound_contador --platforms android --org com.riftbound
flutter pub get
```

`flutter create .` añade la carpeta `android/` y no toca `lib/main.dart`, `pubspec.yaml` ni `assets/`.

### 3. Generar el APK

```
flutter build apk --release
```

El archivo queda en `build\app\outputs\flutter-apk\app-release.apk`. La primera vez tarda varios minutos.

### 4. Instalarlo en el teléfono

Elige una de estas dos formas:

- **Pasar el archivo:** copia `app-release.apk` al teléfono por cable, Google Drive o WhatsApp. Ábrelo y permite «Instalar apps desconocidas» cuando Android lo pida.
- **Instalar por cable:**
  1. En el teléfono, activa *Opciones de desarrollador*: entra en *Ajustes → Acerca del teléfono* y toca 7 veces *Número de compilación*.
  2. Activa *Depuración USB*.
  3. Conecta el teléfono y ejecuta `flutter install`. Para probar mientras desarrollas, usa `flutter run`.

### Si algo falla

Copia el error completo que salga en la terminal y pégalo en el chat con Claude para corregirlo.

## Añadir leyendas nuevas

Las leyendas están en `assets/leyendas_riftbound.json`. Para añadir una (por ejemplo, las de Legacy cuando se publiquen sus dominios), agrega una entrada con este formato:

```json
{"id": "ashe-...", "champion": "Ashe", "title": "...", "domains": ["calm", "body"], "set": "LEG", "setName": "Legacy"}
```

Los dominios válidos son `fury` (Furia), `calm` (Calma), `mind` (Mente), `body` (Cuerpo), `chaos` (Caos) y `order` (Orden).

Para que el selector muestre un set nuevo, añádelo también a `kSets` en `lib/entities/legend.dart`, por ejemplo `['LEG', 'Legacy']`. Después vuelve a generar el APK.

## Ajustar la animación

En `lib/victory/victory_screen.dart`, clase `_VictoryScreenState`:
- `total`: duración total.
- `tCharge` / `tImpact`: momento de la carga y del choque.
- `_makeShards`: número de fragmentos (`cols`, `rows`) y fuerza de la explosión (`speed`).
