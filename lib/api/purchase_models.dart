class PurchaseIncome {
  PurchaseIncome({
    required this.purchaseTime,
    required this.total,
  });

  final String purchaseTime;
  final int total;

  factory PurchaseIncome.fromJson(Map<String, dynamic> json) {
    return PurchaseIncome(
      purchaseTime: (json['purchase_time'] as String?) ?? '',
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class PurchaseDetail {
  PurchaseDetail({
    required this.id,
    required this.passangerId,
    required this.passangerName,
    required this.seatNumber,
  });

  final int id;
  final String passangerId;
  final String passangerName;
  final String seatNumber;

  factory PurchaseDetail.fromJson(Map<String, dynamic> json) {
    return PurchaseDetail(
      id: (json['id'] as num).toInt(),
      passangerId: (json['passanger_id'] as String?) ?? '',
      passangerName: (json['passanger_name'] as String?) ?? '',
      seatNumber: (json['seat_number'] as String?) ?? '',
    );
  }
}

class PurchaseTrainDetails {
  PurchaseTrainDetails({
    required this.id,
    required this.name,
    required this.type,
  });

  final int id;
  final String name;
  final String type;

  factory PurchaseTrainDetails.fromJson(Map<String, dynamic> json) {
    return PurchaseTrainDetails(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
    );
  }
}

class PurchaseScheduleDetails {
  PurchaseScheduleDetails({
    required this.id,
    required this.departuredLocation,
    required this.departuredTime,
    required this.arrivedLocation,
    required this.arrivedTime,
    required this.price,
    required this.trainDetails,
  });

  final int id;
  final String departuredLocation;
  final String departuredTime;
  final String arrivedLocation;
  final String arrivedTime;
  final int price;
  final PurchaseTrainDetails? trainDetails;

  factory PurchaseScheduleDetails.fromJson(Map<String, dynamic> json) {
    final rawTrain = json['train_details'];
    PurchaseTrainDetails? train;
    if (rawTrain is Map) {
      train = PurchaseTrainDetails.fromJson(rawTrain.cast<String, dynamic>());
    }

    return PurchaseScheduleDetails(
      id: (json['id'] as num).toInt(),
      departuredLocation: (json['departured_location'] as String?) ?? '',
      departuredTime: (json['departured_time'] as String?) ?? '',
      arrivedLocation: (json['arrived_location'] as String?) ?? '',
      arrivedTime: (json['arrived_time'] as String?) ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      trainDetails: train,
    );
  }
}

class Purchase {
  Purchase({
    required this.id,
    required this.purchaseDate,
    required this.customerId,
    required this.scheduleId,
    required this.purchasesDetails,
    required this.scheduleDetails,
  });

  final int id;
  final String purchaseDate;
  final int customerId;
  final int scheduleId;
  final List<PurchaseDetail> purchasesDetails;
  final PurchaseScheduleDetails? scheduleDetails;

  factory Purchase.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['purchases_details'];
    final details = rawDetails is List
        ? rawDetails
            .whereType<Map>()
            .map((e) => PurchaseDetail.fromJson(e.cast<String, dynamic>()))
            .toList()
        : <PurchaseDetail>[];

    final rawSchedule = json['schedule_details'];
    PurchaseScheduleDetails? schedule;
    if (rawSchedule is Map) {
      schedule = PurchaseScheduleDetails.fromJson(rawSchedule.cast<String, dynamic>());
    }

    return Purchase(
      id: (json['id'] as num).toInt(),
      purchaseDate: (json['purchase_date'] as String?) ?? '',
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      scheduleId: (json['schedule_id'] as num?)?.toInt() ?? 0,
      purchasesDetails: details,
      scheduleDetails: schedule,
    );
  }
}
