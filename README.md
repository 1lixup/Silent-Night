# Silent Night

Juego de terror 3D en primera persona para Android. El protagonista es Ciro y la historia transcurre en una escuela abandonada.

## Estado actual

- Proyecto Godot 4.7 con renderizador GL Compatibility.
- Se conserva la base original de juego en primera persona, inventario, linterna, enemigo y controles táctiles.
- La escena principal ahora instancia `scenes/school.tscn` en lugar de la casa abandonada.
- `script/school/school_blockout.gd` genera una escuela de dos niveles con pasillo central, aulas, dirección, comedor, baños, gimnasio, escalera y carteles.
- Las aulas incluyen pizarrones, bancos y escritorios; dirección tiene mobiliario de oficina; el comedor tiene mesas y bancos; los baños y el gimnasio tienen elementos básicos.
- El mobiliario es principalmente visual y usa geometría simple para mantener bajo el costo gráfico en Android.
- La navegación se vuelve a hornear en tiempo de ejecución a partir de las colisiones de la escuela, en lugar de reutilizar la malla de la casa abandonada. Esta integración todavía necesita validación dentro de Godot.
- Esta sigue siendo una maqueta: faltan puertas funcionales, acertijos, sótano detallado, patio cerrado e iluminación definitiva.

## Próximos pasos

1. Ajustar altura y punto de aparición del jugador a la planta baja.
2. Probar el horneado de navegación y ajustar el patrullaje del enemigo dentro de la escuela.
3. Completar el patio cerrado y construir el sótano con identidad visual propia.
4. Añadir puertas, llaves, escondites, pistas y acertijos conectados a la historia.
5. Revisar controles táctiles, navegación y rendimiento en Android antes de generar un APK.

## Base técnica y créditos

Este proyecto parte de [3D Horror Game](https://github.com/yassine-mathlouthi/3d-horror-game), de Yassine Mathlouthi, desarrollado con Godot. Se conserva la licencia Apache-2.0 incluida en el repositorio. Los recursos de terceros pueden tener condiciones adicionales; revisar sus avisos antes de redistribuirlos.


## Menú principal

- La escena de inicio es `scenes/main_menu.tscn`, con opciones Jugar, Continuar, Opciones, Créditos y Salir.
- La fotografía de portada se obtiene desde Wikimedia Commons (archivo `Abandoned School (45542005632).jpg`, de Dmitriy Protsenko, marcada como dominio público) y se guarda en caché en el dispositivo después de descargarse. La primera descarga requiere conexión a Internet; si no hay conexión, se muestra el fondo oscuro de respaldo.
- Los créditos del menú identifican al autor y la procedencia de la fotografía.
- La pantalla y el flujo del menú están añadidos al proyecto, pero todavía necesitan una prueba de ejecución en Godot y en el teléfono Android.
