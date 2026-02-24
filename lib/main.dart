import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

/*
  Flusso del gioco:
  1) initState -> reset stato iniziale + avvio timer periodico.
  2) Ogni tick: calcolo nuova testa, controllo collisioni, crescita o movimento.
  3) Swipe utente: aggiorna la direzione per il tick successivo.
  4) Collisione: Game Over e stop timer.
  5) Pulsante Ricomincia: reset completo e riavvio loop.
*/

void main() {
  // Entry point dell'app Flutter.
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snake Swipe',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const SnakePage(),
    );
  }
}

class SnakePage extends StatefulWidget {
  const SnakePage({super.key});

  @override
  State<SnakePage> createState() => _SnakePageState();
}

class _SnakePageState extends State<SnakePage> {
  // Dimensione logica della griglia di gioco.
  static const int rows = 20;
  static const int columns = 20;
  // Velocita' di aggiornamento: piu' basso = snake piu' veloce.
  static const Duration tickRate = Duration(milliseconds: 180);

  final Random _random = Random();

  // Il serpente e' una lista di celle: primo elemento = testa.
  late List<Point<int>> _snake;
  // Posizione corrente del cibo.
  late Point<int> _food;
  // Direzione attuale e prossima direzione richiesta dall'utente.
  Direction _direction = Direction.right;
  Direction _queuedDirection = Direction.right;

  // Timer del game loop.
  Timer? _timer;
  bool _isGameOver = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    // Setup iniziale dello stato e avvio della simulazione.
    _resetGame();
    _startLoop();
  }

  @override
  void dispose() {
    // Evita leak del Timer quando la pagina viene distrutta.
    _timer?.cancel();
    super.dispose();
  }

  void _startLoop() {
    // Avvia (o riavvia) il loop periodico del gioco.
    _timer?.cancel();
    _timer = Timer.periodic(tickRate, (_) => _tick());
  }

  void _resetGame() {
    // Posizioniamo lo snake al centro, orientato verso destra.
    final centerX = columns ~/ 2;
    final centerY = rows ~/ 2;

    setState(() {
      _snake = [
        Point<int>(centerX, centerY),
        Point<int>(centerX - 1, centerY),
        Point<int>(centerX - 2, centerY),
      ];
      _direction = Direction.right;
      _queuedDirection = Direction.right;
      _score = 0;
      _isGameOver = false;
      _food = _generateFood();
    });
  }

  Point<int> _generateFood() {
    // Genera coordinate casuali finche' non trova una cella libera.
    Point<int> point;
    do {
      point = Point<int>(_random.nextInt(columns), _random.nextInt(rows));
    } while (_snake.contains(point));
    return point;
  }

  void _tick() {
    if (_isGameOver) return;

    // Applica l'ultima direzione valida impostata con lo swipe.
    _direction = _queuedDirection;
    final head = _snake.first;
    // Calcola la prossima posizione della testa in base alla direzione.
    final next = switch (_direction) {
      Direction.up => Point<int>(head.x, head.y - 1),
      Direction.down => Point<int>(head.x, head.y + 1),
      Direction.left => Point<int>(head.x - 1, head.y),
      Direction.right => Point<int>(head.x + 1, head.y),
    };

    // Controlli di collisione: muri o corpo dello snake.
    final hitWall =
        next.x < 0 || next.x >= columns || next.y < 0 || next.y >= rows;
    final hitBody = _snake.contains(next);

    if (hitWall || hitBody) {
      // Stato terminale: il loop viene fermato, resta visibile il bottone restart.
      setState(() {
        _isGameOver = true;
      });
      _timer?.cancel();
      return;
    }

    setState(() {
      // Muove lo snake aggiungendo una nuova testa.
      _snake.insert(0, next);

      if (next == _food) {
        // Se mangia, aumenta punteggio e NON rimuove la coda (quindi cresce).
        _score++;
        _food = _generateFood();
      } else {
        // Movimento normale: rimuove la coda per mantenere lunghezza costante.
        _snake.removeLast();
      }
    });
  }

  void _onSwipe(DragEndDetails details) {
    if (_isGameOver) return;

    // Ricava direzione dominante dallo swipe tramite velocita' finale.
    final velocity = details.velocity.pixelsPerSecond;
    final absDx = velocity.dx.abs();
    final absDy = velocity.dy.abs();

    // Ignora swipe troppo deboli/corti.
    if (absDx < 80 && absDy < 80) return;

    Direction newDirection;
    if (absDx > absDy) {
      newDirection = velocity.dx > 0 ? Direction.right : Direction.left;
    } else {
      newDirection = velocity.dy > 0 ? Direction.down : Direction.up;
    }

    if (_isOpposite(newDirection, _direction)) return;

    // Salva la direzione per il prossimo tick.
    _queuedDirection = newDirection;
  }

  bool _isOpposite(Direction a, Direction b) {
    // Evita inversione a 180 gradi (causerebbe auto-collisione immediata).
    return (a == Direction.up && b == Direction.down) ||
        (a == Direction.down && b == Direction.up) ||
        (a == Direction.left && b == Direction.right) ||
        (a == Direction.right && b == Direction.left);
  }

  @override
  Widget build(BuildContext context) {
    final boardAspectRatio = columns / rows;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake con Swipe'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Punti: $_score',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        // Cattura swipe ovunque nell'area di gioco.
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: _onSwipe,
        onVerticalDragEnd: _onSwipe,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                'Swipe per muoverti',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: boardAspectRatio,
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black87, width: 2),
                      ),
                      child: GridView.builder(
                        // Griglia bloccata: lo scorrimento e' gestito dal gioco.
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: rows * columns,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                        ),
                        itemBuilder: (context, index) {
                          // Converte indice lineare in coordinate (x, y).
                          final x = index % columns;
                          final y = index ~/ columns;
                          final point = Point<int>(x, y);

                          final isHead = point == _snake.first;
                          final isBody = _snake.contains(point);
                          final isFood = point == _food;

                          Color color = Colors.white;
                          // Priorita' visuale: cibo > testa > corpo > sfondo.
                          if (isFood) {
                            color = Colors.redAccent;
                          } else if (isHead) {
                            color = Colors.green.shade800;
                          } else if (isBody) {
                            color = Colors.green.shade400;
                          }

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 90),
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (_isGameOver)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Column(
                    children: [
                      const Text(
                        'Game Over',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () {
                          // Restart "pulito": ricrea stato iniziale e riattiva il timer.
                          _resetGame();
                          _startLoop();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Ricomincia'),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox(height: 26),
            ],
          ),
        ),
      ),
    );
  }
}

// Direzioni cardinali usate dal movimento a griglia.
enum Direction { up, down, left, right }
