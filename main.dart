import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MinesweeperApp());

class MinesweeperApp extends StatelessWidget {
  const MinesweeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GameScreen(),
    );
  }
}

class Cell {
  bool mine = false;
  bool open = false;
  bool flag = false;
  int neighbors = 0;
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int rows = 10;
  static const int cols = 10;
  static const int mines = 12;

  late List<List<Cell>> grid;
  bool gameOver = false;
  bool win = false;

  void reset() {
    final rnd = Random();
    grid = List.generate(rows, (_) => List.generate(cols, (_) => Cell()));

    int placed = 0;
    while (placed < mines) {
      final r = rnd.nextInt(rows);
      final c = rnd.nextInt(cols);
      if (!grid[r][c].mine) {
        grid[r][c].mine = true;
        placed++;
      }
    }

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (!grid[r][c].mine) {
          grid[r][c].neighbors = countMinesAround(r, c);
        }
      }
    }

    gameOver = false;
    win = false;
    setState(() {});
  }

  int countMinesAround(int r, int c) {
    int n = 0;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr;
        final nc = c + dc;
        if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && grid[nr][nc].mine) {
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
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
            open(nr, nc);
          }
        }
      }
    }
    checkWin();
    setState(() {});
  }

  void checkWin() {
    bool allOpen = true;
    for (final row in grid) {
      for (final x in row) {
        if (!x.mine && !x.open) allOpen = false;
      }
    }
    if (allOpen) {
      win = true;
      gameOver = true;
    }
  }

  void toggleFlag(int r, int c) {
    if (gameOver) return;
    if (!grid[r][c].open) {
      grid[r][c].flag = !grid[r][c].flag;
      setState(() {});
    }
  }
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Сапёр')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              gameOver
                  ? (win ? 'Победа! 🎉' : 'Взрыв! 💥 Попробуйте снова')
                  : 'Мин на поле: $mines',
              style: const TextStyle(fontSize: 20),
            ),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 400,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    childAspectRatio: 1.0,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  itemCount: rows * cols,
                  itemBuilder: (context, index) {
                    final r = index ~/ cols;
                    final c = index % cols;
                    return buildCell(r, c);
                  },
                ),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: reset,
            child: const Text('Новая игра'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
  
  Widget buildCell(int r, int c) {
    final cell = grid[r][c];

    Color color = Colors.blueGrey;
    if (cell.open) {
      color = cell.mine ? Colors.red : Colors.grey[300]!;
    }

    String text = '';
    if (cell.open) {
      if (cell.mine) {
        text = '💣';
      } else if (cell.neighbors > 0) {
        text = '${cell.neighbors}';
      }
    } else if (cell.flag) {
      text = '🚩';
    }

    return GestureDetector(
      onTap: () => open(r, c),
      onLongPress: () => toggleFlag(r, c),
      child: Container(
        margin: const EdgeInsets.all(1),
        color: color,
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}