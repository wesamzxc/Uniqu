/// In-memory fixtures for the frontend walkthrough. No credentials are persisted.
class DemoStudent {
  DemoStudent(this.email, this.name, this.password, [this.phone = '']);
  final String email;
  String name;
  String phone;
  String password;
}

class DemoAccounts {
  static const code = '7072';
  static final students = <String, DemoStudent>{
    's440000000@st.uqu.edu.sa': DemoStudent(
      's440000000@st.uqu.edu.sa',
      'أحمد محمد الحربي',
      'campus1234',
      '0551234567',
    ),
  };
  static DemoStudent? current;

  static DemoStudent? find(String email) =>
      students[email.trim().toLowerCase()];

  static bool signIn(String email, String password) {
    final student = find(email);
    if (student == null || student.password != password) return false;
    current = student;
    return true;
  }

  static void removeCurrent() {
    students.remove(current?.email.toLowerCase());
    current = null;
  }
}
