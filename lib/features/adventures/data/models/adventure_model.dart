class AdventureModel {
  final int id;
  final String title;
  final String description;
  final Validity validity;
  final Status status;
  final Progress progress;

  AdventureModel({
    required this.id,
    required this.title,
    required this.description,
    required this.validity,
    required this.status,
    required this.progress,
  });

  factory AdventureModel.fromJson(Map<String, dynamic> json) {
    return AdventureModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      validity: Validity.fromJson(json['validity']),
      status: Status.fromJson(json['status']),
      progress: Progress.fromJson(json['progress']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'validity': validity.toJson(),
      'status': status.toJson(),
      'progress': progress.toJson(),
    };
  }
}

class Validity {
  final String start;
  final String end;

  Validity({required this.start, required this.end});

  factory Validity.fromJson(Map<String, dynamic> json) {
    return Validity(start: json['start'], end: json['end']);
  }

  Map<String, dynamic> toJson() {
    return {'start': start, 'end': end};
  }

  String get formatted => '$start-$end';
}

class Status {
  final String state; // 'not_started', 'in_progress', 'completed'
  final String label;

  Status({required this.state, required this.label});

  factory Status.fromJson(Map<String, dynamic> json) {
    return Status(state: json['state'], label: json['label']);
  }

  Map<String, dynamic> toJson() {
    return {'state': state, 'label': label};
  }
}

class Progress {
  final int captured;
  final int total;
  final String label;

  Progress({required this.captured, required this.total, required this.label});

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      captured: json['captured'],
      total: json['total'],
      label: json['label'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'captured': captured, 'total': total, 'label': label};
  }
}

