class TrainDetails {
  TrainDetails({
    required this.id,
    required this.name,
    required this.descriptions,
    required this.type,
  });

  final int id;
  final String name;
  final String descriptions;
  final String type;

  factory TrainDetails.fromJson(Map<String, dynamic> json) {
    return TrainDetails(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      descriptions: (json['descriptions'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
    );
  }
}

class Schedule {
  Schedule({
    required this.id,
    required this.departuredLocation,
    required this.departuredTime,
    required this.arrivedLocation,
    required this.arrivedTime,
    required this.trainId,
    required this.price,
    this.trainDetails,
  });

  final int id;
  final String departuredLocation;
  final DateTime departuredTime;
  final String arrivedLocation;
  final DateTime arrivedTime;
  final int trainId;
  final int price;
  final TrainDetails? trainDetails;

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: (json['id'] as num).toInt(),
      departuredLocation: (json['departured_location'] as String?) ?? '',
      departuredTime: DateTime.parse((json['departured_time'] as String?) ?? ''),
      arrivedLocation: (json['arrived_location'] as String?) ?? '',
      arrivedTime: DateTime.parse((json['arrived_time'] as String?) ?? ''),
      trainId: (json['train_id'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      trainDetails: json['train_details'] is Map<String, dynamic>
          ? TrainDetails.fromJson((json['train_details'] as Map).cast<String, dynamic>())
          : null,
    );
  }
}
