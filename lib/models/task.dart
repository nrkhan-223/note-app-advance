class Task {
  int? id;
  String? title;
  String? desc;
  int? isCompleted;
  String? date;

  Task({
    this.id,
    this.title,
    this.desc,
    this.isCompleted,
    this.date,
  });

  Task.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    desc = json['desc'];
    isCompleted = json['isCompleted'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['title'] = title;
    data['desc'] = desc;
    data['isCompleted'] = isCompleted;
    data['date'] = date;
    return data;
  }

}
