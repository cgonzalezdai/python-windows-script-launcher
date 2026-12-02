# Python Windows Script Launcher

Lanzador de scripts Python en Windows con gestión automática de entornos virtuales locales y sus dependencias. Pensado para scripts pequeños, herramientas internas y tareas de ejecución esporádica que no requieren un entorno de desarrollo abierto.

El objetivo es ejecutar un script con un doble clic, manteniendo el aislamiento de dependencias sin tener que recordar cómo crear o activar un entorno virtual.

## Requisitos

- Windows con Python 3 instalado y accesible mediante `py` o `python`.
- Permisos de escritura en el perfil del usuario.
- Acceso a los paquetes declarados en `requirements.txt` durante la instalación (por ejemplo, a través de PyPI o de una caché disponible).

No es necesario instalar un gestor de entornos adicional ni activar el entorno manualmente. El lanzador utiliza `venv` y `pip` de Python.

## Uso rápido

1. Descarga o clona este repositorio en una carpeta de Windows.
2. Ejecuta `ejecutar.bat` con un doble clic.
3. Comprueba el resultado en la consola. Pulsa una tecla para cerrarla.

El ejemplo `main.py` comprueba que se está utilizando un entorno virtual, que el directorio de trabajo es el del script y que las dependencias `requests` y `Brotli` están disponibles. También comprueba un ciclo de compresión y descompresión con Brotli. El script de demostración no realiza peticiones de red; la instalación de paquetes sí puede requerir conexión.

## Cómo funciona

```text
Carpeta del proyecto (local o sincronizada)
|-- ejecutar.bat
|-- main.py
`-- requirements.txt

Disco local
`-- %USERPROFILE%\.venvs\python-windows-launcher-demo\
    |-- Scripts\python.exe
    `-- Lib\site-packages\
```

El lanzador se sitúa en su propia carpeta, comprueba los archivos necesarios y busca el intérprete del entorno virtual dedicado. Si no existe, crea el entorno; si existe, comprueba que funciona como entorno virtual y lo reutiliza.

Después ejecuta `pip install -r requirements.txt` mediante ese mismo intérprete. Las dependencias que ya cumplen los requisitos no se reinstalan. Por último, ejecuta el script con el Python del entorno, muestra el resultado y conserva su código de salida. Los errores de preparación del entorno devuelven 1.

El código y la declaración de dependencias permanecen junto al proyecto. El entorno virtual se guarda fuera de esa carpeta, en el perfil del usuario, y puede reconstruirse cuando sea necesario.

## Adaptación a otro proyecto

Copia `ejecutar.bat` junto a tu script y a su `requirements.txt`. Modifica las tres variables de configuración que aparecen al principio del BAT:

```bat
set "PROJECT_ID=mi-proyecto"
set "SCRIPT=mi_script.py"
set "REQ=requirements.txt"
```

Utiliza un identificador de proyecto único, preferiblemente formado por letras ASCII, números y guiones. Dos proyectos con el mismo identificador compartirían el mismo entorno local. Mantén el script y el fichero de dependencias en la carpeta del lanzador. Si no hay dependencias externas, conserva un `requirements.txt` vacío.

El archivo de dependencias del ejemplo contiene:

```text
requests>=2.32,<3
Brotli>=1.1,<2
```

Sustituye estos requisitos por los de tu proyecto. No necesitas importar `requests` o `Brotli` en tus propios scripts si no los utilizas.

## Reconstrucción del entorno

Si el entorno deja de funcionar o quieres regenerarlo desde cero, cierra los procesos que lo estén utilizando. Abre `%USERPROFILE%\.venvs` en el Explorador de archivos y elimina exclusivamente la carpeta que corresponda a tu `PROJECT_ID`. Ejecuta de nuevo el BAT.

No guardes código, datos ni credenciales dentro del entorno virtual. El lanzador no borra automáticamente entornos dañados: muestra la ruta para que puedas decidir si debes eliminarla.

## Validación

La versión de ejemplo se ha comprobado en Windows con Python 3.14.10, requests 2.34.2 y Brotli 1.2.1:

| Comprobación | Resultado |
| --- | --- |
| Creación e instalación inicial | Correcto, salida 0 |
| Segunda ejecución con el entorno existente | Correcto, salida 0 |
| Reconstrucción después de eliminar el entorno de ejemplo | Comprobaciones internas correctas |
| Propagación de un error del script | Correcto |

## Alcance y limitaciones

- El lanzador está pensado para ejecuciones interactivas en Windows. Mantiene abierta la consola con `pause`; no es un lanzador desatendido para tareas programadas.
- Comprueba las dependencias en cada ejecución. No fuerza actualizaciones ni elimina automáticamente paquetes que ya no aparecen en `requirements.txt`.
- Los rangos de versiones permiten resolver versiones compatibles, pero no garantizan instalaciones idénticas. Si necesitas reproducibilidad estricta, utiliza una declaración de dependencias fijada y controla también la versión de Python.
- La ubicación bajo `%USERPROFILE%` se considera local; comprueba que en tu equipo no esté redirigida a una carpeta sincronizada.
- No gestiona varias versiones de Python, ejecuciones concurrentes ni migraciones entre equipos. Para proyectos más complejos pueden resultar más apropiadas otras herramientas de gestión de dependencias.
- La validación descrita corresponde a un equipo Windows; no implica compatibilidad con todas las versiones ni con todas las configuraciones posibles.

## Lab relacionado

[Ejecutar scripts Python en Windows sin gestionar entornos virtuales a mano](https://claudiogonzalez.es/lab/ejecutar-scripts-python-en-windows/).

## Licencia

[MIT](LICENSE).

## Autor

Claudio González · [claudiogonzalez.es](https://claudiogonzalez.es/)
