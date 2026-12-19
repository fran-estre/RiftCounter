---
name: convenciones-riftcounter
description: Estructura del código, estilo y reglas del juego de RiftCounter. Consúltala antes de diseñar, modificar o probar cualquier parte de la app.
user-invocable: false
---

# Convenciones de RiftCounter

Contador de puntos para partidas de Riftbound, en Flutter y pensado para Android. El paquete Dart se llama `riftbound_contador`.

## Dónde va cada cosa

| Carpeta | Contenido |
|---|---|
| `lib/core/` | Colores y constantes comunes |
| `lib/entities/` | Datos: `Game`, `Player`, `Legend`, `Domain`, `ModeInfo` |
| `lib/data/` | Carga de las leyendas desde `assets/leyendas_riftbound.json` |
| `lib/screens/` | Pantallas y diálogos. La lógica de la partida está en `home_page.dart` |
| `lib/widgets/` | Piezas visuales reutilizables; reciben datos y avisan con callbacks |
| `lib/starter/` | Sorteo de quién empieza: ruleta y dados de 20 caras |
| `lib/victory/` | Animación de victoria |

## Estilo

- Textos de la app y comentarios en español; identificadores en inglés.
- Imports relativos dentro de `lib/`, agrupados: `dart:`, `package:`, propios.
- Material se importa desde `package:material_ui/material_ui.dart`, no desde `package:flutter/material.dart`, que está obsoleto desde Flutter 3.47.
- Transparencias con `color.withValues(alpha: …)`; `withOpacity` está obsoleto.
- Colores desde `core/colors.dart`. Títulos con `GoogleFonts.cinzel`.
- Estado con `setState`, sin gestor de estado externo.
- Comentarios solo para explicar un porqué que no se ve en el código.
- Si cambias una ruta o clase que cita `README.md`, actualízalo.

## Reglas del juego

- Cada campo de batalla puntúa una vez por turno, por Mantener o por Conquistar.
- Punto final: si llegaría por Conquistar y no se han puntuado todos los campos ese turno, se roba una carta en lugar de sumar.
- Gana quien llega a la meta estando estrictamente por delante. Con empate, la partida sigue.
- Los botones + y − son para efectos de cartas y correcciones.

## Puntos delicados

- **Partida guardada:** se guarda como JSON en `SharedPreferences`, clave `rb`, con la partida en `g` y el historial de deshacer en `u`. Un campo nuevo necesita valor por defecto en `fromJson`; si no, las partidas ya guardadas no se pueden leer y se pierden.
- **Deshacer:** toda acción que cambie la partida llama a `_push()` antes y a `_commit()` después.
- **Panel girado:** en 1 contra 1, el panel de arriba puede estar girado 180°.
- **Victoria:** captura los paneles como imagen mediante el `RepaintBoundary` de cada uno. `VictoryScreen` libera esas imágenes en su `dispose`.
- **Animaciones:** respeta `MediaQuery.disableAnimations`.
