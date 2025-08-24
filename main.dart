import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(CrushGame());

class CrushGame extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Candy Crush Clone',
      debugShowCheckedModeBanner: false,
      home: GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const int gridSize = 6;
  static const List<Color> tileColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.yellow,
  ];

  late List<List<Color>> grid;
  int score = 0;
  Point<int>? selected;

  @override
  void initState() {
    super.initState();
    initGrid();
    Future.delayed(Duration(milliseconds: 200), () {
      checkMatches();
    });
  }

  void initGrid() {
    final random = Random();
    grid = List.generate(gridSize, (_) {
      return List.generate(gridSize, (_) {
        return tileColors[random.nextInt(tileColors.length)];
      });
    });
  }

  void swapTiles(Point<int> a, Point<int> b) {
    final temp = grid[a.x][a.y];
    grid[a.x][a.y] = grid[b.x][b.y];
    grid[b.x][b.y] = temp;
  }

  bool isAdjacent(Point<int> a, Point<int> b) {
    return (a.x == b.x && (a.y - b.y).abs() == 1) ||
        (a.y == b.y && (a.x - b.x).abs() == 1);
  }

  void handleTap(int x, int y) {
    if (selected == null) {
      setState(() => selected = Point(x, y));
    } else {
      if (isAdjacent(selected!, Point(x, y))) {
        setState(() {
          swapTiles(selected!, Point(x, y));
        });
        if (!checkMatches()) {
          // No match, swap back
          Future.delayed(Duration(milliseconds: 300), () {
            setState(() {
              swapTiles(selected!, Point(x, y));
              selected = null;
            });
          });
        } else {
          setState(() {
            selected = null;
          });
        }
      } else {
        setState(() => selected = Point(x, y));
      }
    }
  }

  bool checkMatches() {
    final toRemove = <Point<int>>{};

    // Horizontal
    for (int x = 0; x < gridSize; x++) {
      for (int y = 0; y < gridSize - 2; y++) {
        final c = grid[x][y];
        if (c == grid[x][y + 1] && c == grid[x][y + 2]) {
          toRemove.addAll([Point(x, y), Point(x, y + 1), Point(x, y + 2)]);
        }
      }
    }

    // Vertical
    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize - 2; x++) {
        final c = grid[x][y];
        if (c == grid[x + 1][y] && c == grid[x + 2][y]) {
          toRemove.addAll([Point(x, y), Point(x + 1, y), Point(x + 2, y)]);
        }
      }
    }

    if (toRemove.isNotEmpty) {
      setState(() {
        score += toRemove.length;
        for (var p in toRemove) {
          grid[p.x][p.y] = Colors.transparent;
        }
      });

      Future.delayed(Duration(milliseconds: 250), () {
        applyGravity();
        refillTiles();
        checkMatches();
      });

      return true;
    }
    return false;
  }

  void applyGravity() {
    for (int y = 0; y < gridSize; y++) {
      for (int x = gridSize - 1; x > 0; x--) {
        if (grid[x][y] == Colors.transparent) {
          for (int k = x - 1; k >= 0; k--) {
            if (grid[k][y] != Colors.transparent) {
              grid[x][y] = grid[k][y];
              grid[k][y] = Colors.transparent;
              break;
            }
          }
        }
      }
    }
  }

  void refillTiles() {
    final random = Random();
    for (int x = 0; x < gridSize; x++) {
      for (int y = 0; y < gridSize; y++) {
        if (grid[x][y] == Colors.transparent) {
          grid[x][y] = tileColors[random.nextInt(tileColors.length)];
        }
      }
    }
  }

  Widget buildTile(int x, int y) {
    final color = grid[x][y];
    return GestureDetector(
      onTap: () => handleTap(x, y),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: color,
          border: (selected?.x == x && selected?.y == y)
              ? Border.all(color: Colors.white, width: 3)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade900,
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade700,
        title: Text("🍭 Candy Crush Clone"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                score = 0;
                initGrid();
                selected = null;
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 20),
          Text("Score: $score", style: TextStyle(fontSize: 24, color: Colors.white)),
          SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(20),
              itemCount: gridSize * gridSize,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridSize,
              ),
              itemBuilder: (context, index) {
                final x = index ~/ gridSize;
                final y = index % gridSize;
                return buildTile(x, y);
              },
            ),
          ),
        ],
      ),
    );
  }
}
