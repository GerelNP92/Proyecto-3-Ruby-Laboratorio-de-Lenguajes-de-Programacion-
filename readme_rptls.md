# Proyecto 3: Piedra, Papel, Tijera, Lagarto, Spock

**CI-3661 - Laboratorio de Lenguajes de Programación I**  
Universidad Simón Bolívar  
Septiembre - Diciembre 2025

---

## Integrante

- **Gerel Negreira Peruzzi** - Carnet: **09-11163**

---

## Descripción

Este proyecto implementa el juego extendido de "Piedra, Papel, Tijera, Lagarto, Spock" utilizando Ruby y la librería Shoes para la interfaz gráfica. El juego sigue las reglas popularizadas por la serie The Big Bang Theory.

### Reglas del Juego

- Tijera corta a Papel
- Papel tapa a Piedra
- Piedra aplasta a Lagarto
- Lagarto envenena a Spock
- Spock rompe a Tijera
- Tijera decapita a Lagarto
- Lagarto devora a Papel
- Papel desautoriza a Spock
- Spock vaporiza a Piedra
- Piedra aplasta a Tijera

---

## Estructura del Proyecto

```
proyecto-rptls/
│
├── RPTLS.rb                    # Código principal del juego
├── README.md                   # Este archivo
├── generador_imagenes.html     # Herramienta para generar las imágenes
├── Piedra.png                  # Imagen de la jugada Piedra
├── Papel.png                   # Imagen de la jugada Papel
├── Tijera.png                  # Imagen de la jugada Tijera
├── Lagarto.png                 # Imagen de la jugada Lagarto
└── Spock.png                   # Imagen de la jugada Spock
```

El proyecto está organizado en las siguientes clases:

### Jerarquía de Jugadas
- **Jugada** (clase padre)
  - Piedra
  - Papel
  - Tijera
  - Lagarto
  - Spock

Cada jugada implementa:
- `to_s`: Retorna el nombre de la jugada
- `puntos(contrincante)`: Calcula el resultado de enfrentar dos jugadas

### Jerarquía de Estrategias
- **Estrategia** (clase padre)
  - **Manual**: El usuario selecciona la jugada desde la interfaz
  - **Uniforme**: Selecciona aleatoriamente con probabilidad uniforme
  - **Sesgada**: Selecciona según pesos predefinidos
  - **Copiar**: Repite la última jugada del oponente
  - **Pensar**: Analiza el historial y predice la próxima jugada del oponente

### Clase Partida
Gestiona el flujo del juego, manteniendo:
- Puntajes de ambos jugadores
- Historial de jugadas
- Modos de juego (Rondas o Alcanzar N puntos)

---

## Archivos de Imágenes

El proyecto incluye 5 archivos PNG para representar las jugadas:
- `Piedra.png` - Representa la jugada Piedra (✊)
- `Papel.png` - Representa la jugada Papel (📄)
- `Tijera.png` - Representa la jugada Tijera (✂️)
- `Lagarto.png` - Representa la jugada Lagarto (🦎)
- `Spock.png` - Representa la jugada Spock (🖖)

### Cómo generar las imágenes:

1. Abre el archivo HTML `generador_imagenes.html` en tu navegador
2. Haz clic en "Descargar Todas las Imágenes (PNG)" 
3. Guarda todos los archivos en la misma carpeta que `RPTLS.rb`

**Nota**: Si no tienes las imágenes, el programa funciona perfectamente mostrando emojis y colores de respaldo para cada jugada.

---

## Requisitos y Dependencias

### Requisitos del Sistema
- Ruby 2.7 o superior
- Shoes (Green Shoes o Shoes 4)
- Imágenes PNG de las jugadas (incluidas en el proyecto)

### Instalación de Dependencias

#### Opción 1: Usando Green Shoes (Recomendado)
```bash
gem install green_shoes
```

#### Opción 2: Usando Shoes 4
```bash
gem install shoes --pre
```

#### Opción 3: Usando JRuby + Shoes (si hay problemas con las opciones anteriores)
```bash
# Instalar JRuby
brew install jruby  # En macOS
# O descargar desde https://www.jruby.org/

# Ejecutar con JRuby
jruby RPTLS.rb
```

---

## Cómo Ejecutar el Proyecto

### Ejecución Normal
```bash
ruby RPTLS.rb
```

### Si usas Green Shoes
```bash
shoes RPTLS.rb
```

### Con JRuby
```bash
jruby RPTLS.rb
```

---

## Uso de la Interfaz Gráfica

1. **Configuración Inicial**:
   - Ingresa los nombres de los jugadores
   - Selecciona la estrategia para cada jugador
   - Elige el modo de juego (Rondas o Alcanzar puntos)
   - Define el valor de N (número de rondas o puntos objetivo)

2. **Durante el Juego**:
   - Si seleccionaste estrategia "Manual", aparecerán botones para elegir tu jugada
   - Las estrategias automáticas juegan sin intervención
   - Presiona "Siguiente Ronda" para avanzar
   - El juego muestra las jugadas y actualiza los puntajes

3. **Fin del Juego**:
   - El juego termina automáticamente según el modo elegido
   - Puedes iniciar una nueva partida con el botón "Nueva Partida"

---

## Ejemplo de Uso Programático

El código también puede usarse sin interfaz gráfica para pruebas:

```ruby
# Configuración de estrategias
jug1 = Uniforme.new([:Piedra, :Papel, :Tijera, :Lagarto, :Spock])
jug2 = Pensar.new()

# Inicialización de partida
partida = Partida.new({ Jugador1: jug1, Jugador2: jug2 })

# Ejecutar modo 'Alcanzar' 5 puntos
partida.alcanzar(5)

# Ver resultados
puts "Puntaje Final:"
puts "#{partida.nombre1}: #{partida.puntaje1}"
puts "#{partida.nombre2}: #{partida.puntaje2}"
```

---

## Detalles de Implementación

### Estrategia Uniforme
Recibe una lista de movimientos posibles y selecciona uno aleatoriamente con distribución uniforme, eliminando duplicados automáticamente.

### Estrategia Sesgada
Usa un Hash con pesos para cada jugada. Por ejemplo:
```ruby
Sesgada.new({
  Piedra: 2,
  Papel: 2,
  Tijera: 2,
  Lagarto: 1,
  Spock: 1
})
```
Esto hace que Piedra, Papel y Tijera sean el doble de probables que Lagarto y Spock.

### Estrategia Pensar
Mantiene un registro de frecuencias de las jugadas del oponente y calcula qué jugada es más probable que haga. Luego selecciona la jugada que le ganaría a esa predicción.

### Semilla Aleatoria
Todas las estrategias que usan aleatoriedad comparten una semilla base (`@@semillaPadre`) que se incrementa para cada nueva instancia, permitiendo reproducibilidad en las pruebas.

---

## Problemas Conocidos y Soluciones

### Si Shoes no se instala correctamente:
- Intenta con Green Shoes: `gem install green_shoes`
- O usa JRuby que tiene mejor compatibilidad con Shoes

### Si aparecen errores de encoding:
Agrega al inicio del archivo: `# encoding: UTF-8`

### Si las imágenes no cargan:
La versión actual muestra emojis de respaldo. Para usar imágenes PNG, coloca archivos con los nombres exactos (Piedra.png, Papel.png, etc.) en la misma carpeta.

---

## Notas Adicionales

- El proyecto fue desarrollado siguiendo todas las especificaciones del enunciado
- Se implementaron todas las clases requeridas con sus métodos especificados
- La interfaz gráfica permite jugar de forma interactiva
- El código está comentado para facilitar su comprensión
- Se utilizó herencia y polimorfismo según los principios de POO
- El sistema de visualización es flexible: utiliza imágenes PNG si están disponibles, o emojis como respaldo

---

## Licencia

Este proyecto es parte de un trabajo académico para la Universidad Simón Bolívar.

---

**Fecha de Entrega**: Diciembre 2025