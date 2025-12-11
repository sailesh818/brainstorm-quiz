class Riddle {
  final String question;
  final String answer;
  final List<String> options;
  final String hint;

  Riddle({
    required this.question,
    required this.answer,
    required this.options,
    required this.hint,
  });

  factory Riddle.fromJson(Map<String, dynamic> json) {
    return Riddle(
      question: json['question'],
      answer: json['answer'],
      options: List<String>.from(json['options']),
      hint: json['hint'],
    );
  }
}
