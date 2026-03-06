import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:smart_library_app/models/book_model.dart';

class BookService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 1. Tự động lấy danh sách sách từ Open Library API
  Future<List<BookModel>> fetchFromOpenLibrary(String query) async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      final url = Uri.parse('https://openlibrary.org/search.json?q=${Uri.encodeComponent(query)}&limit=20');
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List docs = data['docs'] ?? [];
        
        return docs.map((item) {
          final String coverId = item['cover_i']?.toString() ?? '';
          return BookModel(
            id: item['key'] ?? '',
            title: item['title'] ?? 'Không có tiêu đề',
            author: (item['author_name'] as List?)?.join(', ') ?? 'Ẩn danh',
            imageUrl: coverId.isNotEmpty
                ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
                : 'https://via.placeholder.com/150',
            description: item['first_publish_year'] != null
                ? 'Xuất bản lần đầu năm ${item['first_publish_year']}. Nội dung về: ${(item['subject'] 
                as List?)?.take(3).join(', ') ?? 'Đang cập nhật'}'
                : 'Chưa có mô tả chi tiết.',
            publishYear: item['first_publish_year']?.toString(),
          );
        }).toList();
      } else {
        throw Exception('Lỗi API: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 2. Thêm hoặc Cập nhật sách vào Firestore
  Future<void> saveToLibrary(BookModel book) async {
    await _firestore.collection('books').add(book.toMap());
  }

  Future<void> updateBook(String id, BookModel book) async {
    await _firestore.collection('books').doc(id).update(book.toMap());
  }

  /// 3. Lắng nghe dữ liệu realtime
  Stream<List<BookModel>> getLibraryStream() {
    return _firestore.collection('books').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => BookModel.fromFirestore(doc.data(), doc.id)).toList();
    });
  }

  /// 4. Xóa sách
  Future<void> deleteFromLibrary(String id) async {
    await _firestore.collection('books').doc(id).delete();
  }
}
