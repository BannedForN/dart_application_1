import 'dart:io';
import 'dart:math';

class Cell {
  String symbol;
  bool isShip;
  bool isHit;
  Cell({this.symbol = '·', this.isShip = false, this.isHit = false});
}

class Ship {
  List<Point<int>> positions;
  Ship(this.positions);
}

class Board {
  static const int size = 10;
  final List<List<Cell>> grid =
      List.generate(size, (_) => List.generate(size, (_) => Cell()));

  bool _canPlaceShip(int x, int y, int size, bool horizontal) {
    for (int i = 0; i < size; i++) {
      int nx = x + (horizontal ? i : 0);
      int ny = y + (horizontal ? 0 : i);
      if (nx >= Board.size || ny >= Board.size) return false;
      if (grid[ny][nx].isShip) return false;
    }
    return true;
  }

  void _placeShip(int x, int y, int size, bool horizontal) {
    for (int i = 0; i < size; i++) {
      grid[y + (horizontal ? 0 : i)][x + (horizontal ? i : 0)].isShip = true;
    }
  }

  void placeShipsRandomly() {
    final random = Random();
    final shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];

    for (int shipSize in shipSizes) {
      bool placed = false;
      while (!placed) {
        bool horizontal = random.nextBool();
        int x = random.nextInt(size - (horizontal ? shipSize : 0));
        int y = random.nextInt(size - (horizontal ? 0 : shipSize));
        if (_canPlaceShip(x, y, shipSize, horizontal)) {
          _placeShip(x, y, shipSize, horizontal);
          placed = true;
        }
      }
    }
  }

  void placeShipsManually() {
    final shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
    display();

    for (int shipSize in shipSizes) {
      bool placed = false;
      while (!placed) {
        stdout.writeln('\nРазмещение корабля длиной $shipSize');
        stdout.write('Введите координаты начала (x y): ');
        var input = stdin.readLineSync();
        if (input == null) continue;
        var parts = input.split(' ');
        if (parts.length != 2) continue;

        int? x = int.tryParse(parts[0]);
        int? y = int.tryParse(parts[1]);
        if (x == null || y == null) {
          stdout.writeln('Некорректный ввод.');
          continue;
        }

        stdout.write('Ориентация (h — горизонтально, v — вертикально): ');
        var dir = stdin.readLineSync()?.toLowerCase();
        bool horizontal = dir == 'h';

        if (_canPlaceShip(x, y, shipSize, horizontal)) {
          _placeShip(x, y, shipSize, horizontal);
          display();
          placed = true;
        } else {
          stdout.writeln('Нельзя разместить корабль в этой позиции.');
        }
      }
    }
  }

  void display({bool hideShips = false}) {
    stdout.writeln('  0 1 2 3 4 5 6 7 8 9');
    for (int y = 0; y < size; y++) {
      stdout.write('$y ');
      for (int x = 0; x < size; x++) {
        var cell = grid[y][x];
        if (cell.isHit && cell.isShip) {
          stdout.write('X ');
        } else if (cell.isHit && !cell.isShip) {
          stdout.write('o ');
        } else if (cell.isShip && !hideShips) {
          stdout.write('■ ');
        } else {
          stdout.write('· ');
        }
      }
      stdout.writeln();
    }
  }

  bool shoot(int x, int y) {
    if (x < 0 || y < 0 || x >= size || y >= size) return false;
    var cell = grid[y][x];
    if (cell.isHit) return false;
    cell.isHit = true;
    return cell.isShip;
  }

  bool allShipsSunk() {
    for (var row in grid) {
      for (var cell in row) {
        if (cell.isShip && !cell.isHit) return false;
      }
    }
    return true;
  }
}

abstract class Player {
  final String name;
  final Board board = Board();
  Player(this.name);
  Point<int> getMove();
}

class HumanPlayer extends Player {
  HumanPlayer(super.name);
  @override
  Point<int> getMove() {
    while (true) {
      stdout.write('$name, введите координаты выстрела (x y): ');
      var input = stdin.readLineSync();
      if (input == null) continue;
      var parts = input.split(' ');
      if (parts.length != 2) continue;
      var x = int.tryParse(parts[0]);
      var y = int.tryParse(parts[1]);
      if (x == null || y == null) continue;
      if (x >= 0 && x < Board.size && y >= 0 && y < Board.size) {
        return Point(x, y);
      } else {
        stdout.writeln('Некорректные координаты.');
      }
    }
  }
}

class AIPlayer extends Player {
  final Random random = Random();
  final List<Point<int>> used = [];
  AIPlayer(super.name);

  @override
  Point<int> getMove() {
    Point<int> move;
    do {
      move = Point(random.nextInt(Board.size), random.nextInt(Board.size));
    } while (used.contains(move));
    used.add(move);
    stdout.writeln('$name стреляет в ${move.x}, ${move.y}');
    return move;
  }
}

class Game {
  final Player player1;
  final Player player2;

  Game(this.player1, this.player2);

  void start() {
    stdout.writeln('\n--- Расстановка кораблей ---');
    if (player1 is HumanPlayer) {
      stdout.writeln('Игрок ${player1.name} расставляет корабли.');
      player1.board.placeShipsManually();
    } else {
      player1.board.placeShipsRandomly();
    }

    player2.board.placeShipsRandomly();

    stdout.writeln('\n--- Игра началась! ---');
    bool player1Turn = true;

    while (true) {
      var attacker = player1Turn ? player1 : player2;
      var defender = player1Turn ? player2 : player1;

      stdout.writeln('\nПоле противника:');
      defender.board.display(hideShips: true);

      var move = attacker.getMove();
      bool hit = defender.board.shoot(move.x, move.y);
      stdout.writeln(hit ? 'Попадание!' : 'Мимо!');

      if (defender.board.allShipsSunk()) {
        stdout.writeln('\n${attacker.name} победил!');
        break;
      }

      player1Turn = !player1Turn;
    }
  }
}

void main() {
  stdout.writeln('МОРСКОЙ БОЙ');
  stdout.writeln('1 — Играть против компьютера');
  stdout.writeln('2 — Играть вдвоем');
  stdout.write('Выбор: ');
  var choice = stdin.readLineSync();

  late Game game;
  if (choice == '2') {
    game = Game(HumanPlayer('Игрок 1'), HumanPlayer('Игрок 2'));
  } else {
    game = Game(HumanPlayer('Игрок'), AIPlayer('Компьютер'));
  }

  game.start();

  stdout.writeln('\nСыграть снова? (y/n)');
  if (stdin.readLineSync()?.toLowerCase() == 'y') {
    main();
  } else {
    stdout.writeln('До встречи!');
  }
}
