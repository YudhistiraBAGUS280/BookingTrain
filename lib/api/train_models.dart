class Seat {
  Seat({
    required this.id,
    required this.seatNumber,
  });

  final int id;
  final String seatNumber;

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: (json['id'] as num).toInt(),
      seatNumber: (json['seat_number'] as String?) ?? '',
    );
  }
}

class Wagon {
  Wagon({
    required this.id,
    required this.name,
    required this.trainId,
    required this.seatCount,
    required this.seats,
  });

  final int id;
  final String name;
  final int trainId;
  final int seatCount;
  final List<Seat> seats;

  factory Wagon.fromJson(Map<String, dynamic> json) {
    final rawSeats = json['seats'];
    final seats = rawSeats is List
        ? rawSeats
            .whereType<Map>()
            .map((e) => Seat.fromJson(e.cast<String, dynamic>()))
            .toList()
        : <Seat>[];

    return Wagon(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      trainId: (json['train_id'] as num).toInt(),
      seatCount: (json['seat_count'] as num?)?.toInt() ?? 0,
      seats: seats,
    );
  }
}

class Train {
  Train({
    required this.id,
    required this.name,
    required this.descriptions,
    required this.type,
    required this.wagons,
  });

  final int id;
  final String name;
  final String descriptions;
  final String type;
  final List<Wagon> wagons;

  factory Train.fromJson(Map<String, dynamic> json) {
    final rawWagons = json['wagons'];
    final wagons = rawWagons is List
        ? rawWagons
            .whereType<Map>()
            .map((e) => Wagon.fromJson(e.cast<String, dynamic>()))
            .toList()
        : <Wagon>[];

    return Train(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      descriptions: (json['descriptions'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      wagons: wagons,
    );
  }
}
