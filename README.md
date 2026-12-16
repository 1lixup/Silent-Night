# Silent Night

Juego de terror 3D en primera persona para Android. El protagonista es Ciro y la historia transcurre en una escuela abandonada.

## Estado actual

- Proyecto Godot 4.7 con renderizador GL Compatibility.
- Se conserva la base original de juego en primera persona, inventario, linterna, enemigo y controles táctiles.
- La escena principal ahora instancia `scenes/school.tscn` en lugar de la casa abandonada.
- `script/school/school_blockout.gd` genera un primer bloque de escuela de dos niveles con pasillo central, divisiones de aulas, sectores de administración/servicios, escalera y carteles.
- Esta es una primera maqueta geométrica: todavía faltan mobiliario, puertas funcionales, acertijos, sótano detallado, iluminación y navegación del enemigo adaptada a la nueva geometría.

## Próximos pasos

1. Ajustar altura y punto de aparición del jugador a la planta baja.
2. Preparar navegación y patrullaje del enemigo dentro de la escuela.
3. Crear aulas, dirección, baños, comedor, gimnasio, patio cerrado y sótano con identidad visual propia.
4. Añadir puertas, llaves, pistas y acertijos conectados a la historia.
5. Revisar controles táctiles y rendimiento en Android antes de generar un APK.

## Base técnica y créditos

Este proyecto parte de [3D Horror Game](https://github.com/yassine-mathlouthi/3d-horror-game), de Yassine Mathlouthi, desarrollado con Godot. Se conserva la licencia Apache-2.0 incluida en el repositorio. Los recursos de terceros pueden tener condiciones adicionales; revisar sus avisos antes de redistribuirlos.
