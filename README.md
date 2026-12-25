# Password Generator para Tinycast

Genera contraseñas aleatorias y frases memorables desde Tinycast en macOS.
Funciona sin conexión, con Swift, AppKit y SwiftUI. Requiere un Mac con Apple
Silicon y macOS 14 o posterior, además de los requisitos de tu versión de Tinycast.

## Instalación

1. Descarga el ZIP de [Releases](https://github.com/gonzariosm/tinycast-password-generator/releases/latest)
   o compila el proyecto localmente.
2. Descomprime y mueve **Password Generator.app** a **~/Applications** o
   **/Applications**. Mantén las dos aplicaciones auxiliares dentro del paquete.
3. En Tinycast, busca uno de los nombres de la tabla. Si no aparece, comprueba
   las carpetas de búsqueda en los ajustes de aplicaciones. Puedes asignar
   favoritos o atajos a cada resultado.

| Buscar en Tinycast | Resultado |
| --- | --- |
| Password Generator · Generate Random Password | Abre la vista aleatoria, con longitud de 5 a 64, números y símbolos opcionales. |
| Copy Random Password | Copia una contraseña nueva al instante, con preferencias independientes. |
| Generate Memorable Password | Abre el editor de formato con el diccionario original en inglés. |

Se usa el [buscador de aplicaciones](https://tinycast.dev/docs/launcher/) de
Tinycast, que también indexa los paquetes de `Contents/Applications`. Funciona
sin activar las extensiones de Raycast ni los comandos de shell. TinycastKit
sigue en la [hoja de ruta](https://tinycast.dev/roadmap/). Este proyecto es una
aplicación independiente y no se instala desde el panel de extensiones.

La firma es ad hoc. Apple no ha notarizado el paquete, por lo que macOS puede
bloquear una descarga. Puedes compilar la aplicación desde el código fuente.
Para desinstalarla, mueve **Password Generator.app** a la Papelera.

## Uso

Usa el ojo para ver u ocultar el resultado, **⌘R** para renovarlo y **Intro**
para copiarlo. **⌘,** abre las preferencias de copia rápida, cierre automático
y persistencia de longitud, opciones y formato. Las preferencias se guardan
localmente. El formato puede incluir texto literal, por lo que conviene evitar
secretos personales en la plantilla.

El editor permite combinar bloques con separadores, por ejemplo
`{word:capitalize}-{word}-{word}-{word}-{number:4}{symbol}`.

| Bloque | Contenido |
| --- | --- |
| `{word}` | Palabra en mayúsculas o minúsculas, sin repetir en el mismo resultado. |
| `{word:uppercase}`, `{word:lowercase}`, `{word:capitalize}` | Cambia las mayúsculas de una palabra. |
| `{number:4}` | Cuatro dígitos entre 2 y 9. |
| `{symbol:2}` | Dos símbolos de la extensión original. |
| `{random:8}` | Ocho caracteres del alfabeto combinado. |

Si omites la cantidad se genera un carácter. Los formatos admiten hasta 256
bytes UTF-8 y 1.024 caracteres de salida. Se rechazan los bloques desconocidos,
las cantidades inválidas y las plantillas sin ningún bloque aleatorio.

## Privacidad

La generación utiliza [SystemRandomNumberGenerator](https://developer.apple.com/documentation/swift/systemrandomnumbergenerator).
La aplicación no guarda las contraseñas generadas en sus preferencias ni las
muestra en las notificaciones. Marca el portapapeles como
[confidencial](https://nspasteboard.org/) y limita la copia al Mac actual.
Otras aplicaciones con acceso al portapapeles podrían leerlo. El valor permanece
hasta que se sustituya. Las pruebas utilizan un portapapeles separado.

## Compilación y pruebas

Con Xcode completo, Swift 6 y un Mac con Apple Silicon, ejecuta desde la raíz:

```sh
./scripts/build.sh
./scripts/test.sh
```

El ZIP y su suma SHA-256 se crean en `release/`. Los tests comprueban las
opciones del generador, el diccionario, los formatos inválidos, la copia
confidencial, los ajustes y los tres paquetes de aplicación tras descomprimir.

## Procedencia

Fork independiente de [Password Generator](https://github.com/raycast/extensions/tree/f84dbbf4808bfbd5c1f2bb814326d2317e539a41/extensions/password-generator)
de Joshua Iz y sus colaboradores. La rama `upstream` conserva la historia
filtrada del subdirectorio de Raycast, con el SHA original en cada mensaje.
La rama `main` contiene la adaptación a Swift, el icono y las 370.104 palabras
del original en texto plano. Consulta el [historial original](UPSTREAM-CHANGELOG.md)
y la [licencia MIT](LICENSE).
