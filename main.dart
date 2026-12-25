import 'dart:math';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MinesweeperApp());

class MinesweeperApp extends StatelessWidget {
  const MinesweeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const MenuScreen(),
    );
  }
}

//  ГЛАВНОЕ МЕНЮ 

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => MenuScreenState();
}

class MenuScreenState extends State<MenuScreen> {
  final Map<String, List<int>> modes = {
    'Новичок':   [9, 9, 10],
    'Любитель':  [16, 16, 40],
    'Энтузиаст': [16, 30, 60],
    'Эксперт':   [24, 30, 99],
  };

  String selectedMode = 'Новичок';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2E), Color(0xFF2D2D44)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'САПЁР',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 40),
              for (final mode in modes.keys)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: SizedBox(
                    width: 260,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            selectedMode == mode ? Colors.blue : Colors.white24,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => setState(() => selectedMode = mode),
                      child: Text(mode, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              SizedBox(
                width: 260,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    final p = modes[selectedMode]!;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          rows: p[0],
                          cols: p[1],
                          mines: p[2],
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'НАЧАТЬ ИГРУ',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//  ИГРА

class Cell {
  bool mine = false;
  bool open = false;
  bool flag = false;
  int neighbors = 0;
}

class GameScreen extends StatefulWidget {
  final int rows;
  final int cols;
  final int mines;

  const GameScreen({
    super.key,
    required this.rows,
    required this.cols,
    required this.mines,
  });

  @override
  State<GameScreen> createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> {
  late List<List<Cell>> grid;
  bool gameOver = false;
  bool win = false;
  int flags = 0;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    final rnd = Random();
    gameOver = false;
    win = false;
    flags = 0;

    grid = List.generate(
        widget.rows, (_) => List.generate(widget.cols, (_) => Cell()));

    // Расставляем мины случайно
    int placed = 0;
    while (placed < widget.mines) {
      final r = rnd.nextInt(widget.rows);
      final c = rnd.nextInt(widget.cols);
      if (!grid[r][c].mine) {
        grid[r][c].mine = true;
        placed++;
      }
    }

    // Считаем соседей-мин у каждой клетки
    for (int r = 0; r < widget.rows; r++) {
      for (int c = 0; c < widget.cols; c++) {
        grid[r][c].neighbors = countMines(r, c);
      }
    }
    setState(() {});
  }

  int countMines(int r, int c) {
    int n = 0;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr, nc = c + dc;
        if (nr >= 0 &&
            nr < widget.rows &&
            nc >= 0 &&
            nc < widget.cols &&
            grid[nr][nc].mine) {
          n++;
        }
      }
    }
    return n;
  }

  void open(int r, int c) {
    if (gameOver) return;
    final cell = grid[r][c];
    if (cell.open || cell.flag) return;
    cell.open = true;

    if (cell.mine) {
      for (final row in grid) {
        for (final x in row) {
          if (x.mine) x.open = true;
        }
      }
      gameOver = true;
    } else if (cell.neighbors == 0) {
      // Открываем пустую область каскадом
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          final nr = r + dr, nc = c + dc;
          if (nr >= 0 &&
              nr < widget.rows &&
              nc >= 0 &&
              nc < widget.cols &&
              !grid[nr][nc].open) {
            open(nr, nc);
          }
        }
      }
    }
    checkWin();
    setState(() {});
  }

  void toggleFlag(int r, int c) {
    if (gameOver) return;
    final cell = grid[r][c];
    if (cell.open) return;
    setState(() {
      cell.flag = !cell.flag;
      flags += cell.flag ? 1 : -1;
    });
  }

  void checkWin() {
    int closed = 0;
    for (final row in grid) {
      for (final x in row) {
        if (!x.open) closed++;
      }
    }
    if (closed == widget.mines) {
      win = true;
      gameOver = true;
    }
  }

  Color cellColor(Cell cell) {
    if (cell.open) return cell.mine ? Colors.red : Colors.grey.shade300;
    return Colors.blueGrey;
  }
  Color numberColor(int n) {
  const colors = [
    Colors.blue,
    Colors.green,
    Colors.red,
    Colors.purple,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.brown,
  ];
  return colors[n - 1];
}

  String cellText(Cell cell) {
    if (!cell.open) return cell.flag ? '🚩' : '';
    if (cell.mine) return '💣';
    if (cell.neighbors == 0) return '';
    return '${cell.neighbors}';
  }
@override
  Widget build(BuildContext context) {
    double cellSize=30.0;
    double finalSize = cellSize;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(win
            ? 'Победа! 🎉'
            : gameOver
                ? 'Проигрыш'
                : 'Мин осталось: ${widget.mines - flags}'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: reset),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.zoom_in, size: 20),
                Expanded(
                  child: Slider(
                    value: cellSize,
                    min: 20,
                    max: 80,
                    divisions: 30,
                    label: '${cellSize.round()} px',
                    onChanged: (v) => setState(() => cellSize = v),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      for (int r = 0; r < widget.rows; r++)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int c = 0; c < widget.cols; c++)
                              GestureDetector(
                                onTap: () => open(r, c),
                                onLongPress: () => toggleFlag(r, c),
                                child: Container(
                                  width: finalSize,
                                  height: finalSize,
                                  margin: const EdgeInsets.all(1),
                                  color: cellColor(grid[r][c]),
                                  alignment: Alignment.center,
                                  child: Text(
                                    cellText(grid[r][c]),
                                    style: TextStyle(
                                      fontSize: finalSize * 0.5,
                                      fontWeight: FontWeight.bold,
                                      color: grid[r][c].open &&
                                              !grid[r][c].mine &&
                                              grid[r][c].neighbors > 0
                                          ? numberColor(grid[r][c].neighbors)
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}