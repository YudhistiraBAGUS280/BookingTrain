final List<String> seatOptions = <String>[
  for (final letter in <String>['A', 'B', 'C', 'D', 'E'])
    for (var i = 1; i <= 24; i++)
      '$letter${i.toString().padLeft(2, '0')}',
];
