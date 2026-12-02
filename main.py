"""Demostracion local del lanzador, sin consultar servicios externos."""
from pathlib import Path
import sys

import brotli
import requests


def main():
    if sys.prefix == sys.base_prefix:
        raise RuntimeError("No se esta ejecutando en un entorno virtual")
    if Path.cwd() != Path(__file__).resolve().parent:
        raise RuntimeError("Directorio de trabajo incorrecto")
    data = b"Python Windows launcher demo"
    if brotli.decompress(brotli.compress(data)) != data:
        raise RuntimeError("Error en la prueba de Brotli")
    print(f"Python: {sys.version.split()[0]}")
    print(f"Interprete: {sys.executable}")
    print(f"requests: {requests.__version__}")
    print(f"Brotli: {brotli.__version__}")
    print("OK: entorno virtual, directorio y dependencias verificados.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
