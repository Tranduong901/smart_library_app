class BookModel {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final String description;
  final String? publishYear;
  final String? userNotes;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.description,
    this.publishYear,
    this.userNotes,
  });

  factory BookModel.fromFirestore(Map<String, dynamic> data, String docId) {
    return BookModel(
      id: docId,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
      publishYear: data['publishYear'],
      userNotes: data['userNotes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
      'description': description,
      'publishYear': publishYear,
      'userNotes': userNotes,
    };
  }
}
