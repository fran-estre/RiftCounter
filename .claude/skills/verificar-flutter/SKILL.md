---
name: verificar-flutter
description: Cómo analizar, probar y compilar RiftCounter, y qué hacer si Flutter no está instalado. Úsala antes de dar por terminado un cambio en el código.
---

# Verificar RiftCounter

## 1. Localizar Flutter

Busca `flutter` en el PATH y después en `C:\src\flutter\bin`. Si no está, no lo instales ni lo descargues: informa de que falta y marca el resultado como `SIN VERIFICAR`. No des por bueno un cambio solo por haberlo leído.

## 2. Comprobar

Desde la raíz del proyecto:

```
flutter pub get
flutter analyze
flutter test --timeout 60s
```

- `analyze` no debe dar errores ni advertencias nuevas. Los avisos `deprecated_member_use` (`withOpacity`, `value`, `activeColor`) ya existían.
- `flutter test` necesita `flutter_test` en `dev_dependencies`. Si falta, hay que añadirlo con `sdk: flutter`; eso lo hace el programador por encargo del orquestador.
- Si un comando tarda más de lo razonable, córtalo e informa; no lo dejes colgado.

## 3. Consejos para pruebas de widgets

- Carga una partida con `SharedPreferences.setMockInitialValues({'rb': jsonEncode({'g': game.toJson(), 'u': <String>[]})})`.
- No uses `pumpAndSettle`: el borde del turno se anima sin parar y nunca termina. Avanza con `pump(Duration)`.
- Fija un tamaño de teléfono con `tester.view.physicalSize` y `devicePixelRatio`, y restáuralo con `addTearDown(tester.view.reset)`.
- `Legends.load` y las capturas de la victoria son asíncronas de verdad: usa `tester.runAsync`.
- Google Fonts intenta descargar las fuentes y puede hacer fallar la prueba. Es un problema del entorno de pruebas, no de la app.
- Los mensajes inferiores tapan los botones unos segundos: espera a que desaparezcan antes de tocar «Menú».

## 4. Compilar

Solo si el encargo lo pide: `flutter build apk --release`, que necesita la carpeta `android/` (ver `README.md`).
