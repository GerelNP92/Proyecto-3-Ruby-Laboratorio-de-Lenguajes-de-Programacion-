# Proyecto 3: Piedra, Papel, Tijera, Lagarto, Spock
# CI-3661 - Laboratorio de Lenguajes de Programación I
# Septiembre-Diciembre 2025
# Gerel Negreira Peruzzi - 09-11163

require 'shoes'

# Clase padre para todas las jugadas
class Jugada
  # Método para obtener la representación en string
  def to_s
    self.class.name
  end
  
  # Método que calcula los puntos según la jugada contraria
  def puntos(contrincante)
    if gana_a?(contrincante)
      [1, 0]
    elsif contrincante.gana_a?(self)
      [0, 1]
    else
      [0, 0]
    end
  end
  
  # Método auxiliar para verificar si esta jugada le gana a otra
  def gana_a?(otra)
    false
  end
end

# Subclases de Jugada
class Piedra < Jugada
  def gana_a?(otra)
    otra.is_a?(Tijera) || otra.is_a?(Lagarto)
  end
end

class Papel < Jugada
  def gana_a?(otra)
    otra.is_a?(Piedra) || otra.is_a?(Spock)
  end
end

class Tijera < Jugada
  def gana_a?(otra)
    otra.is_a?(Papel) || otra.is_a?(Lagarto)
  end
end

class Lagarto < Jugada
  def gana_a?(otra)
    otra.is_a?(Spock) || otra.is_a?(Papel)
  end
end

class Spock < Jugada
  def gana_a?(otra)
    otra.is_a?(Tijera) || otra.is_a?(Piedra)
  end
end

# Clase padre para las estrategias
class Estrategia
  @@semillaPadre = 42
  
  def prox(jugada_anterior = nil)
    # Este método debe ser implementado en las subclases
    raise "Método prox no implementado en subclase"
  end
  
  protected
  
  # Método auxiliar para crear una jugada desde su nombre
  def crear_jugada(nombre)
    case nombre.to_sym
    when :Piedra
      Piedra.new
    when :Papel
      Papel.new
    when :Tijera
      Tijera.new
    when :Lagarto
      Lagarto.new
    when :Spock
      Spock.new
    end
  end
end

# Estrategia Manual (para interfaz gráfica)
class Manual < Estrategia
  attr_accessor :jugada_seleccionada
  
  def initialize
    @jugada_seleccionada = nil
  end
  
  def prox(jugada_anterior = nil)
    # La jugada será establecida desde la GUI
    @jugada_seleccionada
  end
end

# Estrategia Uniforme
class Uniforme < Estrategia
  def initialize(movimientos)
    @movimientos = movimientos.uniq
    @random = Random.new(@@semillaPadre)
    @@semillaPadre += 1
  end
  
  def prox(jugada_anterior = nil)
    mov = @movimientos.sample(random: @random)
    crear_jugada(mov)
  end
end

# Estrategia Sesgada
class Sesgada < Estrategia
  def initialize(pesos)
    @pesos = pesos
    @random = Random.new(@@semillaPadre)
    @@semillaPadre += 1
  end
  
  def prox(jugada_anterior = nil)
    # Calculamos la suma total de pesos
    total = @pesos.values.sum.to_f
    
    # Generamos un número aleatorio entre 0 y el total
    valor = @random.rand * total
    
    # Seleccionamos la jugada según el peso
    acumulado = 0
    @pesos.each do |jugada, peso|
      acumulado += peso
      if valor <= acumulado
        return crear_jugada(jugada)
      end
    end
    
    # Fallback (nunca debería llegar aquí)
    crear_jugada(@pesos.keys.first)
  end
end

# Estrategia Copiar
class Copiar < Estrategia
  def initialize
    @primera_jugada = true
    @random = Random.new(@@semillaPadre)
    @@semillaPadre += 1
  end
  
  def prox(jugada_anterior = nil)
    if @primera_jugada || jugada_anterior.nil?
      @primera_jugada = false
      # En la primera ronda, juega aleatorio
      opciones = [:Piedra, :Papel, :Tijera, :Lagarto, :Spock]
      crear_jugada(opciones.sample(random: @random))
    else
      # Copia la última jugada del oponente
      jugada_anterior.class.new
    end
  end
end

# Estrategia Pensar
class Pensar < Estrategia
  def initialize
    @historial = Hash.new(0)
    @random = Random.new(@@semillaPadre)
    @@semillaPadre += 1
  end
  
  def prox(jugada_anterior = nil)
    # Actualizamos el historial con la jugada del oponente
    unless jugada_anterior.nil?
      @historial[jugada_anterior.class.name.to_sym] += 1
    end
    
    # Si no hay historial suficiente, jugamos aleatorio
    if @historial.empty?
      opciones = [:Piedra, :Papel, :Tijera, :Lagarto, :Spock]
      return crear_jugada(opciones.sample(random: @random))
    end
    
    # Calculamos la jugada más probable del oponente
    jugada_mas_probable = @historial.max_by { |k, v| v }[0]
    
    # Elegimos la jugada que le gane a la más probable
    jugada_ganadora = calcular_jugada_ganadora(jugada_mas_probable)
    crear_jugada(jugada_ganadora)
  end
  
  private
  
  def calcular_jugada_ganadora(jugada_oponente)
    # Mapa de qué le gana a cada jugada
    victorias = {
      Piedra: [:Tijera, :Papel],
      Papel: [:Piedra, :Tijera],
      Tijera: [:Papel, :Lagarto],
      Lagarto: [:Spock, :Tijera],
      Spock: [:Tijera, :Papel]
    }
    
    # Devolvemos una de las jugadas que le ganan
    victorias[jugada_oponente].sample(random: @random)
  end
end

# Clase Partida
class Partida
  attr_reader :jugador1, :jugador2, :puntaje1, :puntaje2
  attr_reader :nombre1, :nombre2, :historial
  
  def initialize(config)
    @nombre1 = config.keys[0].to_s
    @nombre2 = config.keys[1].to_s
    @jugador1 = config.values[0]
    @jugador2 = config.values[1]
    @puntaje1 = 0
    @puntaje2 = 0
    @historial = []
    @ultima_jugada1 = nil
    @ultima_jugada2 = nil
  end
  
  def jugar_ronda
    # Cada jugador hace su jugada
    j1 = @jugador1.prox(@ultima_jugada2)
    j2 = @jugador2.prox(@ultima_jugada1)
    
    # Guardamos las jugadas para la próxima ronda
    @ultima_jugada1 = j1
    @ultima_jugada2 = j2
    
    # Calculamos los puntos
    pts = j1.puntos(j2)
    @puntaje1 += pts[0]
    @puntaje2 += pts[1]
    
    # Agregamos al historial
    @historial << {
      jugada1: j1,
      jugada2: j2,
      puntos1: pts[0],
      puntos2: pts[1]
    }
    
    return j1, j2, pts
  end
  
  def rondas(n)
    n.times do
      jugar_ronda
    end
  end
  
  def alcanzar(n)
    while @puntaje1 < n && @puntaje2 < n
      jugar_ronda
    end
  end
  
  def reiniciar
    @puntaje1 = 0
    @puntaje2 = 0
    @historial = []
    @ultima_jugada1 = nil
    @ultima_jugada2 = nil
  end
end

# Interfaz Gráfica con Shoes
Shoes.app(title: "Piedra, Papel, Tijera, Lagarto, Spock", width: 900, height: 700) do
  background "#2c3e50"
  
  # Variables globales de la app
  @partida = nil
  @modo_juego = :rondas
  @objetivo = 5
  @jugada_j1 = nil
  @jugada_j2 = nil
  @estrategia_j1 = nil
  @estrategia_j2 = nil
  
  # Pantalla de configuración
  @config_flow = flow do
    background "#34495e"
    
    stack(width: 850, margin: 20) do
      title "Configuración del Juego", stroke: white, align: "center"
      
      # Jugador 1
      stack(margin_top: 30) do
        subtitle "Jugador 1", stroke: white
        
        flow do
          para "Nombre: ", stroke: white
          @nombre1_edit = edit_line(text: "Jugador 1", width: 200)
        end
        
        flow(margin_top: 10) do
          para "Estrategia: ", stroke: white
          @estrategia1_list = list_box(
            items: ["Manual", "Uniforme", "Sesgada", "Copiar", "Pensar"],
            choose: "Manual",
            width: 200
          )
        end
      end
      
      # Jugador 2
      stack(margin_top: 30) do
        subtitle "Jugador 2", stroke: white
        
        flow do
          para "Nombre: ", stroke: white
          @nombre2_edit = edit_line(text: "Jugador 2", width: 200)
        end
        
        flow(margin_top: 10) do
          para "Estrategia: ", stroke: white
          @estrategia2_list = list_box(
            items: ["Manual", "Uniforme", "Sesgada", "Copiar", "Pensar"],
            choose: "Uniforme",
            width: 200
          )
        end
      end
      
      # Modo de juego
      stack(margin_top: 30) do
        subtitle "Modo de Juego", stroke: white
        
        flow do
          @modo_rondas_radio = radio(:modo)
          para "Jugar N rondas ", stroke: white
          @modo_rondas_radio.checked = true
        end
        
        flow do
          @modo_alcanzar_radio = radio(:modo)
          para "Alcanzar N puntos ", stroke: white
        end
        
        flow(margin_top: 10) do
          para "Valor de N: ", stroke: white
          @objetivo_edit = edit_line(text: "5", width: 100)
        end
      end
      
      # Botón iniciar
      button("Iniciar Juego", margin_top: 30, width: 200, height: 50) do
        iniciar_juego
      end
    end
  end
  
  # Función para iniciar el juego
  def iniciar_juego
    # Crear estrategias
    est1 = crear_estrategia(@estrategia1_list.text)
    est2 = crear_estrategia(@estrategia2_list.text)
    
    @estrategia_j1 = est1
    @estrategia_j2 = est2
    
    # Determinar modo de juego
    @modo_juego = @modo_rondas_radio.checked? ? :rondas : :alcanzar
    @objetivo = @objetivo_edit.text.to_i
    
    # Crear partida
    nombre1 = @nombre1_edit.text
    nombre2 = @nombre2_edit.text
    
    @partida = Partida.new({
      nombre1.to_sym => est1,
      nombre2.to_sym => est2
    })
    
    # Ocultar configuración y mostrar juego
    @config_flow.hide
    mostrar_pantalla_juego
  end
  
  def crear_estrategia(nombre)
    case nombre
    when "Manual"
      Manual.new
    when "Uniforme"
      Uniforme.new([:Piedra, :Papel, :Tijera, :Lagarto, :Spock])
    when "Sesgada"
      Sesgada.new({
        Piedra: 2,
        Papel: 2,
        Tijera: 2,
        Lagarto: 1,
        Spock: 1
      })
    when "Copiar"
      Copiar.new
    when "Pensar"
      Pensar.new
    end
  end
  
  def mostrar_pantalla_juego
    @juego_flow = flow do
      background "#2c3e50"
      
      # Encabezado
      stack(width: 1.0, margin: 20) do
        title "Piedra, Papel, Tijera, Lagarto, Spock", 
              stroke: white, align: "center"
        
        @info_modo = para "Modo: #{@modo_juego} - Objetivo: #{@objetivo}", 
                          stroke: white, align: "center", size: 14
      end
      
      # Área de juego
      flow(margin: 20) do
        # Jugador 1
        stack(width: 400) do
          @titulo_j1 = subtitle @partida.nombre1, 
                                stroke: white, align: "center"
          @puntaje_j1 = para "Puntos: 0", 
                             stroke: white, align: "center", size: 20
          
          @imagen_j1 = stack(width: 1.0, height: 150) do
            # Imagen se cargará dinámicamente
          end
          
          @jugada_j1_texto = para "", stroke: white, 
                                   align: "center", size: 16, margin_top: 10
          
          # Botones para estrategia manual (solo si aplica)
          @botones_j1 = stack(margin_top: 20) do
            if @estrategia_j1.is_a?(Manual)
              para "Selecciona tu jugada:", stroke: white, align: "center"
              flow do
                button("Piedra") { seleccionar_jugada(1, :Piedra) }
                button("Papel") { seleccionar_jugada(1, :Papel) }
                button("Tijera") { seleccionar_jugada(1, :Tijera) }
              end
              flow do
                button("Lagarto") { seleccionar_jugada(1, :Lagarto) }
                button("Spock") { seleccionar_jugada(1, :Spock) }
              end
            end
          end
        end
        
        # Espacio central
        stack(width: 100) do
          para "VS", stroke: white, align: "center", 
               size: 40, margin_top: 100
        end
        
        # Jugador 2
        stack(width: 400) do
          @titulo_j2 = subtitle @partida.nombre2, 
                                stroke: white, align: "center"
          @puntaje_j2 = para "Puntos: 0", 
                             stroke: white, align: "center", size: 20
          
          @imagen_j2 = stack(width: 1.0, height: 150) do
            # Imagen se cargará dinámicamente
          end
          
          @jugada_j2_texto = para "", stroke: white, 
                                   align: "center", size: 16, margin_top: 10
          
          # Botones para estrategia manual (solo si aplica)
          @botones_j2 = stack(margin_top: 20) do
            if @estrategia_j2.is_a?(Manual)
              para "Selecciona tu jugada:", stroke: white, align: "center"
              flow do
                button("Piedra") { seleccionar_jugada(2, :Piedra) }
                button("Papel") { seleccionar_jugada(2, :Papel) }
                button("Tijera") { seleccionar_jugada(2, :Tijera) }
              end
              flow do
                button("Lagarto") { seleccionar_jugada(2, :Lagarto) }
                button("Spock") { seleccionar_jugada(2, :Spock) }
              end
            end
          end
        end
      end
      
      # Resultado de la ronda
      stack(width: 1.0, margin: 20) do
        @resultado_ronda = para "", stroke: white, 
                                 align: "center", size: 18
      end
      
      # Botón siguiente ronda
      stack(width: 1.0, margin: 20) do
        flow do
          @boton_siguiente = button("Siguiente Ronda", 
                                     width: 200, height: 50, 
                                     margin_left: 350) do
            siguiente_ronda
          end
          
          button("Nueva Partida", width: 200, height: 50, 
                 margin_left: 10) do
            nueva_partida
          end
        end
      end
    end
  end
  
  def seleccionar_jugada(jugador, tipo)
    if jugador == 1
      case tipo
      when :Piedra
        @jugada_j1 = Piedra.new
      when :Papel
        @jugada_j1 = Papel.new
      when :Tijera
        @jugada_j1 = Tijera.new
      when :Lagarto
        @jugada_j1 = Lagarto.new
      when :Spock
        @jugada_j1 = Spock.new
      end
      @estrategia_j1.jugada_seleccionada = @jugada_j1
    else
      case tipo
      when :Piedra
        @jugada_j2 = Piedra.new
      when :Papel
        @jugada_j2 = Papel.new
      when :Tijera
        @jugada_j2 = Tijera.new
      when :Lagarto
        @jugada_j2 = Lagarto.new
      when :Spock
        @jugada_j2 = Spock.new
      end
      @estrategia_j2.jugada_seleccionada = @jugada_j2
    end
  end
  
  def siguiente_ronda
    # Verificar si algún jugador manual no ha seleccionado
    if @estrategia_j1.is_a?(Manual) && @jugada_j1.nil?
      alert("#{@partida.nombre1} debe seleccionar una jugada")
      return
    end
    
    if @estrategia_j2.is_a?(Manual) && @jugada_j2.nil?
      alert("#{@partida.nombre2} debe seleccionar una jugada")
      return
    end
    
    # Jugar ronda
    j1, j2, pts = @partida.jugar_ronda
    
    # Actualizar interfaz
    actualizar_interfaz(j1, j2, pts)
    
    # Resetear jugadas manuales
    @jugada_j1 = nil
    @jugada_j2 = nil
    
    # Verificar fin del juego
    verificar_fin_juego
  end
  
  def actualizar_interfaz(j1, j2, pts)
    # Actualizar puntajes
    @puntaje_j1.text = "Puntos: #{@partida.puntaje1}"
    @puntaje_j2.text = "Puntos: #{@partida.puntaje2}"
    
    # Mostrar jugadas con imágenes
    mostrar_imagen_jugada(@imagen_j1, j1)
    mostrar_imagen_jugada(@imagen_j2, j2)
    
    # Mostrar jugadas (texto como respaldo)
    @jugada_j1_texto.text = j1.to_s
    @jugada_j2_texto.text = j2.to_s
    
    # Mostrar resultado
    if pts[0] > pts[1]
      @resultado_ronda.text = "¡#{@partida.nombre1} gana esta ronda!"
    elsif pts[1] > pts[0]
      @resultado_ronda.text = "¡#{@partida.nombre2} gana esta ronda!"
    else
      @resultado_ronda.text = "¡Empate!"
    end
  end
  
  def mostrar_imagen_jugada(contenedor, jugada)
    contenedor.clear do
      nombre_archivo = "#{jugada.to_s}.png"
      
      # Intentar cargar la imagen
      begin
        if File.exist?(nombre_archivo)
          image(nombre_archivo, width: 150, height: 150, 
                margin_left: 125, margin_top: 20)
        else
          # Si no existe la imagen, mostrar un círculo de color
          stack(margin_left: 125, margin_top: 20, width: 150, height: 150) do
            background obtener_color_jugada(jugada)
            para obtener_emoji_jugada(jugada), stroke: white, 
                 align: "center", size: 60, margin_top: 45
          end
        end
      rescue
        # Si hay error cargando, mostrar representación simple
        stack(margin_left: 125, margin_top: 20, width: 150, height: 150) do
          background obtener_color_jugada(jugada)
          para obtener_emoji_jugada(jugada), stroke: white, 
               align: "center", size: 60, margin_top: 45
        end
      end
    end
  end
  
  def obtener_color_jugada(jugada)
    case jugada.class.name
    when "Piedra"
      "#95a5a6"
    when "Papel"
      "#ecf0f1"
    when "Tijera"
      "#e74c3c"
    when "Lagarto"
      "#27ae60"
    when "Spock"
      "#3498db"
    else
      "#34495e"
    end
  end
  
  def obtener_emoji_jugada(jugada)
    case jugada.class.name
    when "Piedra"
      "✊"
    when "Papel"
      "✋"
    when "Tijera"
      "✌️"
    when "Lagarto"
      "🦎"
    when "Spock"
      "🖖"
    else
      "?"
    end
  end
  
  def verificar_fin_juego
    fin = false
    ganador = ""
    
    if @modo_juego == :rondas
      if @partida.historial.length >= @objetivo
        fin = true
        if @partida.puntaje1 > @partida.puntaje2
          ganador = @partida.nombre1
        elsif @partida.puntaje2 > @partida.puntaje1
          ganador = @partida.nombre2
        else
          ganador = "Empate"
        end
      end
    else # modo alcanzar
      if @partida.puntaje1 >= @objetivo
        fin = true
        ganador = @partida.nombre1
      elsif @partida.puntaje2 >= @objetivo
        fin = true
        ganador = @partida.nombre2
      end
    end
    
    if fin
      @boton_siguiente.hide
      if ganador == "Empate"
        @resultado_ronda.text = "¡Juego terminado! Es un empate"
      else
        @resultado_ronda.text = "¡Juego terminado! Ganador: #{ganador}"
      end
    end
  end
  
  def nueva_partida
    @juego_flow.clear
    @juego_flow.hide
    @config_flow.show
    
    if @partida
      @partida.reiniciar
    end
  end
end