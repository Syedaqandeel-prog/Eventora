enum MenuCourse { starter, main, dessert, drinks }

extension MenuCourseX on MenuCourse {
  String get label => switch (this) {
        MenuCourse.starter => 'Starter',
        MenuCourse.main => 'Main Course',
        MenuCourse.dessert => 'Dessert',
        MenuCourse.drinks => 'Drinks',
      };
}

class MenuItem {
  MenuItem({required this.id, required this.name, required this.course});

  final String id;
  String name;
  MenuCourse course;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'course': course.name};

  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        course: MenuCourse.values.firstWhere(
          (c) => c.name == j['course'],
          orElse: () => MenuCourse.main,
        ),
      );
}
