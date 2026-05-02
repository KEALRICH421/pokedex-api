# Pokedex App

Una aplicacion movil y web moderna construida con Flutter que funciona como una enciclopedia interactiva de Pokemon, consumiendo datos en tiempo real desde la PokeAPI oficial.

## Descripcion General

El proyecto es una Pokedex con un diseño estetico, limpio y minimalista. La aplicacion descarga la lista de Pokemon de forma optima al iniciar y realiza solicitudes asincronas para mostrar detalles dinamicamente, garantizando un rendimiento fluido.

## Caracteristicas Principales

*   **Listado y Busqueda:** Visualizacion en cuadricula de todos los Pokemon existentes. Incluye una barra de busqueda en tiempo real por nombre.
*   **Filtros Avanzados:**
    *   **Por Generacion:** Un panel inferior deslizable (Bottom Sheet) permite filtrar los Pokemon por su region de origen (Kanto, Johto, Hoenn, etc.).
    *   **Por Tipo:** Chips interactivos que permiten filtrar intersectando hasta dos tipos a la vez (ej. Agua y Volador).
*   **Vista de Detalles Completa:** Al seleccionar un Pokemon, se accede a una vista detallada que incluye:
    *   **Estadisticas Base:** Barras de progreso visuales para PS, Ataque, Defensa, Velocidad, etc.
    *   **Version Variocolor (Shiny):** Un boton interactivo sobre la imagen oficial permite alternar instantaneamente a la version Shiny del Pokemon.
    *   **Debilidades:** Calculadas y renderizadas con los colores de la paleta oficial de tipos.
    *   **Linea Evolutiva:** Un carrusel interactivo que muestra las evoluciones anteriores y siguientes. Al tocar cualquier evolucion, la aplicacion navega directamente hacia los detalles de ese Pokemon.:** La vista de detalles utiliza un PageView que permite al usuario deslizar hacia la izquierda o derecha para ver el siguiente Pokemon de la lista sin tener que regresar al menu principal.
*   **Localizacion en Espanol:** Los nombres de los tipos, las descripciones de la pokedex y las propiedades estan adaptados al espanol utilizando diccionarios internos para evitar dependencias lentas de traduccion de la API.

## Tecnologias y Paquetes Utilizados

*   **Flutter & Dart:** Framework principal para el desarrollo multiplataforma.
*   **Provider:** Utilizado para la gestion del estado centralizada (busquedas, filtros, cache).
*   **Dio:** Cliente HTTP robusto utilizado para manejar todas las peticiones REST a PokeAPI.
*   **CachedNetworkImage:** Gestiona la carga y el almacenamiento en cache local de las imagenes de alta resolucion.
*   **Google Fonts:** Proporciona la tipografia "Montserrat".

## Arquitectura y Optimizacion

1.  **Carga Perezosa y Cache (Lazy Loading & Caching):** Las tarjetas de la pantalla principal solo conocen el nombre y la URL base del Pokemon. Al entrar en el area visible, cargan sus datos de tipo y color asincronamente. Estos datos se almacenan en un diccionario local en el Provider para que no se vuelvan a solicitar a la red durante esa sesion.
2.  **Adaptabilidad de Interaccion:** Las tarjetas detectan si el entorno es de escritorio (raton) o movil (pantalla tactil). Implementan animaciones de escalado y sombra diferentes dependiendo si el usuario hace "hover" o presiona la tarjeta, previniendo comportamientos irregulares en dispositivos tactiles.

## Ejecucion

Para ejecutar este proyecto de forma local, asegurate de tener el SDK de Flutter instalado y ejecuta:

```bash
flutter pub get
flutter run
```
